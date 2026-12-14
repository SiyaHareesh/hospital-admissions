USE hospital_data;

-- Examining seasons and possible their possible impact.
ALTER TABLE hsp_admissions
ADD COLUMN season VARCHAR(50);

UPDATE hsp_admissions
SET season=CASE
    WHEN MONTH(admitted_on) IN (12, 1, 2) THEN 'Winter'
    WHEN MONTH(admitted_on) IN (3, 4, 5) THEN 'Summer'
    WHEN MONTH(admitted_on) IN (6,7,8,9) THEN 'Monsoon'
    WHEN MONTH(admitted_on) IN (10,11) THEN 'Autumn'
END;

CREATE VIEW hsp_doc_hospital_1 AS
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
-- DROP VIEW hsp_doc_hospital_1;

CREATE VIEW hsp_doc_hosp_admissions_1 AS 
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
    b.season,
    b.admitted_on,
    b.admission_type,
    b.discharged_on,
    b.outcome,
    b.bill_amount,
    b.readmitted_30d
FROM hsp_doc_hospital as a
RIGHT JOIN hsp_admissions as b 
    ON a.doctor_id = b.doctor_id;

SELECT 
    diagnosis, 
    ROUND(((COUNT(CASE WHEN season = 'Winter' THEN 1 END)*100)/(COUNT(admission_id))),2) AS winter_pct,
    ROUND(((COUNT(CASE WHEN season = 'Summer' THEN 1 END)*100)/(COUNT(admission_id))),2) AS summer_pct,
    ROUND(((COUNT(CASE WHEN season = 'Autumn' THEN 1 END)*100)/(COUNT(admission_id))),2) AS autumn_pct,
    ROUND(((COUNT(CASE WHEN season = 'Monsoon' THEN 1 END)*100)/(COUNT(admission_id))),2) AS monsoon_pct 
FROM hsp_doc_hosp_admissions_1
-- WHERE readmitted_30d !=0
GROUP BY diagnosis
ORDER BY monsoon_pct DESC;

-- Examining seasons based on city wise spikes in malaria/dengue/typhoid
SELECT 
    city,
    diagnosis, 
    ROUND(((COUNT(CASE WHEN season = 'Winter' THEN 1 END)*100)/(COUNT(admission_id))),2) AS winter_pct,
    ROUND(((COUNT(CASE WHEN season = 'Summer' THEN 1 END)*100)/(COUNT(admission_id))),2) AS summer_pct,
    ROUND(((COUNT(CASE WHEN season = 'Autumn' THEN 1 END)*100)/(COUNT(admission_id))),2) AS autumn_pct,
    ROUND(((COUNT(CASE WHEN season = 'Monsoon' THEN 1 END)*100)/(COUNT(admission_id))),2) AS monsoon_pct 
FROM hsp_doc_hosp_admissions_1
WHERE diagnosis IN ('Malaria', 'Dengue fever', 'Typhoid')
-- WHERE readmitted_30d !=0
GROUP BY city, diagnosis 
ORDER BY monsoon_pct DESC;

-- Exploring strain during the months of monsoon: 24
WITH unique_dates AS (
    SELECT 
        YEAR(admitted_on) AS year,
        MONTH(admitted_on) AS month
    FROM hsp_doc_hosp_admissions_1
    GROUP BY year, month
    ORDER BY year, month
)
SELECT 
    COUNT(year) AS total_months
FROM unique_dates;

SELECT
    (SELECT ROUND(COUNT(CASE WHEN admission_type = 'Emergency' THEN 1 END)/24, 2) FROM hsp_doc_hosp_admissions_1) AS avg_monthly_admissions,
    ROUND(COUNT(CASE WHEN admission_type = 'Emergency' THEN 1 END)/8, 2) AS avg_monthly_admissions_monsoon,
    (SELECT ROUND(AVG(DATEDIFF(discharged_on,admitted_on)+1),2) FROM hsp_doc_hosp_admissions_1) AS avg_los,
    ROUND(AVG(DATEDIFF(discharged_on,admitted_on)+1),2) AS avg_los_monsoon
FROM hsp_doc_hosp_admissions_1
WHERE season='Monsoon' AND discharged_on IS NOT NULL;

SELECT
    (SELECT ROUND(COUNT(admission_id)/24, 2) FROM hsp_doc_hosp_admissions_1) AS avg_monthly_admissions,
    ROUND(COUNT(admission_id)/8, 2) AS avg_monthly_admissions_monsoon,
    (SELECT ROUND(AVG(DATEDIFF(discharged_on,admitted_on)+1),2) FROM hsp_doc_hosp_admissions_1) AS avg_los,
    ROUND(AVG(DATEDIFF(discharged_on,admitted_on)+1),2) AS avg_los_monsoon
FROM hsp_doc_hosp_admissions_1
WHERE season='Monsoon' AND discharged_on IS NOT NULL;
