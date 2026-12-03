CREATE OR ALTER PROCEDURE dbo.sp_load_dwh_dim_date
AS
BEGIN
    DECLARE @StartDate DATE = '1900-01-01';
    DECLARE @EndDate   DATE = '2030-12-31';

    ;WITH dates AS (
        SELECT @StartDate AS d
        UNION ALL
        SELECT DATEADD(DAY, 1, d) FROM dates WHERE d < @EndDate
    )
    INSERT INTO dbo.dwh_dim_date (date_key, full_date, day_number, month_number, month_name, quarter_number, year_number, day_name)
    SELECT
        CONVERT(INT, CONVERT(VARCHAR(8), d, 112)),
        d,
        DAY(d),
        MONTH(d),
        DATENAME(MONTH, d),
        DATEPART(QUARTER, d),
        YEAR(d),
        DATENAME(WEEKDAY, d)
    FROM dates
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.dwh_dim_date existing
        WHERE existing.date_key = CONVERT(INT, CONVERT(VARCHAR(8), d, 112))
    )
    OPTION (MAXRECURSION 0);
END;
GO

