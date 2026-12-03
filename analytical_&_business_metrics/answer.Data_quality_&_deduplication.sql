---A. Data quality & deduplication
SELECT COUNT(*) AS raw_rows FROM stg_hospital.dbo.hospital_admissions_raw;
SELECT COUNT(*) AS fact_rows FROM dwh_hospital.dbo.dwh_fact_admission;

---2. Find duplicates in raw before dedup

SELECT
    LTRIM(RTRIM(patient_id)) AS patient_id,
    TRY_CAST(LTRIM(RTRIM(admission_date)) AS DATE) AS admission_date,
    COUNT(*) AS dup_count
FROM stg_hospital.dbo.hospital_admissions_raw
GROUP BY LTRIM(RTRIM(patient_id)), TRY_CAST(LTRIM(RTRIM(admission_date)) AS DATE)
HAVING COUNT(*) > 1
ORDER BY dup_count DESC;

---5. Prove no duplicate (patient_id, admission_date) after merge

SELECT p.patient_id, f.admission_date_key, COUNT(*) AS cnt
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_patient p ON p.patient_key = f.patient_key
GROUP BY p.patient_id, f.admission_date_key
HAVING COUNT(*) > 1;
