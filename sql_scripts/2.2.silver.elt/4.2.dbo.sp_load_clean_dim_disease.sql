CREATE OR ALTER PROCEDURE dbo.sp_load_clean_dim_disease
AS
BEGIN
    INSERT INTO dbo.clean_dim_disease (disease_id, disease)
    SELECT s.disease_stg_id, UPPER(ISNULL(NULLIF(LTRIM(RTRIM(s.disease)), ''), 'UNKNOWN'))
    FROM dbo.stg_dim_disease s
    WHERE NOT EXISTS (SELECT 1 FROM dbo.clean_dim_disease c WHERE c.disease_id = s.disease_stg_id);
END;
GO