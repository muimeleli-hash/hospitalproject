CREATE OR ALTER PROCEDURE dbo.sp_load_clean_dim_admission_status
AS
BEGIN
    INSERT INTO dbo.clean_dim_admission_status (admission_status_id, admission_status)
    SELECT s.admission_status_stg_id, UPPER(ISNULL(NULLIF(LTRIM(RTRIM(s.admission_status)), ''), 'UNKNOWN'))
    FROM dbo.stg_dim_admission_status s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.clean_dim_admission_status c WHERE c.admission_status_id = s.admission_status_stg_id);
END;
GO