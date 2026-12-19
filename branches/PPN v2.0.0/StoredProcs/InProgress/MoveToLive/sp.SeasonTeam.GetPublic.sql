
/*
Created by:      Manoj Kumar Shrestha
Created Date:    16-May-2016
Desc:            To Get Data From [dbo].[OrgSeasonTeam] 
Test: 
EXEC [dbo].[sp.SeasonTeam.GetPublic]
	@TeamCode  = ''
	,@SeasonTeamId  = 132
	,@RootURL  = 'https://api.ppnsports.com'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SeasonTeam.GetPublic]
(
	@TeamCode VARCHAR(20) = ''
	,@SeasonTeamId INT = 0
	,@RootURL VARCHAR(100) = 'https://api.ppnsports.com'
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@TeamCode,'') = '' AND ISNULL(@SeasonTeamId,0) = 0
	BEGIN
		RETURN;
	END;
	
	SELECT OST.SeasonTeamName AS SeasonTeamName
	, (CASE WHEN ISNULL(OST.[RosterPhoto],'') <> '' THEN @RootURL + OST.[RosterPhoto] ELSE '' END) AS SeasonTeamLogo
	,(CASE WHEN OST.[RosterStatus] = 'N' THEN 'New' WHEN OST.[RosterStatus] = 'S'  THEN 'Saved' 
		WHEN OST.[RosterStatus] = 'P' THEN 'Pending For Approval' WHEN OST.[RosterStatus] = 'A'  THEN 'Approved'
		WHEN OST.[RosterStatus] = 'D' THEN 'Declined' ELSE 'New' END) AS RosterStatus
	, CAST((CASE WHEN OST.[RosterStatus] = 'A' THEN 1 ELSE 0 END) AS BIT) AS IsApproved
	,OI.OrganizationName AS OrganizationName
	,(CASE WHEN ISNULL(OI.[ProfilePhoto],'') <> '' THEN @RootURL + OI.[ProfilePhoto] ELSE '' END) AS OrganizationLogo
	,PC.PlayingCategoryName AS PlayingCategoryName
	, OI.DefaultSportsId AS SportsId
	, CAST((CASE WHEN EXISTS (SELECT 1 FROM Position p
							LEFT JOIN
								(SELECT OSTP.PositionId FROM 
									OrgSeasonTeamRosterPlayerPosition OSTP								
								INNER JOIN 
									OrgSeasonTeamRoster OST1
									ON OST1.TeamRosterId = OSTP.TeamRosterId 
								WHERE
									OST1.SeasonTeamId = OST.SeasonTeamId
									AND OSTP.DeletedDate IS NULL) A
								ON A.PositionId = P.PositionId
							WHERE
								P.SportsId = OI.DefaultSportsId
								AND P.IsUsedInDepthChart = 1
							GROUP BY P.PositionId
							HAVING COUNT(*) < ISNULL((SELECT DepthChartPlayerNo FROM SportsType WHERE SportsId = OI.DefaultSportsId),4)) THEN 1 ELSE 0 END) AS BIT) AS IsPositionAvailable
	FROM
		OrgSeasonTeam OST WITH (NOLOCK)
	INNER JOIN
		OrganizationInfo OI WITH (NOLOCK)
		ON OI.OrganizationId = OST.OrganizationId
	LEFT JOIN
		PlayingCategory PC WITH (NOLOCK)
		ON PC.PlayingCategoryId = OST.PlayingCategoryId
	WHERE
		OST.SeasonTeamId = CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN OST.SeasonTeamId ELSE @SeasonTeamId END
		AND OST.TeamCode = CASE WHEN ISNULL(@TeamCode,'') = '' THEN OST.TeamCode ELSE @TeamCode END
		AND OST.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL;
		
	
END
