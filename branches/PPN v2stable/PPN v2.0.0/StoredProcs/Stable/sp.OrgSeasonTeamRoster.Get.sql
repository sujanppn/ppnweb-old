
/* THIS PROCEDURE IS USED TO FETCH THE PLAYER LIST CURRENTLY TIE UP WITH THE ORGANIZATION
@Created By: Prashant
Created Date: 3-10-2015 

Test: 
EXEC [dbo].[sp.OrgSeasonTeamRoster.Get]
	@SeasonTeamId = 5
	,@PlayerId  = 12
	,@ShowAll = 1
	,@PageNumber = 1
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.OrgSeasonTeamRoster.Get]
(
	@TeamRosterId		INT = 0
	,@PlayerId			INT = 0
	,@SeasonTeamId		INT = 0
	,@RootURL			VARCHAR(200) = ''
	,@PageNumber		INT = 1			-- which page number you want to show
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 10		-- represents Number of records per Page
	,@ShowAll			INT = 0			-- 1 represents show all and '0' represents do not show all
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @SportsId INT
	DECLARE @CurrentDate Datetime = GETUTCDATE();
	SELECT 
		@SportsId = O.SportsId
	FROM 
		[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
	
	WHERE 
		O.SeasonTeamId = @SeasonTeamId
		AND O.DeletedDate IS NULL
		AND O.IsActive = 1;

	-- Populate team rooster.
	CREATE TABLE #TMPPlayerList
		(RowNumber INT IDENTITY(1,1),TeamRosterId INT ,PlayerId INT,UserId INT,  UserFullName VARCHAR(200)
		, DisplayName VARCHAR(100),GraduationYear VARCHAR(4), JerseyNumber VARCHAR(3),UserProfileImage VARCHAR(MAX)
		,PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX), AvailableState Varchar(40))

	INSERT INTO #TMPPlayerList
		(TeamRosterId, PlayerId,UserId, UserFullName, DisplayName,GraduationYear,JerseyNumber, UserProfileImage, AvailableState)
		SELECT
			TR.TeamRosterId
			,OP.PlayerId
			,OP.UserId
			,ISNULL((UI.FirstName +' '+ UI.LastName), UI.FirstName) AS UserFullName
			,  (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			,(SELECT [dbo].[FN_UserGraduation] (0,UI.UserId)) AS GraduationYear
			, TR.JerseyNumber
			,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
			, ISNULL(A.AvailState,'Available') AS AvailableState
		FROM 
			[dbo].[OrgSeasonTeamRoster] TR WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH(NOLOCK) ON TR.PlayerId = OP.PlayerId
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON TR.SeasonteamId = ST.SeasonTeamId
		INNER JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON ST.SeasonId = SP.SeasonId
			AND TR.PlayerId = SP.PlayerId
		INNER JOIN
			[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
		INNER JOIN 
			[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
		LEFT JOIN
			[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
			ON UP.UserId = UN.UserId
			AND @CurrentDate BETWEEN FromDate AND ToDate
		LEFT JOIN	
			[dbo].[AvailableState] A WITH (NOLOCK) 
			ON UN.AvailableId = A.AvailableId
		WHERE 
			TR.SeasonTeamId = @SeasonTeamId
			AND SP.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND UP.DeletedDate IS NULL
			aND TR.DeletedDate Is NULL
			AND VUL.UserStatusId NOT IN (Select StatusId from
			ContractStatus where UseFor ='userstatus' AND LookupName in('inactiveUserstatus','releasedUserstatus'))
	
	--Update PlayerPOsition

	UPDATE 
		T
	SET 
		PlayerPosition = ISNULL(CSV.PositionName,'')
	FROM #TMPPlayerList T
	LEFT JOIN 
		(
		
		SELECT 
			PP_A.UserId
			,PositionName = 
			STUFF((SELECT ', ' + P.PositionName
				   FROM 
						[dbo].[PlayerPosition] PP_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[Position] P WITH(NOLOCK) ON PP_B.PositionId = P.PositionId
					WHERE PP_B.UserId= PP_A.UserId
					AND PP_B.SportsId = @SportsId
					AND PP_B.DeletedDate IS NULL
					AND P.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerPosition] PP_A WITH(NOLOCK)
		WHERE PP_A.DeletedDate Is NULL
		GROUP BY PP_A.UserId
		) CSV
	ON T.UserId = CSV.UserId

	-- Update Player Hitter Type

	UPDATE 
		T
	SET 
		PlayerHitterType = ISNULL(CSV.HitterTypeName,'')
	FROM #TMPPlayerList T
	LEFT JOIN 
		(
		
		SELECT 
			PH_A.UserId
			,HitterTypeName= 
			STUFF((SELECT ', ' + H.[HitterTypeName]
				   FROM 
						[dbo].[PlayerHitterType] PH_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[HitterType] H WITH(NOLOCK) ON PH_B.HitterTypeId= H.HitterTypeId
					WHERE PH_B.UserId= PH_A.UserId
					AND PH_B.DeletedDate IS NULL
					AND H.DeletedDate IS NULL
					--GROUP BY PP_B.PositionId
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerHitterType] PH_A WITH(NOLOCK)
		WHERE PH_A.DeletedDate Is NULL
		GROUP BY PH_A.UserId
		) CSV
	ON T.UserId = CSV.UserId


	DECLARE @TotalRecords INT;
	SELECT @TotalRecords  = COUNT(1) FROM #TMPPlayerList
	
	--PAGINATION AS PER GIVEN PARAMETER
	SELECT
		RowNumber 
		,TeamRosterId
		,PlayerId
		--,UserId
		,UserFullName
		,DisplayName
		,GraduationYear
		,RIGHT('  '+ISNULL(JerseyNumber,''),2) JerseyNumber
		,UserProfileImage
		,PlayerPosition
		,PlayerHitterType
		,AvailableState
	 FROM #TMPPlayerList
	WHERE (@ShowAll= 1 OR (RowNumber > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber <= (@PageNumber * @PageSize)));
	
	
	IF(@ShowAll <> 1)
		BEGIN
			SELECT 
				@PageNumber PageNumber
				,@PageSize PageSize
				,@TotalRecords TotalRecords, 
				CAST(CEILING(CAST(@TotalRecords AS REAL)/@PageSize) AS INT) AS TotalPages;
		END
		
	
	DROP TABLE #TMPPlayerList
		
END;



