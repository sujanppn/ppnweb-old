

/*
Created by: Sunil
Created Date:4/8/2015
Desc: Get My Teams 
Test: 
EXEC [dbo].[sp.MyTeams.Get]
	@OrganizationID = 2
	,@SeasonId = 52
	,@UserId  = 3
	,@DefaultSeasonTeamId = null
	,@PageNumber = 1
	,@RootUrl = 'http://localhost'
	,@PageSize = 1
	,@ShowDeleted = 0
	,@ShowAll = 0
*/


/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 28-Aug-2015
Desc: Organization Admin and Regional Coach can get all the Current/Future SeasonTeam

Updated By: Manoj Kumar Shrestha	
Change Log Date: 03-Sep-2015
Desc: Only Apporved SeasonTeam is listed (RosterStatus = 'A')
*/


ALTER PROCEDURE [dbo].[sp.MyTeams.Get]
(
	 @UserId				INT
	,@OrganizationId	INT = 0
	,@SeasonId		INT = 0
	,@DefaultSeasonTeamId INT = 0
	,@RootURL			VARCHAR(200) = ''
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 1

)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	DECLARE @UserEditionCategoryName  VARCHAR(40) 
	DECLARE @IsEditableFlag BIT = 0 -- Initially false for player

	-- Check if Player Or Coach
	SELECT 
		@UserEditionCategoryName = EC.[EditionCategoryName]
	FROM 
		[dbo].[EditionCategory] EC WITH(NOLOCk)
	INNER JOIN 
		[dbo].[UserInfo] UI WITH(NOLOCk)  ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @UserId
		AND UI.DeletedDate IS NULL
		AND EC.DeletedDate IS NULL


	-- Check if user is coach and current organization id falls under select user roles.
	IF (@UserEditionCategoryName = 'Coach')
		BEGIN
			-- {ON PROGRESS}
			-- Set Editable to True
			SET @IsEditableFlag = 1
			--Print 'On Progress'
		END
	
	--================
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @CurYear INT, @CurMonth INT, @CurDay INT;
	DECLARE @CurDate DATE = GETUTCDATE();
	
	SET @CurYear = DATEPART(YYYY, @CurDateTime);
	SET @CurMonth = DATEPART(MM, @CurDateTime);
	SET @CurDay = DATEPART(DD, @CurDateTime);
	
	
	
	-- Create temporary tables that contains Seasons
	CREATE TABLE #TMP_Season(Id INT IDENTITY(1,1),  SeasonId INT,StartDate DATE,EndDate DATE)
	--SELECTING SEASON OF THE ORGANIZATION
	/*IF (@UserEditionCategoryName = 'Coach')
	BEGIN
		INSERT INTO #TMP_Season (SeasonId, StartDate, EndDate)
		SELECT SeasonId,  SeasonStartDate  AS StartDate
			, SeasonEndDate AS EndDate 
		FROM 
			[dbo].[OrgSeason] WITH (NOLOCK)
		WHERE 
			OrganizationId = @OrganizationId
			AND IsActive = 1
			AND @CurDate BETWEEN SeasonStartDate AND SeasonEndDate
			
			AND SeasonId = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN SeasonId Else @SeasonId END) 
			AND DeletedDate IS NULL;
		
	END;
	ELSE
	BEGIN
		INSERT INTO #TMP_Season (SeasonId, StartDate, EndDate)		
		SELECT SeasonId,  SeasonStartDate  AS StartDate
			, SeasonEndDate AS EndDate 
		FROM 
			[dbo].[OrgSeason] WITH (NOLOCK)
		WHERE 
			IsActive = 1
			AND @CurDate BETWEEN SeasonStartDate AND SeasonEndDate
			AND SeasonId = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN SeasonId Else @SeasonId END) 
			AND DeletedDate IS NULL;
		*/
		
		/*SELECT SeasonId,  (CASE WHEN SeasonStartMonth < SeasonEndMonth THEN 	
			(CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonStartMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonStartDay AS VARCHAR(2)),2)) 
			ELSE (CAST((@CurYear - 1) AS VARCHAR(4))  + RIGHT('00'+CAST(SeasonStartMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonStartDay AS VARCHAR(2)),2))
			END)  AS StartDate
			, (CAST(@CurYear AS VARCHAR(4)) + RIGHT('00'+CAST(SeasonEndMonth AS VARCHAR(2)),2)+ RIGHT('0'+CAST(SeasonEndDay AS VARCHAR(2)),2)) AS EndDate 
		FROM 
			[dbo].[OrgSeason] WITH (NOLOCK)
		WHERE 
			DeletedDate IS NULL;*/
	--END;
		
	--=================================
	--SELECT * FROM #Tmp_Season

	-- Create temporary tables that contains teams for user.
	CREATE TABLE #TMP_SeasonTeamList(Id INT IDENTITY(1,1), SeasonTeamId INT,SeasonTeamName VARCHAR(300), RosterPhoto VARCHAR(3000),SportsId INT, SportsName VARCHAR(100),Gender VARCHAR(100))
	IF (@UserEditionCategoryName = 'Coach')
	BEGIN
		print 'inside coach';
		
		--======  FOR Organization Admin and Regional Coach ========
		IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
					WHERE OrganizationId = @OrganizationId
					AND UserId = @UserId
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA','RC')
										AND DeletedDate IS NULL)
					AND DeletedDate IS NULL)
		BEGIN
			INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,RosterPhoto,SportsId,SportsName,Gender)
				SELECT 
					OST.[SeasonTeamId]
					,OST.SeasonTeamName
					,CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END AS RosterPhoto					
					,ST.SportsId
					,ISNULL(ST.[SportsName],'') AS SportsName
					,OST.Gender
				FROM 
					[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
				INNER JOIN
					[dbo].[OrgSeason] OS WITH (NOLOCK)
					ON OST.SeasonId = OS.SeasonId
				INNER JOIN 
					[dbo].[SportsType] ST WITH(NOLOCK) 
					ON ST.SportsId = OST.SportsId
				/*INNER JOIN
					[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
					ON OST.SeasonTeamId = STC.SeasonTeamId	*/				
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON OST.OrganizationId = OC.OrganizationId
				WHERE 
					(OST.OrganizationId = @OrganizationId)
					AND OS.SeasonId = @SeasonId
					AND OST.RosterStatus = 'A'
					AND OS.IsActive = 1
					--AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
					AND OC.UserId = @UserId
					AND OS.DeletedDate IS NULL
					AND OST.DeletedDate IS NULL
					AND ST.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
					ContractStatus where UseFor ='userstatus' AND LookupName in('releaseduserstatus','inactiveuserstatus'));
				
					
		END;
		--======== FOR COACH HAVING ROLE OTHER THAN Organization Admin and Regional Coach =======
		ELSE IF NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
					WHERE OrganizationId = @OrganizationId
					AND UserId = @UserId
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA','RC')
										AND DeletedDate IS NULL)
					AND DeletedDate IS NULL)
		BEGIN
			print 'normal coach'
			INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,RosterPhoto,SportsId,SportsName,Gender)
				SELECT 
					OST.[SeasonTeamId]
					,OST.SeasonTeamName
					,CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END AS RosterPhoto					
					,ST.SportsId
					,ISNULL(ST.[SportsName],'') AS SportsName
					,OST.Gender
				FROM 
					[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
				INNER JOIN
					[dbo].[OrgSeason] OS WITH (NOLOCK)
					ON OST.SeasonId = OS.SeasonId
				INNER JOIN 
					[dbo].[SportsType] ST WITH(NOLOCK) 
					ON ST.SportsId = OST.SportsId
				INNER JOIN
					[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
					ON OST.SeasonTeamId = STC.SeasonTeamId					
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON STC.CoachId = OC.CoachId	
				WHERE 
					(OST.OrganizationId = @OrganizationId)
					AND OS.SeasonId = @SeasonId
					AND OST.RosterStatus = 'A'
					AND OS.IsActive = 1
					--AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
					AND OC.UserId = @UserId
					AND OS.DeletedDate IS NULL
					AND OST.DeletedDate IS NULL
					AND ST.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
					AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
					ContractStatus where UseFor ='userstatus' AND LookupName in('releaseduserstatus','inactiveuserstatus'));
				
		END;
				
				

				--print 'inserted in coach'
	END
	ELSE
	BEGIN --Fill Season Team List for Players
		--PRINT 'PLAYER'
		INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,RosterPhoto,SportsId,SportsName,Gender)
			SELECT 
				OST.[SeasonTeamId]
				,OST.SeasonTeamName
				,CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END AS RosterPhoto
				,ST.SportsId
				,ISNULL(ST.[SportsName],'') AS SportsName
				,OST.Gender AS Gender
			FROM 
				[dbo].[OrgSeasonTeamRoster] OSTR WITH(NOLOCK)
			INNER JOIN 
				[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) 
				ON OST.SeasonTeamId = OSTR.SeasonTeamId
			INNER JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OST.SeasonId = OS.SeasonId
			LEFT JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.PlayerId = OSTR.PlayerId
			LEFT JOIN 
				[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = OST.SportsId
			LEFT JOIN 
				[dbo].[UserInfo] UI WITH(NOLOCK) ON OP.UserId = UI.UserId
			WHERE 
				(UI.UserId = @UserId)
				AND OS.IsActive = 1
				AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
				AND OST.RosterStatus = 'A'
				AND OS.DeletedDate IS NULL
				AND OSTR.DeletedDate IS NULL
				AND OST.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND  ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where  UseFor ='userstatus' AND LookupName in('releaseduserstatus','inactiveuserstatus'));
				
			
				
	END	
		
	SELECT * FROM #TMP_SeasonTeamList
		
	--DROP TABLE #Tmp_Season;
	DROP TABLE #TMP_SeasonTeamList;
END;

