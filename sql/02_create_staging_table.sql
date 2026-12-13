--Create SQL Staging Table
-- Project: Marketing A/B Test

USE Marketing_AB_Test;
GO

-- Create a separate schema for staging data
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'stg'
)
BEGIN
    EXEC('CREATE SCHEMA stg');
END;
GO

-- Create staging table with the 18 CSV columns
IF OBJECT_ID('stg.MarketingABParticipants', 'U') IS NULL
BEGIN
    CREATE TABLE stg.MarketingABParticipants (
        participant_id NVARCHAR(50) NULL,
        event_date DATE NULL,
        experiment_group NVARCHAR(50) NULL,
        channel NVARCHAR(100) NULL,
        customer_segment NVARCHAR(100) NULL,
        device_type NVARCHAR(50) NULL,
        impressions INT NULL,
        clicks INT NULL,
        converted INT NULL,
        revenue_gbp DECIMAL(18,2) NULL,
        campaign_cost_gbp DECIMAL(18,2) NULL,
        eligible_for_test INT NULL,
        country NVARCHAR(50) NULL,
        campaign_name NVARCHAR(100) NULL,
        source_row_number INT NULL,
        original_event_date NVARCHAR(50) NULL,
        review_reason NVARCHAR(255) NULL,
        conversion_without_click_flag INT NULL
    );
END;
GO

-- Verify the staging table exists
SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS TableName
FROM sys.tables
WHERE name = 'MarketingABParticipants'
  AND schema_id = SCHEMA_ID('stg');
