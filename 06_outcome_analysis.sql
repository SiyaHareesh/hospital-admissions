USE hospital_data;

-- Exploring outcome based analysis: 
SELECT 
    outcome,
    SUM(COUNT(admission_id)) OVER () AS total_outcomes,
    COUNT(admission_id) AS count,
    (((COUNT(admission_id)) * 100)/(SUM(COUNT(admission_id)) OVER ())) AS pct_outcome
FROM hsp_doc_hosp_admissions_1
GROUP BY outcome;

-- Which diagnosis have higher incidences LAMA
SELECT
    diagnosis,
    ((COUNT(CASE WHEN outcome='LAMA' THEN 1 END)*100)/COUNT(admission_id)) AS lama_rate
FROM hsp_doc_hosp_admissions_1
GROUP BY diagnosis
ORDER BY lama_rate DESC;

-- Which admission_type have higher incidences LAMA
-- Transfer is high mostly due to low counts
SELECT
    admission_type,
    COUNT(CASE WHEN outcome='LAMA' THEN 1 END) AS lama,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN outcome='LAMA' THEN 1 END)*100)/COUNT(admission_id)) AS lama_rate
FROM hsp_doc_hosp_admissions_1
GROUP BY admission_type
ORDER BY lama_rate DESC;

-- Which ownership have higher incidences LAMA
SELECT 
    ownership, 
    COUNT(CASE WHEN outcome!='LAMA' THEN 1 END) AS nonlama,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN outcome!='LAMA' THEN 1 END)*100)/COUNT(admission_id)) AS nonlama_rate,
    ROUND(AVG(CASE WHEN outcome != 'LAMA' THEN bill_amount END), 2) AS nonlama_avg_bill,
    COUNT(CASE WHEN outcome='LAMA' THEN 1 END) AS lama,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN outcome='LAMA' THEN 1 END)*100)/COUNT(admission_id)) AS lama_rate,
    ROUND(AVG(CASE WHEN outcome = 'LAMA' THEN bill_amount END), 2) AS lama_avg_bill
FROM hsp_doc_hosp_admissions_1
GROUP BY ownership
ORDER BY nonlama_rate DESC;

-- Which insurance type has higher incidences LAMA
SELECT
    insurance, 
    COUNT(CASE WHEN outcome='LAMA' THEN 1 END) AS lama,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN outcome='LAMA' THEN 1 END)*100)/COUNT(admission_id)) AS lama_rate
FROM hsp_doc_hosp_admissions_1 as dha
LEFT JOIN hsp_patients as hp
    ON dha.patient_id=hp.patient_id
GROUP BY insurance
ORDER BY lama_rate DESC;

SELECT 
    ownership,
    insurance,
    COUNT(CASE WHEN outcome!='LAMA' THEN 1 END) AS nonlama,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN outcome!='LAMA' THEN 1 END)*100)/COUNT(admission_id)) AS nonlama_rate,
    ROUND(AVG(CASE WHEN outcome != 'LAMA' THEN bill_amount END), 2) AS nonlama_avg_bill,
    COUNT(CASE WHEN outcome='LAMA' THEN 1 END) AS lama,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN outcome='LAMA' THEN 1 END)*100)/COUNT(admission_id)) AS lama_rate,
    ROUND(AVG(CASE WHEN outcome = 'LAMA' THEN bill_amount END), 2) AS lama_avg_bill
FROM hsp_doc_hosp_admissions_1 as dha
LEFT JOIN hsp_patients as hp
    ON dha.patient_id=hp.patient_id
GROUP BY ownership, insurance
ORDER BY nonlama_rate DESC;

-- Exploring re-admissions
SELECT
    diagnosis,
    ((COUNT(CASE WHEN readmitted_30d!=0 THEN 1 END)*100)/COUNT(admission_id)) AS readmission_rate
FROM hsp_doc_hosp_admissions_1
GROUP BY diagnosis
ORDER BY readmission_rate DESC;

-- Which admission_type have higher incidences readmissions
-- Again more due to low transfer rate
SELECT
    admission_type,
    COUNT(CASE WHEN readmitted_30d!=0 THEN 1 END) AS readmission,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN readmitted_30d!=0 THEN 1 END)*100)/COUNT(admission_id)) AS readmission_rate
FROM hsp_doc_hosp_admissions_1
GROUP BY admission_type
ORDER BY readmission_rate DESC;

