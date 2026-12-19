
/* To get lookup of FileCategory
Created by:      Manoj Kumar Shrestha
Created Date:    16-Jan-2019
Desc:            To Get Data From [dbo].[FileCategory] 
Test: 
EXEC [dbo].[sp.FileCategory.GetList]
	@OrganizationId  = 0
	,@SportsId		 = 0
	,@SearchText  = ''
	,@RequestingUserId  = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.FileCategory.GetList]
(
	@OrganizationId INT = 0
	,@SportsId		INT = 0
	,@SearchText VARCHAR(300) = ''
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE() ;
	
	IF ISNULL(@SportsId,0) = 0
	BEGIN
		SELECT @SportsId = DefaultSportsId FROM OrganizationInfo OI
		WHERE	
			OI.OrganizationId = @OrganizationId;
	END;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY F.[FileCategoryName]))  AS RowNumber
	,F.FileCategoryId
	FROM
	[dbo].[FileCategory] F WITH(NOLOCK)
	WHERE 
		(F.SportsId = @SportsId OR F.SportsId IS NULL)
		AND FileCategoryName LIKE '%'+ ISNULL(@SearchText,'') + '%'
		
	)
	SELECT
		RowNumber
		,F.FileCategoryId
		,F.FileCategoryName
		,F.LookupName
	INTO #TBL_FileCategory
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[FileCategory] F  WITH(NOLOCK) 
		ON F.FileCategoryId = T.FileCategoryId
	

	SELECT * FROM #TBL_FileCategory
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_FileCategory

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_FileCategory
	
END
