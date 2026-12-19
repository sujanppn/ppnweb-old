

/* THIS PROCEDURE IS USED FOR PLAYER TRACKER
@Created By: Manoj Kumar Shrestha
Created Date: 10-APR-2015 

Test: 

Exec   [dbo].[sp.CurrentSeason.Get]
	@OrganizationId = 2
	,@RootUrl = 'http://localhost'
	,@RequestingUserId = NULL
	
	


*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.CurrentSeason.Get]
(
	@OrganizationId	INT = 0
	,@RootURL			VARCHAR(200) = ''
	,@RequestingUserId	INT = 0
	,@SeasonTeamIds VARCHAR(MAX)= NULL OUTPUT 
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	
	SELECT 
		OST.[SeasonTeamId]
		,OST.SeasonTeamName
		,(CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END) AS RosterPhoto		
		,ST.SportsId
		,ISNULL(ST.[SportsName],'') AS SportsName
		,OST.Gender
	INTO #TMP_SeasonTeamList
	FROM 
		[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
	INNER JOIN
		[dbo].[OrgSeason] OS WITH (NOLOCK)
		ON OST.SeasonId = OS.SeasonId
	INNER JOIN 
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = OST.SportsId
	WHERE 
		OST.OrganizationId  = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OST.OrganizationId ELSE @OrganizationId END)
		AND OS.IsActive = 1
		AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
		AND OST.RosterStatus = 'A'
		AND OS.DeletedDate IS NULL
		AND OST.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
	
	/*
	DECLARE @CurYear INT, @CurMonth INT, @CurDay INT;
	DECLARE @CurDate VARCHAR(12);
	
	SET @CurYear = DATEPART(YYYY, @CurDateTime);
	SET @CurMonth = DATEPART(MM, @CurDateTime);
	SET @CurDay = DATEPART(DD, @CurDateTime);
	
	SET @CurDate = CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(@CurMonth AS VARCHAR(2)),2) + RIGHT('00'+CAST(@CurDay AS VARCHAR(2)),2); 
	
	
	--SELECTING SEASON OF THE ORGANIZATION
	SELECT SeasonId,  (CASE WHEN SeasonStartMonth < SeasonEndMonth THEN 	
		(CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonStartMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonStartDay AS VARCHAR(2)),2)) 
		WHEN SeasonEndMonth < SeasonStartMonth AND @CurMonth >= SeasonStartMonth THEN
		(CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonStartMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonStartDay AS VARCHAR(2)),2))
		WHEN SeasonEndMonth < SeasonStartMonth AND @CurMonth < SeasonStartMonth THEN
		(CAST((@CurYear - 1) AS VARCHAR(4))  + RIGHT('00'+CAST(SeasonStartMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonStartDay AS VARCHAR(2)),2)) 
		END) AS StartDate
		,(CASE WHEN SeasonStartMonth < SeasonEndMonth THEN
		(CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonEndMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonEndDay AS VARCHAR(2)),2))
		WHEN SeasonEndMonth < SeasonStartMonth AND @CurMonth >= SeasonStartMonth THEN
		(CAST((@CurYear + 1) AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonEndMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonEndDay AS VARCHAR(2)),2))
		WHEN SeasonEndMonth < SeasonStartMonth AND @CurMonth < SeasonStartMonth THEN
		(CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonEndMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonEndDay AS VARCHAR(2)),2))
		END )	AS EndDate 
	INTO #Tmp_Season
	FROM 
		[dbo].[OrgSeason] WITH (NOLOCK)
	WHERE 
		OrganizationId = @OrganizationId
		AND DeletedDate IS NULL;
		
	
		
	CREATE TABLE #TMP_SeasonTeamList
	(Id INT IDENTITY(1,1), SeasonTeamId INT,SeasonTeamName VARCHAR(100), RosterPhoto VARCHAR(300),
		SportsId INT, SportsName VARCHAR(100),Gender VARCHAR(100));
	
	--INSERTING ONLY VALID SEASON TEAM WHICH SEASON LIES BETWEEN GIVEN DATETIME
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
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = OST.SportsId
	WHERE 
		OST.SeasonYear = @CurYear
		AND OST.SeasonId  IN (SELECT SeasonId	FROM #Tmp_Season WHERE @CurDate BETWEEN StartDate AND EndDate)
		AND OST.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
	*/	
	SELECT * FROM #TMP_SeasonTeamList;
	
	SELECT
			@SeasonTeamIds = COALESCE(@SeasonTeamIds + ',', '') + CAST(SeasonTeamId AS VARCHAR) 		
		FROM #TMP_SeasonTeamList
	
	DROP TABLE #TMP_SeasonTeamList;
	
	
END;



