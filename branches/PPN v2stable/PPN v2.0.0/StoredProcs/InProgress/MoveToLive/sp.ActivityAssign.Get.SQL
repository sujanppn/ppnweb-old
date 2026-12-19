/*
Created by:      Manoj Kumar Shrestha
Created Date:    5/12/2017
Desc:            To Get Data From [dbo].[ActivityAssign] 
Test: 
EXEC [dbo].[sp.ActivityAssign.Get]
@ActivityAssignId = 0
,@ActivityAssignTitle = ''
,@ShortName = ''
,@PBActivityId = 0
,@AssignedType = ''
,@AssignedTo = 0
,@FromDate = ''
,@ToDate = ''
,@RequestingUserId = 0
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

CREATE PROCEDURE [dbo].[sp.ActivityAssign.Get]
(
	@ActivityAssignId INT = 0
	,@ActivityAssignTitle VARCHAR(120) = ''
	,@ShortName VARCHAR(50) = ''
	,@PBActivityId INT = 0
	,@AssignedType VARCHAR(2) = ''
	,@AssignedTo INT = 0
	,@FromDate DATETIME = ''
	,@ToDate DATETIME = ''
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE();
	
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY A.[ActivityAssignId]))  AS RowNumber
	,A.ActivityAssignId
	FROM
	[dbo].[ActivityAssign] A WITH(NOLOCK)
	WHERE 
		(ISNULL(@ActivityAssignId,0) = 0 OR A.ActivityAssignId = @ActivityAssignId)
		AND (ISNULL(@ActivityAssignTitle,'') = '' OR A.ActivityAssignTitle = @ActivityAssignTitle)
		AND (ISNULL(@ShortName,'') = '' OR A.ShortName = @ShortName)
		AND (ISNULL(@PBActivityId,0) = 0 OR A.PBActivityId = @PBActivityId)
		AND (ISNULL(@AssignedType,'') = '' OR A.AssignedType = @AssignedType)
		AND (ISNULL(@AssignedTo,0) = 0 OR A.AssignedTo = @AssignedTo)
		AND (ISNULL(@FromDate,@CurDate) BETWEEN ISNULL(A.FromDate,ISNULL(@FromDate,@CurDate)) AND ISNULL(A.ToDate,ISNULL(@FromDate,@CurDate))
			OR ISNULL(@ToDate,@CurDate) BETWEEN ISNULL(A.FromDate,ISNULL(@ToDate,@CurDate)) AND ISNULL(A.ToDate,ISNULL(@ToDate,@CurDate))
			OR ISNULL(A.FromDate,@CurDate) BETWEEN ISNULL(@FromDate,@CurDate) AND ISNULL(@ToDate,@CurDate)
			OR ISNULL(A.ToDate,@CurDate) BETWEEN ISNULL(@FromDate,@CurDate) AND ISNULL(@ToDate,@CurDate))
		--AND (ISNULL(@FromDate,'') = '' OR A.FromDate = @FromDate)
		--AND (ISNULL(@ToDate,'') = '' OR A.ToDate = @ToDate)
		
	)
	SELECT
		RowNumber
		,ISNULL(A.[ActivityAssignId],0) AS ActivityAssignId
		,ISNULL(A.[ActivityAssignTitle],'') AS ActivityAssignTitle
		,ISNULL(A.[ShortName],'') AS ShortName
		,ISNULL(A.[PBActivityId],0) AS PBActivityId
		,ISNULL(A.[AssignedType],'') AS AssignedType
		,ISNULL(A.[AssignedTo],0) AS AssignedTo
		,ISNULL(CONVERT(VARCHAR(10),A.[FromDate],1),'') AS FromDate
		,ISNULL(CONVERT(VARCHAR(10),A.[ToDate],1),'') AS ToDate
		,ISNULL(A.[Duration],0) AS Duration
		,ISNULL(A.[MeasurementUnitId],0) AS MeasurementUnitId
		,ISNULL(A.[MeasurementTypeId],0) AS MeasurementTypeId
		,ISNULL(A.[MeasurementUnitId2],0) AS MeasurementUnitId2
		,ISNULL(A.[MeasurementTypeId2],0) AS MeasurementTypeId2
		,ISNULL(A.[MeasurementUnitId3],0) AS MeasurementUnitId3
		,ISNULL(A.[MeasurementTypeId3],0) AS MeasurementTypeId3
		,ISNULL(A.[TotalReps],0) AS TotalReps
		,ISNULL(A.[TotalSets],0) AS TotalSets
		,ISNULL(A.[Tempo],'') AS Tempo
		,ISNULL(A.[IsAccuracyRequired],1) AS IsAccuracyRequired
		,ISNULL(A.[IsEvaluationRequired],1) AS IsEvaluationRequired
		,ISNULL(A.[UseSet],1) AS UseSet
		,ISNULL(A.[AccuracyMeasureTypeId],0) AS AccuracyMeasureTypeId
		,ISNULL(A.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),A.[CreatedDate],1),'') AS CreatedDate	
	INTO #TBL_ActivityAssign
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[ActivityAssign] A  WITH(NOLOCK) 
		ON A.ActivityAssignId = T.ActivityAssignId

	SELECT * FROM #TBL_ActivityAssign
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_ActivityAssign

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_ActivityAssign;
END
