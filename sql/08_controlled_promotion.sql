-- Step 8A: Verify Final Table Before Controlled Promotion


USE Marketing_AB_Test;
GO

SELECT
    (SELECT COUNT(*)
     FROM stg.MarketingABParticipants) AS StagingRowCount,

    (SELECT COUNT(*)
     FROM dbo.MarketingABParticipants) AS FinalRowCount,

    (SELECT COUNT(*)
     FROM dbo.MarketingABLoadAudit) AS AuditRecordCount;



-- Step 8B: Create Controlled Promotion Procedure
-- Loading Strategy: Transactional Full Refresh

USE Marketing_AB_Test;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ControlledPromotion
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RunID UNIQUEIDENTIFIER = NEWID();
    DECLARE @StagedCount INT;
    DECLARE @FinalCount INT;

    SELECT @StagedCount = COUNT(*)
    FROM stg.MarketingABParticipants;

    -- Record the start of this load attempt
    INSERT INTO dbo.MarketingABLoadAudit (
        run_id,
        source_filename,
        start_time,
        input_count,
        accepted_count,
        rejected_count,
        review_count,
        staged_count,
        load_status
    )
    VALUES (
        @RunID,
        'clean_marketing_ab.csv',
        SYSDATETIME(),
        50000,
        49531,
        330,
        139,
        @StagedCount,
        'Started'
    );

    BEGIN TRY

        BEGIN TRANSACTION;

        -- Prevent concurrent promotion runs
        DECLARE @LockResult INT;

        EXEC @LockResult = sys.sp_getapplock
            @Resource = 'MarketingAB_ControlledPromotion',
            @LockMode = 'Exclusive',
            @LockOwner = 'Transaction',
            @LockTimeout = 0;

        IF @LockResult < 0
            THROW 50001, 'Another promotion is running.', 1;

        -- Confirm staging row count
        IF @StagedCount <> 49531
            THROW 50002, 'Unexpected staging row count.', 1;

        -- Validate mandatory fields and business rules
        IF EXISTS (
            SELECT 1
            FROM stg.MarketingABParticipants
            WHERE participant_id IS NULL
               OR LTRIM(RTRIM(participant_id)) = ''
               OR event_date IS NULL
               OR experiment_group IS NULL
               OR experiment_group NOT IN ('Control', 'Treatment')
               OR eligible_for_test IS NULL
               OR eligible_for_test NOT IN (0, 1)
               OR converted IS NULL
               OR converted NOT IN (0, 1)
               OR impressions IS NULL
               OR impressions < 0
               OR clicks IS NULL
               OR clicks < 0
               OR clicks > impressions
               OR revenue_gbp IS NULL
               OR campaign_cost_gbp IS NULL
               OR campaign_cost_gbp < 0
               OR conversion_without_click_flag IS NULL
               OR conversion_without_click_flag NOT IN (0, 1)
        )
            THROW 50003, 'Staging validation failed.', 1;

        -- Check duplicate participant IDs
        IF EXISTS (
            SELECT 1
            FROM stg.MarketingABParticipants
            GROUP BY participant_id
            HAVING COUNT(*) > 1
        )
            THROW 50004, 'Duplicate participant IDs found.', 1;

        -- Full-refresh approach
        DELETE FROM dbo.MarketingABParticipants;

        -- Promote validated staging records
        INSERT INTO dbo.MarketingABParticipants (
            participant_id,
            event_date,
            experiment_group,
            channel,
            customer_segment,
            device_type,
            impressions,
            clicks,
            converted,
            revenue_gbp,
            campaign_cost_gbp,
            eligible_for_test,
            country,
            campaign_name,
            source_row_number,
            original_event_date,
            review_reason,
            conversion_without_click_flag
        )
        SELECT
            participant_id,
            event_date,
            experiment_group,
            channel,
            customer_segment,
            device_type,
            impressions,
            clicks,
            converted,
            revenue_gbp,
            campaign_cost_gbp,
            eligible_for_test,
            country,
            campaign_name,
            source_row_number,
            original_event_date,
            review_reason,
            conversion_without_click_flag
        FROM stg.MarketingABParticipants;

        SELECT @FinalCount = COUNT(*)
        FROM dbo.MarketingABParticipants;

        IF @FinalCount <> @StagedCount
            THROW 50005, 'Final row count mismatch.', 1;

        -- Record successful promotion
        UPDATE dbo.MarketingABLoadAudit
        SET end_time = SYSDATETIME(),
            final_count = @FinalCount,
            load_status = 'Success'
        WHERE run_id = @RunID;

        COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- Record failed promotion
        UPDATE dbo.MarketingABLoadAudit
        SET end_time = SYSDATETIME(),
            load_status = 'Failed',
            error_message = ERROR_MESSAGE()
        WHERE run_id = @RunID;

        THROW;

    END CATCH;
END;
GO

-- Verify Stored Procedure Creation

SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ProcedureName
FROM sys.procedures
WHERE name = 'usp_ControlledPromotion'
  AND schema_id = SCHEMA_ID('dbo');


-- Step 8C: Execute Controlled Promotion
-- Transfer validated staging records to the final table

EXEC dbo.usp_ControlledPromotion;


-- Step 8D: Verify Controlled Promotion Results

USE Marketing_AB_Test;
GO

-- Check staging and final table counts
SELECT
    (SELECT COUNT(*)
     FROM stg.MarketingABParticipants) AS StagingRowCount,

    (SELECT COUNT(*)
     FROM dbo.MarketingABParticipants) AS FinalRowCount;

-- Check the load audit record
SELECT
    audit_id,
    run_id,
    source_filename,
    input_count,
    accepted_count,
    rejected_count,
    review_count,
    staged_count,
    final_count,
    load_status,
    start_time,
    end_time,
    error_message
FROM dbo.MarketingABLoadAudit
ORDER BY audit_id DESC;

