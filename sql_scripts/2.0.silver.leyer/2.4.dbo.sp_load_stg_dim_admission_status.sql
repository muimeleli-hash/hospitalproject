CREATE OR ALTER PROCEDURE dbo.sp_load_stg_dim_admission_status
AS
BEGIN
    INSERT INTO stg_hospital.dbo.stg_dim_admission_status (admission_status)
    SELECT DISTINCT NULLIF(LTRIM(RTRIM(r.admission_status)), '')
    FROM dbo.hospital_admissions_raw r
    WHERE NULLIF(LTRIM(RTRIM(r.admission_status)), '') IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM dbo.stg_dim_admission_status s
          WHERE s.admission_status = NULLIF(LTRIM(RTRIM(r.admission_status)), '')
      );
END;
GO
