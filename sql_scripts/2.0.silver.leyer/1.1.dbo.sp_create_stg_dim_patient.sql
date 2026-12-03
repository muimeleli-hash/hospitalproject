CREATE OR ALTER PROCEDURE dbo.sp_create_stg_dim_patient
AS
BEGIN
    IF OBJECT_ID('dbo.stg_dim_patient', 'U') IS NULL
        CREATE TABLE dbo.stg_dim_patient
        (
            patient_stg_id INT IDENTITY(1,1) PRIMARY KEY,
            patient_id     VARCHAR(50),
            first_name     VARCHAR(100),
            surname        VARCHAR(100),
            national_id    VARCHAR(50),
            date_of_birth  DATE
        );
END;
GO