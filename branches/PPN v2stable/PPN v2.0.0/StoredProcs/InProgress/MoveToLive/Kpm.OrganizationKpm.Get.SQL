/*
Created by:      Manoj Kumar Shrestha
Created Date:    24-Nov-2017
Desc:            To Get Data From [dbo].[Kpm] 
Test: 
EXEC [dbo].[Kpm.OrganizationKpm.Get]
@KpmId = 0
,@KpmName = ''
,@OwnerOrganizationId = 0
,@InviteeType  = ''
,@InviteeCode  = 0
,@SportsId = 0
,@KpmTypeId = 0
,@KpmSubTypeId = 0
,@KpmOf = 0
,@IsActive = 1
,@RequestingUserId = null
,@PageNumber = 1
,@PageSize = 2
,@ShowAll = 1
*/

/*
KpmTypeId			INT			-- Exercise, Drill, Bio-metrics, Stats
	KpmSubTypeId		INT			--PBActivityCategoryId (for Exercise and Drill),StatTypeId (For Stat) and NULL (For Bio-metrics)
	KpmOf				INT			--PBActivityId (for Exercise and Drill),GameStatisticsId (For Stat) and BioCategoryId (For Bio-metrics)
Updated By: Manoj Kumar Shrestha
Change Log Date: 12-Dec-2017
Desc: KpmInvitees Full Name Selected
*/

ALTER PROCEDURE [dbo].[Kpm.OrganizationKpm.Get]
(
	@KpmId INT = 0
	,@KpmName VARCHAR(60) = ''
	,@OwnerOrganizationId INT = 0
	,@InviteeType CHAR(1) = ''
	,@InviteeCode INT = 0
	,@SportsId INT = 0
	,@KpmTypeId INT = 0
	,@KpmSubTypeId INT = 0
	,@KpmOf INT = 0
	,@IsActive BIT = 1
	,@RequestingUserId INT = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT;
	
	IF @SportsId IS NULL
		SET @SportsId = 0 
		
	IF ISNULL(@InviteeType,'') <> ''	 AND ISNULL(@InviteeCode,0) <> 0
	BEGIN
	
	SELECT 
		ROW_NUMBER() OVER(ORDER BY KpmName) AS RowNumber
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
		,'[' + STUFF((SELECT ',' + '{"InviteeType":"' + KD1.InviteeType + '",'
									+'"InviteeCode":'+ CAST(KD1.InviteeCode AS VARCHAR(10)) + ','
									+'"FullName":"' +
										(CASE WHEN KD1.InviteeType = 'I' THEN
										(SELECT FullName FROM dbo.VW_UserProfile U WHERE U.UserId = KD1.InviteeCode)
										WHEN KD1.InviteeType = 'T' THEN
										(SELECT SeasonTeamName FROM dbo.OrgSeasonTeam T WHERE T.SeasonTeamId = KD1.InviteeCode)		
										WHEN KD1.InviteeType = 'G' THEN
										(SELECT Name FROM dbo.OrgGroup G WHERE G.OrgGroupId = KD1.InviteeCode)	
										END)
												+ '"}'
						FROM
							KpmDtl KD1
						WHERE 
							KD1.KpmId = K.KpmId
						FOR XML PATH(''), root('MyString'), type 
								 ).value('/MyString[1]','varchar(max)'), 1, 1, '') + ']' AS KPMInvitees
	INTO #TBL_Kpm
	FROM
		Kpm K
	INNER JOIN
		KpmDtl KD
		ON K.KpmId = KD.KpmId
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
		(K.KpmId = @KpmId OR 0 = ISNULL(@KpmId,0))
		AND (ISNULL(@KpmName,'') = '' OR K.KpmName = @KpmName)
		AND (ISNULL(@OwnerOrganizationId,0) = 0 OR K.OwnerOrganizationId = @OwnerOrganizationId)
		--AND (ISNULL(@OwnerUserId,0) = 0 OR K.OwnerUserId = @OwnerUserId)
		AND ISNULL(K.SportsId,@SportsId) = (CASE WHEN ISNULL(@SportsId,0) <> 0 THEN @SportsId ELSE ISNULL(K.SportsId,@SportsId) END)
		AND (KD.InviteeType = @InviteeType )
		AND (KD.InviteeCode = @InviteeCode )
		--AND (ISNULL(@SportsId,0) = 0 OR K.SportsId = @SportsId)
		AND (ISNULL(@KpmTypeId,0) = 0 OR K.KpmTypeId = @KpmTypeId)
		AND (ISNULL(@KpmSubTypeId,0) = 0 OR K.KpmSubTypeId = @KpmSubTypeId)
		AND (ISNULL(@KpmOf,0) = 0 OR K.KpmOf = @KpmOf)
		AND (ISNULL(@IsActive,1) = 1 OR K.IsActive = @IsActive)
		AND K.DeletedDate IS NULL;
		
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
		
	END;
	ELSE
	BEGIN
		SELECT 
		ROW_NUMBER() OVER(ORDER BY KpmName) AS RowNumber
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
		,'[' + STUFF((SELECT ',' + '{"InviteeType":"' + KD1.InviteeType + '",'
									+'"InviteeCode":'+ CAST(KD1.InviteeCode AS VARCHAR(10)) + ','
									+'"FullName":"' +
										(CASE WHEN KD1.InviteeType = 'I' THEN
										(SELECT FullName FROM dbo.VW_UserProfile U WHERE U.UserId = KD1.InviteeCode)
										WHEN KD1.InviteeType = 'T' THEN
										(SELECT SeasonTeamName FROM dbo.OrgSeasonTeam T WHERE T.SeasonTeamId = KD1.InviteeCode)		
										WHEN KD1.InviteeType = 'G' THEN
										(SELECT Name FROM dbo.OrgGroup G WHERE G.OrgGroupId = KD1.InviteeCode)	
										END)
												+ '"}'
						FROM
							KpmDtl KD1
						WHERE 
							KD1.KpmId = K.KpmId
						FOR XML PATH(''), root('MyString'), type 
								 ).value('/MyString[1]','varchar(max)'), 1, 1, '') + ']' AS KPMInvitees
	INTO #TBL_Kpm1
	FROM
		Kpm K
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
		(K.KpmId = @KpmId OR 0 = ISNULL(@KpmId,0))
		AND (ISNULL(@KpmName,'') = '' OR K.KpmName = @KpmName)
		AND (ISNULL(@OwnerOrganizationId,0) = 0 OR K.OwnerOrganizationId = @OwnerOrganizationId)
		--AND (ISNULL(@OwnerUserId,0) = 0 OR K.OwnerUserId = @OwnerUserId)
		AND ISNULL(K.SportsId,@SportsId) = (CASE WHEN ISNULL(@SportsId,0) <> 0 THEN @SportsId ELSE ISNULL(K.SportsId,@SportsId) END)
		--AND (ISNULL(@SportsId,0) = 0 OR K.SportsId = @SportsId)
		AND (ISNULL(@KpmTypeId,0) = 0 OR K.KpmTypeId = @KpmTypeId)
		AND (ISNULL(@KpmSubTypeId,0) = 0 OR K.KpmSubTypeId = @KpmSubTypeId)
		AND (ISNULL(@KpmOf,0) = 0 OR K.KpmOf = @KpmOf)
		AND (ISNULL(@IsActive,1) = 1 OR K.IsActive = @IsActive)
		AND K.DeletedDate IS NULL;
		
		SELECT * FROM #TBL_Kpm1
		WHERE 
			(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));
			
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #TBL_Kpm1

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
				 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		
		DROP TABLE #TBL_Kpm1;
	END;

	

	
END
