CREATE OR ALTER PROCEDURE dbo.sp_create_clean_dim_severity
AS
BEGIN
    DROP TABLE IF EXISTS dbo.clean_dim_severity;
    CREATE TABLE dbo.clean_dim_severity (
    severity_id INT PRIMARY KEY,
    severity VARCHAR(50) NOT NULL
    );
END;
GO