

/* THIS PROCEDURE IS USED TO FETCH THE PLAYER LIST CURRENTLY TIE UP WITH THE GAME
@Created By: Manoj Shrestha
Created Date: 17-Aug-2015 

Test: 
EXEC [dbo].[sp.GameRosterPlayerPosition.Get]
	@GameRosterId = 10
	,@GameRosterPlayerId  = 12
	,@ShowAll = 1
	,@PageNumber = 1
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.GameRosterPlayerPosition.Get]
(
	@GamePlayerPositionId	INT = 0
	,@GameRosterId		BIGINT = 0
	,@GameRosterPlayerId	INT = 0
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
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON O.SeasonTeamId = GR.SeasonTeamId
	WHERE 
		GR.GameRosterId = @GameRosterId
		AND O.RosterStatus ='A'
		AND O.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL;


	-- Populate team rooster player position.

	CREATE TABLE #TMPPlayerList(RowNumber INT IDENTITY(1,1),GamePlayerPositionId INT ,PlayerId INT,UserId INT,  UserFullName VARCHAR(200), DisplayName VARCHAR(100)
								, GraduationYear VARCHAR(4),UserProfileImage VARCHAR(MAX),PositionId INT, PositionName VARCHAR(60),PositionPriority INT
								, PositionColor VARCHAR(10),ShortName VARCHAR(10),PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX)
								, JerseyNumber VARCHAR(3),DominantJSON VARCHAR(MAX), PositionSerialNo INT )

	INSERT INTO #TMPPlayerList(GamePlayerPositionId, PlayerId,UserId, UserFullName,DisplayName, UserProfileImage,PositionId,PositionName
			,GraduationYear,PositionPriority,PositionColor,ShortName,JerseyNumber,PositionSerialNo)
		SELECT
			GRPP.GamePlayerPositionId
			,GRP.PlayerId
			,OP.UserId
			,ISNULL((UI.FirstName +' '+ UI.LastName),UI.FirstName) AS UserFullName
			, (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			--,ISNULL(UP.UserProfileImage,'') AS UserProfileImage
			,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
			,ISNULL(P.PositionId,0) AS PositionId
			,ISNULL(P.PositionName,'') AS PositionName
			,UP.HighSchoolGraduation AS GraduationYear
			,ISNULL(GRPP.[PositionPriority],0) AS PositionPriority
			,ISNULL(GRPP.[PositionColor],0) AS PositionColor
			,ISNULL(P.ShortName,'') AS ShortName
			,(RIGHT('  '+ISNULL((CASE WHEN ISNULL(OSTR.JerseyNumber,'') <> '' THEN  OSTR.JerseyNumber ELSE VPJ.JerseyNumber END),''),2)) AS JerseyNumber
			,ISNULL(GRPP.PositionSerialNo,0)
		FROM 
			[dbo].[GameRosterPlayerPosition] GRPP WITH(NOLOCK)
		INNER JOIN 
			[dbo].[GameRosterPlayer] GRP WITH(NOLOCK) ON GRPP.GameRosterPlayerId = GRP.GameRosterPlayerId
		INNER JOIN
			[dbo].[GameRoster] GR WITH (NOLOCK) ON GRP.GameRosterId = GR.GameRosterId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.PlayerId  = GRP.PlayerId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
			ON OSTR.PlayerId = GRP.PlayerId 
			AND OSTR.SeasonTeamId = GR.SeasonTeamId
			AND OSTR.DeletedDate IS NULL
		LEFT JOIN
			VWPlayerJersey VPJ
			ON GRP.PlayerId = VPJ.PlayerId
		INNER JOIN
			[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
		INNER JOIN 
			[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
		LEFT JOIN
			[dbo].[Position] P WITH(NOLOCK) 
			ON P.PositionId = GRPP.PositionId
			AND P.DeletedDate IS NULL
		WHERE 
			GR.GameRosterId = (CASE WHEN ISNULL(@GameRosterId,0)=0 THEN GR.GameRosterId ELSE @GameRosterId END)
			AND GRP.GameRosterPlayerId = (CASE WHEN ISNULL(@GameRosterPlayerId,0)=0 THEN GRP.GameRosterPlayerId ELSE @GameRosterPlayerId END)
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND UP.DeletedDate IS NULL
			AND GR.DeletedDate IS NULL
			AND GRP.DeletedDate IS NULL
			AND GRPP.DeletedDate Is NULL
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		ORDER BY GRPP.PositionId,GRPP.PositionPriority	
		
		
	--Update DominantJSON	
	UPDATE 
		T
	SET 
		DominantJSON = '['+ISNULL(CSV.DominantJSON,'') + ']'
	FROM #TMPPlayerList T
	LEFT JOIN 
		(
		
		SELECT 
			P.UserId
			,DominantJSON = 
			STUFF((SELECT ', ' + '{"DominantPlaceId":' + '"' + CAST(ISNULL(SDP_B.DominantPlaceId,0) AS VARCHAR(4)) 
							   +'",' + '"DominantType":' + '"' + ISNULL(PDS_B.DominantType,'') 
							   +'",' + '"ShortName":' + '"' + SDP_B.ShortName 
							   + '",' + + '"DominantPlaceName":' + '"' + SDP_B.DominantPlaceName +  '"}'
				   FROM 
						[dbo].[SportsDominantPlace] SDP_B WITH(NOLOCK)
					LEFT JOIN 
						[dbo].[PlayerDominantSide] PDS_B  WITH(NOLOCK) 
						ON PDS_B.[DominantPlaceId] = SDP_B.[DominantPlaceId]
						AND PDS_B.UserId= P.UserId
						AND PDS_B.DeletedDate IS NULL
					INNER JOIN 
						#TMPPlayerList P_A ON P_A.UserId = PDS_B.UserId
					WHERE SDP_B.SportsId = @SportsId					
					AND SDP_B.DeletedDate IS NULL
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			#TMPPlayerList P 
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
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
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
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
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