-- Which ownership have higher incidences readmissions
SELECT 
    ownership, 
    COUNT(CASE WHEN readmitted_30d=0 THEN 1 END) AS normal,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN readmitted_30d=0 THEN 1 END)*100)/COUNT(admission_id)) AS normal_rate,
    ROUND(AVG(CASE WHEN readmitted_30d=0 THEN bill_amount END), 2) AS normal_avg_bill,
    COUNT(CASE WHEN readmitted_30d!=0 THEN 1 END) AS readmission,
    COUNT(admission_id) AS total,
    ((COUNT(CASE WHEN readmitted_30d!=0 THEN 1 END)*100)/COUNT(admission_id)) AS readmission_rate,
    ROUND(AVG(CASE WHEN readmitted_30d!=0 THEN bill_amount END), 2) AS readmission_avg_bill
FROM hsp_doc_hosp_admissions_1
GROUP BY ownership
ORDER BY normal_rate DESC;

-- Which insurance type has higher incidences of 30-day readmissions
SELECT 
    hp.insurance,
    COUNT(CASE WHEN dha.readmitted_30d != 0 THEN 1 END) AS readmission,
    COUNT(dha.admission_id) AS total,
    ROUND((COUNT(CASE WHEN dha.readmitted_30d != 0 THEN 1 END) * 100) / COUNT(dha.admission_id), 4) AS readmission_rate
FROM hsp_doc_hosp_admissions_1 AS dha
LEFT JOIN hsp_patients AS hp
    ON dha.patient_id = hp.patient_id
GROUP BY hp.insurance
ORDER BY readmission_rate DESC;

-- Breakdown by ownership and insurance (normal vs. 30-day readmission + avg bill)
SELECT 
    dha.ownership,
    hp.insurance,
    COUNT(CASE WHEN dha.readmitted_30d = 0 THEN 1 END) AS normal,
    COUNT(dha.admission_id) AS total,
    ROUND((COUNT(CASE WHEN dha.readmitted_30d = 0 THEN 1 END) * 100) / COUNT(dha.admission_id), 4) AS normal_rate,
    ROUND(AVG(CASE WHEN dha.readmitted_30d = 0 THEN dha.bill_amount END), 2) AS normal_avg_bill,
    COUNT(CASE WHEN dha.readmitted_30d != 0 THEN 1 END) AS readmission,
    ROUND((COUNT(CASE WHEN dha.readmitted_30d != 0 THEN 1 END) * 100) / COUNT(dha.admission_id), 4) AS readmission_rate,
    ROUND(AVG(CASE WHEN dha.readmitted_30d != 0 THEN dha.bill_amount END), 2) AS readmission_avg_bill
FROM hsp_doc_hosp_admissions_1 AS dha
LEFT JOIN hsp_patients AS hp
    ON dha.patient_id = hp.patient_id
GROUP BY dha.ownership, hp.insurance
ORDER BY readmission_rate DESC;

-- Exploring deaths
SELECT 
    diagnosis,
    COUNT(CASE WHEN outcome='Died' THEN 1 END) AS death_count,
    (COUNT(admission_id)) AS total_count,
    ROUND(100.0 * COUNT(CASE WHEN outcome = 'Died' THEN 1 END)/ NULLIF(COUNT(admission_id), 0),2) AS death_rate_pct
FROM hsp_doc_hosp_admissions_1
GROUP BY diagnosis
ORDER BY death_rate_pct DESC;

SELECT 
    insurance,
    COUNT(CASE WHEN outcome='Died' THEN 1 END) AS death_count,
    (COUNT(admission_id)) AS total_count,
    ROUND(100.0 * COUNT(CASE WHEN outcome = 'Died' THEN 1 END)/ NULLIF(COUNT(admission_id), 0),2) AS death_rate_pct
FROM hsp_doc_hosp_admissions_1 AS dha
LEFT JOIN hsp_patients AS hp
    ON dha.patient_id=hp.patient_id
GROUP BY insurance
ORDER BY death_rate_pct DESC;

-- Exploring hospital wise
SELECT 
    city,
    hospital_name,
    ROUND((COUNT(admission_id)*100.0/(SELECT COUNT(admission_id) FROM hsp_doc_hosp_admissions_1)),4) AS pct_admission,
    ROUND((COUNT(CASE WHEN outcome='Died' THEN 1 END)*100.0/COUNT(admission_id)),4) AS pct_death,
    ROUND((COUNT(CASE WHEN outcome='LAMA' THEN 1 END)*100.0/COUNT(admission_id)),4) AS pct_lama
FROM hsp_doc_hosp_admissions_1
GROUP BY city, hospital_name
ORDER BY pct_death DESC;
