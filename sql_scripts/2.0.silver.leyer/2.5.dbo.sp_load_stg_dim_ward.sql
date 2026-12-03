CREATE OR ALTER PROCEDURE dbo.sp_load_stg_dim_ward
AS
BEGIN
    INSERT INTO stg_hospital.dbo.stg_dim_ward (ward)
    SELECT DISTINCT NULLIF(LTRIM(RTRIM(r.ward)), '')
    FROM dbo.hospital_admissions_raw r
    WHERE NULLIF(LTRIM(RTRIM(r.ward)), '') IS NOT NULL
      AND NOT EXISTS (
          SELECT 1 FROM stg_hospital.dbo.stg_dim_ward s
          WHERE s.ward = NULLIF(LTRIM(RTRIM(r.ward)), '')
      );
END;
GO