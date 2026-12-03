
CREATE OR ALTER PROCEDURE dbo.sp_load_dwh_fact_admission
AS
BEGIN
    INSERT INTO dbo.dwh_fact_admission
        (patient_key, disease_key, severity_key, admission_status_key, ward_key,
         admission_date_key, discharge_date_key, length_of_stay_days, admission_count)
    SELECT 
        p.patient_key,
        d.disease_key,
        s.severity_key,
        ast.admission_status_key,
        w.ward_key,
        CONVERT(INT, CONVERT(VARCHAR(8), TRY_CAST(r.admission_date AS DATE), 112)),
        CONVERT(INT, CONVERT(VARCHAR(8), ISNULL(TRY_CAST(r.discharge_date AS DATE), '1900-01-01'), 112)),
        CASE
            WHEN TRY_CAST(r.discharge_date AS DATE) IS NULL THEN 0
            WHEN TRY_CAST(r.admission_date AS DATE) IS NULL THEN 0
            ELSE DATEDIFF(DAY, TRY_CAST(r.admission_date AS DATE), TRY_CAST(r.discharge_date AS DATE))
        END,
        1
    FROM stg_hospital.dbo.hospital_admissions_raw r
    INNER JOIN dbo.dwh_dim_patient p
        ON p.patient_id = ISNULL(NULLIF(LTRIM(RTRIM(r.patient_id)), ''), 'UNKNOWN')
    INNER JOIN dbo.dwh_dim_disease d
        ON d.disease = UPPER(ISNULL(NULLIF(LTRIM(RTRIM(r.disease)), ''), 'UNKNOWN'))
    INNER JOIN dbo.dwh_dim_severity s
        ON s.severity = UPPER(ISNULL(NULLIF(LTRIM(RTRIM(r.severity)), ''), 'UNKNOWN'))
    INNER JOIN dbo.dwh_dim_admission_status ast
        ON ast.admission_status = UPPER(ISNULL(NULLIF(LTRIM(RTRIM(r.admission_status)), ''), 'UNKNOWN'))
    INNER JOIN dbo.dwh_dim_ward w
        ON w.ward = UPPER(ISNULL(NULLIF(LTRIM(RTRIM(r.ward)), ''), 'UNKNOWN'))
    WHERE TRY_CAST(r.admission_date AS DATE) IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM dbo.dwh_fact_admission f
          WHERE f.patient_key = p.patient_key
            AND f.disease_key = d.disease_key
            AND f.admission_date_key = CONVERT(INT, CONVERT(VARCHAR(8), TRY_CAST(r.admission_date AS DATE), 112))
      );
END;
GO