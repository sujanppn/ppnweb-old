/* THIS PROCEDURE IS USED TO FETCH THE PLAYER LIST CURRENTLY TIE UP WITH THE ORGANIZATION
@Created By: Manoj Kumar Shrestha
Created Date: 24-APR-20015 

Test: 
EXEC [dbo].[sp.SeasonTeamAvailablePlayer]
	@OrganizationId = 0
	,@SeasonTeamId = 136
	,@PlayerId  = 0
	,@ShowAll = 1
	,@PageNumber = 1
	
@Updated By : Manoj Kumar Shrestha		
Updated Date : 10-May-2015
Changed Remarks : Age level wise available player selection

Changed Remarks : Only Approved Season Is shown with Player

Updated By: Manoj Kumar Shrestha
Change Log Date: 12-Mar-2019
Desc : IF CutoffMonth, CutoffDay is available, Player age is calculated using these two parameter

Updated By: Manoj Kumar Shrestha
Change Log Date: 07-Jun-2019
Desc : IF CutoffDate is available, Check Player DOB for the team eligibility
*/
ALTER PROCEDURE [dbo].[sp.SeasonTeamAvailablePlayer]
(
	@PlayerId			INT = 0
	,@SportsId			INT = 0
	,@OrganizationId	INT = 0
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

	DECLARE @UptoAge INT, @CutoffDate DATE ;
	DECLARE @SeasonYear INT, @SeasonId INT, @AllowPlayerInMultipleTeam BIT;
	DECLARE @CurrentDate Datetime = GETUTCDATE();
	
	-- SELECTING AGE LEVEL OF SEASON TEAM and SeasonYear with SeasonId 
	IF ISNULL(@SeasonTeamId,0) > 0 
		BEGIN
			SELECT @UptoAge = A.UptoAge, @SeasonYear = Year(O.SeasonStartDate), @SeasonId = OS.SeasonId 
				,@CutoffDate = OS.CutoffDate
			FROM 
				[dbo].[OrgSeasonTeam] OS WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrgSeason] O WITH (NOLOCK)
				ON OS.SeasonId = O.SeasonId
			LEFT JOIN
				[dbo].[PlayingCategory] PC WITH (NOLOCK)
				ON OS.PlayingCategoryId = PC.PlayingCategoryId
			LEFT JOIN
				[dbo].[AgeGroup] A WITH (NOLOCK)
				ON PC.AgeGroupId = A.GroupId
			WHERE 
				SeasonTeamId = @SeasonTeamId;
				
			IF @UptoAge IS NULL
				SET @UptoAge = 100;
				
			
			
			
		END;
	ELSE
		BEGIN
			SET @UptoAge = 100;
		END;
		
	--===================
	-- checking if organizaiton allow to Player in multiple team of season or not
	SELECT @AllowPlayerInMultipleTeam = ISNULL(AllowPlayerInMultipleTeam,0)
	FROM
		[dbo].[OrganizationInfo] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId

	--CHECKING FOR THE PLAYER EXISTANCE
	IF (ISNULL(@PlayerId,0) <> 0 ) AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] OP	WITH (NOLOCK) 
													INNER JOIN
														VWTerminatedUser VTU
														ON OP.OrganizationId = VTU.OrganizationId
														AND OP.UserId = VTU.UserId
													WHERE OP.PlayerId = @PlayerId 
													AND VTU.OrgUserStatusId IS NULL
													AND OP.DeletedDate IS NULL)
		BEGIN
			
			RETURN;		
		END;

	-- CHECKING FOR THE SEASON TEAM EXISTANCE
	IF(@SeasonTeamId <> 0) AND NOT EXISTS(SELECT 1 FROM [dbo].[OrgSeasonTeam] WITH(NOLOCK) WHERE DeletedDate IS NULL AND SeasonTeamId = @SeasonTeamId)
		BEGIN
			RETURN;
		END;

	IF(@SeasonTeamId <> 0) AND EXISTS(SELECT 1 FROM [dbo].[OrgSeasonTeam] WITH(NOLOCK) WHERE DeletedDate IS NULL AND SeasonTeamId = @SeasonTeamId)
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

		
	
	-- Populate team roster.
