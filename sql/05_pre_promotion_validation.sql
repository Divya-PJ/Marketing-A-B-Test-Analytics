--Pre-Promotion Data Validation
-- Check 1: Mandatory Fields
-- Project: Marketing A/B Test

USE Marketing_AB_Test;
GO

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN participant_id IS NULL
          OR LTRIM(RTRIM(participant_id)) = ''
        THEN 1 ELSE 0
    END) AS MissingParticipantIDs,

    SUM(CASE
        WHEN event_date IS NULL
        THEN 1 ELSE 0
    END) AS MissingEventDates,

    SUM(CASE
        WHEN experiment_group IS NULL
        THEN 1 ELSE 0
    END) AS MissingExperimentGroups,

    SUM(CASE
        WHEN eligible_for_test IS NULL
        THEN 1 ELSE 0
    END) AS MissingEligibilityFlags

FROM stg.MarketingABParticipants;


-- Check 2: Duplicate Participant IDs

SELECT
    participant_id,
    COUNT(*) AS RecordCount,
    COUNT(DISTINCT experiment_group) AS AssignmentCount
FROM stg.MarketingABParticipants
GROUP BY participant_id
HAVING COUNT(*) > 1
    OR COUNT(DISTINCT experiment_group) > 1;


-- Check 3: Validate Experiment Groups and Binary Flags

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN experiment_group IS NULL
          OR experiment_group NOT IN ('Control', 'Treatment')
        THEN 1 ELSE 0
    END) AS InvalidExperimentGroups,

    SUM(CASE
        WHEN converted IS NULL
          OR converted NOT IN (0, 1)
        THEN 1 ELSE 0
    END) AS InvalidConvertedFlags,

    SUM(CASE
        WHEN eligible_for_test IS NULL
          OR eligible_for_test NOT IN (0, 1)
        THEN 1 ELSE 0
    END) AS InvalidEligibilityFlags,

    SUM(CASE
        WHEN conversion_without_click_flag IS NULL
          OR conversion_without_click_flag NOT IN (0, 1)
        THEN 1 ELSE 0
    END) AS InvalidConversionWithoutClickFlags

FROM stg.MarketingABParticipants;


-- Check 4: Validate Numeric Values and Business Rules

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN impressions IS NULL OR impressions < 0
        THEN 1 ELSE 0
    END) AS InvalidImpressions,

    SUM(CASE
        WHEN clicks IS NULL OR clicks < 0
        THEN 1 ELSE 0
    END) AS InvalidClicks,

    SUM(CASE
        WHEN clicks > impressions
        THEN 1 ELSE 0
    END) AS ClicksExceedImpressions,

    SUM(CASE
        WHEN campaign_cost_gbp IS NULL
          OR campaign_cost_gbp < 0
        THEN 1 ELSE 0
    END) AS InvalidCampaignCosts,

    SUM(CASE
        WHEN revenue_gbp IS NULL
        THEN 1 ELSE 0
    END) AS MissingRevenue

FROM stg.MarketingABParticipants;


-- Check 5: Validate Conversion Attribution Flags

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN converted = 1 AND clicks = 0
        THEN 1 ELSE 0
    END) AS ActualConversionsWithoutClicks,

    SUM(CASE
        WHEN conversion_without_click_flag = 1
        THEN 1 ELSE 0
    END) AS FlaggedConversionsWithoutClicks,

    SUM(CASE
        WHEN conversion_without_click_flag <>
             CASE
                 WHEN converted = 1 AND clicks = 0 THEN 1
                 ELSE 0
             END
        THEN 1 ELSE 0
    END) AS AttributionFlagMismatches

FROM stg.MarketingABParticipants;



