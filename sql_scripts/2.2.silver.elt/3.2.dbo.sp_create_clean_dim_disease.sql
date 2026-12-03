CREATE OR ALTER PROCEDURE dbo.sp_create_clean_dim_disease
AS
BEGIN
    DROP TABLE IF EXISTS dbo.clean_dim_disease;
    CREATE TABLE dbo.clean_dim_disease (
    disease_id INT PRIMARY KEY,
    disease VARCHAR(100) NOT NULL
    );
END;
GO