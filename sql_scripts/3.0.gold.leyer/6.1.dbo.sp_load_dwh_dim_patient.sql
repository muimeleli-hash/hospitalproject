CREATE OR ALTER PROCEDURE dbo.sp_load_dwh_dim_patient
AS
BEGIN
    INSERT INTO dbo.dwh_dim_patient (patient_id, first_name, surname, national_id, date_of_birth)
    SELECT c.patient_id, c.first_name, c.surname, c.national_id, c.date_of_birth
    FROM stg_hospital.dbo.clean_dim_patient c
    WHERE NOT EXISTS (SELECT 1 
    FROM dbo.dwh_dim_patient d
    WHERE d.patient_id = c.patient_id);
END;
GO