-- Check 6: Validate Missing Values Across Staging Data

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE WHEN channel IS NULL
        OR LTRIM(RTRIM(channel)) = ''
        THEN 1 ELSE 0 END) AS MissingChannels,

    SUM(CASE WHEN customer_segment IS NULL
        OR LTRIM(RTRIM(customer_segment)) = ''
        THEN 1 ELSE 0 END) AS MissingCustomerSegments,

    SUM(CASE WHEN device_type IS NULL
        OR LTRIM(RTRIM(device_type)) = ''
        THEN 1 ELSE 0 END) AS MissingDeviceTypes,

    SUM(CASE WHEN country IS NULL
        OR LTRIM(RTRIM(country)) = ''
        THEN 1 ELSE 0 END) AS MissingCountries,

    SUM(CASE WHEN campaign_name IS NULL
        OR LTRIM(RTRIM(campaign_name)) = ''
        THEN 1 ELSE 0 END) AS MissingCampaignNames,

    SUM(CASE WHEN source_row_number IS NULL
        THEN 1 ELSE 0 END) AS MissingSourceRowNumbers,

    SUM(CASE WHEN original_event_date IS NULL
        OR LTRIM(RTRIM(original_event_date)) = ''
        THEN 1 ELSE 0 END) AS MissingOriginalDates,

    SUM(CASE WHEN review_reason IS NULL
        OR LTRIM(RTRIM(review_reason)) = ''
        THEN 1 ELSE 0 END) AS EmptyReviewReasons

FROM stg.MarketingABParticipants;


-- Check 7: Validate Standardised Category Values

SELECT
    COUNT(*) AS TotalRecords,

    SUM(CASE
        WHEN channel NOT IN
            ('Email', 'Paid Search', 'Social', 'Display', 'SMS')
        THEN 1 ELSE 0
    END) AS InvalidChannels,

    SUM(CASE
        WHEN customer_segment NOT IN
            ('New', 'Returning', 'Loyal', 'At Risk')
        THEN 1 ELSE 0
    END) AS InvalidCustomerSegments,

    SUM(CASE
        WHEN device_type NOT IN
            ('Mobile', 'Desktop', 'Tablet')
        THEN 1 ELSE 0
    END) AS InvalidDeviceTypes,

    SUM(CASE
        WHEN country NOT IN
            ('UK', 'France', 'Germany', 'Ireland')
        THEN 1 ELSE 0
    END) AS InvalidCountries,

    SUM(CASE
        WHEN campaign_name NOT IN
            ('Campaign A', 'Campaign B', 'Campaign C', 'Campaign D')
        THEN 1 ELSE 0
    END) AS InvalidCampaignNames

FROM stg.MarketingABParticipants;


-- Check 8: Validate Event Dates and Source Traceability

SELECT
    COUNT(*) AS TotalRecords,

    MIN(event_date) AS EarliestEventDate,
    MAX(event_date) AS LatestEventDate,

    SUM(CASE
        WHEN event_date IS NULL
          OR event_date < '2026-01-01'
          OR event_date >= '2026-04-01'
        THEN 1 ELSE 0
    END) AS DatesOutsideExpectedPeriod,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, original_event_date, 23) IS NULL
          OR TRY_CONVERT(DATE, original_event_date, 23) <> event_date
        THEN 1 ELSE 0
    END) AS OriginalDateMismatches,

    SUM(CASE
        WHEN source_row_number IS NULL
          OR source_row_number < 2
          OR source_row_number > 50001
        THEN 1 ELSE 0
    END) AS InvalidSourceRowNumbers

FROM stg.MarketingABParticipants;


-- Check 9: Validate Source Row Number Uniqueness

SELECT
    source_row_number,
    COUNT(*) AS RecordCount
FROM stg.MarketingABParticipants
GROUP BY source_row_number
HAVING COUNT(*) > 1;


-- Check 10: Reconcile SQL Totals with Python

SELECT
    experiment_group,
    COUNT(*) AS Participants,
    SUM(impressions) AS TotalImpressions,
    SUM(clicks) AS TotalClicks,
    SUM(converted) AS TotalConversions,
    SUM(revenue_gbp) AS TotalRevenueGBP,
    SUM(campaign_cost_gbp) AS TotalCampaignCostGBP
FROM stg.MarketingABParticipants
GROUP BY experiment_group
ORDER BY experiment_group;


