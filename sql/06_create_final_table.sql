-- Step 6: Create Final Participant Table


USE Marketing_AB_Test;
GO

IF OBJECT_ID('dbo.MarketingABParticipants', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.MarketingABParticipants (

        participant_id NVARCHAR(50) NOT NULL
            PRIMARY KEY,

        event_date DATE NOT NULL,

        experiment_group NVARCHAR(50) NOT NULL,

        channel NVARCHAR(100) NULL,

        customer_segment NVARCHAR(100) NULL,

        device_type NVARCHAR(50) NULL,

        impressions INT NOT NULL,

        clicks INT NOT NULL,

        converted INT NOT NULL,

        revenue_gbp DECIMAL(18,2) NOT NULL,

        campaign_cost_gbp DECIMAL(18,2) NOT NULL,

        eligible_for_test INT NOT NULL,

        country NVARCHAR(50) NULL,

        campaign_name NVARCHAR(100) NULL,

        source_row_number INT NULL,

        original_event_date NVARCHAR(50) NULL,

        review_reason NVARCHAR(255) NULL,

        conversion_without_click_flag INT NOT NULL,

        CONSTRAINT CK_MarketingAB_ExperimentGroup
            CHECK (experiment_group IN ('Control', 'Treatment')),

        CONSTRAINT CK_MarketingAB_Impressions
            CHECK (impressions >= 0),

        CONSTRAINT CK_MarketingAB_Clicks
            CHECK (clicks >= 0 AND clicks <= impressions),

        CONSTRAINT CK_MarketingAB_Converted
            CHECK (converted IN (0, 1)),

        CONSTRAINT CK_MarketingAB_Eligibility
            CHECK (eligible_for_test IN (0, 1)),

        CONSTRAINT CK_MarketingAB_CampaignCost
            CHECK (campaign_cost_gbp >= 0),

        CONSTRAINT CK_MarketingAB_AttributionFlag
            CHECK (conversion_without_click_flag IN (0, 1))
    );
END;
GO

-- Verify final table creation

SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS TableName
FROM sys.tables
WHERE name = 'MarketingABParticipants'
  AND schema_id = SCHEMA_ID('dbo');
