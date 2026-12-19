/*THIS PROCEDURE IS USED TO GET SEASON TEAM AND PLAYER IN ONE LIST
-- PlayerId for player, CoachId for coach and SeasonTeamId for Season Team
@Created By: Manoj Kumar Shrestha
Created Date: 03-Mar-2015
Test: 
EXEC [dbo].[sp.TeamAndPlayer.Get]
	@OrganizationId  = 2
	,@PageNumber  = 1
	,@UserId = 3
	,@SeasonId = 1
	,@SearchText = NULL
	,@ShowDeleted  = null
	,@PageSize  = 20
	,@TryoutNonMembers 	= 1
	,@ShowAll = 1
	,@Type = ''
	,@IncludeAllOrgPlayers = 1
	,@AgeGroupIdArray = '13'
	,@BirthDateFrom = '09/29/1998'
	,@BirthDateTo = '12/29/1998'
	,@GraduationYearArray = '2014,2015'
	
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 19-May-2016
Desc: Selecting non member (Users) of organization who are invited in previous tryout but not joined the organization yet

Updated By: Manoj Kumar Shrestha
Change Log Date: 11-Aug-2017 
Desc: Coach is not filtered by he SeasonId
*/

ALTER PROCEDURE [dbo].[sp.TeamAndPlayer.Get]
(
	@OrganizationId INT = 0
	,@SeasonId	INT = 0
	,@SearchText VARCHAR(100) = ''
	,@UserId INT = 0
	,@RootURL 	VARCHAR(300) = ''
	,@AgeGroupIdArray VARCHAR(512) = ''
	,@GraduationYearArray VARCHAR(512) = ''
	,@PositionArray VARCHAR(512) = ''
	,@BirthDateFrom DATETIME = NULL
	,@BirthDateTo DATETIME = NULL
	,@Type VARCHAR(20) = ''
	,@IncludeAllOrgPlayers BIT = 0
	,@TryoutNonMembers 	BIT = 0
	,@MonthBefore	INT = 12
	,@Field			VARCHAR(100)= NULL
	,@Dir			VARCHAR(20) = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
) 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	DECLARE @CurDate DATE = GETUTCDATE();
	
	IF ISNULL(@MonthBefore,0) = 0
		SET @MonthBefore = 12;
	
	SET @MonthBefore = -@MonthBefore;
	
	
	/*IF (ISNULL(@OrganizationId,0) = 0)
	BEGIN
		SELECT
		@OrganizationId = O.OrganizationId
		FROM 
			[dbo].[OrganizationInfo] O WITH(NOLOCK)
		WHERE 
			(O.UserId = @UserId)
	END*/

	SELECT CAST(ISNULL(items,0) AS INT) AS Id INTO #Tmp_AgeGroups FROM [dbo].[SplitBy] (@AgeGroupIdArray,',')
	SELECT CAST(ISNULL(items,0) AS INT) AS Id INTO #Tmp_GradYears FROM [dbo].[SplitBy] (@GraduationYearArray,',')
	SELECT CAST(ISNULL(items,0) AS INT) AS Id INTO #Tmp_Positions FROM [dbo].[SplitBy] (@PositionArray,',');
	/*IF ISNULL(@Type,'') = ''
		SET @Type = 'T,G,C,P';*/		
	SELECT items AS UserType INTO #Tmp_UserType FROM [dbo].[SplitBy] (@Type,',');
	
	-- to filter player position
	CREATE TABLE #Tmp_PlayerPosition (PlayerId INT, PositionId INT , ShortName varchar(60), PositionName VARCHAR(200));
	
	INSERT INTO #Tmp_PlayerPosition 
	EXEC [dbo].[sp.OrgPlayerwithPosition] @OrganizationId = @OrganizationId;
	
	SELECT * INTO #Tmp_PlayerPosition1 FROM #Tmp_PlayerPosition WHERE 1 = 0;
	
	-- select all player if position is not given
	IF (SELECT COUNT(*) FROM #Tmp_Positions) = 0 
	BEGIN
		INSERT INTO #Tmp_PlayerPosition1
		(PlayerId, PositionId, ShortName, PositionName)
		SELECT PlayerId, PositionId, ShortName, PositionName FROM #Tmp_PlayerPosition;
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_PlayerPosition1
		(PlayerId, PositionId, ShortName, PositionName)
		SELECT T.PlayerId, T.PositionId, T.ShortName, T.PositionName
		FROM
			#Tmp_PlayerPosition T
		INNER JOIN
			#Tmp_Positions TP
			ON T.PositionId = TP.Id
	END;

	SELECT  CAST(P.ID AS VARCHAR(100)) AS Id, CAST(P.Name AS VARCHAR(MAX)) AS Name
	,CAST(P.NameWithTeam AS VARCHAR(MAX)) AS NameWithTeam
	, P.BirthDate, P.GraduationYear
	, cast(InviteeType AS VARCHAR(20)) AS InviteeType, P.UserId
	,P.Position AS PlayerPosition, CAST(P.UserProfileImage AS VARCHAR(MAX)) AS ProfileImage
	INTO #TBL_TeamAndPlayer
	FROM 
	(
		SELECT 
			CAST(OST.SeasonTeamId AS VARCHAR(6)) + ':Team' ID,OST.SeasonTeamName AS Name
			, OST.SeasonTeamName + '(' + OS.SeasonName +')' AS NameWithTeam, NULL BirthDate, NULL AS GraduationYear
			, 'Team' As InviteeType, NULL AS UserId, NULL AS Position
			, (CASE WHEN OST.[RosterPhoto] IS NOT NULL AND OST.[RosterPhoto] <> '' THEN @RootURL+OST.[RosterPhoto] ELSE '' END) AS UserProfileImage
		FROM 
			[dbo].OrgSeasonTeam OST WITH(NOLOCK)
		INNER JOIN 
			[dbo].[PlayingCategory] PC WITH (NOLOCK) ON OST.PlayingCategoryId = PC.PlayingCategoryId
		INNER JOIN
			[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
		INNER JOIN 
			[dbo].[OrganizationInfo] O WITH(NOLOCK) ON O.OrganizationId = OS.OrganizationId
		WHERE
			ISNULL(@GraduationYearArray, '') = ''
			AND ISNULL(@BirthDateFrom, '') = ''
			AND ISNULL(@BirthDateTo, '') = ''
			AND (ISNULL(@AgeGroupIdArray, '') = '' OR PC.AgeGroupId IN (SELECT Id from #Tmp_AgeGroups UNION (Select GroupId from AgeGroup Where GroupName = 'All Ages' AND SportsId = O.DefaultSportsId)))
			--AND (ISNULL(@Type, '') = '' OR @Type = 'T')
			AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'T' IN (SELECT UserType FROM #Tmp_UserType))
			AND O.OrganizationId= @OrganizationId
			--AND ISNULL(OS.SeasonId,0) = (CASE WHEN @IncludeAllOrgPlayers = 1 THEN ISNULL(OS.SeasonId,0) ELSE @SeasonId END)
			AND OST.DeletedDate IS NULL
			AND OST.Rosterstatus ='A' 
			AND PC.DeletedDate IS NULL
			AND OS.DeletedDate IS NULL
			AND O.DeletedDate IS NULL
			AND OST.SeasonTeamName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
		
		UNION ALL	

		SELECT 
			CAST(OG.OrgGroupId AS VARCHAR(6)) + ':Group' ID, OG.Name AS Name,OG.Name AS NameWithTeam
			, NULL BirthDate, NULL AS GraduationYear
			, 'Group' As InviteeType, NULL AS UserId, NULL AS Position, NULL AS UserProfileImage
		FROM 
			[dbo].OrgGroup OG WITH(NOLOCK)
		WHERE
			OG.OrganizationId= @OrganizationId
			AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'G' IN (SELECT UserType FROM #Tmp_UserType))
			AND OG.Name LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
		
		UNION ALL

		SELECT DISTINCT
			CAST(OC.CoachId AS  VARCHAR(6)) + ':Coach' ID ,UI.FullName AS Name, UI.FullName /*+ ' ('+OS.SeasonTeamName + ')'*/
			/*+
			ISNULL(' (' + STUFF((SELECT ', ' + OS1.SeasonTeamName
				FROM 
					[dbo].OrgSeasonTeam OS1 WITH(NOLOCK)
				INNER JOIN 
					[dbo].SeasonTeamCoach ST1 WITH(NOLOCK) 
					ON ST1.SeasonTeamId = OS1.SeasonTeamId
				INNER JOIN 
					[dbo].OrganizationCoach OC1 WITH(NOLOCK) 
					ON OC1.CoachId = ST1.CoachId
				WHERE OC1.CoachId = OC.CoachId
				AND OS1.SeasonId = @SeasonId
				AND ST1.DeletedDate IS NULL
				AND OS1.DeletedDate IS NULL
				AND OS1.RosterStatus ='A'
				FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')+ ')','') */
				AS
			NameWithTeam
			, UP.BirthDate, NULL AS GraduationYear
			, 'Coach' AS InviteeType, UI.UserId AS UserId
			, NULL AS Position
			, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
		FROM 
			[dbo].OrganizationCoach OC WITH(NOLOCK) 
		INNER JOIN 
			[dbo].VW_UserProfile UI WITH(NOLOCK) ON OC.UserId = UI.UserId
		INNER JOIN
			[dbo].UserProfile UP WITH(NOLOCK) ON UP.UserId = UI.UserId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS WITH (NOLOCK) 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		LEFT JOIN 
			[dbo].SeasonTeamCoach ST WITH(NOLOCK) ON ST.CoachId = OC.CoachId AND ST.DeletedDate IS NULL
		LEFT JOIN
			[dbo].OrgSeasonTeam OS WITH(NOLOCK) ON ST.SeasonTeamId = OS.SeasonTeamId AND OS.DeletedDate Is NULL AND OS.RosterStatus ='A'
		WHERE 
			ISNULL(@GraduationYearArray, '') = ''
			AND ISNULL(@AgeGroupIdArray, '') = ''
			AND ISNULL(@BirthDateFrom, '') = ''
			AND ISNULL(@BirthDateTo, '') = ''
			--AND (ISNULL(@Type, '') = '' OR @Type = 'C')
			AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'C' IN (SELECT UserType FROM #Tmp_UserType))
			AND OC.OrganizationId = @OrganizationId
			--AND ISNULL(OS.SeasonId,0) = (CASE WHEN @IncludeAllOrgPlayers = 1 THEN ISNULL(OS.SeasonId,0) ELSE @SeasonId END)
			--AND (ISNULL(OC.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND OC.DeletedDate IS NULL
			AND UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
			
		UNION ALL
		SELECT 
			CAST(OP.PlayerId AS  VARCHAR(6)) + ':Player' ID , UI.FullName AS Name, UI.FullName 
			+ ISNULL((' ('+STUFF((Select ', ' + SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId 
						IN (SELECT  OSTR.SeasonTeamId
							FROM 
								OrgSeasonTeamRoster OSTR WITH (NOLOCK)
							INNER JOIN
								OrgSeasonTeam OST WITH (NOLOCK)
								ON OSTR.SeasonTeamId = OST.SeasonTeamId
							INNER JOIN
								OrgSeason OS WITH (NOLOCK)
								ON OST.SeasonId = OS. SeasonId
							where OSTR.PlayerId = OP.PlayerId
							AND OSTR.DeletedDate IS NULL
							AND OS.Deleteddate IS NULL
							AND OS.SeasonState = 'CURRENT')
						FOR XML PATH('')),1,2,'')+ ')'),'') NameWithTeam
				--		= ([dbo].[Fn.PlayerLatestTeam.Organizationwise] (OP.UserId, OP.OrganizationId))) + ')'),'') Name
			, UI.BirthDate
			, UI.HighSchoolGraduation AS GraduationYear, 'Player' AS InviteeType, UI.UserId AS UserId
			, (STUFF ((SELECT ', ' + ShortName FROM #Tmp_PlayerPosition1 WHERE PlayerId = OP.PlayerId FOR XML PATH(''), root('MyString')
				, type).value('/MyString[1]','varchar(max)'),1,2,'')) AS Position
			, (CASE WHEN UI.[UserProfileImage] IS NOT NULL AND UI.[UserProfileImage] <> '' THEN @RootURL+UI.[UserProfileImage] ELSE '' END) AS UserProfileImage
		FROM 
			[dbo].OrgPlayer OP WITH(NOLOCK) 
		INNER JOIN	
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OP.OrganizationId = OI.OrganizationId
		INNER JOIN 
			[dbo].VW_UserProfile UI WITH(NOLOCK) 
			ON OP.UserId = UI.UserId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS WITH (NOLOCK) 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		INNER JOIN
			(SELECT DISTINCT PlayerId FROM #Tmp_PlayerPosition1) T
			ON OP.PlayerId = T.PlayerId
		LEFT JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON OP.PlayerId = SP.PlayerId
			AND SP.SeasonId = @SeasonId
			AND SP.DeletedDate IS NULL
			AND SP.IsActive = 1		
		WHERE 
			OP.OrganizationId= @OrganizationId
			--AND (@IncludeAllOrgPlayers = 1 OR SP.SeasonPlayerId IS NOT NULL)
			AND ISNULL(sp.SeasonPlayerId,0) = (CASE WHEN @IncludeAllOrgPlayers = 1 THEN ISNULL(sp.SeasonPlayerId,0) ELSE sp.SeasonPlayerId END)
			AND (ISNULL(@GraduationYearArray, '') = '' OR UI.HighSchoolGraduation IN (SELECT Id from #Tmp_GradYears))
			
			AND (ISNULL(@BirthDateFrom, '') = '' OR UI.BirthDate >= @BirthDateFrom OR UI.BirthDate IS NULL)
			AND (ISNULL(@BirthDateTo, '') = '' OR UI.BirthDate <= @BirthDateTo OR UI.BirthDate IS NULL)
			AND ((SELECT COUNT(*) FROM #Tmp_UserType) = 0 OR 'P' IN (SELECT UserType FROM #Tmp_UserType))
			--AND (ISNULL(@Type, '') = '' OR @Type = 'P')
			AND (
				ISNULL(@AgeGroupIdArray, '') = '' 
				OR dbo.[Fn.UserAge](UI.UserId,OI.DefaultSportsId) IN (SELECT AG.UptoAge from #Tmp_AgeGroups TAG JOIN AgeGroup AG ON TAG.Id = AG.GroupId AND AG.DeletedDate IS NULL) 
				OR (Select GroupId from AgeGroup Where GroupName = 'All Ages' AND SportsId = OI.DefaultSportsId ) IN (SELECT Id from #Tmp_AgeGroups)
				)
			--AND (ISNULL(OP.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )	
			AND OP.DeletedDate IS NULL
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND (UI.FullName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
				OR UI.UserEmail LIKE '%'+ @SearchText +'%')
			
		/*SELECT 
			CAST(OP.PlayerId AS  VARCHAR) + ':Player' ID , UI.LastName + ', ' + UI.FirstName + ' ('+OS.SeasonTeamName + ')' Name 
		FROM 
			[dbo].OrgSeasonTeam OS WITH(NOLOCK)
		INNER JOIN 
			[dbo].OrgSeasonTeamRoster ST WITH(NOLOCK) ON ST.SeasonTeamId = OS.SeasonTeamId
		INNER JOIN  
			[dbo].OrgPlayer OP WITH(NOLOCK) ON OP.PlayerId = ST.PlayerId
		INNER JOIN 
			[dbo].UserInfo UI WITH(NOLOCK) ON OP.UserId = UI.UserId	
		WHERE 
			(ISNULL(@OrganizationId,0) = 0 OR OP.OrganizationId= @OrganizationId)
			AND (ISNULL(OP.ReleaseDate,CONVERT(date, getdate())) >= CONVERT(date, getdate()) )	
			AND OS.DeletedDate IS NULL
			AND ST.DeletedDate Is NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND (UI.FirstName LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
			OR UI.LastName LIKE '%'+ @SearchText +'%' )*/
	) P;
	
	IF @TryoutNonMembers = 1
	BEGIN
	 
		INSERT INTO #TBL_TeamAndPlayer (Id, Name,NameWithTeam, BirthDate, GraduationYear,InviteeType, UserId, PlayerPosition, ProfileImage)
		SELECT DISTINCT(CAST(UI.UserId AS VARCHAR(6)) + ':NonMember') AS Id
			,  (UI.FullName) AS Name
			,  (UI.FullName) AS NameWithTeam
			,UP.BirthDate
			, UP.HighSchoolGraduation AS GraduationYear
			, 'Non Member' AS InviteeType, UI.UserId AS UserId
			, NULL AS Position
			,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[Tryouts] T WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON T.UserId = UI.UserId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UI.UserId = UP.UserId
		INNER JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON UI.EditionCategoryId = EC.EditionCategoryId
		LEFT JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON UI.UserId = OP.UserId
			AND OP.OrganizationId = @OrganizationId
			AND OP.DeletedDate IS NULL		
		WHERE 
			EM.OwnerOrganizationId = @OrganizationId
			AND EM.ProgramTypeCode = 'TRYOUT'
			AND EM.StartDate > DATEADD(month, @MonthBefore, @CurDate)
			AND EC.ShortName = 'PL'
			AND (ISNULL(@Type, '') = '' OR @Type = 'N')
			AND OP.PlayerId IS NULL
			AND EM.DeletedDate IS NULL
			AND T.DeletedDate IS NULL
			AND UP.DeletedDate IS NULL
			AND EC.DeletedDate IS NULL
	END;
	
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #TBL_TeamAndPlayer1 FROM #TBL_TeamAndPlayer WHERE 1 = 0;
	
	ALTER TABLE #TBL_TeamAndPlayer1 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_TeamAndPlayer1
									SELECT * FROM #TBL_TeamAndPlayer ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN ' LTRIM(RTRIM(Name)),InviteeType' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	
	SELECT 
		ID,
		Name,
		NameWithTeam,
		CONVERT(VARCHAR(12), BirthDate, 101) AS BirthDate,
		GraduationYear,
		InviteeType,
		UserId,
		PlayerPosition,
		ProfileImage
	FROM 
		#TBL_TeamAndPlayer1
	WHERE 
	 (@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber1
	
	/*WITH SortedTable AS
	(
		SELECT
			ID,
			Name,
			BirthDate,
			GraduationYear,
			InviteeType
			ROW_NUMBER() OVER (ORDER BY Name) AS SNo
		FROM
			#TBL_TeamAndPlayer
	)
	SELECT
		ID,
		Name,
		BirthDate,
		GraduationYear,
		InviteeType
	FROM
		SortedTable
	WHERE 
	 (@ShowAll =1 OR (SNo > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR SNo <=((@PageNumber-1) * @PageSize) +@PageSize))*/

	 --SELECT * FROM #TBL_TeamAndPlayer
	 --WHERE 
	 --(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 --AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_TeamAndPlayer

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	 
	 DROP TABLE #TBL_TeamAndPlayer;
	 DROP TABLE #TBL_TeamAndPlayer1;
END;