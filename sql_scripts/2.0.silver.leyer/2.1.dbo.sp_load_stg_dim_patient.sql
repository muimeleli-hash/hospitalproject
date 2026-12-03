CREATE OR ALTER PROCEDURE dbo.sp_load_stg_dim_patient
AS
BEGIN
    INSERT INTO stg_hospital.dbo.stg_dim_patient (
    patient_id, first_name, surname, national_id, date_of_birth)
    SELECT DISTINCT
        NULLIF(LTRIM(RTRIM(r.patient_id)), ''),
        NULLIF(LTRIM(RTRIM(r.first_name)), ''),
        NULLIF(LTRIM(RTRIM(r.surname)), ''),
        NULLIF(LTRIM(RTRIM(r.national_id)), ''),
        TRY_CAST(NULLIF(LTRIM(RTRIM(r.date_of_birth)), '') AS DATE)
    FROM dbo.hospital_admissions_raw r
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.stg_dim_patient s
        WHERE s.patient_id = NULLIF(LTRIM(RTRIM(r.patient_id)), '')
    );
END;
GO