-- Step 7: Create Load Audit Table


USE Marketing_AB_Test;
GO

IF OBJECT_ID('dbo.MarketingABLoadAudit', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.MarketingABLoadAudit (
        audit_id INT IDENTITY(1,1) PRIMARY KEY,
        run_id UNIQUEIDENTIFIER NOT NULL,
        source_filename NVARCHAR(255) NOT NULL,
        start_time DATETIME2 NOT NULL,
        end_time DATETIME2 NULL,
        input_count INT NOT NULL,
        accepted_count INT NOT NULL,
        rejected_count INT NOT NULL,
        review_count INT NOT NULL,
        staged_count INT NULL,
        final_count INT NULL,
        load_status NVARCHAR(20) NOT NULL,
        error_message NVARCHAR(MAX) NULL,

        CONSTRAINT CK_MarketingABLoadAudit_Status
            CHECK (load_status IN ('Started', 'Success', 'Failed'))
    );
END;
GO

-- Verify audit table creation

SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS TableName
FROM sys.tables
WHERE name = 'MarketingABLoadAudit'
  AND schema_id = SCHEMA_ID('dbo');
