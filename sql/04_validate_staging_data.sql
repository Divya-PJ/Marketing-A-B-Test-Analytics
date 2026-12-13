--Verify Imported Staging Data
-- Project: Marketing A/B Test

USE Marketing_AB_Test;
GO

SELECT
    COUNT(*) AS StagingRowCount,
    COUNT(DISTINCT participant_id) AS UniqueParticipants,
    COUNT(CASE WHEN experiment_group = 'Control' THEN 1 END) AS ControlParticipants,
    COUNT(CASE WHEN experiment_group = 'Treatment' THEN 1 END) AS TreatmentParticipants
FROM stg.MarketingABParticipants;
