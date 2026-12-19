/* THIS PROCEDURE IS USED TO FETCH THE PLAYER LIST CURRENTLY TIE UP WITH THE ORGANIZATION
@Created By: Prashant
Created Date: 3-10-2015 

Test: 
EXEC [dbo].[sp.OrgSeasonTeamRoster.Get]
	@SeasonTeamId = 107
	,@PlayerId  = 0
	,@ShowAll = 1
	,@PageNumber = 1
	
Updated By: Manoj Kumar Shrestha
Change Log Date: 12-Mar-2019
Desc : IF CutoffMonth, CutoffDay is available Player age is calculated using these two parameter
	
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

	DECLARE @SportsId INT,@CutoffMonth	INT,@CutOffDay INT;
	DECLARE @CurrentDate Datetime = GETUTCDATE();
	SELECT 
		@SportsId = OI.DefaultSportsId
		,@CutoffMonth = O.CutoffMonth, @CutOffDay = O.CutOffDay
	FROM 
		[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON O.OrganizationId = OI.OrganizationId	
	WHERE 
		O.SeasonTeamId = @SeasonTeamId
		AND O.DeletedDate IS NULL

	-- Populate team rooster.
	CREATE TABLE #TMPPlayerList
		(RowNumber INT IDENTITY(1,1),TeamRosterId INT ,PlayerId INT,UserId INT,  UserFullName VARCHAR(200)
		, DisplayName VARCHAR(100),GraduationYear VARCHAR(4), JerseyNumber VARCHAR(3),UserProfileImage VARCHAR(MAX)
		,PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX), AvailableState Varchar(40), DominantJSON VARCHAR(MAX)
		, Height VARCHAR(30),Weight VARCHAR(30), PlayerEmail VARCHAR(300),PlayerPhone VARCHAR(20), GPA NUMERIC(4,2)
		, SATScore NUMERIC(6,2)	,ACTScore NUMERIC(6,2), School VARCHAR(500), DOB VARCHAR(30), PlayerAge INT )

	INSERT INTO #TMPPlayerList
		(TeamRosterId, PlayerId,UserId, UserFullName, DisplayName,GraduationYear,JerseyNumber, UserProfileImage, AvailableState
		, Height, Weight, PlayerEmail, PlayerPhone, GPA, SATScore, ACTScore,School, DOB, PlayerAge)
		SELECT
			TR.TeamRosterId
			,OP.PlayerId
			,OP.UserId
			,(UI.FullName) AS UserFullName
			,  (select [dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			,UP.HighSchoolGraduation AS GraduationYear
			, TR.JerseyNumber
			,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
			, ISNULL(A.AvailState,'Available') AS AvailableState
			,(CASE WHEN (ISNULL(VLB1.MeasuredValue,UP.Height)%12) = 0 
			THEN CAST(CAST((ISNULL(VLB1.MeasuredValue,UP.Height)/12) AS INT) AS VARCHAR(20)) + ''' ' 
			ELSE CAST(CAST((ISNULL(VLB1.MeasuredValue,UP.Height)/12) AS INT) AS VARCHAR(20)) + ''' ' 
				+ CAST(CAST((ISNULL(VLB1.MeasuredValue,UP.Height)%12) AS INT) AS VARCHAR(20)) + '"' END) AS Height
			, (CAST(CAST(ISNULL(VLB.MeasuredValue,UP.Weight) AS INT) AS VARCHAR(10)) ) AS Weight
			, UI.UserEmail AS PlayerEmail
			, UP.PhoneNumber AS PlayerPhone
			, (SELECT TOP 1 GPA FROM [dbo].[AcademicInfo] WITH (NOLOCK)
				WHERE UserId = UI.UserId
				AND GraduationYear = (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
										WHERE UserId = UI.UserId AND DeletedDate IS NULL)) AS GPA
			, (SELECT TOP 1 SATScore FROM [dbo].[AcademicInfo] WITH (NOLOCK)
				WHERE UserId = UI.UserId
				AND GraduationYear = (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
										WHERE UserId = UI.UserId AND DeletedDate IS NULL)) AS SATScore
			, (SELECT TOP 1 ACTScore FROM [dbo].[AcademicInfo] WITH (NOLOCK)
				WHERE UserId = UI.UserId
				AND GraduationYear = (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
										WHERE UserId = UI.UserId AND DeletedDate IS NULL)) AS ACTScore
			, (SELECT TOP 1 SchoolName FROM [dbo].[AcademicInfo] WITH (NOLOCK)
				WHERE UserId = UI.UserId
				AND GraduationYear = (SELECT MAX(GraduationYear) FROM [dbo].[AcademicInfo] WITH (NOLOCK)
										WHERE UserId = UI.UserId AND DeletedDate IS NULL)) AS School
			, FORMAT ( UI.BirthDate, 'd', 'en-US' ) AS DOB
			,(CASE WHEN @CutoffMonth IS NOT NULL AND @CutoffDay IS NOT NULL
					THEN [dbo].[Fn.UserCutoffAge] (OP.UserId,@CutoffMonth,@CutoffDay)
					ELSE [dbo].[Fn.UserAge](OP.UserId, OI.DefaultSportsId) END) AS PlayerAge
		FROM 
			[dbo].[OrgSeasonTeamRoster] TR WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH(NOLOCK) ON TR.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OI.OrganizationId = OP.OrganizationId
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON TR.SeasonteamId = ST.SeasonTeamId
		INNER JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON ST.SeasonId = SP.SeasonId
			AND TR.PlayerId = SP.PlayerId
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
		LEFT JOIN
			VWUserLatestBioMeasurement VLB
			ON VLB.UserId = UI.UserId
			AND VLB.BioCategory = 'weight'
		LEFT JOIN
			VWUserLatestBioMeasurement VLB1
			ON VLB1.UserId = UI.UserId
			AND VLB1.BioCategory = 'height'
		LEFT JOIN
			[dbo].[MeasurementUnit] MU WITH (NOLOCK)
			ON UP.WeightUnitId = MU.MeasurementId
		LEFT JOIN
			[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
			ON UP.UserId = UN.UserId
			AND FromDate <= @CurrentDate
			AND ToDate > @CurrentDate
		LEFT JOIN	
			[dbo].[AvailableState] A WITH (NOLOCK) 
			ON UN.AvailableId = A.AvailableId
		WHERE 
			TR.SeasonTeamId = @SeasonTeamId
			AND SP.IsActive = 1
			AND SP.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UP.DeletedDate IS NULL
			AND TR.DeletedDate Is NULL
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
	
	--Update PlayerPOsition
	UPDATE 
		T
	SET 
		PlayerPosition = ISNULL(CSV.PositionName,'')
	FROM #TMPPlayerList T
	LEFT JOIN 
		(
		
		SELECT 
			PP_A.TeamRosterId
			,PositionName = 
			STUFF((SELECT ', ' + P.ShortName
				   FROM 
						[dbo].[OrgSeasonTeamRosterPlayerPosition] PP_B WITH(NOLOCK)
					INNER JOIN 
						[dbo].[Position] P WITH(NOLOCK) 
						ON PP_B.PositionId = P.PositionId
					WHERE PP_B.TeamRosterId= PP_A.TeamRosterId
					--AND PP_B.SportsId = @SportsId
					AND PP_B.DeletedDate IS NULL
					AND P.DeletedDate IS NULL
				  FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			[dbo].[OrgSeasonTeamRosterPlayerPosition] PP_A WITH(NOLOCK)
		WHERE PP_A.DeletedDate Is NULL
		GROUP BY PP_A.TeamRosterId
		) CSV
	ON T.TeamRosterId = CSV.TeamRosterId

	/*UPDATE 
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
				  FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
		FROM 
			[dbo].[PlayerPosition] PP_A WITH(NOLOCK)
		WHERE PP_A.DeletedDate Is NULL
		GROUP BY PP_A.UserId
		) CSV
	ON T.UserId = CSV.UserId*/

	-- Update Player Hitter Type

	IF EXISTS (SELECT 1 FROM [dbo].[SportsType] WITH (NOLOCK)
					WHERE SportsId = @SportsId
					AND DefSportsId in( 'baseball', 'softball')
					AND DeletedDate IS NULL)
	BEGIN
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
					  FOR XML PATH('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
			FROM 
				[dbo].[PlayerHitterType] PH_A WITH(NOLOCK)
			WHERE PH_A.DeletedDate Is NULL
			GROUP BY PH_A.UserId
			) CSV
		ON T.UserId = CSV.UserId
	END;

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
			STUFF((SELECT DISTINCT ', ' + '{"DominantPlaceId":' + '"' + CAST(ISNULL(PDS_B.DominantPlaceId,0) AS VARCHAR(4)) 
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
		,DominantJSON
		, Height, Weight, PlayerEmail, PlayerPhone, GPA, SATScore, ACTScore, School, DOB, PlayerAge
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



