

--select * from OrgSeason

--select * from OrgSeasonTeam where DeletedDate is null AND SEASONtEAMiD = 77

--select * from orgseasonTeamRoster where DeletedDate is null and seasonTeamId = 77

--select * from orgplayer where playerid = 358

/* THIS PROCEDURE IS USED TO FIND OUT CURRENT SEASON OF THE USER
@Created By: Manoj Kumar Shrestha
Created Date: 24-APR-2015 

Test: 
DECLARE @SeasonTeamId INT;
Exec   [dbo].[sp.UserCurrentSeason.Get]
	@OrganizationId = 8
	,@UserId = 374
	,@CurDateTime = '10/7/2015'
	,@SportsId = NULL
	,@RequestingUserId = NULL
	,@SeasonTeamId = @SeasonTeamId OUTPUT
	
SELECT @SeasonTeamId SeasonTeamId;
	
	


*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.UserCurrentSeason.Get]
(
	@OrganizationId	INT = 0
	,@UserId	INT = 0
	,@CurDateTime	DATETIME
	,@SportsId		INT = NULL
	,@RequestingUserId	INT = 0
	,@SeasonTeamId INT OUTPUT
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurYear INT, @CurMonth INT, @CurDay INT;
	DECLARE @CurDate DATE = GETUTCDATE();
	DECLARE @Playerid INT, @CoachId INT;
	
	SET @CurYear = DATEPART(YYYY, @CurDateTime);
	SET @CurMonth = DATEPART(MM, @CurDateTime);
	SET @CurDay = DATEPART(DD, @CurDateTime);
	
	
	
	-- SELECTING PLAYER ID 
	SELECT @PlayerId = PlayerId 
	FROM 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OP.OrganizationId = VUL.OrganizationId
		AND OP.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS WITH (NOLOCK) 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE 
		OP.UserId = @UserId
		AND OP.OrganizationId = @OrganizationId
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate;
	
	--IF NOT IN PLAYER, CHECK IF THE USER IS COACH	
	IF @Playerid IS NULL
	BEGIN
		SELECT @CoachId = CoachId FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
		WHERE
			UserId = @UserId
			AND OrganizationId = @OrganizationId
	END

		
	
	
	
	--SELECTING ONLY CURRENT SEASON OF THE ORGANIZATION
	SELECT SeasonId,  SeasonStartDate AS StartDate
		,SeasonEndDate	AS EndDate 
	INTO #Tmp_Season
	FROM 
		[dbo].[OrgSeason] WITH (NOLOCK)
	WHERE 
		OrganizationId = @OrganizationId
		AND DeletedDate IS NULL;
		
	
	--SELECT * FROM #Tmp_Season;

	CREATE TABLE #TMP_SeasonTeamList
	(Id INT IDENTITY(1,1), SeasonTeamId INT,SeasonTeamName VARCHAR(100), PlayingCategoryId INT);
	
	IF @Playerid IS NOT NULL
	BEGIN
		--INSERTING ONLY VALID SEASON TEAM OF PLAYER WHICH SEASON LIES BETWEEN GIVEN DATETIME
		INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,PlayingCategoryId)
		SELECT 
			OST.[SeasonTeamId]
			,OST.SeasonTeamName
			,OST.PlayingCategoryId
		FROM 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
		INNER JOIN
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OST.SeasonId = OS.SeasonId
		INNER JOIN 
			[dbo].[OrgSeasonTeamRoster] OSTR WITH(NOLOCK) 
			ON OSTR.SeasonTeamId = OST.SeasonTeamId
		WHERE 
			OS.IsActive = 1
			AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
			AND OSTR.PlayerId = @PlayerId
			AND OS.DeletedDate IS NULL
			AND OST.DeletedDate IS NULL
			AND OSTR.DeletedDate IS NULL
	END

	IF @CoachId IS NOT NULL
	BEGIN
		--INSERTING ONLY VALID SEASON TEAM OF COACH WHICH SEASON LIES BETWEEN GIVEN DATETIME
		INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,PlayingCategoryId)
		SELECT 
			OST.[SeasonTeamId]
			,OST.SeasonTeamName
			,OST.PlayingCategoryId
		FROM 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
		INNER JOIN	
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OST.SeasonId = OS.SeasonId
		INNER JOIN 
			[dbo].[SeasonTeamCoach] STC WITH(NOLOCK) 
			ON STC.SeasonTeamId = OST.SeasonTeamId
		WHERE 
			OS.IsActive = 1
			AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
			AND STC.CoachId = @CoachId
			AND OS.DeletedDate IS NULL
			AND OST.DeletedDate IS NULL
			AND STC.DeletedDate IS NULL
	END
	-- s
	--SELECT * FROM #TMP_SeasonTeamList;

	SET @SeasonTeamId = (SELECT  Top 1 SeasonTeamId FROM #TMP_SeasonTeamList);
	
	DROP TABLE #TMP_SeasonTeamList;
	DROP TABLE #Tmp_Season;
	
END;



