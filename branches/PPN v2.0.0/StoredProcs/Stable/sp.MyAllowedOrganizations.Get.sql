
/*
Created by:      Vivek Shrestha
Created Date:    5/8/2015
Desc:            To Get Data From [sp.MyAllowedOrganizations.Get]
Test: 
EXEC [dbo].[sp.MyOrganizations.Get]
@UserId = 31
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.MyAllowedOrganizations.Get]
(
	@CurDateTime	DATETIME
	,@SportsId		INT = NULL
	,@RootURL			VARCHAR(200) = ''
	,@RequestingUserId	INT = 0
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurYear INT, @CurMonth INT, @CurDay INT;
	DECLARE @CurDate VARCHAR(12);
	
	SET @CurYear = DATEPART(YYYY, @CurDateTime);
	SET @CurMonth = DATEPART(MM, @CurDateTime);
	SET @CurDay = DATEPART(DD, @CurDateTime);
	
	SET @CurDate = CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(@CurMonth AS VARCHAR(2)),2) + RIGHT('00'+CAST(@CurDay AS VARCHAR(2)),2); 
	
	
	--SELECTING SEASON OF THE ORGANIZATION
	SELECT SeasonId,  SeasonStartDate AS StartDate
		, SeasonEndDate AS EndDate 
	INTO #Tmp_Season
	FROM 
		[dbo].[OrgSeason] WITH (NOLOCK)
	WHERE 
		OrganizationId in (Select OrganizationId from OrgPlayer where UserId = @RequestingUserId)
		AND DeletedDate IS NULL
		
	
		
	CREATE TABLE #TMP_SeasonTeamList
	(Id INT IDENTITY(1,1), SeasonTeamId INT,SeasonTeamName VARCHAR(100), RosterPhoto VARCHAR(300),
		SportsId INT, SportsName VARCHAR(100),Gender VARCHAR(100));
		
	INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,RosterPhoto,SportsId,SportsName,Gender)
	SELECT 
		OST.[SeasonTeamId]
		,OST.SeasonTeamName
		,(CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END) AS RosterPhoto		
		,ST.SportsId
		,ISNULL(ST.[SportsName],'') AS SportsName
		,OST.Gender
	FROM 
		[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
	INNER JOIN	
		[dbo].[OrgSeason] OS WITH (NOLOCK)
		ON OST.SeasonId = OS.SeasonId
	INNER JOIN 
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = OST.SportsId
	WHERE
		OS.SeasonState = 'CURRENT'
		AND OS.DeletedDate IS NULL
		AND OST.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
	ORDER BY OST.SeasonTeamName

	SELECT * FROM #TMP_SeasonTeamList;
	
	DROP TABLE #TMP_SeasonTeamList;
	DROP TABLE #Tmp_Season;
	
END;




