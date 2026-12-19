
/* THIS PROCEDURE IS USED TO FETCH THE PLAYER LIST CURRENTLY TIE UP WITH THE ORGANIZATION SEASON
@Created By: Manoj Kumar Shrestha
Created Date: 05-Feb-20015 

Test: 
EXEC [dbo].[sp.OrgSeasonTeamPlayer.Get]
	@OrganizationId = 0
	,@SeasonTeamId = 2076
	,@PlayerId  = 0
	,@ShowAll = 1
	,@PageNumber = 1
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.OrgSeasonTeamPlayer.Get]
(
	@PlayerUserId		INT = 0
	,@PlayerId			INT = 0
	,@SportsId			INT = 0
	,@OrganizationId	INT = 0
	,@PlayLevelId		INT = 0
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


	--CHECKING FOR THE PLAYER EXISTANCE
	IF (ISNULL(@PlayerId,0) <> 0 ) AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] OP	WITH (NOLOCK) 
													INNER  JOIN
														VWOrgUserLatestStatus VUL
														ON OP.OrganizationId = VUL.OrganizationId
														AND OP.UserId = VUL.UserId
													INNER JOIN 
														ContractStatus CS WITH (NOLOCK) 
														ON VUL.UserStatusId = CS.StatusId 
														AND CS.DeletedDate IS NULL
													WHERE OP.PlayerId = @PlayerId 
													AND CS.LookupName = 'activeUserstatus'
													--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND OP.DeletedDate IS NULL)
		BEGIN
			RETURN;		
		END;

	-- CHECKING FOR THE SEASON TEAM EXISTANCE
	IF(@SeasonTeamId <> 0) AND NOT EXISTS(SELECT 1 FROM [dbo].[OrgSeasonTeam] WITH(NOLOCK) WHERE DeletedDate IS NULL AND SeasonTeamId = @SeasonTeamId)
		BEGIN
			RETURN;
		END;

	IF(@SeasonTeamId <> 0) AND EXIsTS(SELECT 1 FROM [dbo].[OrgSeasonTeam] WITH(NOLOCK) WHERE DeletedDate IS NULL AND SeasonTeamId = @SeasonTeamId)
		BEGIN

			SELECT 
				@OrganizationId = OS.OrganizationId
				,@SportsId = O.SportsId
			FROM 
				[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
			INNER JOIN [dbo].[OrgSeason] OS WITH(NOLOCK)
				ON O.SeasonId = OS.SeasonId
			WHERE 
				O.SeasonTeamId = @SeasonTeamId
				AND O.DeletedDate IS NULL
				AND OS.DeletedDate IS NULL;
			END
	ELSE IF(@SportsId = 0 AND EXISTS(SELECT 1 FROM [dbo].[OrganizationInfo] WITH(NOLOCK) WHERE DeletedDate Is NULL AND OrganizationId = @OrganizationId))
		BEGIN
			SELECT
				@SportsId = DefaultSportsId
			FROM [dbo].[OrganizationInfo]  WITH(NOLOCK)
			WHERE OrganizationId = @OrganizationId
		END


	
	-- Populate team rooster.
CREATE TABLE #TMPPlayerList(RowNumber INT IDENTITY(1,1) ,PlayerId INT,UserId INT,  UserFullName VARCHAR(200), DisplayName VARCHAR(100)
								, RosterPosition VARCHAR(MAX)
								,UserProfileImage VARCHAR(MAX),LastPosition VARCHAR(100),LastSeasonTeamId INT
								,LastSeasonTeamName VARCHAR(100),PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX)
								, JerseyNumber VARCHAR(3), GraduationYear VARCHAR(4),DominantJSON VARCHAR(MAX))

	--INSERT INTO #TMPPlayerList(PlayerId, UserId, UserFullName, UserName, UserProfileImage, OrganizationId, SportsId)
	INSERT INTO #TMPPlayerList(PlayerId,UserId, UserFullName, DisplayName, UserProfileImage,GraduationYear)
		SELECT
			OP.PlayerId
			,OP.UserId
			,(UI.FullName) AS UserFullName
			, (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			--,UI.UserName AS UserName
			--,ISNULL(UP.UserProfileImage,'') AS UserProfileImage
			,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
			,UP.HighSchoolGraduation AS GraduationYear
			--,ISNULL(PG.ShortName,'') AS PlayGroupShortName
			--,ISNULL(PG.GroupName,'') aS PlayGroupName
			--,@OrganizationId AS OrganizationId
			--,@SportsId AS SportsId
		FROM 
			[dbo].[OrgPlayer] OP WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON OP.OrganizationId = ST.OrganizationId
		INNER JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON OP.PlayerId = SP.PlayerId
			AND ST.SeasonId = SP.SeasonId
		INNER JOIN
			[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
			ON ST.SeasonTeamId = STR.SeasonTeamId
			AND OP.PlayerId = STR.PlayerId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
		INNER JOIN 
			[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS WITH (NOLOCK) 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		--LEFT JOIN PlayingCategory PC
		--	[dbo].[PlayGroup] PG WITH(NOLOCK) ON PC.PlayingCategoryId = O.[PlayLevelId]
		WHERE 
			 (OP.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
			AND (ST.SeasonTeamId = @SeasonTeamId OR ISNULL(@SeasonTeamId,0) = 0) 
			AND (OP.PlayerId = @PlayerId OR ISNULL(@PlayerId,0) = 0)
			AND SP.IsActive = 1
			AND SP.DeletedDate IS NULL
			--AND (OT.PlayLevelId = @PlayLevelId OR ISNULL(@PlayLevelId,0) = 0)
			AND STR.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UP.DeletedDate IS NULL
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate

			--AND PG.DeletedDate IS NULL



	-- Update Last POsition
	UPDATE 
		#TMPPlayerList
	SET LastPosition = ''



	-- Update LastTeam Value

	UPDATE TPL
	SET 
		TPL.LastSeasonTeamId = ISNULL(LV.SeasonTeamId,0)
		,TPL.LastSeasonTeamName = ISNULL(LV.SeasonTeamName,'')
		,TPL.JerseyNumber = LV.JerseyNumber
	FROM
		#TMPPlayerList TPL 
	LEFT JOIN 
		(
			SELECT 
				TP.PlayerId
				,LastValue.SeasonTeamId
				,LastValue.SeasonTeamName
				,LastValue.JerseyNumber
			FROM 
				#TMPPlayerList TP
			CROSS APPLY(
				SELECT
					TOP 1 
							ISNULL(LOST.[SeasonTeamId],0) AS SeasonTeamId
						,ISNULL(LOST.[SeasonTeamName],'') AS SeasonTeamName
						, ISNULL(LSTR.JerseyNumber,'') AS JerSeyNumber
				FROM 
					[dbo].[OrgSeasonTeamRoster] LSTR WITH(NOLOCK) 
				INNER JOIN 
					[dbo].[OrgSeasonTeam] LOST WITH(NOLOCk) ON LSTR.SeasonTeamId = LOST.SeasonTeamId
				INNER JOIN 
					[dbo].[OrgSeason] LOS WITH(NOLOCK) ON LOS.SeasonId = LOST.SeasonId
				WHERE LSTR.PlayerId = TP.PlayerId
				ORDER BY LOS.[SeasonStartDate] DESC
			)AS LastValue
		) LV
			ON LV.PlayerId = TPL.PlayerId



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
					--GROUP BY PP_B.PositionId
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			[dbo].[PlayerPosition] PP_A WITH(NOLOCK)
		WHERE PP_A.DeletedDate Is NULL
		GROUP BY PP_A.UserId
		) CSV
	ON T.UserId = CSV.UserId
	
	-- UPDATE ROSTER POSITION JSON
	UPDATE 
		T
	SET 
		RosterPosition =  '['+ ISNULL(CSV.PositionName,'') + ']' 
	FROM #TMPPlayerList T
	LEFT JOIN 
		(		
		SELECT 
			TP_A.PlayerId
			,PositionName = 
			STUFF((SELECT ', ' + '{"PositionId":' + '"' + CAST(PP_B.PositionId AS VARCHAR(4)) 
							   +'",' + '"PositionName":' + '"' + (SELECT PositionName FROM [dbo].[Position] WITH (NOLOCK) 
																	WHERE PositionId = PP_B.PositionId)
								+'",' + '"ShortName":' + '"' + (SELECT ShortName FROM [dbo].[Position] WITH (NOLOCK) 
																	WHERE PositionId = PP_B.PositionId) +  '"}'
					FROM 
						#TMPPlayerList TP						
					INNER JOIN 
						(SELECT * FROM [dbo].[OrgSeasonTeamRosterPlayerPosition] WITH(NOLOCK)
							WHERE PlayerId= TP_A.PlayerId
							AND TeamRosterId IN (SELECT TeamRosterId FROM [dbo].[OrgSeasonTeamRoster] WITH (NOLOCK)
													WHERE SeasonTeamId = @SeasonTeamId
													AND PlayerId = TP_A.PlayerId)
							AND DeletedDate IS NULL)  PP_B
						ON TP.PlayerId = PP_B.PlayerId			
				  FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			#TMPPlayerList TP_A			
		INNER JOIN 
			(SELECT * FROM [dbo].[OrgSeasonTeamRosterPlayerPosition] WITH(NOLOCK)
							WHERE TeamRosterId IN (SELECT TeamRosterId FROM [dbo].[OrgSeasonTeamRoster] WITH (NOLOCK)
													WHERE SeasonTeamId = @SeasonTeamId
													)
							AND DeletedDate IS NULL) PP_A 
			ON PP_A.PlayerId = TP_A.PlayerId
		
		GROUP BY TP_A.PlayerId
		) CSV
	ON T.PlayerId = CSV.PlayerId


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
			STUFF((SELECT ', ' + '{"DominantPlaceId":' + '"' + CAST(ISNULL(PDS_B.DominantPlaceId,0) AS VARCHAR(4)) 
							   +'",' + '"DominantType":' + '"' + ISNULL(PDS_B.DominantType,'') 
							   +'",' + '"ShortName":' + '"' + SDP_B.ShortName 
							   + '",' + + '"DominantPlaceName":' + '"' + SDP_B.DominantPlaceName +  '"}'
				   FROM 
						[dbo].[SportsDominantPlace] SDP_B WITH(NOLOCK)
					LEFT JOIN 
						[dbo].[PlayerDominantSide] PDS_B WITH(NOLOCK) 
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

	-- ORDER 3: PLAYER ROOSTER AS LIST
	-- Get Data from OrgPlayer


	DECLARE @TotalRecords INT;
	SELECT @TotalRecords  = COUNT(1) FROM #TMPPlayerList
	
	--PAGINATION AS PER GIVEN PARAMETER
	SELECT
		RowNumber 
		,PlayerId
		,UserFullName
		,DisplayName
		,UserProfileImage
		,LastPosition
		,LastSeasonTeamId
		,LastSeasonTeamName
		,PlayerPosition
		,PlayerHitterType
		,RosterPosition
		--,PlayGroupShortName 
		--,PlayGroupName
		, RIGHT('  '+ISNULL(JerseyNumber,''),2) AS JerseyNumber
		,GraduationYear
		,DominantJSON
	 FROM #TMPPlayerList
	WHERE (@ShowAll= 1 OR (RowNumber > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber <= (@PageNumber * @PageSize)))
	ORDER BY PlayerId;
	
	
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




