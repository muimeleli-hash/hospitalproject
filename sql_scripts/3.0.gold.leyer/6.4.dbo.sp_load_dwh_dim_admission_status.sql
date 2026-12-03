CREATE OR ALTER PROCEDURE dbo.sp_load_dwh_dim_admission_status
AS
BEGIN
    INSERT INTO dbo.dwh_dim_admission_status (admission_status)
    SELECT DISTINCT c.admission_status
    FROM stg_hospital.dbo.clean_dim_admission_status c
    WHERE NOT EXISTS (SELECT 1 FROM dbo.dwh_dim_admission_status d 
    WHERE d.admission_status = c.admission_status);
END;
GO