
/* THIS PROCEDURE IS USED TO GET SeasonTeams
@Created By: Manoj Kumar Shrestha
Created Date: 04-Feb-2016

Test: 

DECLARE @SeasonTeamID VARCHAR(MAX)
Exec  [dbo].[sp.SeasonTeams.Select]
	@SeasonId = 53
	,@RootUrl = 'http://localhost'
	,@ShowApprovedOnly BIT
	,@RequestingUserId = 3
	,@PageNumber = 1
	,@ShowDeleted = 0
	,@PageSize = 20
	,@ShowAll = 1
	,@SeasonTEamId = @SeasonTeamId OUTPUT

SELECT @SeasonTeamID

*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.SeasonTeams.Select]
(
	@SeasonId 	INT 
	,@RootURL			VARCHAR(300) = ''
	,@ShowApprovedOnly	BIT = 0
	,@RequestingUserId	INT = 0
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 1
	,@SeasonTeamId VARCHAR(MAX)= NULL OUTPUT 
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @OrganizationId INT;
	
	
	
	-- IF ORGANIZATION is not given
	IF ISNULL(@SeasonId,0) = 0
	BEGIN
		SET @SeasonTeamId = NULL;
		RETURN
	END;
	
	SELECT @OrganizationId = OrganizationId FROM [dbo].[OrgSeason] WITH (NOLOCK)
	WHERE SeasonId = @SeasonId
	AND DeletedDate IS NULL
	
	-- FOR SEASON TEAMS
	CREATE TABLE #TMP_SeasonTeamList
	(RowNumber INT IDENTITY(1,1), SeasonTeamId INT,SeasonTeamName VARCHAR(100), RosterPhoto VARCHAR(400), SportsId INT
	, SportsName VARCHAR(100),Gender VARCHAR(60), TeamType VARCHAR(30), PlayingCategory VARCHAR(40), Division VARCHAR(40));
		
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
		BEGIN
			INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,RosterPhoto,SportsId,SportsName,Gender
									,TeamType, PlayingCategory, Division)
			SELECT 
				OST.[SeasonTeamId]
				,OST.SeasonTeamName
				,(CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END) AS RosterPhoto		
				,ST.SportsId
				,ISNULL(ST.[SportsName],'') AS SportsName
				,OST.Gender
				,ISNULL(TT.TeamTypeName,'') As TeamType
				,ISNULL(PC.PlayingCategoryName,'') AS PlayingCategory
				,ISNULL(D.DivisionName,'') AS Division
			FROM 
				[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OST.SeasonId = OS.SeasonId
			INNER JOIN 
				[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = OST.SportsId
			LEFT JOIN
				[dbo].[TeamType] TT WITH (NOLOCK)
				ON OST.TeamTypeId = TT.TeamTypeId
				AND TT.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[PlayingCategory] PC WITH (NOLOCK)
				ON OST.PlayingCategoryId = PC.PlayingCategoryId
				AND PC.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[Division] D WITH (NOLOCK)
				ON OST.DivisionId = D.DivisionId
				AND D.DeletedDate IS NULL
			WHERE 
				OST.SeasonId  = (CASE WHEN ISNULL(@SeasonId ,0) = 0 THEN OST.SeasonId ELSE @SeasonId END)
				AND OST.RosterStatus = (CASE WHEN @ShowApprovedOnly = 1 THEN 'A' ELSE OST.RosterStatus END)
				AND OST.DeletedDate IS NULL
				AND OS.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
			ORDER BY OST.SeasonTeamName
		END;
	ELSE  -- IF SEASONAL COACH
		BEGIN
			INSERT INTO #TMP_SeasonTeamList(SeasonTeamId,SeasonTeamName,RosterPhoto,SportsId,SportsName,Gender
									,TeamType, PlayingCategory, Division)
			SELECT 
				OST.[SeasonTeamId]
				,OST.SeasonTeamName
				,(CASE WHEN OST.RosterPhoto IS NOT NULL THEN @RootURL+ OST.RosterPhoto ELSE '' END) AS RosterPhoto		
				,ST.SportsId
				,ISNULL(ST.[SportsName],'') AS SportsName
				,OST.Gender
				,ISNULL(TT.TeamTypeName,'') As TeamType
				,ISNULL(PC.PlayingCategoryName,'') AS PlayingCategory
				,ISNULL(D.DivisionName,'') AS Division
			FROM 
				[dbo].[OrgSeasonTeam] OST WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OST.SeasonId = OS.SeasonId
			INNER JOIN 
				[dbo].[SportsType] ST WITH(NOLOCK) 
				ON ST.SportsId = OST.SportsId
			INNER JOIN 
				[dbo].[SeasonTeamCoach] STC WITH(NOLOCK)
				ON OST.SeasonTeamId = STC.SeasonTeamID
			INNER JOIN
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON STC.CoachId = OC.CoachId
			INNER  JOIN
				VWOrgUserLatestStatus VUL
				ON OC.OrganizationId = VUL.OrganizationId
				AND OC.UserId = VUL.UserId
			INNER JOIN 
				ContractStatus CS WITH (NOLOCK) 
				ON VUL.UserStatusId = CS.StatusId 
				AND CS.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[TeamType] TT WITH (NOLOCK)
				ON OST.TeamTypeId = TT.TeamTypeId
				AND TT.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[PlayingCategory] PC WITH (NOLOCK)
				ON OST.PlayingCategoryId = PC.PlayingCategoryId
				AND PC.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[Division] D WITH (NOLOCK)
				ON OST.DivisionId = D.DivisionId
				AND D.DeletedDate IS NULL
			LEFT  JOIN
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			WHERE 
				OST.SeasonId  = (CASE WHEN ISNULL(@SeasonId ,0) = 0 THEN OST.SeasonId ELSE @SeasonId END)
				AND OST.RosterStatus = (CASE WHEN @ShowApprovedOnly = 1 THEN 'A' ELSE OST.RosterStatus END)
				AND OS.DeletedDate IS NULL
				AND STC.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND OC.UserId = @RequestingUserId
				AND OST.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate			
			ORDER BY OST.SeasonTeamName
		END;
		
		SELECT
			@SeasonTeamId = COALESCE(@SeasonTeamId + ',', '') + CAST(SeasonTeamId AS VARCHAR) 		
		FROM #TMP_SeasonTeamList
		
	
	SELECT * FROM #TMP_SeasonTeamList
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TMP_SeasonTeamList

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
		
	DROP TABLE #TMP_SeasonTeamList;
	
	
END;



