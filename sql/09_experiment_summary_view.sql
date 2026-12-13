-- Step 9A: Create Experiment Summary & Lift View

USE Marketing_AB_Test;
GO

CREATE OR ALTER VIEW dbo.vw_ExperimentSummary
AS
WITH GroupTotals AS (
    SELECT
        experiment_group,
        COUNT(*) AS participants,
        SUM(CASE WHEN eligible_for_test = 1 THEN 1 ELSE 0 END)
            AS eligible_participants,
        SUM(impressions) AS impressions,
        SUM(clicks) AS clicks,
        SUM(CASE WHEN eligible_for_test = 1 AND converted = 1
                 THEN 1 ELSE 0 END) AS conversions,
        SUM(revenue_gbp) AS revenue_gbp,
        SUM(campaign_cost_gbp) AS campaign_cost_gbp
    FROM dbo.MarketingABParticipants
    GROUP BY experiment_group
),
GroupMetrics AS (
    SELECT
        *,
        CAST(100.0 * clicks /
             NULLIF(impressions, 0) AS DECIMAL(18,4)) AS ctr_pct,

        CAST(100.0 * conversions /
             NULLIF(eligible_participants, 0) AS DECIMAL(18,4))
             AS cvr_pct,

        CAST(revenue_gbp /
             NULLIF(eligible_participants, 0) AS DECIMAL(18,4))
             AS revenue_per_eligible,

        CAST(revenue_gbp /
             NULLIF(campaign_cost_gbp, 0) AS DECIMAL(18,4))
             AS roas
    FROM GroupTotals
),
ExperimentLift AS (
    SELECT
        MAX(CASE WHEN experiment_group = 'Control'
                 THEN cvr_pct END) AS control_cvr,

        MAX(CASE WHEN experiment_group = 'Treatment'
                 THEN cvr_pct END) AS treatment_cvr
    FROM GroupMetrics
)
SELECT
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

    CAST(l.treatment_cvr - l.control_cvr AS DECIMAL(18,4))
        AS absolute_lift_pp,

    CAST(
        100.0 * (l.treatment_cvr - l.control_cvr) /
        NULLIF(l.control_cvr, 0)
        AS DECIMAL(18,4)
    ) AS relative_lift_pct

FROM GroupMetrics m
CROSS JOIN ExperimentLift l;
GO

-- Verify View Creation

SELECT
    SCHEMA_NAME(schema_id) AS SchemaName,
    name AS ViewName
FROM sys.views
WHERE name = 'vw_ExperimentSummary'
  AND schema_id = SCHEMA_ID('dbo');


-- Step 9B: Verify Experiment Summary View

SELECT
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
    revenue_per_eligible,
    roas,
    absolute_lift_pp,
    relative_lift_pct
FROM dbo.vw_ExperimentSummary
ORDER BY experiment_group;



