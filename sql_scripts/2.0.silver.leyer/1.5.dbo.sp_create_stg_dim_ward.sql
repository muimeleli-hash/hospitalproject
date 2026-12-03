
CREATE OR ALTER PROCEDURE dbo.sp_create_stg_dim_ward
AS
BEGIN
    IF OBJECT_ID('dbo.stg_dim_ward', 'U') IS NULL
        CREATE TABLE dbo.stg_dim_ward
        (
          ward_stg_id INT IDENTITY(1,1) PRIMARY KEY, 
          ward VARCHAR(100)
        );
END;
GO