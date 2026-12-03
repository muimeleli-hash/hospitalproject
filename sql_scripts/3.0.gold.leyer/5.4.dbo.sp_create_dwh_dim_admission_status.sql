CREATE OR ALTER PROCEDURE dbo.sp_create_dwh_dim_admission_status
AS
BEGIN
    IF OBJECT_ID('dbo.dwh_dim_admission_status', 'U') IS NULL
        CREATE TABLE dbo.dwh_dim_admission_status (
        admission_status_key INT IDENTITY(1,1) PRIMARY KEY, 
        admission_status VARCHAR(50) NOT NULL,
        CONSTRAINT UQ_dwh_status UNIQUE (admission_status)
        );
END;
GO