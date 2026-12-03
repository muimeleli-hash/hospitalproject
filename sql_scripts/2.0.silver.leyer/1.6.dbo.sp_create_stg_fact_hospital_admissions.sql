CREATE OR ALTER PROCEDURE dbo.sp_create_stg_fact_hospital_admissions
AS
BEGIN
    IF OBJECT_ID('dbo.stg_fact_hospital_admissions', 'U') IS NULL
        CREATE TABLE dbo.stg_fact_hospital_admissions
        (
            stg_fact_id       INT IDENTITY(1,1) PRIMARY KEY,
            patient_id        VARCHAR(50),
            disease           VARCHAR(100),
            severity          VARCHAR(50),
            admission_status  VARCHAR(50),
            ward              VARCHAR(100),
            admission_date    DATETIME,
            discharge_date    DATETIME,
            length_of_stay    INT
        );
END;
GO
