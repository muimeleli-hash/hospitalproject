CREATE OR ALTER PROCEDURE dbo.sp_create_clean_dim_ward
AS
BEGIN
    DROP TABLE IF EXISTS dbo.clean_dim_ward;
    CREATE TABLE dbo.clean_dim_ward (
    ward_id INT PRIMARY KEY, 
    ward VARCHAR(100) NOT NULL
    );
END;
GO