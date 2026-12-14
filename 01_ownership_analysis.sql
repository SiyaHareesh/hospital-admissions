CREATE DATABASE hospital_data;
USE hospital_data;

CREATE TABLE hsp_hospitals (
  hospital_id INTEGER PRIMARY KEY,
  hospital_name VARCHAR(80),
  city VARCHAR(40),
  ownership VARCHAR(12),
  beds INTEGER
);

CREATE TABLE hsp_doctors (
  doctor_id INTEGER PRIMARY KEY,
  full_name VARCHAR(80),
  hospital_id INTEGER,
  specialty VARCHAR(30),
  years_experience INTEGER,
  FOREIGN KEY (hospital_id) REFERENCES hsp_hospitals (hospital_id)
);

CREATE TABLE hsp_patients (
  patient_id INTEGER PRIMARY KEY,
  age INTEGER,
  sex VARCHAR(1),
  home_city VARCHAR(40),
  insurance VARCHAR(20)
);

CREATE TABLE hsp_admissions (
  admission_id INTEGER PRIMARY KEY,
  patient_id INTEGER,
  doctor_id INTEGER,
  diagnosis VARCHAR(40),
  admitted_on DATE,
  admission_type VARCHAR(12),
  discharged_on DATE,
  outcome VARCHAR(20),
  bill_amount DECIMAL(12,2),
  readmitted_30d INTEGER,
  FOREIGN KEY (patient_id) REFERENCES hsp_patients (patient_id),
  FOREIGN KEY (doctor_id) REFERENCES hsp_doctors (doctor_id)
);

--Sourced data was inserted.
-- Create a view to combine doctor and corresponding hospital data:
CREATE VIEW hsp_doc_hospital AS
SELECT
    d.doctor_id,
    d.full_name,
    d.specialty,
    d.years_experience,
    h.hospital_id,
    h.hospital_name,
    h.city,
    h.ownership,
    h.beds
FROM hsp_doctors as d
LEFT JOIN hsp_hospitals as h
    ON d.hospital_id = h.hospital_id;

-- Create a view to combine doctor, hospital and admissions data:
CREATE VIEW hsp_doc_hosp_admissions AS
SELECT
    a.doctor_id,
    a.full_name,
    a.specialty,
    a.years_experience,
    a.hospital_id,
    a.hospital_name,
    a.city,
    a.ownership,
    a.beds,
    b.admission_id,
    b.patient_id,
    b.diagnosis,
    b.admitted_on,
    b.admission_type,
    b.discharged_on,
    b.outcome,
    b.bill_amount,
    b.readmitted_30d
FROM hsp_doc_hospital as a
RIGHT JOIN hsp_admissions as b
    ON a.doctor_id = b.doctor_id;

-- Average bill amounts across ownership types 
SELECT
    ownership,
    ROUND(AVG(bill_amount),3) as avg_amount
FROM hsp_doc_hosp_admissions
GROUP BY ownership;

-- Bill amounts per bed across the different ownership types 
SELECT
    a.ownership,
    a.total_amount,
    b.total_beds,
    ROUND((a.total_amount/b.total_beds),3) AS amount_per_bed
FROM (
    SELECT
        ownership,
        SUM(bill_amount) as total_amount
    FROM hsp_doc_hosp_admissions
    GROUP BY ownership
) AS a
LEFT JOIN (
    SELECT
        ownership,
        SUM(beds) AS total_beds
    FROM hsp_hospitals
    GROUP BY ownership
) AS b
    ON a.ownership = b.ownership;

-- Exploring reasons for differences in amount/bed per ownership type
-- amount/bed = (tot admission/tot beds) x (tot amount)/(tot admission)
-- tot admission/tot beds: Throughput
-- tot amount/tot admission: avg amount (influenced by pricing and case mix: already determined)

-- Calculating throughput
SELECT
    a.ownership,
    a.total_admissions,
    b.total_beds,
    (total_admissions/total_beds) AS throughput
FROM (
    SELECT
        ownership,
        COUNT(admission_id) AS total_admissions
    FROM hsp_doc_hosp_admissions
    GROUP BY ownership
) AS a
LEFT JOIN (
    SELECT
        ownership,
        SUM(beds) AS total_beds
    FROM hsp_hospitals
    GROUP BY ownership
) AS b
    ON a.ownership = b.ownership;

