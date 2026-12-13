-- Step 12A: Create Daily Trend and Data Completeness View


USE Marketing_AB_Test;
GO

CREATE OR ALTER VIEW dbo.vw_DailyTrendDataQuality
AS

WITH DailyTotals AS (
    SELECT
        event_date,
        experiment_group,

        COUNT(*) AS participants,

        SUM(CASE
            WHEN eligible_for_test = 1 THEN 1
            ELSE 0
        END) AS eligible_participants,

        SUM(impressions) AS impressions,
        SUM(clicks) AS clicks,

        SUM(CASE
            WHEN eligible_for_test = 1
             AND converted = 1 THEN 1
            ELSE 0
        END) AS conversions,

        SUM(revenue_gbp) AS revenue_gbp,
        SUM(campaign_cost_gbp) AS campaign_cost_gbp,

        SUM(CASE
            WHEN conversion_without_click_flag = 1
            THEN 1
            ELSE 0
        END) AS conversions_without_click

    FROM dbo.MarketingABParticipants

    GROUP BY
        event_date,
        experiment_group
),

LatestSuccessfulAudit AS (
    SELECT TOP (1)
        run_id,
        rejected_count,
        review_count,
        end_time AS last_refresh_time
    FROM dbo.MarketingABLoadAudit
    WHERE load_status = 'Success'
    ORDER BY audit_id DESC
)

SELECT
    d.event_date,
    d.experiment_group,
    d.participants,
    d.eligible_participants,
    d.impressions,
    d.clicks,

    CAST(
        100.0 * d.clicks /
        NULLIF(d.impressions, 0)
        AS DECIMAL(18,4)
    ) AS ctr_pct,

    d.conversions,

    CAST(
        100.0 * d.conversions /
        NULLIF(d.eligible_participants, 0)
        AS DECIMAL(18,4)
    ) AS cvr_pct,

    d.revenue_gbp,
    d.campaign_cost_gbp,
    d.conversions_without_click,

    CAST(
        100.0 * d.conversions_without_click /
        NULLIF(d.conversions, 0)
        AS DECIMAL(18,4)
    ) AS conversions_without_click_pct,

    a.rejected_count AS load_rejected_count,
    a.review_count AS load_review_count,
    a.run_id AS load_run_id,
    a.last_refresh_time

FROM DailyTotals d
CROSS JOIN LatestSuccessfulAudit a;
GO

-- Verify View Creation

SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ViewName
FROM sys.views
WHERE name = 'vw_DailyTrendDataQuality'
  AND schema_id = SCHEMA_ID('dbo');


-- Step 12B: Verify Daily Trend and Data Quality View

-- Check 1: Review daily experiment performance
SELECT TOP (20)
    event_date,
    experiment_group,
    participants,
    eligible_participants,
    impressions,
    clicks,
    ctr_pct,
    conversions,
    cvr_pct,
    revenue_gbp,
    conversions_without_click,
    conversions_without_click_pct,
    load_rejected_count,
    load_review_count,
    last_refresh_time
FROM dbo.vw_DailyTrendDataQuality
ORDER BY event_date, experiment_group;

-- Check 2: Reconcile daily totals with Python
SELECT
    COUNT(*) AS ViewRows,
    SUM(participants) AS TotalParticipants,
    SUM(impressions) AS TotalImpressions,
    SUM(clicks) AS TotalClicks,
    SUM(conversions) AS TotalConversions,
    SUM(revenue_gbp) AS TotalRevenueGBP,
    SUM(campaign_cost_gbp) AS TotalCostGBP,
    SUM(conversions_without_click) AS TotalConversionsWithoutClicks
FROM dbo.vw_DailyTrendDataQuality;

-- Check 3: Verify load-level audit information
SELECT DISTINCT
    load_rejected_count,
    load_review_count,
    load_run_id,
    last_refresh_time
FROM dbo.vw_DailyTrendDataQuality;

