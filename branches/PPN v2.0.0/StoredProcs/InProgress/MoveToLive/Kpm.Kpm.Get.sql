/*
Created by:      Manoj Kumar Shrestha
Created Date:    24-Dec-2015
Desc:            To Get Data From [dbo].[Kpm] 
Test: 
EXEC [dbo].[Kpm.Kpm.Get]
@KpmId = 0
,@KpmName = ''
,@OwnerOrganizationId = 0
,@OwnerUserId = 0
,@SportsId = 0
,@KpmTypeId = 0
,@KpmSubTypeId = 0
,@KpmOf = 0
,@IsActive = 1
,@RequestingUserId = null
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
KpmTypeId			INT			-- Exercise, Drill, Bio-metrics, Stats
	KpmSubTypeId		INT			--PBActivityCategoryId (for Exercise and Drill),StatTypeId (For Stat) and NULL (For Bio-metrics)
	KpmOf				INT			--PBActivityId (for Exercise and Drill),GameStatisticsId (For Stat) and BioCategoryId (For Bio-metrics)
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Kpm.Kpm.Get]
(
	@KpmId INT = 0
	,@KpmName VARCHAR(60) = ''
	,@OwnerOrganizationId INT = 0
	,@OwnerUserId INT = 0
	,@SportsId INT = 0
	,@KpmTypeId INT = 0
	,@KpmSubTypeId INT = 0
	,@KpmOf INT = 0
	,@IsActive BIT = 1
	,@RequestingUserId INT = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF @SportsId IS NULL
		SET @SportsId = 0 

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY K.[KpmId]))  AS RowNumber
	,K.KpmId
	FROM
	[dbo].[Kpm] K WITH(NOLOCK)
	WHERE 
		(ISNULL(@KpmId,0) = 0 OR K.KpmId = @KpmId)
		AND (ISNULL(@KpmName,'') = '' OR K.KpmName = @KpmName)
		AND (ISNULL(@OwnerOrganizationId,0) = 0 OR K.OwnerOrganizationId = @OwnerOrganizationId OR K.OwnerOrganizationId IS NULL)
		AND (ISNULL(@OwnerUserId,0) = 0 OR K.OwnerUserId = @OwnerUserId)
		AND ISNULL(K.SportsId,@SportsId) = (CASE WHEN ISNULL(@SportsId,0) <> 0 THEN @SportsId ELSE ISNULL(K.SportsId,@SportsId) END)
		--AND (ISNULL(@SportsId,0) = 0 OR K.SportsId = @SportsId)
		AND (ISNULL(@KpmTypeId,0) = 0 OR K.KpmTypeId = @KpmTypeId)
		AND (ISNULL(@KpmSubTypeId,0) = 0 OR K.KpmSubTypeId = @KpmSubTypeId)
		AND (ISNULL(@KpmOf,0) = 0 OR K.KpmOf = @KpmOf)
		AND (ISNULL(@IsActive,1) = 1 OR K.IsActive = @IsActive)
		AND (K.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	SELECT
		RowNumber
		,ISNULL(K.[KpmId],0) AS KpmId
		,ISNULL(K.[KpmName],'') AS KpmName
		,ISNULL(KT.LookUpName, '') AS KpmTypeLookUpName
		,ISNULL(K.[OwnerOrganizationId],0) AS OwnerOrganizationId
		,ISNULL(K.[OwnerUserId],0) AS OwnerUserId
		,ISNULL(K.[SportsId],0) AS SportsId
		,ISNULL(K.[KpmTypeId],0) AS KpmTypeId
		,ISNULL(KT.KpmTypeName,'') AS KpmTypeName
		,ISNULL(K.[KpmSubTypeId],0) AS KpmSubTypeId
		,(CASE WHEN KT.LookupName In('exercise','drill') THEN ISNULL(PAC.ActivityCategoryName,'')
			WHEN KT.LookUpName = 'stats' THEN ISNULL(ST.StatTypeName,'')
			ELSE '' END) as KpmSubTypeName
		,ISNULL(K.[KpmOf],0) AS KpmOf
		,(CASE WHEN KT.LookupName In('exercise','drill') THEN ISNULL(PA.ActivityName,'')
			WHEN KT.LookUpName = 'stats' THEN ISNULL(GS.StatName,'')
			WHEN KT.LookUpName = 'biometrics' THEN ISNULL(BC.CategoryName,'')
			ELSE '' END) as KpmOfName
		,ISNULL(K.[IsActive],1) AS IsActive
	INTO #TBL_Kpm
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[Kpm] K  WITH(NOLOCK) 
		ON K.KpmId = T.KpmId
	INNER JOIN
		[dbo].[KpmType] KT WITH (NOLOCK)
		ON K.KpmTypeId = KT.KpmTypeId
	LEFT JOIN
		[dbo].[PBActivityCategory] PAC WITH (NOLOCK)
		ON K.KpmSubTypeId = PAC.PBActivityCategoryId
		AND PAC.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[PPNStatType] ST WITH (NOLOCK)
		ON K.KpmSubTypeId = ST.StatTypeId
		AND ST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[PBActivity] PA WITH (NOLOCK)
		ON K.KpmOf = PA.PBActivityId
		AND PA.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[GameStatistics] GS WITH (NOLOCK)
		ON K.KpmOf = GS.GameStatisticsId
		AND GS.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[BioCategory] BC WITH (NOLOCK)
		ON K.KpmOf = BC.BioCategoryId
		AND BC.DeletedDate IS NULL
	WHERE
		KT.DeletedDate IS NULL

	SELECT * FROM #TBL_Kpm
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));
		
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_Kpm

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_Kpm;
END
