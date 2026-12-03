CREATE OR ALTER PROCEDURE dbo.sp_load_stg_dim_disease
AS
BEGIN
    INSERT INTO stg_hospital.dbo.stg_dim_disease (disease)
    SELECT DISTINCT NULLIF(LTRIM(RTRIM(r.disease)), '')
    FROM dbo.hospital_admissions_raw r
    WHERE NULLIF(LTRIM(RTRIM(r.disease)), '') IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM dbo.stg_dim_disease s
          WHERE s.disease = NULLIF(LTRIM(RTRIM(r.disease)), '')
      );
END;
GO