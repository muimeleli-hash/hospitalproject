CREATE OR ALTER PROCEDURE dbo.sp_load_stg_dim_severity
AS
BEGIN
    INSERT INTO stg_hospital.dbo.stg_dim_severity (severity)
    SELECT DISTINCT NULLIF(LTRIM(RTRIM(r.severity)), '')
    FROM dbo.hospital_admissions_raw r
    WHERE NULLIF(LTRIM(RTRIM(r.severity)), '') IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM stg_hospital.dbo.stg_dim_severity s
          WHERE s.severity = NULLIF(LTRIM(RTRIM(r.severity)), '')
      );
END;
GO