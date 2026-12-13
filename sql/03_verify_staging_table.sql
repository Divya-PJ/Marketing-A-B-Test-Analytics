--Verify Staging Table Before Import

USE Marketing_AB_Test;
GO

SELECT
    COUNT(*) AS StagingRowCount
FROM stg.MarketingABParticipants;
