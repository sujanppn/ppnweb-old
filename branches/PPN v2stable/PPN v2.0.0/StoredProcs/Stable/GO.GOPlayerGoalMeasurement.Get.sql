/* This procedure is used to get the day by day measurement of goal specified
Created by:      Manoj Kumar Shrestha
Created Date:    10-Dec-2015
Desc:            To Get Data From [dbo].[GOPlayerGoalMeasurement] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[GO.GOPlayerGoalMeasurement.Get]
@PlayerGoalMeasurementId = 0
,@PlayerGoalId = 0
,@MeasuredDate = NULL
,@MeasuredValue = 0
,@RequestingUserId = 0
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GO.GOPlayerGoalMeasurement.Get]
(
	@PlayerGoalMeasurementId INT = 0
	,@PlayerGoalId INT = 0
	,@MeasuredDate DATETIME = NULL
	,@MeasuredValue NUMERIC = 0
	,@RequestingUserId INT
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY G.[PlayerGoalMeasurementId]))  AS RowNumber
	,G.PlayerGoalMeasurementId
	FROM
	[dbo].[GOPlayerGoalMeasurement] G WITH(NOLOCK)
	WHERE 
		(ISNULL(@PlayerGoalMeasurementId,0) = 0 OR G.PlayerGoalMeasurementId = @PlayerGoalMeasurementId)
		AND (ISNULL(@PlayerGoalId,0) = 0 OR G.PlayerGoalId = @PlayerGoalId)
		AND (ISNULL(@MeasuredDate,'') = '' OR G.MeasuredDate = @MeasuredDate)
		AND (ISNULL(@MeasuredValue,0) = 0 OR G.MeasuredValue = @MeasuredValue)
		AND (G.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	SELECT
		RowNumber
		,ISNULL(G.[PlayerGoalMeasurementId],0) AS PlayerGoalMeasurementId
		,ISNULL(G.[PlayerGoalId],0) AS PlayerGoalId
		--,ISNULL(PG.GoalName,'') AS GoalName
		,G.[MeasuredDate] AS MeasuredDate
		,ISNULL(G.[MeasuredValue],0) AS MeasuredValue	
		--,ISNULL(MT.MeasurementName,'') AS MeasurementTypeName
		--,ISNULL(MU.UnitName,'') AS MeasurementUnitName
	INTO #TBL_GOPlayerGoalMeasurement
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[GOPlayerGoalMeasurement] G  WITH(NOLOCK) 
		ON G.PlayerGoalMeasurementId = T.PlayerGoalMeasurementId
	/*INNER JOIN
		[dbo].[GOPlayerGoal] PG WITH (NOLOCK)
		ON G.PlayerGoalId = PG.PlayerGoalId
	LEFT JOIN
		[dbo].[MeasurementType] MT WITH (NOLOCK)
		ON PG.MeasurementTypeId = MT.TypeId
		AND MT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[MeasurementUnit] MU WITH (NOLOCK)
		ON PG.MeasurementUnitId = MU.MeasurementId
		AND MU.DeletedDate IS NULL
	WHERE 
		PG.DeletedDate IS NULL*/
	ORDER BY 
		G.MeasuredDate Desc;
	
	
	-- PAGING 
	SELECT * FROM #TBL_GOPlayerGoalMeasurement
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_GOPlayerGoalMeasurement

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_GOPlayerGoalMeasurement;
END
