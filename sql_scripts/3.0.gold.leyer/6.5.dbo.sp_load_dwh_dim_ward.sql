CREATE OR ALTER PROCEDURE dbo.sp_load_dwh_dim_ward
AS
BEGIN
    INSERT INTO dbo.dwh_dim_ward (ward)
    SELECT DISTINCT c.ward
    FROM stg_hospital.dbo.clean_dim_ward c
    WHERE NOT EXISTS (SELECT 1 
    FROM dbo.dwh_dim_ward d 
    WHERE d.ward = c.ward);
END;
GO