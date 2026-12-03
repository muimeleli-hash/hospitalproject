CREATE OR ALTER PROCEDURE dbo.sp_create_stg_dim_admission_status
AS
BEGIN
    IF OBJECT_ID('dbo.stg_dim_admission_status', 'U') IS NULL
        CREATE TABLE dbo.stg_dim_admission_status
        (
          admission_status_stg_id INT IDENTITY(1,1) PRIMARY KEY,
          admission_status VARCHAR(50)
        );
END;
GO