USE hospital_data;

-- Evaluating if over all doctors with more experience attract more admission and revenue
CREATE VIEW doctor_data AS
SELECT
    doctor_id,
    full_name,
    years_experience,
    specialty,
    COUNT(admission_id) AS admission_count,
    SUM(bill_amount) AS amount_earned  -- years_experience, COUNT(admission_id) AS count
FROM hsp_doc_hosp_admissions_1 
GROUP BY doctor_id;

WITH doctor_tiers AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY years_experience) AS exp_quartile
    FROM doctor_data
)
SELECT
    exp_quartile,
    MIN(years_experience) AS min_exp,
    MAX(years_experience) AS max_exp,
    AVG(admission_count) AS avg_admits,
    ROUND(AVG(amount_earned),2) AS avg_amount_earned
FROM doctor_tiers
GROUP BY exp_quartile
ORDER BY exp_quartile;

SELECT * FROM hsp_doc_hosp_admissions_1;
-- Over all do doctors with more experience attract more admission and amount in same specialty
CREATE VIEW doctor_data AS
SELECT
    doctor_id,
    full_name,
    years_experience,
    specialty,
    COUNT(admission_id) AS admission_count,
    SUM(bill_amount) AS amount_earned  -- years_experience, COUNT(admission_id) AS count
FROM hsp_doc_hosp_admissions_1 
GROUP BY doctor_id;

WITH doctor_tiers AS (
    SELECT
        *,
        NTILE(4) OVER (PARTITION BY specialty ORDER BY years_experience) AS exp_quartile
    FROM doctor_data
)
SELECT
    specialty,
    exp_quartile,
    MIN(years_experience) AS min_exp,
    MAX(years_experience) AS max_exp,
    ROUND(AVG(admission_count),2) AS avg_admits,
    ROUND(AVG(amount_earned),2) AS avg_amount_earned
FROM doctor_tiers
GROUP BY specialty, exp_quartile
ORDER BY specialty, exp_quartile;
