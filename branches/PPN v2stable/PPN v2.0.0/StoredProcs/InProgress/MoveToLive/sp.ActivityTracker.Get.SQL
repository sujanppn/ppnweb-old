/*
Created by:      Manoj Kumar Shrestha
Created Date:    16-May-2016
Desc:            To Get Data From [dbo].[ActivityTracker] 
Test: 
EXEC [dbo].[sp.ActivityTracker.Get]
@ActivityTrackerId = 0
,@UserId = 0
,@ActivityAssignId = 0
,@MeasuredValue = ''
,@MeasuredValue2 = ''
,@MeasuredValue3 = ''
,@IsComplete = 1
,@EvaluationPoint = 0
,@CreatedBy = 0
,@CreatedDate = ''
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ActivityTracker.Get]
(
	@ActivityTrackerId INT = 0
	,@UserId INT = 0
	,@ActivityAssignId INT = 0
	,@IsComplete BIT = 1
	,@FromDate DATETIME = NULL
	,@ToDate	DATETIME = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 1
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY A.[ActivityTrackerId]))  AS RowNumber
	,A.ActivityTrackerId
	FROM
	[dbo].[ActivityTracker] A WITH(NOLOCK)
	WHERE 
		(ISNULL(@ActivityTrackerId,0) = 0 OR A.ActivityTrackerId = @ActivityTrackerId)
		AND (ISNULL(@UserId,0) = 0 OR A.UserId = @UserId)
		AND (ISNULL(@ActivityAssignId,0) = 0 OR A.ActivityAssignId = @ActivityAssignId)
		AND (A.IsComplete = @IsComplete)
		AND A.CreatedDate BETWEEN ISNULL(@FromDate,A.CreatedDate) AND ISNULL(@ToDate,A.CreatedDate)		
	)
	SELECT
		RowNumber
		,ISNULL(A.[ActivityTrackerId],0) AS ActivityTrackerId
		,ISNULL(A.[UserId],0) AS UserId
		,ISNULL(A.[ActivityAssignId],0) AS ActivityAssignId
		,ISNULL(A.[MeasuredValue],'') AS MeasuredValue
		,ISNULL(A.[MeasuredValue2],'') AS MeasuredValue2
		,ISNULL(A.[MeasuredValue3],'') AS MeasuredValue3
		,ISNULL(A.[IsComplete],1) AS IsComplete
		,A.[EvaluationPoint] AS EvaluationPoint
		,ISNULL(A.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),A.[CreatedDate],1),'') AS CreatedDate
	
	INTO #TBL_ActivityTracker
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[ActivityTracker] A  WITH(NOLOCK) 
		ON A.ActivityTrackerId = T.ActivityTrackerId

	SELECT * FROM #TBL_ActivityTracker
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber;
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_ActivityTracker

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_ActivityTracker;
END
