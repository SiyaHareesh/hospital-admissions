USE hospital_data;

-- Exploring Insurance 
-- Share of admissions and total bill_amount is covered by Government scheme, Private, Employer, or None (out-of-pocket)
-- Length of stay as per insurance type:
WITH hsp_diagnosis_patients AS (
    SELECT 
        ha.admission_id,
        ha.patient_id,
        ha.doctor_id,
        ha.diagnosis,
        ha.admitted_on,
        ha.admission_type,
        ha.discharged_on,
        ha.outcome,
        ha.bill_amount,
        ha.readmitted_30d,
        hp.age,
        hp.sex,
        hp.home_city,
        hp.insurance 
    FROM hsp_admissions as ha 
    LEFT JOIN hsp_patients as hp
        ON ha.patient_id=hp.patient_id
)
SELECT 
    insurance,
    COUNT(admission_id) AS count, 
    SUM(COUNT(admission_id)) OVER () AS total_admissions,
    ROUND((COUNT(admission_id) * 100.0) / SUM(COUNT(admission_id)) OVER (), 2) AS pct_count,
    SUM(bill_amount) AS bill,
    SUM(SUM(bill_amount)) OVER () AS total_bill,
    ROUND((SUM(bill_amount) * 100.0) / SUM(SUM(bill_amount)) OVER (), 2) AS pct_bill,
    ROUND(AVG(GREATEST(DATEDIFF(discharged_on, admitted_on), 1)), 2) AS avg_los,
    ROUND(STDDEV(GREATEST(DATEDIFF(discharged_on, admitted_on), 1)), 2) AS std_dev
FROM hsp_diagnosis_patients 
WHERE discharged_on IS NOT NULL
GROUP BY insurance;

-- Insurance split is consistent among diagnoses. Govt scheme dominates.
WITH hsp_diagnosis_patients AS (
    SELECT 
        ha.admission_id,
        ha.diagnosis,
        hp.insurance
    FROM hsp_admissions AS ha
    LEFT JOIN hsp_patients AS hp
        ON ha.patient_id = hp.patient_id
)
SELECT 
    diagnosis,
    COUNT(CASE WHEN insurance = 'Government scheme' THEN 1 END) AS government_scheme,
    COUNT(CASE WHEN insurance = 'Private' THEN 1 END) AS private_ins,
    COUNT(CASE WHEN insurance = 'Employer' THEN 1 END) AS employer,
    COUNT(CASE WHEN insurance = 'None' THEN 1 END) AS none_oop,
    COUNT(admission_id) AS total_admissions
FROM hsp_diagnosis_patients
GROUP BY diagnosis
ORDER BY total_admissions DESC;

-- Insurance split is consistent among admission type. Govt scheme dominates
WITH hsp_admission_patients AS (
    SELECT 
        ha.admission_id,
        ha.admission_type,
        hp.insurance
    FROM hsp_admissions AS ha
    LEFT JOIN hsp_patients AS hp
        ON ha.patient_id = hp.patient_id
)
SELECT 
    admission_type,
    COUNT(CASE WHEN insurance = 'Government scheme' THEN 1 END) AS government_scheme,
    COUNT(CASE WHEN insurance = 'Private' THEN 1 END) AS private_ins,
    COUNT(CASE WHEN insurance = 'Employer' THEN 1 END) AS employer,
    COUNT(CASE WHEN insurance = 'None' THEN 1 END) AS none_oop,
    COUNT(admission_id) AS total_admissions
FROM hsp_admission_patients
GROUP BY admission_type
ORDER BY total_admissions DESC;

-- Distribution of insurance with hospital type.Govt scheme dominates
WITH hsp_admission_patient AS (
    SELECT
        ha.admission_id,
        ha.ownership,
        ha.patient_id,
        ha.doctor_id,
        ha.hospital_id,
        ha.diagnosis,
        ha.admitted_on,
        ha.admission_type,
        ha.discharged_on,
        ha.outcome,
        ha.bill_amount,
        ha.readmitted_30d,
        hp.age,
        hp.sex,
        hp.home_city,
        hp.insurance    
    FROM hsp_doc_hosp_admissions AS ha
    LEFT JOIN hsp_patients AS hp
        ON ha.patient_id = hp.patient_id
)
SELECT 
    ownership,
    COUNT(CASE WHEN insurance = 'Government scheme' THEN 1 END) AS government_scheme,
    COUNT(CASE WHEN insurance = 'Private' THEN 1 END) AS private_scheme,
    COUNT(CASE WHEN insurance = 'Employer' THEN 1 END) AS employer_scheme,
    COUNT(CASE WHEN insurance = 'None' THEN 1 END) AS none_scheme,
    COUNT(admission_id) AS total_admissions
FROM hsp_admission_patient 
GROUP BY ownership
ORDER BY total_admissions DESC;
