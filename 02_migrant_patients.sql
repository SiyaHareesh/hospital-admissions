USE hospital_data;

-- Exploring how many patients travel to hospitals in other cities: Migrant Patients 
WITH 
migrant_patients AS (
    SELECT
        city,
        COUNT(admission_id) AS migrant_count
    FROM hsp_patients as hp
    LEFT JOIN hsp_doc_hosp_admissions as dha
        ON hp.patient_id=dha.patient_id
    WHERE home_city != city
    GROUP BY city
),
nonmigrant_patients AS (
    SELECT
        city,
        COUNT(admission_id) AS nonmigrant_count
    FROM hsp_patients as hp
    LEFT JOIN hsp_doc_hosp_admissions as dha
        ON hp.patient_id=dha.patient_id
    WHERE home_city = city
    GROUP BY city
)
SELECT 
    mp.city, 
    IFNULL(mp.migrant_count, 0) AS migrant_count, 
    IFNULL(nmp.nonmigrant_count, 0) AS nonmigrant_count, 
    (IFNULL(mp.migrant_count, 0)+IFNULL(nmp.nonmigrant_count, 0)) AS total_count,
    ROUND(((IFNULL(mp.migrant_count, 0)/(IFNULL(mp.migrant_count, 0)+IFNULL(nmp.nonmigrant_count, 0)))*100),2) AS percentage_migrants,
    ROUND(((IFNULL(nmp.nonmigrant_count, 0)/(IFNULL(mp.migrant_count, 0)+IFNULL(nmp.nonmigrant_count, 0)))*100),2) AS percentage_nonmigrants
FROM migrant_patients as mp
LEFT JOIN nonmigrant_patients as nmp
    ON mp.city=nmp.city
-- ORDER BY mp.migrant_count DESC;
ORDER BY percentage_migrants DESC;
