
/* THIS FUNCTION IS USED TO GET Organization Season
@Created By: Manoj Kumar Shrestha
Created Date: 12-APR-2015 

Test: 


EXEC [dbo].[sp.OrgSeason.Get]
	@SeasonId = 0
	,@OrganizationId = 0
	,@SeasonStartDay = ''
	,@SeasonEndDay = ''
	,@SeasonState  = 'CURRENT' 
	,@IsActive = 1
	,@RequestingUserId = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowDeleted = 0
	,@ShowAll = 1



*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/
/*
Created by:      Prashant
Created Date:    4/13/2015
Desc:            To Get Data From [dbo].[OrgSeason] 
Test: 

*/


ALTER PROCEDURE [dbo].[sp.OrgSeason.Get]
(
	@SeasonId INT = 0
	,@OrganizationId INT = 0
	,@SeasonStartDate DATE = NULL
	,@SeasonEndDate	DATE = NULL
	,@SeasonState VARCHAR(10) = 'CURRENT' 	-- 'PAST', 'CURRENT', 'FUTURE'
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[SeasonId]))  AS RowNumber
	,O.SeasonId
	FROM
	[dbo].[OrgSeason] O WITH(NOLOCK)
	WHERE 
		(ISNULL(@SeasonId,0) = 0 OR O.SeasonId = @SeasonId)
		AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
		AND (ISNULL(@SeasonStartDate,'') = '' OR O.SeasonStartDate = @SeasonStartDate)
		AND (ISNULL(@SeasonEndDate,'') = '' OR O.SeasonEndDate = @SeasonEndDate)
		AND (ISNULL(@SeasonState,0) = 0 OR O.SeasonState = @SeasonState)
		AND (O.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	SELECT
		RowNumber
		,ISNULL(O.[SeasonId],0) AS SeasonId
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		,ISNULL(O.[SeasonName],'') AS SeasonName
		,O.[SeasonStartDate] AS SeasonStartDate
		,O.[SeasonEndDate] AS SeasonEndDate
		,O.[RegisterStartDate] AS RegisterStartDate
		,O.[RegisterEndDate] AS RegisterEndDate
		,ISNULL(O.[SeasonState],0) AS SeasonState
		,ISNULL(O.SeasonColor,'') AS SeasonColor
		,ISNULL(O.[IsActive],1) AS IsActive
	INTO #TBL_OrgSeason
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrgSeason] O  WITH(NOLOCK) 
		ON O.SeasonId = T.SeasonId

	SELECT * FROM #TBL_OrgSeason
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgSeason

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_OrgSeason;
END




