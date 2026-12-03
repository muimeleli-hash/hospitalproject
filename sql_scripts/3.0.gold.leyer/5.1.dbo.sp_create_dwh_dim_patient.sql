===============================================================================
-- 3. GOLD LAYER (Enterprise Data Warehouse & Analytics)
-- Star Schema data warehouse model, metrics, and BI queries.
===============================================================================

USE dwh_hospital;
GO

CREATE OR ALTER PROCEDURE dbo.sp_create_dwh_dim_patient
AS
BEGIN
    IF OBJECT_ID('dbo.dwh_dim_patient', 'U') IS NULL
        CREATE TABLE dbo.dwh_dim_patient
        (
            patient_key    INT IDENTITY(1,1) PRIMARY KEY,
            patient_id     VARCHAR(50) NOT NULL,
            first_name     VARCHAR(100) NOT NULL,
            surname        VARCHAR(100) NOT NULL,
            national_id    VARCHAR(50) NOT NULL,
            date_of_birth  DATE NOT NULL,
            CONSTRAINT UQ_dwh_patient UNIQUE (patient_id)
        );
END;
GO