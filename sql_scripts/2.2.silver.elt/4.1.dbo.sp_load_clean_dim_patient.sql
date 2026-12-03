CREATE OR ALTER PROCEDURE dbo.sp_load_clean_dim_patient
AS
BEGIN
    INSERT INTO dbo.clean_dim_patient (patient_id, first_name, surname, national_id, date_of_birth)
    SELECT DISTINCT
        ISNULL(NULLIF(LTRIM(RTRIM(s.patient_id)), ''), 'UNKNOWN'),
        UPPER(ISNULL(NULLIF(LTRIM(RTRIM(s.first_name)), ''), 'UNKNOWN')),
        UPPER(ISNULL(NULLIF(LTRIM(RTRIM(s.surname)), ''), 'UNKNOWN')),
        ISNULL(NULLIF(LTRIM(RTRIM(s.national_id)), ''), 'UNKNOWN'),
        ISNULL(s.date_of_birth, '1900-01-01')
    FROM dbo.stg_dim_patient s
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.clean_dim_patient c
        WHERE c.patient_id = ISNULL(NULLIF(LTRIM(RTRIM(s.patient_id)), ''), 'UNKNOWN')
    );
END;
GO 