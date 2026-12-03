CREATE OR ALTER PROCEDURE dbo.sp_create_dwh_dim_severity
AS
BEGIN
    IF OBJECT_ID('dbo.dwh_dim_severity', 'U') IS NULL
        CREATE TABLE dbo.dwh_dim_severity (
        severity_key INT IDENTITY(1,1) PRIMARY KEY, 
        severity VARCHAR(50) NOT NULL, 
        CONSTRAINT UQ_dwh_severity UNIQUE (severity)
        );
END;
GO