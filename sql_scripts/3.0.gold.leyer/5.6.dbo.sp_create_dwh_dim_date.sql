CREATE OR ALTER PROCEDURE dbo.sp_create_dwh_dim_date
AS
BEGIN
    IF OBJECT_ID('dbo.dwh_dim_date', 'U') IS NULL
        CREATE TABLE dbo.dwh_dim_date
        (
            date_key       INT PRIMARY KEY,
            full_date      DATE NOT NULL,
            day_number     INT NOT NULL,
            month_number   INT NOT NULL,
            month_name     VARCHAR(20) NOT NULL,
            quarter_number INT NOT NULL,
            year_number    INT NOT NULL,
            day_name       VARCHAR(20) NOT NULL
        );
END;
GO
