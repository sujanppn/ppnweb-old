/* THIS PROCEDURE IS USED TO FETCH THE COACH LIST CURRENTLY TIE UP WITH THE ORGANIZATION
  TO ASSIGN THEM IN GAMEROSTER BUT IF COACH IS ALREADY ASSIGNED FOR GAMEROSTER THEY SHOULD NOT BE IN LIST
@Created By: Manoj Kumar Shrestha
Created Date: 02-Sep-20015 

Test: 
EXEC [dbo].[sp.GameRosterCoachList.Get]
	@GameRosterId = 124
	,@CoachId = 1
	,@RootURL = 'http://localhost'
	,@PageNumber =1
	,@PageSize = 3
	,@ShowDeleted = 0
	,@ShowAll = 0
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.GameRosterCoachList.Get]
(
	@CoachUserId		INT = 0
	,@CoachId			INT = 0
	,@GameRosterId		BIGINT 
	,@SportsId			INT = 0
	,@FilterGameRoster	INT = 1
	,@OrganizationId	INT = 0
	,@RequestingUserId 	INT = NULL
	,@RootURL			VARCHAR(200) = ''
	,@PageNumber		INT = 1			-- which page number you want to show
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20		-- represents Number of records per Page
	,@ShowAll			INT = 0   -- 1 represents show all and '0' represents do not show all
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	DECLARE @SeasonTeamId  INT
	
	--==== CHECKING FOR VALID GameRosterId ============= find out OrganizationId and SeasonTeamId for valid one ========
	IF(@GameRosterId <> 0) AND
		EXIsTS(SELECT 1 FROM [dbo].[GameRoster] WITH(NOLOCK) WHERE DeletedDate IS NULL AND GameRosterId = @GameRosterId)
	BEGIN
		SELECT 
			@SeasonTeamId 	= GR.SeasonTeamId
			,@OrganizationId = O.OrganizationId
			,@SportsId = O.SportsId
		FROM 
			[dbo].[GameRoster] GR WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgSeasonTeam] O  WITH(NOLOCK) 
			ON GR.SeasonTeamId = O.SeasonTeamId
		WHERE 
			GR.GameRosterId = @GameRosterId
			AND O.DeletedDate IS NULL
			AND GR.DeletedDate IS NULL;
	END;
	
	

	CREATE TABLE #CoachDetails(RowNumber INT,CoachId INT,UserId INT, FullName VARCHAR(200), PhoneNumber VARCHAR(20), UserEmail VARCHAR(300), ReportToFullName VARCHAR(200),UserProfileImage VARCHAR(MAX))

	INSERT INTO #CoachDetails(RowNumber,CoachId,UserId, FullName,PhoneNumber,UserEmail,ReportToFullName,UserProfileImage)

	SELECT 
		(ROW_NUMBER() OVER (ORDER BY UI.FullName, O.OrganizationName)) AS RowNumber
		,OC.CoachId AS CoachId
		,OC.UserId aS UserId
		,(UI.FullName) AS FullName
		,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
		,UI.[UserEmail] AS UserEmail
		,(UI_R.FullName) AS ReportToFullName
		, (CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
	FROM 
		[dbo].[OrganizationCoach] OC WITH(NOLOCK)
	INNER JOIN 
		[dbo].[VW_UserProfile] UI WITH(NOLOCK) 
		ON OC.UserId = UI.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON OC.UserId = UP.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OC.OrganizationId = VUL.OrganizationId
		AND OC.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	LEFT JOIN 
		[dbo].[VW_UserProfile] UI_R WITH(NOLOCK) 
		ON OC.ReportTo = UI_R.UserId
	LEFT JOIN 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)	ON OC.OrganizationId = O.OrganizationId
	WHERE 
		(ISNULL(@CoachUserId,0) = 0 OR OC.UserId = @CoachUserId)
		AND (ISNULL(@CoachId,0) = 0 OR OC.CoachId = @CoachId)
		AND (ISNULL(@OrganizationId,0) = 0 OR OC.OrganizationId = @OrganizationId)
		AND (ISNULL(@SportsId,0) = 0 OR OC.SportsId = @SportsId)
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND (OC.DeletedDate IS NULL OR (@ShowDeleted = 1))
		AND UP.DeletedDate Is NULL
		AND O.DeletedDate Is NULL

	-- Filter By GameRoster
	IF(@GameRosterId <> 0 AND @FilterGameRoster = 1)
		BEGIN
			DELETE FROM #CoachDetails
			WHERE CoachId IN 
			(SELECT 
				CoachId
			FROM [dbo].[GameRosterCoach] 
			WHERE 
				GameRosterId = @GameRosterId
				AND DeletedDate Is NULL
			)
		END

	-- SELECTING TOTAL RECORD COUNT
	SELECT @TotalRecords = count(1) FROM #CoachDetails;
	
	/*IF((ISNULL(@CoachId,0) <> 0) AND (@TotalRecords = 1))
		BEGIN
			UPDATE CD
			SET CD.UserProfileImage = ISNULL(UP.UserProfileImage,'')
			FROM 
				#CoachDetails CD
			LEFT JOIN 
				 [dbo].[UserProfile] UP ON UP.[UserId] = CD.UserId
		
		END*/


	--PAGINATION AS PER GIVEN PARAMETER
	SELECT * FROM #CoachDetails
	WHERE (@ShowAll= 1 OR (RowNumber > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber < (@PageNumber * @PageSize)));
	
	
		
	SELECT @PageNumber PageNumber, @PageSize PageSize, @TotalRecords TotalRecords, 
		CAST(CEILING(CAST(@TotalRecords AS REAL)/@PageSize) AS INT) AS TotalPages;
	
	IF((ISNULL(@CoachId,0) <> 0) AND (@TotalRecords = 1))
		BEGIN
			SELECT
				CWS.[CoachSpecialityId]
				,CWS.[SpecialityId]
				,CS.[Speciality]
			FROM 
				[dbo].[CoachWiseSpeciality] CWS WITH(NOLOCK)
			INNER JOIN 
				[dbo].[CoachSpeciality] CS WITH(NOLOCK) ON CS.SpecialityId = CWS.SpecialityId
			WHERE 
				CWS.DeletedDate Is NULL
				AND CS.DeletedDate IS NULL
				AND CWS.CoachId = @CoachId
		END

		
	DROP TABLE  #CoachDetails;
		
END;





