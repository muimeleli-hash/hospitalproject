CREATE OR ALTER PROCEDURE dbo.sp_load_clean_dim_severity
AS
BEGIN
    INSERT INTO dbo.clean_dim_severity (severity_id, severity)
    SELECT s.severity_stg_id, UPPER(ISNULL(NULLIF(LTRIM(RTRIM(s.severity)), ''), 'UNKNOWN'))
    FROM dbo.stg_dim_severity s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.clean_dim_severity c WHERE c.severity_id = s.severity_stg_id);
END;
GO