CREATE TABLE #TMPPlayerList(RowNumber INT IDENTITY(1,1) ,PlayerId INT,UserId INT,  UserFullName VARCHAR(200), DisplayName VARCHAR(100)
								, RosterPosition VARCHAR(MAX),UserProfileImage VARCHAR(MAX),LastPosition VARCHAR(100)
								,LastSeasonTeamId INT ,LastSeasonTeamName VARCHAR(100),PlayerPosition VARCHAR(MaX)
								,PlayerHitterType VARCHAR(MAX), JerseyNumber VARCHAR(3), GraduationYear VARCHAR(4)
								,DominantJSON VARCHAR(MAX),DOB VARCHAR(30), PlayerAge INT, AvailableState VARCHAR(40)
								)

	/*print 'check'+ cast(@OrganizationId as varchar(10))+' ' +cast(@SeasonId  as varchar(10))+' '+cast(@SeasonTeamId as varchar(10)) +' '+cast( @SportsId as varchar(10)) 
	+ ' '+ cast(@UptoAge as varchar(10))*/
	--INSERTING INTO TEMPORARY TABLE
	IF @AllowPlayerInMultipleTeam = 1 
	BEGIN
		-- Player born later than Cutoffdate is eligible
		IF @CutOffDate IS NOT NULL 
		BEGIN
			INSERT INTO #TMPPlayerList(PlayerId,UserId, UserFullName, DisplayName, UserProfileImage,GraduationYear
			, DOB, PlayerAge, AvailableState)
			SELECT
				OP.PlayerId
				,OP.UserId
				,UI.FullName AS UserFullName
				, (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
				,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
				,(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear
				, FORMAT ( UI.BirthDate, 'd', 'en-US' ) AS DOB
				,[dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId) AS PlayerAge
				, ISNULL(A.AvailState,'Available') AS AvailableState
				
			FROM 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON OI.OrganizationId = OP.OrganizationId
			INNER JOIN	
				[dbo].[SeasonPlayer] SP WITH (NOLOCK)
				ON OP.PlayerId = SP.PlayerId
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
			INNER JOIN 
				[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
			LEFT JOIN
				[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
				ON UP.UserId = UN.UserId
				AND FromDate <= @CurrentDate 
				AND ToDate > @CurrentDate
			LEFT JOIN	
				[dbo].[AvailableState] A WITH (NOLOCK) 
				ON UN.AvailableId = A.AvailableId
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				 (OP.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
				AND SP.SeasonId = @SeasonId
				AND SP.IsActive = 1
				AND (OP.PlayerId = @PlayerId OR ISNULL(@PlayerId,0) = 0)
				AND OP.DeletedDate IS NULL
				AND SP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
				AND UP.DeletedDate IS NULL
				AND UI.BirthDate >= @CutOffDate
		END;
		ELSE -- check the age lower than team age
		BEGIN
			INSERT INTO #TMPPlayerList(PlayerId,UserId, UserFullName, DisplayName, UserProfileImage,GraduationYear
			, DOB, PlayerAge, AvailableState)
			SELECT
				OP.PlayerId
				,OP.UserId
				,UI.FullName AS UserFullName
				, (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
				,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
				,(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear
				, FORMAT ( UI.BirthDate, 'd', 'en-US' ) AS DOB
				,[dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId) AS PlayerAge
				, ISNULL(A.AvailState,'Available') AS AvailableState
				
			FROM 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON OI.OrganizationId = OP.OrganizationId
			INNER JOIN	
				[dbo].[SeasonPlayer] SP WITH (NOLOCK)
				ON OP.PlayerId = SP.PlayerId
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
			INNER JOIN 
				[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
			LEFT JOIN
				[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
				ON UP.UserId = UN.UserId
				AND FromDate <= @CurrentDate 
				AND ToDate > @CurrentDate
			LEFT JOIN	
				[dbo].[AvailableState] A WITH (NOLOCK) 
				ON UN.AvailableId = A.AvailableId
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				 (OP.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
				AND SP.SeasonId = @SeasonId
				AND SP.IsActive = 1
				AND (OP.PlayerId = @PlayerId OR ISNULL(@PlayerId,0) = 0)
				AND OP.DeletedDate IS NULL
				AND SP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
				AND UP.DeletedDate IS NULL
				AND [dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId)  <= @UptoAge
		END;
				
	END;
	ELSE
	BEGIN
		-- Player born later than Cutoffdate is eligible
		IF @CutOffDate IS NOT NULL 
		BEGIN
			INSERT INTO #TMPPlayerList(PlayerId,UserId, UserFullName, DisplayName, UserProfileImage,GraduationYear
				,DOB, PlayerAge, AvailableState)
			SELECT
				OP.PlayerId
				,OP.UserId
				, UI.FullName AS UserFullName
				, (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
				,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
				,(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear
				, FORMAT ( UI.BirthDate, 'd', 'en-US' ) AS DOB
				,[dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId)  AS PlayerAge
				, ISNULL(A.AvailState,'Available') AS AvailableState
				
			FROM 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON OI.OrganizationId = OP.OrganizationId
			INNER JOIN	
				[dbo].[SeasonPlayer] SP WITH (NOLOCK)
				ON OP.PlayerId = SP.PlayerId
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
			INNER JOIN 
				[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
			LEFT JOIN
				[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
				ON UP.UserId = UN.UserId
				AND FromDate <= @CurrentDate 
				AND ToDate > @CurrentDate
			LEFT JOIN	
				[dbo].[AvailableState] A WITH (NOLOCK) 
				ON UN.AvailableId = A.AvailableId
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				 (OP.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
				AND SP.SeasonId = @SeasonId
				AND SP.IsActive = 1
				AND (OP.PlayerId = @PlayerId OR ISNULL(@PlayerId,0) = 0)
				AND OP.DeletedDate IS NULL
				AND SP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
				AND UP.DeletedDate IS NULL
				AND UI.BirthDate >= @CutoffDate;
		END;
		ELSE -- check the age lower than team age
		BEGIN
			INSERT INTO #TMPPlayerList(PlayerId,UserId, UserFullName, DisplayName, UserProfileImage,GraduationYear
				,DOB, PlayerAge, AvailableState)
			SELECT
				OP.PlayerId
				,OP.UserId
				, UI.FullName AS UserFullName
				, (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
				,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
				,(SELECT [dbo].[FN_UserGraduation](0,UI.UserId)) AS GraduationYear
				, FORMAT ( UI.BirthDate, 'd', 'en-US' ) AS DOB
				,[dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId)  AS PlayerAge
				, ISNULL(A.AvailState,'Available') AS AvailableState
				
			FROM 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
			INNER JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON OI.OrganizationId = OP.OrganizationId
			INNER JOIN	
				[dbo].[SeasonPlayer] SP WITH (NOLOCK)
				ON OP.PlayerId = SP.PlayerId
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
			INNER JOIN 
				[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
			LEFT JOIN
				[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
				ON UP.UserId = UN.UserId
				AND FromDate <= @CurrentDate 
				AND ToDate > @CurrentDate
			LEFT JOIN	
				[dbo].[AvailableState] A WITH (NOLOCK) 
				ON UN.AvailableId = A.AvailableId
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			--LEFT JOIN PlayingCategory PC
			--	[dbo].[PlayGroup] PG WITH(NOLOCK) ON PC.PlayingCategoryId = O.[PlayLevelId]
			WHERE 
				(OP.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
				AND SP.SeasonId = @SeasonId
				AND SP.IsActive = 1
				AND (OP.PlayerId = @PlayerId OR ISNULL(@PlayerId,0) = 0)
				AND OP.DeletedDate IS NULL
				AND SP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
				AND UP.DeletedDate IS NULL
				AND [dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId) <= @UptoAge;
		END;
	END;

			
	-- Update Last POsition
	UPDATE 
		#TMPPlayerList
	SET LastPosition = ''


	-- Update LastTeam Value
	UPDATE TPL
	SET 
		TPL.LastSeasonTeamId = ISNULL(LV.SeasonTeamId,0)
		,TPL.LastSeasonTeamName = ISNULL(LV.SeasonTeamName,'')
		,TPL.JerseyNumber = (CASE WHEN ISNULL(LV.JerseyNumber,'')= '' THEN ISNULL(PD.PreferredJerseyNumber,'') ELSE LV.JerseyNumber END)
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
						, LSTR.JerseyNumber AS JerSeyNumber
				FROM 
					[dbo].[OrgSeasonTeamRoster] LSTR WITH(NOLOCK) 
				INNER JOIN 
					[dbo].[OrgSeasonTeam] LOST WITH(NOLOCk) ON LSTR.SeasonTeamId = LOST.SeasonTeamId
				INNER JOIN 
					[dbo].[OrgSeason] LOS WITH(NOLOCK) ON LOS.SeasonId = LOST.SeasonId
				WHERE LSTR.PlayerId = TP.PlayerId
				--AND LOST.RosterStatus = 'A'
				AND LOST.DeletedDate IS NULL
				AND LOS.DeletedDate IS NULL
				AND LSTR.DeletedDate IS NULL
				ORDER BY LOS.[SeasonStartDate] DESC
			)AS LastValue
		) LV
			ON LV.PlayerId = TPL.PlayerId
		LEFT JOIN
			[dbo].[PlayerDraft] PD WITH (NOLOCK)
			ON PD.UserId = TPL.UserId
			AND PD.SportsId = @SportsId
			AND PD.DeletedDate IS NULL
			
	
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
		,DOB
		, PlayerAge
		, AvailableState
		,DominantJSON
		,UserId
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




