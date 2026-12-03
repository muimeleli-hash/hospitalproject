CREATE OR ALTER PROCEDURE dbo.sp_create_stg_dim_severity
AS
BEGIN
    IF OBJECT_ID('dbo.stg_dim_severity', 'U') IS NULL
        CREATE TABLE dbo.stg_dim_severity
        (
           severity_stg_id INT IDENTITY(1,1) PRIMARY KEY, 
           severity VARCHAR(50)
        );
END;
GO