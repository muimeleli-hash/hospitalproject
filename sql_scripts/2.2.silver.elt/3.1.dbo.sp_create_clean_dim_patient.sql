CREATE OR ALTER PROCEDURE dbo.sp_create_clean_dim_patient
AS
BEGIN
    IF OBJECT_ID('dbo.clean_dim_patient', 'U') IS NULL
        CREATE TABLE dbo.clean_dim_patient
        (
            patient_id     VARCHAR(50) PRIMARY KEY,
            first_name     VARCHAR(100) NOT NULL,
            surname        VARCHAR(100) NOT NULL,
            national_id    VARCHAR(50) NOT NULL,
            date_of_birth  DATE NOT NULL
        );
END;
GO
