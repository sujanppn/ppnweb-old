
/* THIS PROCEDURE IS USED TO FETCH THE COACH LIST CURRENTLY TIE UP WITH THE ORGANIZATION
@Created By: Manoj Kumar Shrestha
Created Date: 04-Feb-2015 

Test: 
EXEC [dbo].[sp.OrgCoach.Get]
	@CoachId = 77
	,@RootURL = 'http://localhost'
	,@SeasonTeamId = 135
	,@PageNumber =1
	,@PageSize = 20
	,@ShowDeleted = 0
	,@ShowAll = 0
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.OrgCoach.Get]
(
	@CoachUserId		INT = 0
	,@CoachId			INT = 0
	,@SportsId			INT = 0
	,@SeasonTeamId		INT = 0
	,@FilterSeasonTeam	INT = 0
	,@OrganizationId	INT = 0
	,@SeasonId 			INT = 0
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
				AND O.RosterStatus ='A'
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


	CREATE TABLE #CoachDetails(RowNumber INT,CoachId INT,UserId INT, FullName VARCHAR(200), PhoneNumber VARCHAR(20), UserEmail VARCHAR(300), ReportToFullName VARCHAR(200),UserProfileImage VARCHAR(MAX))

	INSERT INTO #CoachDetails(RowNumber,CoachId,UserId, FullName,PhoneNumber,UserEmail,ReportToFullName,UserProfileImage)

	SELECT 
		(ROW_NUMBER() OVER (ORDER BY UI.FullName)) AS RowNumber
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
		[dbo].[VW_UserProfile] UI WITH(NOLOCK) ON OC.UserId = UI.UserId
	INNER JOIN 
		[dbo].[UserProfile] UP WITH(NOLOCK) ON OC.UserId = UP.UserId
	LEFT  JOIN
		VWOrgUserLatestStatus VUL
		ON OC.OrganizationId = VUL.OrganizationId
		AND OC.UserId = VUL.UserId
	LEFT JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	LEFT JOIN 
		[dbo].[VW_UserProfile] UI_R WITH(NOLOCK) 
		ON OC.ReportTo = UI_R.UserId
	LEFT JOIN 
		[dbo].[OrganizationInfo] O WITH(NOLOCK)	ON OC.OrganizationId = O.OrganizationId
		AND O.DeletedDate Is NULL
	WHERE 
		(ISNULL(@CoachUserId,0) = 0 OR OC.UserId = @CoachUserId)
		AND (ISNULL(@CoachId,0) = 0 OR OC.CoachId = @CoachId)
		AND OC.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OC.OrganizationId ELSE @OrganizationId END)
		--AND (ISNULL(@SportsId,0) = 0 OR OC.SportsId = @SportsId)
		AND ISNULL(CS.LookupName,'') <> 'releasedUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND (OC.DeletedDate IS NULL OR (@ShowDeleted = 1))
		AND UP.DeletedDate Is NULL

	
		

	-- Filter By SeasonTEam
	IF(@SeasonTeamId <> 0 AND @FilterSeasonTeam = 1)
		BEGIN
			DELETE FROM #CoachDetails
			WHERE CoachId IN 
			(SELECT 
				CoachId
			FROM [dbo].[SeasonTeamCoach] 
			WHERE 
				DeletedDate Is NULL
				AND SeasonTeamId = @SeasonTeamId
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





