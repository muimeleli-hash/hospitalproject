CREATE OR ALTER PROCEDURE dbo.sp_create_clean_fact_admission
AS
BEGIN

    IF OBJECT_ID('dbo.clean_fact_admission', 'U') IS NULL
    BEGIN

        CREATE TABLE dbo.clean_fact_admission
        (
            admission_fact_id BIGINT IDENTITY(1,1) PRIMARY KEY,

            patient_id VARCHAR(50) NOT NULL,

            disease_id INT NOT NULL,

            severity_id INT NOT NULL,

            admission_status_id INT NOT NULL,

            ward_id INT NOT NULL,

            admission_date DATE NOT NULL,

            discharge_date DATE NULL,

            length_of_stay INT NULL,

            admission_count INT NOT NULL DEFAULT 1
        );

    END;

END;
GO