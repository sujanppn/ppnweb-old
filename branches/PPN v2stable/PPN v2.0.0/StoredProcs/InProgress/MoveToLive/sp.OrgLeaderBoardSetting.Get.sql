
/*
Created by:      Manoj Kumar Shrestha
Created Date:    28-Dec-2017
Desc:            To Get Data From [dbo].[OrgLeaderBoardSetting] 
Test: 
EXEC [dbo].[sp.OrgLeaderBoardSetting.Get]
@OrganizationId = 0
,@RequestingUserId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLeaderBoardSetting.Get]
(
	@OrganizationId INT = 0
	,@SeasonTeamId	INT = 0
	,@RequestingUserId 	INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@OrganizationId ,0) = 0
	BEGIN
		SELECT @OrganizationId = OrganizationId FROM dbo.OrgSeasonTeam
		WHERE
			SeasonTeamId = @SeasonTeamId;
	END;
	
	--=======
	SELECT 
		OL.OrgLeaderBoardSettingId
		,OL.IsActivityOrStat
		, (CASE WHEN OL.IsActivityOrStat = 'A' THEN PA.PBActivityId WHEN OL.IsActivityOrStat = 'S' THEN GS.GameStatisticsId END) AS ItemId
		,(CASE WHEN OL.IsActivityOrStat = 'A' THEN PA.ActivityName WHEN OL.IsActivityOrStat = 'S' THEN GS.StatName END) AS ItemName
	FROM
		dbo.OrgLeaderBoardSetting OL
	LEFT JOIN
		dbo.PBActivity PA 
		ON PA.PBActivityId = OL.PBActivityId
	LEFT JOIN
		dbo.GameStatistics GS
		ON GS.GameStatisticsId = OL.GameStatisticsId
	WHERE 
		OL.OrganizationId = @OrganizationId
		AND OL.IsActive = 1;
		 
END
