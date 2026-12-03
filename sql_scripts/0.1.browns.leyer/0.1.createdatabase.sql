USE master;
GO

IF DB_ID('stg_hospital') IS NULL
BEGIN
    EXEC('CREATE DATABASE stg_hospital');
END;
GO

IF DB_ID('dwh_hospital') IS NULL
BEGIN
    EXEC('CREATE DATABASE dwh_hospital');
END;
GO