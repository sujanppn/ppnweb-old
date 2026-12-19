
/* THIS PROCEDURE IS USED TO GET CURRENT SEASON
@Created By: Manoj Kumar Shrestha
Created Date: 10-APR-2015 

Test: 

DECLARE @SeasonTeamID VARCHAR(MAX)
Exec  [dbo].[sp.CurrentSeasonTeams.Get]
	@OrganizationId = 4
	,@CurDateTime = '4/6/2015'
	,@SportsId = NULL
	,@RootUrl = 'http://localhost'
	,@RequestingUserId = NULL
	,@SeasonTEamId = @SeasonTeamId OUTPUT

SELECT @SeasonTeamID

*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.CurrentSeasonTeams.Get]
(
	@OrganizationId	INT = 0
	--,@CurDateTime	DATETIME
	--,@SportsId		INT = NULL
	,@RootURL			VARCHAR(300) = ''
	,@RequestingUserId	INT = 0
	,@SeasonTeamId VARCHAR(MAX)= NULL OUTPUT 
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	
	/*DECLARE @CurYear INT, @CurMonth INT, @CurDay INT;
	DECLARE @CurDate VARCHAR(12);
	
	SET @CurYear = DATEPART(YYYY, @CurDateTime);
	SET @CurMonth = DATEPART(MM, @CurDateTime);
	SET @CurDay = DATEPART(DD, @CurDateTime);
	
	SET @CurDate = CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(@CurMonth AS VARCHAR(2)),2) + RIGHT('00'+CAST(@CurDay AS VARCHAR(2)),2); 
	
	
	--SELECTING SEASON OF THE ORGANIZATION
	
	SELECT SeasonId,  (CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonStartMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonStartDay 			AS VARCHAR(2)),2))  AS StartDate
			, (CASE WHEN SeasonStartMonth < SeasonEndMonth THEN
			(CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonEndMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonEndDay AS VARCHAR(2)),2)) 
			ELSE (CAST((@CurYear + 1) AS VARCHAR(4))  + RIGHT('00'+CAST(SeasonEndMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonEndDay AS VARCHAR(2)),2))
			END) AS EndDate
	INTO #Tmp_Season
	FROM 
		[dbo].[OrgSeason] WITH (NOLOCK)
	WHERE 
		OrganizationId = @OrganizationId
		AND DeletedDate IS NULL;
	*/	

		
	CREATE TABLE #TMP_SeasonTeamList
	(Id INT IDENTITY(1,1), SeasonTeamId INT,SeasonTeamName VARCHAR(100), RosterPhoto VARCHAR(400),
		SportsId INT, SportsName VARCHAR(100),Gender VARCHAR(100));
		
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
				WHERE OrganizationId = @OrganizationId
				AND UserId = @RequestingUserId
				AND DeletedDate IS NULL
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'organization'
										AND ShortName IN ('OA','RC')
										AND DeletedDate IS NULL))	OR ISNULL(@RequestingUserId,0) = 0
		BEGIN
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
				OST.OrganizationId  = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OST.OrganizationId ELSE @OrganizationId END)
				AND OS.IsActive = 1
				AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
				AND OST.RosterStatus = 'A'
				AND OS.DeletedDate IS NULL
				AND OST.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
			ORDER BY OST.SeasonTeamName
		END;
	ELSE  -- IF SEASONAL COACH
		BEGIN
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
			INNER JOIN 
				[dbo].[SeasonTeamCoach] STC WITH(NOLOCK)
				ON OST.SeasonTeamId = STC.SeasonTeamID
			INNER JOIN
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON STC.CoachId = OC.CoachId
			WHERE 
				OST.OrganizationId  = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OST.OrganizationId ELSE @OrganizationId END)
				AND OS.IsActive = 1
				AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
				--AND OST.RosterStatus = 'A'
				AND STC.DeletedDate IS NULL
				AND OS.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND OC.UserId = @RequestingUserId
				AND OST.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
				AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))				
			ORDER BY OST.SeasonTeamName
		END;
		
		SELECT
			@SeasonTeamId = COALESCE(@SeasonTeamId + ',', '') + CAST(SeasonTeamId AS VARCHAR) 		
		FROM #TMP_SeasonTeamList
		
	
	SELECT 
			EC.[EligibilityCriteriaId]
			,EC.[EligibleCriteriaName]
			,EC.[DocumentTypeId]
	INTO #EligibilityList
	FROM 
		[dbo].[EligibilityCriteria] EC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayerEligibilitySettings] OPES WITH(NOLOCK) ON EC.EligibilityCriteriaId = OPES.EligibilityCriteriaId
	INNER JOIN 
		[dbo].[DocumentType] DT WITH(NOLOCK) ON DT.DocumentTypeId = EC.DocumentTypeId
	WHERE 
		EC.DeletedDate IS NULL
		AND OPES.DeletedDate IS NULL
		AND DT.DeletedDate IS NULL
		AND OPES.OrganizationId = @OrganizationId
		AND OPES.IsActive = 1

	SELECT * FROM 	#EligibilityList

	SELECT * FROM #TMP_SeasonTeamList;
	
	DROP TABLE #TMP_SeasonTeamList;
	
	
END;



