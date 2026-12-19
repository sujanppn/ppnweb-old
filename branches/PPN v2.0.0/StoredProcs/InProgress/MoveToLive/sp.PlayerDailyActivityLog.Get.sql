
/*
Created by:      Prashant
Created Date:    8/16/2017
Desc:            To Get Data From [dbo].[PlayerDailyActivityLog] 
Test: 
EXEC [dbo].[sp.PlayerDailyActivityLog.Get]

@OrgId = 2
,@UserId =335
,@Date = ''
,@Description = ''
,@PageNumber = 1
,@RequestingUserId=335
,@PageSize = 2
,@ShowAll = 1
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 15-May-2018
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerDailyActivityLog.Get]
(
	@OrgId INT = 0
	,@UserId INT = 0
	,@Date DATETIME = ''
	,@Description VARCHAR(2000) = ''
	,@RequestingUserId INT =0
	,@PageNumber INT = 1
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
	(
		ROW_NUMBER() OVER(ORDER BY P.[Date] DESC))  AS RowNumber
		,P.Id
		,PA.ActivityName
		,(SELECT ShortName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId) AS MeasurementUnitShortName1
		,(SELECT ShortName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId2) AS MeasurementUnitShortName2
		,(SELECT ShortName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId3) AS MeasurementUnitShortName3
		,(SELECT UnitName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId) AS MeasurementUnitName1
		,(SELECT UnitName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId2) AS MeasurementUnitName2
		,(SELECT UnitName FROM dbo.MeasurementUnit M WHERE M.MeasurementId = PA.MeasurementUnitId3) AS MeasurementUnitName3
		,(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId) AS MeasurementTypeName1
		,(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId2) AS MeasurementTypeName2
		,(SELECT MeasurementName FROM dbo.MeasurementType MT WHERE MT.TypeId = PA.MeasurementTypeId3) AS MeasurementTypeName3
	FROM
		[dbo].[PlayerDailyActivityLog] P WITH(NOLOCK)
	LEFT JOIN
		dbo.PBActivity  PA
		ON PA.PBActivityId = P.PBActivityId
	WHERE 
		 (ISNULL(@OrgId,0) = 0 OR P.OrgId = @OrgId)
		AND (ISNULL(@UserId,0) = 0 OR P.UserId = @UserId)
		AND (ISNULL(@Date,'') = '' OR P.Date = @Date)
		AND (ISNULL(@Description,'') = '' OR P.Description LIKE '%'+@Description+'%' OR PA.ActivityName LIKE '%'+@Description+'%'  )	
	)
	SELECT
		RowNumber
		,ISNULL(P.[Id],0) AS Id
		,ISNULL(P.[OrgId],0) AS OrgId
		,ISNULL(P.[UserId],0) AS UserId
		,P.[Date]
		,ISNULL(P.[Description],'') AS Description
		,ISNULL(P.[MeasurementRep],'') AS MeasurementRep
		,P.PBActivityId AS PBActivityId
		,P.MeasuredValue1 AS MeasuredValue1
		,P.MeasuredValue2 AS MeasuredValue2
		,P.MeasuredValue3 AS MeasuredValue3
		,T.ActivityName AS ActivityName
		,T.MeasurementUnitShortName1
		,T.MeasurementUnitShortName2
		,T.MeasurementUnitShortName3
		,T.MeasurementUnitName1
		,T.MeasurementUnitName2
		,T.MeasurementUnitName3
		,T.MeasurementTypeName1
		,T.MeasurementTypeName2
		,T.MeasurementTypeName3
		,ISNULL(P.[CreatedBy],0) AS CreatedBy
		,ISNULL(P.[UpdatedBy],'') AS UpdatedBy
	
	INTO #TBL_PlayerDailyActivityLog
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[PlayerDailyActivityLog] P  WITH(NOLOCK) ON P.Id = T.Id

	SELECT TT.*, O.OrganizationName as OrganizationName 
	FROM 
		#TBL_PlayerDailyActivityLog TT
	LEFT JOIN 
		OrganizationInfo O WITH(NOLOCK) ON
		TT.OrgId=O.OrganizationId
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_PlayerDailyActivityLog

	SELECT
	@PageNumber AS PageNumber
	,@PageSize AS PageSize
	,@TotalRecords AS TotalRecords
	,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END
