
/* This procedure is used to get the player goals 
Created by:      Manoj Kumar Shreshta
Created Date:    10-Dec-2015
Desc:            To Get Data From [dbo].[GOPlayerGoal] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[GO.GOPlayerGoal.Get]
@PlayerGoalId = 0
,@UserId = 0
,@GoalName = ''
,@PBTemplateCategoryId = 0
,@PBActivityId = 0
,@InitialMeasurement = 0
,@TargetMeasurement = 0
,@MeasurementTypeId = 0
,@MeasurementUnitId = 0
,@StartDate = NULL
,@TargetDate = NULL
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

ALTER PROCEDURE [dbo].[GO.GOPlayerGoal.Get]
(
	@PlayerGoalId INT = 0
	,@UserId INT = 0
	,@GoalName VARCHAR(300) = ''
	,@PBTemplateCategoryId INT = 0
	,@PBActivityId INT = 0
	,@InitialMeasurement NUMERIC = 0
	,@TargetMeasurement NUMERIC = 0
	,@MeasurementTypeId INT = 0
	,@MeasurementUnitId INT = 0
	,@StartDate DATETIME = NULL
	,@TargetDate DATETIME = NULL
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
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY VU.FullName))  AS RowNumber
	,G.PlayerGoalId
	FROM
	[dbo].[GOPlayerGoal] G WITH(NOLOCK)
	INNER JOIN
		VW_UserProfile VU
		ON VU.UserId = G.Userid
	WHERE 
		(ISNULL(@PlayerGoalId,0) = 0 OR G.PlayerGoalId = @PlayerGoalId)
		AND (ISNULL(@UserId,0) = 0 OR G.UserId = @UserId)
		AND (ISNULL(@GoalName,'') = '' OR G.GoalName = @GoalName)
		AND (ISNULL(@PBTemplateCategoryId,0) = 0 OR G.PBTemplateCategoryId = @PBTemplateCategoryId)
		AND (ISNULL(@PBActivityId,0) = 0 OR G.PBActivityId = @PBActivityId)
		AND (ISNULL(@InitialMeasurement,0) = 0 OR G.InitialMeasurement = @InitialMeasurement)
		AND (ISNULL(@TargetMeasurement,0) = 0 OR G.TargetMeasurement = @TargetMeasurement)
		AND (ISNULL(@MeasurementTypeId,0) = 0 OR G.MeasurementTypeId = @MeasurementTypeId)
		AND (ISNULL(@MeasurementUnitId,0) = 0 OR G.MeasurementUnitId = @MeasurementUnitId)
		AND (ISNULL(@StartDate,'') = '' OR G.StartDate = @StartDate)
		AND (ISNULL(@TargetDate,'') = '' OR G.TargetDate = @TargetDate)
		AND (G.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	SELECT
		RowNumber
		,ISNULL(G.[PlayerGoalId],0) AS PlayerGoalId
		,ISNULL(G.[UserId],0) AS UserId
		,ISNULL(UI.FullName,'') AS UserFullName 
		,ISNULL(G.[GoalName],'') AS GoalName
		,ISNULL(G.[PBTemplateCategoryId],0) AS PBTemplateCategoryId
		,ISNULL(TC.PBTemplateCategoryName,'') AS PBTemplateCategoryName
		,ISNULL(G.[PBActivityId],0) AS PBActivityId
		,ISNULL(G.[InitialMeasurement],0) AS InitialMeasurement
		,ISNULL(G.[TargetMeasurement],0) AS TargetMeasurement
		,ISNULL(G.[MeasurementTypeId],0) AS MeasurementTypeId
		,ISNULL(MT.MeasurementName,'') AS MeasurementTypeName
		,ISNULL(G.[MeasurementUnitId],0) AS MeasurementUnitId
		,ISNULL(MU.UnitName,'') AS MeasurementUnitName
		,ISNULL(MU.ShortName,'') AS MeasurementShortName
		,G.[StartDate] AS StartDate
		,G.[TargetDate] AS TargetDate
		, G.IsComplete AS IsComplete
		,(SELECT TOP 1 MeasuredDate FROM [dbo].[GOPlayerGoalMeasurement] WITH (NOLOCK) WHERE PlayerGoalId = G.PlayerGoalId 
			AND DeletedDate IS NULL ORDER BY MeasuredDate Desc) AS LastMeasuredDate
		,(SELECT TOP 1 MeasuredValue FROM [dbo].[GOPlayerGoalMeasurement] WITH (NOLOCK) WHERE PlayerGoalId = G.PlayerGoalId 
			AND DeletedDate IS NULL ORDER BY MeasuredDate Desc) AS LastMeasuredValue
	INTO #TBL_GOPlayerGoal
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[GOPlayerGoal] G  WITH(NOLOCK) 
		ON G.PlayerGoalId = T.PlayerGoalId
	LEFT JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON G.UserId = UI.UserId
	LEFT JOIN
		[dbo].[PBTemplateCategory] TC WITH (NOLOCK)
		ON G.PBTemplateCategoryId = TC.PBTemplateCategoryId
		AND TC.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[MeasurementType] MT WITH (NOLOCK)
		ON G.MeasurementTypeId = MT.TypeId
		AND MT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[MeasurementUnit] MU WITH (NOLOCK)
		ON G.MeasurementUnitId = MU.MeasurementId
		AND MU.DeletedDate IS NULL
		
	/*--===== SELECTING LAST MEASURED VALUE AND DATE =====
	SELECT TOP 1
		ISNULL([PlayerGoalMeasurementId],0) AS PlayerGoalMeasurementId
		,ISNULL([PlayerGoalId],0) AS PlayerGoalId
		,ISNULL(CONVERT(VARCHAR(10),[MeasuredDate],1),'') AS LastMeasuredDate
		,ISNULL([MeasuredValue],0) AS LastMeasuredValue
	FROM 
		[dbo].[GOPlayerGoalMeasurement]  WITH(NOLOCK)
	WHERE 
		PlayerGoalId = @PlayerGoalId
		AND DeletedDate IS NULL
	ORDER BY MeasuredDate DESC*/

	-- Paging
	SELECT * FROM #TBL_GOPlayerGoal
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_GOPlayerGoal

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	SET @MsgType =	'OK'
	SET @MsgText =  'OK'
	
	DROP TABLE #TBL_GOPlayerGoal;
	
END
