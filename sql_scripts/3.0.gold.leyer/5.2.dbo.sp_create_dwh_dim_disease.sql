CREATE OR ALTER PROCEDURE dbo.sp_create_dwh_dim_disease
AS
BEGIN
    IF OBJECT_ID('dbo.dwh_dim_disease', 'U') IS NULL
        CREATE TABLE dbo.dwh_dim_disease (
        disease_key INT IDENTITY(1,1) PRIMARY KEY, 
        disease VARCHAR(100) NOT NULL, 
        CONSTRAINT UQ_dwh_disease UNIQUE (disease)
        );
END;
GO