-- Private ownership hospitals have a low throughput
-- This is a cause for low amount/bed despite high amount/admission
-- Exploring the cause for low throughtput: 
-- Possibly related to higher number of beds, capacity utilization, occupancy, discharge turnaround:empty beds/long stay

-- 67 instances of non-availability of discharge_id (have not left hospital yet/ have passed away)
SELECT COUNT(admission_id)
FROM hsp_doc_hosp_admissions
WHERE admitted_on IS NULL OR discharged_on IS NULL;

-- Average Length of Stay is comparable across ownerships. LOS may not contribute to low throughput. Empty beds may be a factor
SELECT
    ownership,
    AVG(DATEDIFF(discharged_on, admitted_on)) AS AVG_LOS
FROM hsp_doc_hosp_admissions
WHERE discharged_on IS NOT NULL
GROUP BY ownership;

-- Exploring vacancy rate as the possible reason for low throughput
-- Vacancy is nearly the same across the different ownership types. Next possible cause for low throughput is likely case mix.
-- Evaluating admission_type post this anyways to verify
WITH a AS (
    WITH days_count AS (
        SELECT (DATEDIFF(MAX(discharged_on), MIN(admitted_on))+1) AS total_days
        FROM hsp_doc_hosp_admissions
        WHERE discharged_on IS NOT NULL
    ),
    total_los AS (
        SELECT
            ownership,
            SUM(DATEDIFF(discharged_on, admitted_on)) AS sum_los
        FROM hsp_doc_hosp_admissions
        WHERE discharged_on IS NOT NULL
        GROUP BY ownership
    )
    SELECT
        t.ownership,
        t.sum_los,
        d.total_days,
        ROUND(t.sum_los / d.total_days, 2) AS avg_occupied_beds_per_day
    FROM total_los AS t
    CROSS JOIN days_count AS d
),
b AS (
    SELECT
        ownership,
        SUM(beds) AS total_beds
    FROM hsp_hospitals
    GROUP BY ownership
)
SELECT
    a.ownership,
    a.sum_los,
    a.total_days,
    a.avg_occupied_beds_per_day,
    b.total_beds,
    ((b.total_beds-(ROUND(a.sum_los / a.total_days, 2)))/b.total_beds)*100 AS vacancy_rate
FROM a
LEFT JOIN b
    ON a.ownership=b.ownership;

-- Exploring the distribution of admission_type as a possible influence 
-- Despite higher instances of emergency cases in Private, there is also a comparable amount of high cases in Government
-- Also vacancy rate is high enough to accomodate more individuals
-- Thus eliminating this as a cause for low-throughput
SELECT
    ownership,
    COUNT(CASE WHEN admission_type = 'Emergency' THEN 1 END) AS count_emergency,
    COUNT(CASE WHEN admission_type = 'Transfer' THEN 1 END) AS count_transfer,
    COUNT(CASE WHEN admission_type = 'Planned' THEN 1 END) AS count_planned,
    COUNT(admission_type) AS total_count,
    ROUND((COUNT(CASE WHEN admission_type = 'Emergency' THEN 1 END) * 100.0) / COUNT(admission_type), 2) AS pct_emergency,
    ROUND((COUNT(CASE WHEN admission_type = 'Transfer' THEN 1 END) * 100.0) / COUNT(admission_type), 2) AS pct_transfer,
    ROUND((COUNT(CASE WHEN admission_type = 'Planned' THEN 1 END) * 100.0) / COUNT(admission_type), 2) AS pct_planned
FROM hsp_doc_hosp_admissions
GROUP BY ownership;

-- Exploring the impact of case mix on throughput
SELECT
    ownership,
    diagnosis,
    COUNT(admission_id) AS admits,
    ROUND(100.0 * COUNT(admission_id) / SUM(COUNT(admission_id)) OVER (PARTITION BY ownership),2) AS pct_of_ownership_admits,
    ROUND(AVG(bill_amount), 2) AS avg_bill,
    ROUND(SUM(bill_amount), 2) AS total_bill
FROM hsp_doc_hosp_admissions
WHERE diagnosis IS NOT NULL
GROUP BY ownership, diagnosis
-- ORDER BY ownership, admits DESC;
ORDER BY diagnosis;

-- Concluding low throughput in Private category to be due to higher number of beds.
