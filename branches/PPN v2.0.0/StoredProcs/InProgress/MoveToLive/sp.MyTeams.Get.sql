

/*
Created by: Sunil
Created Date:4/8/2015
Desc: Get My Teams 
Test: 

EXEC [dbo].[sp.MyTeams.Get]
	@OrganizationID = 0
	,@SportsId = 0
	,@UserId  = 335

EXEC [dbo].[sp.MyTeams.Get]
	@OrganizationID = 0
	,@SeasonId = 0
	,@UserId  = 335
	,@DefaultSeasonTeamId = null
	--,@ApprovedOnlyForAdmin = 0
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

Updated By: Manoj Kumar Shrestha	
Change Log Date: 08-Feb-2018
Desc: Last Game Stat added for the Team
16-Mar-2018 TotalNumbers of Players in SeasonTeam
*/


ALTER PROCEDURE [dbo].[sp.MyTeams.Get]
(
	@UserId				INT
	--,@Year				INT = NULL
	,@OrganizationId	INT = 0
	,@SportsId 	INT = 0 
	,@SeasonId		INT = 0
	,@DefaultSeasonTeamId INT = 0
	,@AssignedTeamOnly BIT = 0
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
	CREATE TABLE #TMP_SeasonTeamList(Id INT IDENTITY(1,1), SeasonTeamId INT,SeasonTeamName VARCHAR(300),TotalPlayers INT, RosterPhoto VARCHAR(3000),SportsId INT, SportsName VARCHAR(100),Gender VARCHAR(100), OrganizationId INT, OrganizationName VARCHAR(300), SeasonName VARCHAR(300)
	, HasOrganizationLicense BIT, IsLicenseActive BIT, LicenseExpireDate DATETIME, PlayerRank INT, RoleName VARCHAR(40)
	, OrganizationStatus BIT, RosterStatus VARCHAR(2), GameRosterId BIGINT, Rostername VARCHAR(200),TeamScore INT, OpponentTeamName VARCHAR(200)
	,OpponentScore INT, IsHomeGame BIT, GameTimeZone VARCHAR(100), GameDateEventTimeZone DATETIME,GameDateUTC DATETIME  )
	IF (@UserEditionCategoryName = 'Coach')
	BEGIN
		print 'inside coach';
		
		--======  FOR Organization Admin and Regional Coach ========
		-- Checked Organization admin in parent organization also
		IF (([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
			([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin')
			AND @AssignedTeamOnly = 0
		BEGIN
			INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,TotalPlayers,RosterPhoto,SportsId,SportsName,Gender,OrganizationId
				,OrganizationName, SeasonName, RoleName,OrganizationStatus,RosterStatus, GameRosterId,Rostername
				,TeamScore, OpponentTeamName,OpponentScore, IsHomeGame, GameTimeZone, GameDateEventTimeZone, GameDateUTC)
				SELECT 
					OST.[SeasonTeamId]
					,OST.SeasonTeamName
					,(SELECT COUNT(*) FROM  OrgSeasonTeamRoster WHERE SeasonTEamId = OST.SeasonTeamId AND DeletedDate IS NULL) AS TotalPlayers
					,(CASE WHEN ISNULL(OST.RosterPhoto,'') <> '' THEN @RootURL+ OST.RosterPhoto ELSE 
						(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) END) AS RosterPhoto					
					,ST.SportsId
					,ISNULL(ST.[SportsName],'') AS SportsName
					,OST.Gender
					,OS.OrganizationId
					,OI.OrganizationName
					,OS.SeasonName
					,UR.DisplayName AS RoleName
					,CAST((CASE WHEN CS.LookupName = 'activeUserstatus' THEN 1 ELSE 0 END) AS BIT) AS OrganizationStatus
					,OST.RosterStatus AS RosterStatus
					,LGS.GameRosterId AS GameRosterId
					,LGS.Rostername  AS Rostername
					,LGS.TeamScore AS TeamScore
					,LGS.OpponentTeamName AS OpponentTeamName
					,LGS.OpponentScore AS OpponentScore
					,LGS.IsHomeGame AS IsHomeGame
					,LGS.EventTimeZone AS GameTimeZone
					,LGS.GameDateEventTimeZone AS GameDateEventTimeZone
					,LGS.GameDateUTC AS GameDateUTC
				FROM 
					[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
				INNER JOIN
					[dbo].[OrgSeason] OS WITH (NOLOCK)
					ON OST.SeasonId = OS.SeasonId
				INNER JOIN
					[dbo].[OrganizationInfo] OI WITH (NOLOCK)
					ON OST.OrganizationId = OI.OrganizationId
				INNER JOIN 
					[dbo].[SportsType] ST WITH(NOLOCK) 
					ON ST.SportsId = OST.SportsId
				/*INNER JOIN
					[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
					ON OST.SeasonTeamId = STC.SeasonTeamId	*/				
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON OST.OrganizationId = OC.OrganizationId
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON OC.OrganizationId = VUL.OrganizationId
					AND OC.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				INNER JOIN
					OrganizationUserRoles OUR
					ON OUR.OrganizationId = OC.OrganizationId
					AND OUR.UserId = OC.UserId
				INNER JOIN
					UserRole UR
					ON UR.UserRoleId = OUR.UserRoleId
				LEFT JOIN
					VW_SeasonTeamLatestGameStat  LGS
					ON OST.SeasonTeamId = LGS.SeasonTeamId
				WHERE 
					(OST.OrganizationId = @OrganizationId)
					AND OS.SeasonId = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN OS.SeasonId  ELSE @SeasonId END)
					--AND Year(OS.SeasonStartDate) = (CASE WHEN @Year IS NULL THEN Year(OS.SeasonStartDate) ELSE @Year END)
					--AND OST.RosterStatus = (CASE WHEN @ApprovedOnlyForAdmin = 1 THEN 'A' ELSE OST.RosterStatus END )
					--AND OST.RosterStatus IN ('A')
					AND OS.IsActive = 1
					--AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
					AND OC.UserId = @UserId
					AND CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND OS.DeletedDate IS NULL
					AND OI.DeletedDate IS NULL
					AND OST.DeletedDate IS NULL
					AND ST.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND OUR.DeletedDate IS NULL
				ORDER BY OST.SeasonTeamName;
				
					
		END;
		--======== FOR COACH HAVING ROLE OTHER THAN Organization Admin and Regional Coach =======
		ELSE 
		BEGIN
			print 'normal coach'
			INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,TotalPlayers, RosterPhoto,SportsId,SportsName,Gender, OrganizationId
				,OrganizationName, SeasonName, RoleName,OrganizationStatus,RosterStatus, GameRosterId,Rostername
				,TeamScore, OpponentTeamName,OpponentScore,  IsHomeGame, GameTimeZone, GameDateEventTimeZone, GameDateUTC)
				SELECT 
					OST.[SeasonTeamId]
					,OST.SeasonTeamName
					,(SELECT COUNT(*) FROM  OrgSeasonTeamRoster WHERE SeasonTEamId = OST.SeasonTeamId AND DeletedDate IS NULL) AS TotalPlayers
					,(CASE WHEN ISNULL(OST.RosterPhoto,'') <> '' THEN @RootURL+ OST.RosterPhoto ELSE 
						(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) END) AS RosterPhoto					
					,ST.SportsId
					,ISNULL(ST.[SportsName],'') AS SportsName
					,OST.Gender
					,OS.OrganizationId
					,OI.OrganizationName
					,OS.SeasonName
					,UR.DisplayName AS RoleName
					,CAST((CASE WHEN CS.LookupName = 'activeUserstatus' THEN 1 ELSE 0 END) AS BIT) AS OrganizationStatus
					,OST.RosterStatus AS RosterStatus
					,LGS.GameRosterId AS GameRosterId
					,LGS.Rostername  AS Rostername
					,LGS.TeamScore AS TeamScore
					,LGS.OpponentTeamName AS OpponentTeamName
					,LGS.OpponentScore AS OpponentScore
					,LGS.IsHomeGame AS IsHomeGame
					,LGS.EventTimeZone AS GameTimeZone
					,LGS.GameDateEventTimeZone AS GameDateEventTimeZone
					,LGS.GameDateUTC AS GameDateUTC
				FROM 
					[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
				INNER JOIN
					[dbo].[OrgSeason] OS WITH (NOLOCK)
					ON OST.SeasonId = OS.SeasonId
				INNER JOIN
					[dbo].[OrganizationInfo] OI WITH (NOLOCK)
					ON OST.OrganizationId = OI.OrganizationId
				INNER JOIN 
					[dbo].[SportsType] ST WITH(NOLOCK) 
					ON ST.SportsId = OST.SportsId
				INNER JOIN
					[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
					ON OST.SeasonTeamId = STC.SeasonTeamId					
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON STC.CoachId = OC.CoachId	
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON OC.OrganizationId = VUL.OrganizationId
					AND OC.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				INNER JOIN
					SeasonTeamUserRoles STUR
					ON STUR.SeasonTeamId=OST.SeasonTeamId 
					AND STUR.UserId = OC.UserId
				INNER JOIN
					UserRole UR
					ON UR.UserRoleId = STUR.UserRoleId
				LEFT JOIN
					VW_SeasonTeamLatestGameStat  LGS
					ON OST.SeasonTeamId = LGS.SeasonTeamId
				WHERE 
					(OST.OrganizationId = @OrganizationId)
					AND OS.SeasonId = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN OS.SeasonId  ELSE @SeasonId END)
					--AND Year(OS.SeasonStartDate) = (CASE WHEN @Year IS NULL THEN Year(OS.SeasonStartDate) ELSE @Year END)
					AND OST.RosterStatus IN ('A','S')
					AND OS.IsActive = 1
					AND OI.DeletedDate IS NULL
					--AND @CurDate BETWEEN OS.SeasonStartDate AND OS.SeasonEndDate
					AND OC.UserId = @UserId
					AND CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND OS.DeletedDate IS NULL
					AND OST.DeletedDate IS NULL
					AND ST.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
					AND STUR.DeletedDate IS NULL
				ORDER BY OST.SeasonTeamName;
				
		END;
				
				

				--print 'inserted in coach'
	END
	ELSE
	BEGIN --Fill Season Team List for Players
		IF (@SportsId IS NULL OR @SportsId = 0)
		SET @SportsId = (SELECT SportsId from SportsType where DefSportsId = 'baseball')

		INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,TotalPlayers,RosterPhoto,SportsId,SportsName,Gender,OrganizationId
					,OrganizationName, SeasonName,HasOrganizationLicense,IsLicenseActive,LicenseExpireDate,PlayerRank
					, RoleName,OrganizationStatus, RosterStatus, GameRosterId,Rostername
				,TeamScore, OpponentTeamName,OpponentScore,  IsHomeGame, GameTimeZone, GameDateEventTimeZone, GameDateUTC)
			SELECT 
				OST.[SeasonTeamId]
				,OST.SeasonTeamName
				,(SELECT COUNT(*) FROM  OrgSeasonTeamRoster WHERE SeasonTEamId = OST.SeasonTeamId AND DeletedDate IS NULL) AS TotalPlayers
				,(CASE WHEN ISNULL(OST.RosterPhoto,'') <> '' THEN @RootURL+ OST.RosterPhoto ELSE 
						(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) END) AS RosterPhoto
				,ST.SportsId
				,ISNULL(ST.[SportsName],'') AS SportsName
				,OST.Gender AS Gender
				,OST.OrganizationId
				,OI.OrganizationName
				,OS.SeasonName
				, CAST(0 AS BIT) AS HasOrganizationLicense
				,0 AS IsLicenseActive
				, GETUTCDATE() AS LicenseExpireDate
				,OP.PlayerRank
				,'Player'
				,CAST((CASE WHEN CS.LookupName = 'activeUserstatus' THEN 1 ELSE 0 END) AS BIT) AS OrganizationStatus
				,OST.RosterStatus AS RosterStatus
				,LGS.GameRosterId AS GameRosterId
				,LGS.Rostername  AS Rostername
				,LGS.TeamScore AS TeamScore
				,LGS.OpponentTeamName AS OpponentTeamName
				,LGS.OpponentScore AS OpponentScore
				,LGS.IsHomeGame AS IsHomeGame
				,LGS.EventTimeZone AS GameTimeZone
				,LGS.GameDateEventTimeZone AS GameDateEventTimeZone
				,LGS.GameDateUTC AS GameDateUTC
			FROM 
				[dbo].[OrgSeasonTeamRoster] OSTR WITH(NOLOCK)
			INNER JOIN 
				[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) 
				ON OST.SeasonTeamId = OSTR.SeasonTeamId
			INNER JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON OST.OrganizationId = OI.OrganizationId
			INNER JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OST.SeasonId = OS.SeasonId
			INNER JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.PlayerId = OSTR.PlayerId
			INNER JOIN 
				[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = OI.DefaultSportsId
			INNER JOIN 
				[dbo].[UserInfo] UI WITH(NOLOCK) ON OP.UserId = UI.UserId
			INNER  JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
			INNER JOIN 
				ContractStatus CS 
				ON VUL.UserStatusId = CS.StatusId 
				AND CS.DeletedDate IS NULL
			LEFT JOIN
				VW_SeasonTeamLatestGameStat  LGS
				ON OST.SeasonTeamId = LGS.SeasonTeamId
			WHERE 
				(UI.UserId = @UserId)
				AND OS.IsActive = 1
				AND ST.SportsId = @SportsId
				AND @CurDate BETWEEN DATEADD(MM,-1,OS.SeasonStartDate) AND OS.SeasonEndDate
				/*AND (@CurDate BETWEEN (CASE WHEN @Year IS NULL THEN OS.SeasonStartDate ELSE @CurDate END)
													AND (CASE WHEN @Year IS NULL THEN OS.SeasonEndDate ELSE @CurDate END)
				OR Year(OS.SeasonStartDate) = @Year  )*/
				AND OST.RosterStatus = 'A'
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				AND OS.DeletedDate IS NULL
				AND OSTR.DeletedDate IS NULL
				AND OST.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
			ORDER BY OST.SeasonTeamName;
				
			
				
	END	
		
	SELECT * FROM #TMP_SeasonTeamList
		
	--DROP TABLE #Tmp_Season;
	DROP TABLE #TMP_SeasonTeamList;
END;

