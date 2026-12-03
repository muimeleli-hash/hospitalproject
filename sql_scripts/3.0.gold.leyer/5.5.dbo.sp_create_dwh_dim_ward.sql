CREATE OR ALTER PROCEDURE dbo.sp_create_dwh_dim_ward
AS
BEGIN
    IF OBJECT_ID('dbo.dwh_dim_ward', 'U') IS NULL
        CREATE TABLE dbo.dwh_dim_ward (
        ward_key INT IDENTITY(1,1) PRIMARY KEY,
        ward VARCHAR(100) NOT NULL, 
        CONSTRAINT UQ_dwh_ward UNIQUE (ward)
        );
END;
GO