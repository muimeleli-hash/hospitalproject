-------------------------------------------------------------------------------
-- C. Gold Execution Procedures
-------------------------------------------------------------------------------
EXEC dbo.sp_create_dwh_dim_date;
GO
EXEC dbo.sp_load_dwh_dim_date;
GO
EXEC dbo.sp_create_dwh_fact_admission;
GO
EXEC dbo.sp_load_dwh_fact_admission;
GO

-------------------------------------------------------------------------------
-- D. Gold Verification & Quality Checks
-------------------------------------------------------------------------------
SELECT f.admission_key, p.patient_id, d.disease, s.severity, ast.admission_status, w.ward,
       ad.full_date AS admission_date, dd.full_date AS discharge_date, f.length_of_stay_days, f.admission_count
FROM dbo.dwh_fact_admission f
INNER JOIN dbo.dwh_dim_patient p ON p.patient_key = f.patient_key
INNER JOIN dbo.dwh_dim_disease d ON d.disease_key = f.disease_key
INNER JOIN dbo.dwh_dim_severity s ON s.severity_key = f.severity_key
INNER JOIN dbo.dwh_dim_admission_status ast ON ast.admission_status_key = f.admission_status_key
INNER JOIN dbo.dwh_dim_ward w ON w.ward_key = f.ward_key
INNER JOIN dbo.dwh_dim_date ad ON ad.date_key = f.admission_date_key
INNER JOIN dbo.dwh_dim_date dd ON dd.date_key = f.discharge_date_key
ORDER BY ad.full_date;

SELECT TOP 20 date_key, full_date, day_number, month_number, month_name, quarter_number, year_number, day_name
FROM dbo.dwh_dim_date ORDER BY full_date;

SELECT * FROM dbo.dwh_dim_patient;
SELECT * FROM dbo.dwh_dim_disease;
SELECT * FROM dbo.dwh_dim_severity;
SELECT * FROM dbo.dwh_dim_admission_status;
SELECT * FROM dbo.dwh_dim_ward;
SELECT * FROM dbo.dwh_dim_date;
SELECT * FROM dbo.dwh_fact_admission;
GO

-- Quality Checks
SELECT COUNT(*) AS raw_rows FROM stg_hospital.dbo.hospital_admissions_raw;
SELECT COUNT(*) AS fact_rows FROM dwh_hospital.dbo.dwh_fact_admission;

SELECT LTRIM(RTRIM(patient_id)) AS patient_id,
       TRY_CAST(LTRIM(RTRIM(admission_date)) AS DATE) AS admission_date,
       COUNT(*) AS dup_count
FROM stg_hospital.dbo.hospital_admissions_raw
GROUP BY LTRIM(RTRIM(patient_id)), TRY_CAST(LTRIM(RTRIM(admission_date)) AS DATE)
HAVING COUNT(*) > 1
ORDER BY dup_count DESC;

SELECT p.patient_id, f.admission_date_key, COUNT(*) AS cnt
FROM dwh_hospital.dbo.dwh_fact_admission f
JOIN dwh_hospital.dbo.dwh_dim_patient p ON p.patient_key = f.patient_key
GROUP BY p.patient_id, f.admission_date_key
HAVING COUNT(*) > 1;