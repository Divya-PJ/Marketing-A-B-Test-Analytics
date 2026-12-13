--Create Marketing A/B Test Database

IF DB_ID('Marketing_AB_Test') IS NULL
BEGIN
    CREATE DATABASE Marketing_AB_Test;
END;
GO

USE Marketing_AB_Test;
GO

SELECT DB_NAME() AS CurrentDatabase;

