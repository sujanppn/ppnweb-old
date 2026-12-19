


/* THIS PROCEDURE IS USED TO FETCH THE PLAYER LIST CURRENTLY TIE UP WITH THE Game 'GameRosterPlayer'
@Created By: Manoj Kumar Shrestha
Created Date: 18-Aug-2015

Test: 
EXEC [dbo].[sp.GameRosterPlayer.Get]
	@GameRosterId = 2292
	,@PlayerId  = 320
	,@ShowAll = 1
	,@PageNumber = 1
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.GameRosterPlayer.Get]
(
	@GameRosterPlayerId		INT = 0
	,@PlayerId			INT = 0
	,@GameRosterId	BIGINT = 0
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
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON O.SeasonTeamId = GR.SeasonTeamId
	WHERE 
		GR.GameRosterId = @GameRosterId
		AND O.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL;

	-- Populate team rooster.
	CREATE TABLE #TMPPlayerList
		(RowNumber INT IDENTITY(1,1),GameRosterPlayerId INT, PlayerId INT,UserId INT,  UserFullName VARCHAR(200)
		, DisplayName VARCHAR(100),GraduationYear VARCHAR(4), JerseyNumber VARCHAR(3),UserProfileImage VARCHAR(MAX)
		,PlayerPosition VARCHAR(MaX),PlayerHitterType VARCHAR(MAX), AvailableState Varchar(40), Height VARCHAR(30)
		,Weight VARCHAR(30), PlayerEmail VARCHAR(300),PlayerPhone VARCHAR(20), GPA NUMERIC(4,2), SATScore NUMERIC(6,2)
		,ACTScore NUMERIC(6,2))

	INSERT INTO #TMPPlayerList
		(GameRosterPlayerId, PlayerId,UserId, UserFullName, DisplayName,GraduationYear,JerseyNumber, UserProfileImage, AvailableState
		, Height, Weight, PlayerEmail, PlayerPhone, GPA, SATScore, ACTScore)
		SELECT
			GR.GameRosterPlayerId
			,OP.PlayerId
			,OP.UserId
			,ISNULL((UI.FirstName +' '+ UI.LastName), UI.FirstName) AS UserFullName
			,([dbo].[fn_UserDisplayName] (UI.UserId)) AS DisplayName
			,([dbo].[FN_UserGraduation] (0,UI.UserId)) AS GraduationYear
			, GR.JerseyNumber
			,CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
			, ISNULL(A.AvailState,'Available') AS AvailableState
			,(CASE WHEN (UP.Height%12) = 0 THEN CAST((UP.Height/12) AS VARCHAR(20)) + ' ft ' ELSE CAST((UP.Height/12) AS VARCHAR(20)) + ' ft ' + CAST((UP.Height%12) AS VARCHAR(20)) + ' In' END) AS Height
			, (CAST(CAST(UP.Weight AS INT) AS VARCHAR(10)) + ' ' + MU.ShortName) AS Weight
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
		FROM 
			[dbo].[GameRosterPlayer] GR WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH(NOLOCK) ON GR.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[UserInfo] UI WITH(NOLOCK) ON UI.UserId = OP.UserId
		INNER JOIN 
			[dbo].[UserProfile] UP WITH(NOLOCK) ON UP.UserId = OP.UserId
		LEFT JOIN
			[dbo].[MeasurementUnit] MU WITH (NOLOCK)
			ON UP.WeightUnitId = MU.MeasurementId
		LEFT JOIN
			[dbo].[UserUnavailableNote] UN WITH (NOLOCK)
			ON UP.UserId = UN.UserId
			AND @CurrentDate BETWEEN FromDate AND ToDate
		LEFT JOIN	
			[dbo].[AvailableState] A WITH (NOLOCK) 
			ON UN.AvailableId = A.AvailableId
		WHERE
			GR.GameRosterId = @GameRosterId
			AND OP.PlayerId = (CASE WHEN ISNULL(@PlayerId,0) = 0 THEN OP.PlayerId ELSE @PlayerId END)
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND UP.DeletedDate IS NULL
			aND GR.DeletedDate Is NULL
			AND ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
	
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
		,GameRosterPlayerId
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
		,Height
		,Weight
		,PlayerEmail
		,PlayerPhone
		,GPA
		,SATScore
		,ACTScore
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



