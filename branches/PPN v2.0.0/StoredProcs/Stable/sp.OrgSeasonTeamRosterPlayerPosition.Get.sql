
/* THIS PROCEDURE IS USED TO FETCH THE PLAYER LIST CURRENTLY TIE UP WITH THE ORGANIZATION
@Created By: Prashant
Created Date: 3-10-2015 

Test: 
EXEC [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Get]
	@SeasonTeamId = 10
	,@PlayerId  = 12
	,@ShowAll = 1
	,@PageNumber = 1
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Get]
(
	@TeamPlayerPositionId	INT = 0
	,@PlayerId				INT = 0
	,@SeasonTeamId			INT = 0
	,@RootURL				VARCHAR(200) = ''
	,@PageNumber			INT = 1			-- which page number you want to show
	,@ShowDeleted			SMALLINT = 0
	,@PageSize				INT = 10		-- represents Number of records per Page
	,@ShowAll				INT = 0			-- 1 represents show all and '0' represents do not show all
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
	DECLARE @SportsId INT
	SELECT 
		@SportsId = O.SportsId
	FROM 
		[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
	WHERE 
		O.SeasonTeamId = @SeasonTeamId
		AND O.DeletedDate IS NULL;


	-- Populate team rooster player position.

	CREATE TABLE #TMPPlayerList(RowNumber INT IDENTITY(1,1),TeamPlayerPositionId INT ,PlayerId INT,UserId INT,  UserFullName VARCHAR(200), DisplayName VARCHAR(100)
								, GraduationYear VARCHAR(4),UserProfileImage VARCHAR(MAX),PositionId INT, PositionName VARCHAR(60),PositionPriority INT
								, PositionColor VARCHAR(10),ShortName VARCHAR(10),PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX)
								, JerseyNumber VARCHAR(3),DominantJSON VARCHAR(MAX) )

	INSERT INTO #TMPPlayerList(TeamPlayerPositionId, PlayerId,UserId, UserFullName,DisplayName, UserProfileImage,PositionId,PositionName
			,GraduationYear,PositionPriority,PositionColor,ShortName,JerseyNumber)
		SELECT
			OSTPP.TeamPlayerPositionId
			,TR.PlayerId
			,OP.UserId
			,ISNULL((UI.FirstName +' '+ UI.LastName),UI.FirstName) AS UserFullName
			, (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			--,ISNULL(UP.UserProfileImage,'') AS UserProfileImage
			,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
			,ISNULL(P.PositionId,0) AS PositionId
			,ISNULL(P.PositionName,'') AS PositionName
			,(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear
			,ISNULL(OSTPP.[PositionPriority],0) AS PositionPriority
			,ISNULL(OSTPP.[PositionColor],0) AS PositionColor
			,ISNULL(P.ShortName,'') AS ShortName
			,(RIGHT('  '+ISNULL(TR.JerseyNumber,''),2)) AS JerseyNumber
		FROM 
			[dbo].[OrgSeasonTeamRosterPlayerPosition] OSTPP WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeasonTeamRoster] TR WITH(NOLOCK) ON OSTPP.TeamRosterId = TR.TeamRosterId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.PlayerId  = TR.PlayerId
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN
			[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
		INNER JOIN 
			[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
		LEFT JOIN
			[dbo].[Position] P WITH(NOLOCK) ON P.PositionId = OSTPP.PositionId
											AND P.SportsId = OP.SportsId
		WHERE 
			TR.SeasonTeamId = @SeasonTeamId
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND UP.DeletedDate IS NULL
			AND TR.DeletedDate IS NULL
			AND P.DeletedDate IS NULL
			AND OSTPP.DeletedDate Is NULL
			AND VUL.UserStatusId NOT IN (Select StatusId from
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN('inactiveUserstatus','releasedUserstatus'))
		ORDER BY OSTPP.PositionId,OSTPP.PositionPriority	
		
		
	--Update DominantJSON	
	UPDATE 
		T
	SET 
		DominantJSON = '['+ISNULL(CSV.DominantJSON,'') + ']'
	FROM #TMPPlayerList T
	LEFT JOIN 
		(
		
		SELECT 
			PDS_A.UserId
			,DominantJSON = 
			STUFF((SELECT ', ' + '{"DominantPlaceId":' + '"' + CAST(PDS_B.DominantPlaceId AS VARCHAR(4)) 
							   +'",' + '"DominantType":' + '"' + PDS_B.DominantType 
							   +'",' + '"ShortName":' + '"' + SDP_B.ShortName 
							   + '",' + + '"DominantPlaceName":' + '"' + SDP_B.DominantPlaceName +  '"}'
				   FROM 
						[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[SportsDominantPlace] SDP_B WITH(NOLOCK) ON PDS_B.[DominantPlaceId] = SDP_B.[DominantPlaceId]
					INNER JOIN 
						#TMPPlayerList P ON P.UserId = PDS_B.UserId
					WHERE PDS_B.UserId= PDS_A.UserId
					AND PDS_B.DeletedDate IS NULL
					AND SDP_B.DeletedDate IS NULL
				  FOR XML PATH('')), 1, 2, '')
		FROM 
			[dbo].[PlayerDominantSide] PDS_A WITH(NOLOCK)
		INNER JOIN 
			#TMPPlayerList P ON P.UserId = PDS_A.UserId
		WHERE PDS_A.DeletedDate Is NULL
		GROUP BY PDS_A.UserId
		) CSV
	ON T.UserId = CSV.UserId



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
		*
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


--select * from [OrgSeasonTeamRosterPlayerPosition]



