CREATE OR ALTER PROCEDURE dbo.sp_load_dwh_dim_disease
AS
BEGIN
    INSERT INTO dbo.dwh_dim_disease (disease)
    SELECT DISTINCT c.disease
    FROM stg_hospital.dbo.clean_dim_disease c
    WHERE NOT EXISTS (SELECT 1
    FROM dbo.dwh_dim_disease d 
    WHERE d.disease = c.disease);
END;
GO