-- Step 14A: Final SQL Database Object Audit

USE Marketing_AB_Test;
GO

SELECT
    'Table' AS ObjectType,
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ObjectName
FROM sys.tables
WHERE name IN (
    'MarketingABParticipants',
    'MarketingABLoadAudit'
)

UNION ALL

SELECT
    'View',
    SCHEMA_NAME(schema_id),
    name
FROM sys.views
WHERE name IN (
    'vw_ExperimentSummary',
    'vw_FunnelChannel',
    'vw_SegmentDeviceCountry',
    'vw_DailyTrendDataQuality'
)

UNION ALL

SELECT
    'Stored Procedure',
    SCHEMA_NAME(schema_id),
    name
FROM sys.procedures
WHERE name = 'usp_ControlledPromotion'

ORDER BY ObjectType, SchemaName, ObjectName;


-- Step 14B: Final SQL Data Integrity Audit

USE Marketing_AB_Test;
GO

WITH TableCounts AS (
    SELECT
        (SELECT COUNT(*)
         FROM stg.MarketingABParticipants) AS StagingCount,

        (SELECT COUNT(*)
         FROM dbo.MarketingABParticipants) AS FinalCount,

        (SELECT COUNT(DISTINCT participant_id)
         FROM dbo.MarketingABParticipants) AS UniqueParticipants
),

LatestAudit AS (
    SELECT TOP (1)
        staged_count,
        final_count,
        load_status
    FROM dbo.MarketingABLoadAudit
    ORDER BY audit_id DESC
)

SELECT
    t.StagingCount,
    t.FinalCount,
    t.UniqueParticipants,
    a.staged_count AS AuditStagingCount,
    a.final_count AS AuditFinalCount,
    a.load_status AS LatestLoadStatus,

    CASE
        WHEN t.StagingCount = 49531
         AND t.FinalCount = 49531
         AND t.UniqueParticipants = 49531
         AND a.staged_count = t.StagingCount
         AND a.final_count = t.FinalCount
         AND a.load_status = 'Success'
        THEN 'PASS'
        ELSE 'FAIL'
    END AS FinalIntegrityStatus

FROM TableCounts t
CROSS JOIN LatestAudit a;


-- Step 14C: Document SQL Server Environment

SELECT
    @@VERSION AS SQLServerVersion,
    SERVERPROPERTY('ProductVersion') AS ProductVersion,
    SERVERPROPERTY('ProductLevel') AS ProductLevel,
    SERVERPROPERTY('Edition') AS Edition,
    DB_NAME() AS CurrentDatabase;
