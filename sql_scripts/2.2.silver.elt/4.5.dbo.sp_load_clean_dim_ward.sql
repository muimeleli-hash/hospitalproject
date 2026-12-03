CREATE OR ALTER PROCEDURE dbo.sp_load_clean_dim_ward
AS
BEGIN
    INSERT INTO dbo.clean_dim_ward (ward_id, ward)
    SELECT s.ward_stg_id, UPPER(ISNULL(NULLIF(LTRIM(RTRIM(s.ward)), ''), 'UNKNOWN'))
    FROM dbo.stg_dim_ward s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.clean_dim_ward c WHERE c.ward_id = s.ward_stg_id);
END;
GO