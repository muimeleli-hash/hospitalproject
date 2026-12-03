CREATE OR ALTER PROCEDURE dbo.sp_create_stg_dim_disease
AS
BEGIN
    IF OBJECT_ID('dbo.stg_dim_disease', 'U') IS NULL
        CREATE TABLE dbo.stg_dim_disease 
        (
            disease_stg_id INT IDENTITY(1,1) PRIMARY KEY,
            disease VARCHAR(100)
       );
END;
GO