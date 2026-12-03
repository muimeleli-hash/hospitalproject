CREATE OR ALTER PROCEDURE dbo.sp_create_clean_dim_admission_status
AS
BEGIN
    DROP TABLE IF EXISTS dbo.clean_dim_admission_status;
    CREATE TABLE dbo.clean_dim_admission_status (
    admission_status_id INT PRIMARY KEY,
    admission_status VARCHAR(50) NOT NULL
    );
END;