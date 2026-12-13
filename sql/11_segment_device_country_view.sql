-- Step 11A: Create Segment, Device and Country View


USE Marketing_AB_Test;
GO

CREATE OR ALTER VIEW dbo.vw_SegmentDeviceCountry
AS

WITH DimensionData AS (

    -- Customer Segment
    SELECT
        'Customer Segment' AS dimension_name,
        customer_segment AS dimension_value,
        experiment_group,
        eligible_for_test,
        impressions,
        clicks,
        converted,
        revenue_gbp,
        campaign_cost_gbp
    FROM dbo.MarketingABParticipants

    UNION ALL

    -- Device Type
    SELECT
        'Device Type',
        device_type,
        experiment_group,
        eligible_for_test,
        impressions,
        clicks,
        converted,
        revenue_gbp,
        campaign_cost_gbp
    FROM dbo.MarketingABParticipants

    UNION ALL

    -- Country
    SELECT
        'Country',
        country,
        experiment_group,
        eligible_for_test,
        impressions,
        clicks,
        converted,
        revenue_gbp,
        campaign_cost_gbp
    FROM dbo.MarketingABParticipants
),

GroupTotals AS (
    SELECT
        dimension_name,
        dimension_value,
        experiment_group,

        COUNT(*) AS participants,

        SUM(CASE
            WHEN eligible_for_test = 1 THEN 1
            ELSE 0
        END) AS eligible_participants,

        SUM(impressions) AS impressions,
        SUM(clicks) AS clicks,

        SUM(CASE
            WHEN eligible_for_test = 1 AND converted = 1
            THEN 1 ELSE 0
        END) AS conversions,

        SUM(revenue_gbp) AS revenue_gbp,
        SUM(campaign_cost_gbp) AS campaign_cost_gbp

    FROM DimensionData
    GROUP BY
        dimension_name,
        dimension_value,
        experiment_group
),

GroupMetrics AS (
    SELECT
        *,

        CAST(
            100.0 * clicks / NULLIF(impressions, 0)
            AS DECIMAL(18,4)
        ) AS ctr_pct,

        CAST(
            100.0 * conversions /
            NULLIF(eligible_participants, 0)
            AS DECIMAL(18,4)
        ) AS cvr_pct,

        CAST(
            revenue_gbp /
            NULLIF(eligible_participants, 0)
            AS DECIMAL(18,4)
        ) AS revenue_per_eligible,

        CAST(
            revenue_gbp /
            NULLIF(campaign_cost_gbp, 0)
            AS DECIMAL(18,4)
        ) AS roas

    FROM GroupTotals
),

DimensionLift AS (
    SELECT
        dimension_name,
        dimension_value,

        MAX(CASE
            WHEN experiment_group = 'Control'
            THEN 1.0 * conversions /
                 NULLIF(eligible_participants, 0)
        END) AS control_cvr,

        MAX(CASE
            WHEN experiment_group = 'Treatment'
            THEN 1.0 * conversions /
                 NULLIF(eligible_participants, 0)
        END) AS treatment_cvr

    FROM GroupTotals
    GROUP BY
        dimension_name,
        dimension_value
)

SELECT
    m.dimension_name,
    m.dimension_value,
    m.experiment_group,
    m.participants,
    m.eligible_participants,
    m.impressions,
    m.clicks,
    m.ctr_pct,
    m.conversions,
    m.cvr_pct,
    m.revenue_gbp,
    m.campaign_cost_gbp,
    m.revenue_per_eligible,
    m.roas,

    CAST(
        100.0 * (l.treatment_cvr - l.control_cvr)
        AS DECIMAL(18,4)
    ) AS absolute_lift_pp,

    CAST(
        100.0 * (l.treatment_cvr - l.control_cvr) /
        NULLIF(l.control_cvr, 0)
        AS DECIMAL(18,4)
    ) AS relative_lift_pct

FROM GroupMetrics m

INNER JOIN DimensionLift l
    ON m.dimension_name = l.dimension_name
   AND m.dimension_value = l.dimension_value;
GO

-- Verify View Creation

SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ViewName
FROM sys.views
WHERE name = 'vw_SegmentDeviceCountry'
  AND schema_id = SCHEMA_ID('dbo');


-- Step 11B: Verify Segment, Device and Country Reporting View

-- Check 1: Review KPIs for each dimension and experiment group
SELECT
    dimension_name,
    dimension_value,
    experiment_group,
    participants,
    eligible_participants,
    impressions,
    clicks,
    ctr_pct,
    conversions,
    cvr_pct,
    revenue_gbp,
    campaign_cost_gbp,
    roas,
    absolute_lift_pp,
    relative_lift_pct
FROM dbo.vw_SegmentDeviceCountry
ORDER BY dimension_name, dimension_value, experiment_group;

-- Check 2: Reconcile totals separately for each dimension
SELECT
    dimension_name,
    COUNT(*) AS ViewRows,
    SUM(participants) AS TotalParticipants,
    SUM(impressions) AS TotalImpressions,
    SUM(clicks) AS TotalClicks,
    SUM(conversions) AS TotalConversions,
    SUM(revenue_gbp) AS TotalRevenueGBP,
    SUM(campaign_cost_gbp) AS TotalCostGBP
FROM dbo.vw_SegmentDeviceCountry
GROUP BY dimension_name
ORDER BY dimension_name;
