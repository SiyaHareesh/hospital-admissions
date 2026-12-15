# Hospital Admissions Analytics

SQL and Power BI analysis of **4,000 in-patient admissions** across a network of **30 hospitals** (source: **DataStride**), covering ownership economics, patient migration, insurance distribution, seasonal surge patterns, physician experience tiers, and clinical outcomes (`LAMA`, 30-day readmissions, and mortality). Raw data `INSERT` scripts are excluded from this repository to keep the codebase clean and avoid exposing raw records.

## Dataset & Schema Overview

* **Data Source:** DataStride
* **Scale:** 4,000 in-patient admission records across 30 hospitals, capturing specialties, doctors, patients, diagnoses, length of stay, billing, and payment/insurance coverage.
* **Semi-Star Schema:**
  * **Fact Table:** `hsp_admissions`
  * **Dimension Tables:** `hsp_patients`, `hsp_doctors`, `hsp_hospitals`
  * **Bridge Relationship:** `hsp_admissions` does not carry a direct foreign key to `hsp_hospitals`; facility attributes (`hospital_id`, `hospital_name`, `city`, `ownership`, `beds`) connect to admissions through `hsp_doctors` (`doctor_id`).

## Repository Structure

```text
├── sql/
│   ├── 01_ownership_analysis.sql
│   ├── 02_migrant_patients.sql
│   ├── 03_insurance_analysis.sql
│   ├── 04_seasonality.sql
│   ├── doctor.sql
│   └── outcome_analysis.sql
└── README.md
```

## Analytical Views

* **`hsp_doc_hospital` / `hsp_doc_hospital_1`**: Joins `hsp_doctors` with `hsp_hospitals` on `hospital_id`.
* **`hsp_doc_hosp_admissions` / `hsp_doc_hosp_admissions_1`**: Connects provider and hospital fields to `hsp_admissions` (including `season` after `04_seasonality.sql` updates `hsp_admissions`).
* **`doctor_data`**: Aggregates admission counts and billed revenue per doctor across `hsp_doc_hosp_admissions_1`.

## Analytical Scope

1. **Ownership Based Differences (`sql/01_ownership_analysis.sql`):** Determines ownership-based differences across total admissions, total beds, total revenue, average revenue per admission, and revenue per bed; decomposes revenue per bed into throughput and average bill, and evaluates length of stay, bed vacancy rates, admission types, and case mix.
2. **Migrant vs. Non-Migrant Patients Per City (`sql/02_migrant_patients.sql`):** Compares patients admitted outside their home city against local patients by city.
3. **Insurance Based Analysis (`sql/03_insurance_analysis.sql`):** Examines whether insurance affects length of stay and maps how insurance coverage is distributed across hospital ownership types, diagnoses, and admission types.
4. **Seasonality (`sql/04_seasonality.sql`):** Identifies diseases that dominate during Monsoon, explores potential strain during Monsoon conditions driven by overall increases in patients, and examines city-wise spikes in admissions during Monsoon.
5. **Doctors (`sql/doctor.sql`):** Analyses potential increments in revenue and admissions both overall with experience and within each specialty.
6. **Outcome Based Analysis (`sql/outcome_analysis.sql`):** Identifies which diagnoses, admission types, ownerships, and insurance types have higher incidences of LAMA, readmissions, and deaths, along with hospital-level outcome breakdowns.
7. **Interactive Dashboard (`Hospital_Data.pbix`):** Presents the analyzed SQL outputs in a consolidated Power BI report covering hospital ownership performance, patient migration, seasonal trends, physician experience tiers, and clinical outcomes.
