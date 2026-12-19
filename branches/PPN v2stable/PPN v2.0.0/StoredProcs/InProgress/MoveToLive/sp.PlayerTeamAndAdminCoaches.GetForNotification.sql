

/*
Created by: Vivek
Created Date:2/23/2016
Desc: Get player's team coaches and its org admins for notification purpose
Test: 
EXEC [dbo].[sp.PlayerTeamAndAdminCoaches.GetForNotification]
	@UserId = 3,
	@ShowAdminCoaches = NULL,
	@SportsId = 1
*/


/*
Updated By:	Abin
Change Log Date: 9/1/2017
Desc: Admin coaches added
*/


ALTER PROCEDURE [dbo].[sp.PlayerTeamAndAdminCoaches.GetForNotification]
(
	 @UserId INT,
	 @SportsId INT = NULL,
	 @ShowAdminCoaches BIT = 1
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	CREATE TABLE #Tmp_SeasonTeams
	(
		Id INT,
		SeasonTeamId INT,
		SeasonTeamName VARCHAR(800),
		TotalPlayers	INT,
		RosterPhoto VARCHAR(300),
		SportsId INT,
		SportsName VARCHAR(50),
		Gender VARCHAR(20),
		OrganizationId	INT,
		OrganizationName VARCHAR(300),
		SeasonName VARCHAR(300),
		HasOrganizationLicense BIT,
		IsLicenseActive BIT,
		LicenseExpireDate DATETIME,
		PlayerRank INT,
		RoleName VARCHAR(40),
		OrganizationStatus BIT,
		RosterStatus VARCHAR(2)
		,GameRosterId BIGINT, Rostername VARCHAR(200),TeamScore INT, OpponentTeamName VARCHAR(200)
			,OpponentScore INT, IsHomeGame BIT, GameTimeZone VARCHAR(100), GameDateEventTimeZone DATETIME,GameDateUTC DATETIME
	)

	INSERT INTO #Tmp_SeasonTeams
	EXEC [dbo].[sp.MyTeams.Get]
		@OrganizationID = 0,
		@SeasonId = 0,
		@UserId  = @UserId,
		@DefaultSeasonTeamId = null,
		@PageNumber = 1,
		@RootUrl = '',
		@ShowAll = 1,
		@SportsId = @SportsId

	;WITH CTE AS
	(
		SELECT DISTINCT OC.UserId
		FROM #Tmp_SeasonTeams ST
			INNER JOIN OrganizationCoach OC 
			ON OC.OrganizationId = ST.OrganizationId
		WHERE  
			[dbo].[Fn.AdminUserRole.check] (OC.UserId, OC.OrganizationId, 'NAME') = 'Org_Admin'
			AND ISNULL(@ShowAdminCoaches, 1) = 1
		UNION ALL
		SELECT DISTINCT OC.UserId AS UserId 
		FROM SeasonTeamCoach STC
			INNER JOIN #Tmp_SeasonTeams ST 
				ON ST.SeasonTeamId = STC.SeasonTeamId
			INNER JOIN OrganizationCoach OC 
				ON OC.CoachId = STC.CoachId
			WHERE
				STC.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
	)
	SELECT C.UserId, UI.FullName1 AS FullName 
	FROM CTE as C
	INNER JOIN VW_UserProfile as UI 
		ON UI.UserId = C.UserId
	GROUP BY C.UserId, UI.FullName1

	DROP TABLE #Tmp_SeasonTeams;

END;