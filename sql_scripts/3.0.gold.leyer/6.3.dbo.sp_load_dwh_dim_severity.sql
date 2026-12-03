CREATE OR ALTER PROCEDURE dbo.sp_load_dwh_dim_severity
AS
BEGIN
    INSERT INTO dbo.dwh_dim_severity (severity)
    SELECT DISTINCT c.severity
    FROM stg_hospital.dbo.clean_dim_severity c
    WHERE NOT EXISTS (SELECT 1 
    FROM dbo.dwh_dim_severity d
    WHERE d.severity = c.severity);
END;
GO