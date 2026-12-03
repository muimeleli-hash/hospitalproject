
===============================================================================
-- 1. BRONZE LAYER (Raw Ingestion & Raw Querying)
-- Raw, unrefined ingestion as-is from source systems.
===============================================================================
USE stg_hospital;
GO

IF OBJECT_ID('dbo.hospital_admissions_raw', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.hospital_admissions_raw
    (
        patient_id        VARCHAR(50),
        first_name        VARCHAR(100),
        surname           VARCHAR(100),
        national_id       VARCHAR(50),
        date_of_birth     VARCHAR(50),
        disease           VARCHAR(100),
        severity          VARCHAR(50),
        admission_status  VARCHAR(50),
        ward              VARCHAR(100),
        admission_date    VARCHAR(50),
        discharge_date    VARCHAR(50)
    );
END;
GO