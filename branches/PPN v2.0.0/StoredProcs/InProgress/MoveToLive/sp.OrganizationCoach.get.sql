/*THIS PROCEDURE IS USED TO GET Organization coach List
@Created By: Manoj Kumar Shrestha
Created Date: 11-Mar-20015
Test: 
EXEC [dbo].[sp.OrganizationCoach.get]
	@OrganizationId		 = 2
	, @RootURL  = ''
	, @RequestingUserId = NULL
	, @PageNumber 		= 1
	, @PageSize 		= 20
	, @ShowDeleted 		= 0
	, @ShowAll 			= 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrganizationCoach.get]
(
	@OrganizationId		INT = NULL
	,@SeasonId 			INT = 0
	, @RootURL VARCHAR(200) = ''
	, @RequestingUserId INT = NULL
	, @PageNumber 		INT = 1
	, @PageSize 		INT = 20
	, @ShowDeleted 		SMALLINT = 0
	, @ShowAll 			INT = 1
	, @MsgType	VARCHAR(10) =	NULL OUTPUT
	, @MsgText	VARCHAR(100) =	NULL OUTPUT
) 
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	WITH TMP_TBL AS
	(
		SELECT (ROW_NUMBER() OVER (ORDER BY U.FullName) ) AS RowNumber
			, CoachId
		FROM [dbo].[OrganizationCoach] as O WITH(NOLOCK)
		INNER JOIN [dbo].[VW_UserProfile] as U WITH(NOLOCK)
			ON O.UserId = U.UserId
		WHERE 
			(O.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
			AND (O.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
		SELECT
			T.RowNumber
			, O.OrganizationId
			, O.OrganizationName
			, CAST((CASE WHEN U.UserId = O.UserId THEN 1 ELSE 0 END) AS BIT) AS IsOrganizationOwner
			, OC.CoachId
			, U.UserId
			, (U.FullName) CoachName
			, CASE WHEN UP.[UserProfileImage] IS NOT NULL THEN @RootURL+UP.[UserProfileImage] ELSE '' END AS UserProfileImage
			
		INTO #TmpOrgCoach	
		FROM TMP_TBL T
		INNER JOIN [dbo].[OrganizationCoach] as OC WITH(NOLOCK)
			ON T.CoachId = OC.CoachId
		INNER JOIN [dbo].[VW_UserProfile] as U WITH(NOLOCK)
			ON OC.UserId = U.UserId
		INNER JOIN [dbo].[UserProfile] as UP WITH(NOLOCK)
			ON U.UserId = UP.UserId
		INNER JOIN [dbo].[OrganizationInfo] as O WITH(NOLOCK)
			ON OC.OrganizationId = O.OrganizationId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		WHERE 
			OC.DeletedDate IS NULL
			AND CS.LookupName = 'activeUserstatus'
			--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
			AND UP.DeletedDate IS NULL
			AND O.DeletedDate IS NULL ;
		
	SELECT * FROM #TmpOrgCoach
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber;

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TmpOrgCoach;

	SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;
		
	DROP TABLE #TmpOrgCoach;
		


END;  -- END OF PROCEDURE



