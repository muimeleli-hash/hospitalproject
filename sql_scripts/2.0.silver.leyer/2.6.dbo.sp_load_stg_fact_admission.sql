CREATE OR ALTER PROCEDURE dbo.sp_load_stg_fact_admission
AS
BEGIN

    SET NOCOUNT ON;

    INSERT INTO dbo.stg_fact_hospital_admissions
    (
        patient_id,
        disease,
        severity,
        admission_status,
        ward,
        admission_date,
        discharge_date
    )

    SELECT DISTINCT

        NULLIF(LTRIM(RTRIM(r.patient_id)), '') AS patient_id,

        NULLIF(LTRIM(RTRIM(r.disease)), '') AS disease,

        NULLIF(LTRIM(RTRIM(r.severity)), '') AS severity,

        NULLIF(LTRIM(RTRIM(r.admission_status)), '') AS admission_status,

        NULLIF(LTRIM(RTRIM(r.ward)), '') AS ward,

        TRY_CAST(
            NULLIF(LTRIM(RTRIM(r.admission_date)), '')
            AS DATE
        ) AS admission_date,

        TRY_CAST(
            NULLIF(LTRIM(RTRIM(r.discharge_date)), '')
            AS DATE
        ) AS discharge_date

    FROM dbo.hospital_admissions_raw r

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.stg_fact_admission f

        WHERE f.patient_id =
              NULLIF(LTRIM(RTRIM(r.patient_id)), '')

          AND f.admission_date =
              TRY_CAST(
                  NULLIF(LTRIM(RTRIM(r.admission_date)), '')
                  AS DATE
              )
    );

END;
GO