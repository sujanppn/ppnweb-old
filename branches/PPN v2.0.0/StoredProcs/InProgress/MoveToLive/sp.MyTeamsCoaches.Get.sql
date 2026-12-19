
/*
Created by: Vivek
Created Date:2/23/2016
Desc: Get My Teams Coaches' Ids
Test: 
EXEC [dbo].[sp.MyTeamsCoaches.Get]
	@UserId = 1379
	,@SportsId = 1
*/


/*
Updated By:	Abin
Change Log Date: 08/28/2017
Desc: @SportsId is added, distinct user is selected
*/


ALTER PROCEDURE [dbo].[sp.MyTeamsCoaches.Get]
(
	 @UserId	INT,
	 @SportsId	INT = NULL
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
		@DefaultSeasonTeamId = NULL,
		@PageNumber = 1,
		@RootUrl = '',
		@ShowAll = 1,
		@SportsId = @SportsId


	SELECT DISTINCT OC.UserId AS UserId 
	FROM SeasonTeamCoach STC
		INNER JOIN 
			#Tmp_SeasonTeams ST ON ST.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN
			OrganizationCoach OC ON OC.CoachId = STC.CoachId
		WHERE
			STC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL

	DROP TABLE #Tmp_SeasonTeams;
END;