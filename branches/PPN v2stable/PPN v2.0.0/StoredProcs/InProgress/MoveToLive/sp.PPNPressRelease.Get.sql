/*
Created by:      Manoj Kumar Shrestha
Created Date:    02-Mar-2018 
Desc:            To Get Data From [dbo].[PPNPressRelease] 
Test: 
EXEC [dbo].[sp.PPNPressRelease.Get]
@PPNPressReleaseId = 0
,@PressReleaseDate = ''
,@SearchText = ''
,@RequestingUserId = 0
,@PageNumber = 1
,@PageSize = 20
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.PPNPressRelease.Get]
(
	@PPNPressReleaseId INT = 0
	,@PressReleaseDate DATETIME = ''
	,@SearchText VARCHAR(500) = ''
	--,@PressReleaseBody VARCHAR(MAX) = ''
	,@RequestingUSerId	 INT = 0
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
	(ROW_NUMBER() OVER(ORDER BY P.[PPNPressReleaseId]))  AS RowNumber
	,P.PPNPressReleaseId
	FROM
	[dbo].[PPNPressRelease] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@PPNPressReleaseId,0) = 0 OR P.PPNPressReleaseId = @PPNPressReleaseId)
		AND (ISNULL(@PressReleaseDate,'') = '' OR P.PressReleaseDate = @PressReleaseDate)
		AND P.PressReleaseTitle LIKE '%' + @SearchText + '%'
		AND P.PressReleaseBody LIKE '%' + @SearchText + '%'
		
	)
	SELECT
		RowNumber
		,ISNULL(P.[PPNPressReleaseId],0) AS PPNPressReleaseId
		,P.[PressReleaseDate] AS PressReleaseDate
		,ISNULL(P.[PressReleaseTitle],'') AS PressReleaseTitle
		,ISNULL(P.[PressReleaseBody],'') AS PressReleaseBody
	INTO #TBL_PPNPressRelease
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[PPNPressRelease] P  WITH(NOLOCK) 
		ON P.PPNPressReleaseId = T.PPNPressReleaseId

	SELECT * FROM #TBL_PPNPressRelease
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_PPNPressRelease

	IF @ShowAll = 0
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
END
