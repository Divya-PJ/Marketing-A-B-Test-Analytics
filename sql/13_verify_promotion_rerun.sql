-- Step 13A: Test Duplicate-Safe Controlled Promotion

USE Marketing_AB_Test;
GO

-- Rerun the full-refresh promotion
EXEC dbo.usp_ControlledPromotion;
GO

-- Verify that records have not been duplicated
SELECT
    COUNT(*) AS FinalRowCount,
    COUNT(DISTINCT participant_id) AS UniqueParticipants
FROM dbo.MarketingABParticipants;

-- Review the latest promotion audit
SELECT TOP (2)
    audit_id,
    staged_count,
    final_count,
    load_status,
    error_message
FROM dbo.MarketingABLoadAudit
ORDER BY audit_id DESC;


-- Step 13B: Reconcile Final Table After Rerun

USE Marketing_AB_Test;
GO

SELECT
    experiment_group,
    COUNT(*) AS Participants,
    SUM(impressions) AS TotalImpressions,
    SUM(clicks) AS TotalClicks,
    SUM(converted) AS TotalConversions,
    SUM(revenue_gbp) AS TotalRevenueGBP,
    SUM(campaign_cost_gbp) AS TotalCostGBP
FROM dbo.MarketingABParticipants
GROUP BY experiment_group
ORDER BY experiment_group;

