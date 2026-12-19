

/*
exec findtable @name = 'roles'

Created by:      Prashant
Created Date:    2/5/2015
Desc:            To Get Data From [dbo].[OrgSeasonTeam] 
Test: 
EXEC [dbo].[sp.OrgSeasonTeam.Get]
@SeasonTeamId = 0
,@SeasonId = 122
,@OrganizationId =2
,@RequestingUserId = 3
,@PageNumber = 1
,@PageSize = 2
,@ShowAll = 1
*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 19-Mar-2015
Desc: Changes according to the column added to the SeasonTeam

Updated By: Manoj Kumar Shrestha	
Change Log Date: 29-Jan-2016
Desc: Parameter @SeasonYear removed (SeasonYear column is droped from OrgSeasonTeam Table)
*/

ALTER PROCEDURE [dbo].[sp.OrgSeasonTeam.Get]
(
	@SeasonTeamId INT = 0
	--,@SeasonYear SMALLINT = 0
	,@SeasonId INT = 0
	,@OrganizationId INT = 0
	,@RequestingUserId INT
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
	,@RootUrl VARCHAR(200) = ''
	,@Field				VARCHAR(50) = NULL
	,@Direction			VARCHAR(6) = NULL
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	-- BEGIN OF ROLES VERIFICATION
	-- GET LIST OF ALL THE USER ROLES
	-- CHECK ROLES BY ACTION, IF NOT ALLOWED RETURN WITH ERROR MESSAGE 
	CREATE TABLE #REQUEST_ROLES(Season_Org_Id INT,RoleId INT, RoleName VARCHAR(60), CategoryType VARCHAR(25))
	Insert Into #REQUEST_ROLES
	EXEC [dbo].[sp.RolesByUser.Get] 
		@RequestingUserId = @RequestingUserId
		,@SeasonTeamId = @SeasonTeamId
		,@OrganizationId = @OrganizationId
		,@SeasonId = @SeasonId
	

	--select * from #REQUEST_ROLES

	-- If table #REQUEST_ROLES Doesn't contain any data related to ORGANIZATION category Type
	-- Then the user has no rights to view data from another organization. 
	-- Display unauthorized error.

	IF NOT EXIsTS (SELECT 1 FROM #REQUEST_ROLES WHERE CategoryType = 'ORGANIZATION')
		BEGIN
			SELECT * FROM [dbo].[MessageFormat] WHERE [MsgCode] = 'GET_ORG_AUTH_ERR'
			RETURN;
		END
	
	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[SeasonTeamName]))  AS RowNumber
	,O.SeasonTeamId
	,Os.OrganizationId
	FROM
		[dbo].[OrgSeasonTeam] O WITH(NOLOCK)
	INNER JOIN 
		[dbo].[OrgSeason] OS WITH(NOLOCK)
			ON O.SeasonId  = OS.SeasonId
	-- AN INNER JOIN WITH REQUEST_ROLES TABLE CONFIRMS THAT USER CAN VIEW  ORGANIZATIONS OF THEIR RIGHTS ONLY.

	INNER JOIN #REQUEST_ROLES RR
		ON (RR.Season_Org_Id = O.OrganizationId AND RR.CategoryType = 'ORGANIZATION')
	WHERE 
		(ISNULL(@SeasonTeamId,0) = 0 OR O.SeasonTeamId = @SeasonTeamId)
		--AND (ISNULL(@SeasonYear,'') = '' OR O.SeasonYear = @SeasonYear)
		AND (ISNULL(@SeasonId,0) = 0 OR O.SeasonId = @SeasonId)
		AND (ISNULL(@OrganizationId,0) = 0 OR OS.OrganizationId= @OrganizationId)		
		AND (O.DeletedDate IS NULL)
		AND (OS.DeletedDate IS NULL)
	)
	SELECT
		RowNumber
		, (SELECT COUNT(*) FROM [dbo].[OrgSeasonTeamRoster] WHERE SeasonTeamId = O.SeasonTeamId AND DeletedDate IS NULL) AS PlayerCount
		,ISNULL(O.[SeasonTeamId],0) AS SeasonTeamId
		--,ISNULL(O.[SeasonYear],0) AS SeasonYear
		, OS.SeasonStartDate AS SesonStart
		, OS.SeasonEndDate	AS SeasonEnd
		,ISNULL(O.[SeasonId],0) AS SeasonId
		, OS.SeasonName 
		, O.TeamColor AS TeamColor
		, O.OrganizationId AS OrganizationId
		, O.SportsId AS SportsId
		, O.PlayingCategoryId AS PlayingCategoryId
		, PC.PlayingCategoryName AS PlayingCategoryName
		, CAST(([dbo].[Fn.FindTeamCoach] (O.SeasonTeamId,'COACHID')) AS INT)  AS CoachId
		, CAST(([dbo].[Fn.FindTeamCoach] (O.SeasonTeamId,'USERID')) AS INT) AS UserId
		, ([dbo].[Fn.FindTeamCoach] (O.SeasonTeamId,'NAME')) AS CoachName
		, ([dbo].[Fn.FindTeamCoach] (O.SeasonTeamId,'EMAIL')) AS CoachEmail
		, O.TeamTypeId	 AS TeamTypeId
		, TT.TeamTypeName as TeamTypeName
		, O.Gender AS Gender
		, O.League AS League
		,ISNULL(O.[TeamCode],'') AS TeamCode
		,ISNULL(O.[AllowCreateRoster],1) AS AllowCreateRoster
		--,ISNULL(CONVERT(VARCHAR(10),O.[RosterCreateDate],1),'') AS RosterCreateDate
			,ISNULL(O.[RosterCreateDate],'') AS RosterCreateDate
		--,ISNULL(O.[RosterPhoto],'') AS RosterPhoto
		,CASE WHEN O.[RosterPhoto] IS NOT NULL AND O.[RosterPhoto] <> '' THEN @RootURL+O.[RosterPhoto] ELSE 
			(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL+OI.ProfilePhoto ELSE ''END)  END AS RosterPhoto
	
		, (CASE WHEN O.[RosterStatus] = 'N' THEN 'New' WHEN O.[RosterStatus] = 'S'  THEN 'Saved' 
		WHEN O.[RosterStatus] = 'P' THEN 'Pending For Approval' WHEN O.[RosterStatus] = 'A'  THEN 'Approved'
		WHEN O.[RosterStatus] = 'D' THEN 'Declined' ELSE 'New' END) AS RosterStatus
		,(SELECT Notes FROM [dbo].[TeamRosterApproval] WITH (NOLOCK)
			WHERE SeasonTeamId = O.SeasonTeamId
			AND TeamRosterApprovalId = (SELECT MAX(TeamRosterApprovalId) FROM [dbo].[TeamRosterApproval] WITH (NOLOCK) WHERE SeasonTeamId = O.SeasonTeamId)) RosterStatusNote
		,ISNULL(O.[AllowToUseStat],0) AS AllowToUseStat
		,O.CutoffMonth
		,O.CutoffDay
		, O.DefaultFormation AS DefaultFormation
		,ISNULL(O.[IsActive],1) AS IsActive
		,ISNULL(O.SeasonTeamName,'') AS SeasonTeamName	
	INTO #TBL_OrgSeasonTeam
	FROM 	TMP_TBL T
	 INNER JOIN [dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
		ON O.SeasonTeamId = T.SeasonTeamId
	INNER JOIN [dbo].[OrgSeason] OS WITH(NOLOCK)
		ON O.SeasonId = OS.SeasonId
	INNER JOIN	
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON O.OrganizationId = OI.OrganizationId
	LEFT JOIN [dbo].[TeamType] TT WITH (NOLOCK)
		ON O.TeamTypeId = TT.TeamTypeId
	LEFT JOIN [dbo].[PlayingCategory] PC WITH (NOLOCK)
		ON O.PlayingCategoryId = PC.PlayingCategoryID
	
	
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #TBL_OrgSeasonTeam1 FROM #TBL_OrgSeasonTeam WHERE 1 = 0;
	
	ALTER TABLE #TBL_OrgSeasonTeam1 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_OrgSeasonTeam1
									SELECT * FROM #TBL_OrgSeasonTeam ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Direction,'') = '' THEN 'ASC' ELSE @Direction END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	
	DECLARE @CanEdit BIT = NULL
	DECLARE @SuperRoleType VARChAR(60) = ''
	DECLARE @SuperCategory VARCHAR(20) = ''
	SELECT TOP 1 
		@CanEdit = 1
		,@SuperRoleType = UR.RoleName 
		,@SuperCategory = RR.CategoryType
	FROM #REQUEST_ROLES RR
	INNER JOIN [dbo].[UserRole] UR WITH(NOLOCK) ON UR.RoleName = RR.RoleName
	WHERE 
		RR.CategoryType = 'ORGANIZATION' AND UR.ShortName IN ('OA','RC')
		AND UR.DeletedDate IS NULL
		OrDER BY UR.DisplayOrder

	-- ORDER 1: Display OK Message
	SELECT * FROM [dbo].[MessageFormat] WHERE MsgCode = 'GET_OK'

	-- ORDER 2: Display Season Team Information
	 SELECT 
		T.*
		,ISNULL(@SuperRoleType ,'') AS PrimaryRoleType
		,ISNULL(@SuperCategory,'') AS PrimaryRoleCategory
		 ,R.RoleName
		,R.CategoryType
		,CASE 
			WHEN ISNULL(@CanEdit,0) = 1 THEN @CanEdit ELSE 
				CASE WHEN ISNULL(R.Season_Org_Id,0) <> 0 THEN 1 ELSE 0 END 
		END AS CanEdit
	FROM 
		#TBL_OrgSeasonTeam1 T
	 LEFT JOIN 
		#REQUEST_ROLES R ON (R.Season_Org_Id = T.SeasonTeamId AND R.CategoryType = 'SEASON'
		AND R.RoleName IN ('Season_Assistant_Coach','Season_Head_Coach','Season_Team_Manager')
		)
	 WHERE 
	 (@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgSeasonTeam

	 -- ORDER 3: Finally display pagination
	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	 
	DROP TABLE #TBL_OrgSeasonTeam1;
	DROP TABLE #TBL_OrgSeasonTeam;

END


