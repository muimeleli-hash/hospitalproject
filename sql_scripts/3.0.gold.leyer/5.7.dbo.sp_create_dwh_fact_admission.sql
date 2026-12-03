
CREATE OR ALTER PROCEDURE dbo.sp_create_dwh_fact_admission
AS
BEGIN
    IF OBJECT_ID('dbo.dwh_fact_admission', 'U') IS NULL
        CREATE TABLE dbo.dwh_fact_admission
        (
            admission_key         INT IDENTITY(1,1) PRIMARY KEY,
            patient_key           INT NOT NULL,
            disease_key           INT NOT NULL,
            severity_key          INT NOT NULL,
            admission_status_key  INT NOT NULL,
            ward_key              INT NOT NULL,
            admission_date_key    INT NOT NULL,
            discharge_date_key    INT NOT NULL,
            length_of_stay_days   INT NOT NULL,
            admission_count       INT NOT NULL,
            CONSTRAINT FK_fact_patient          FOREIGN KEY (patient_key)          REFERENCES dbo.dwh_dim_patient(patient_key),
            CONSTRAINT FK_fact_disease          FOREIGN KEY (disease_key)          REFERENCES dbo.dwh_dim_disease(disease_key),
            CONSTRAINT FK_fact_severity         FOREIGN KEY (severity_key)         REFERENCES dbo.dwh_dim_severity(severity_key),
            CONSTRAINT FK_fact_status           FOREIGN KEY (admission_status_key) REFERENCES dbo.dwh_dim_admission_status(admission_status_key),
            CONSTRAINT FK_fact_ward             FOREIGN KEY (ward_key)             REFERENCES dbo.dwh_dim_ward(ward_key),
            CONSTRAINT FK_fact_admission_date   FOREIGN KEY (admission_date_key)   REFERENCES dbo.dwh_dim_date(date_key),
            CONSTRAINT FK_fact_discharge_date   FOREIGN KEY (discharge_date_key)   REFERENCES dbo.dwh_dim_date(date_key)
        );
END;
GO