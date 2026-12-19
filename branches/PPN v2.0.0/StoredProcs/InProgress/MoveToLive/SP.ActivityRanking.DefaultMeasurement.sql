/* THIS PROCEDURE IS USED TO GET Ranking of player using activity's defaultRankingMeasurement
@Created By: Manoj Kumar Shrestha
Created Date: 28-Jun-2018

Test: 

Exec [dbo].[SP.ActivityRanking.DefaultMeasurement]
	@OrganizationId	= 2
	,@ActivityId = '151,131,121'
	,@EventMetaId = 143808


*/

/*	
@Updated By : 
Updated Date : 	
Changed Remarks : 

*/

ALTER PROCEDURE [dbo].[SP.ActivityRanking.DefaultMeasurement]
    (
      @OrganizationId INT ,
      @ActivityId VARCHAR(500) ,
      @EventMetaId INT ,
      @RequestingUserId INT = NULL 
    )
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @useset INT, @DefaultRankingMeasurement VARCHAR(10), 
		@IsLowestBest INT ,
		--@IsLowestBest2 INT ,
		--@IsLowestBest3 INT ,
		--@MeasurementTypeId2 INT,
		--@MeasurementTypeId3 INT,
		@i INT ,
		@j INT;


	SET @i = 1;

	CREATE TABLE #temps
	(
	  PBActivityId INT
	);

	-- insert Activity Id in Temp Table
	INSERT  INTO #temps
	( PBActivityId)
	SELECT  CONVERT(INT, items)
	FROM    dbo.SplitBy(@ActivityId, ',');
		
     
	CREATE TABLE #tempPlayer
	(
		UserId INT ,
		PBActivityId INT ,
		ActivityName VARCHAR(100) ,
		PlayerName VARCHAR(100) ,
		MeasuredValue DECIMAL(12,4) ,
		EvaluationPoint DECIMAL(9,2),
		ColorCode		VARCHAR(12),
		UnitDataType	VARCHAR(10),
		ActivityRank INT
	);
	
	--******************************
	
	--1
	/*SELECT  PA1.PBActivityId,(CASE WHEN PA1.DefaultRankingMeasurement = '2' THEN PA1.IsLowestBest2 
									WHEN PA1.DefaultRankingMeasurement = '3' THEN PA1.IsLowestBest3
									ELSE PA1.IsLowestBest1 END) AS IsLowestBest,
		ISNULL(PA1.DefaultRankingMeasurement,'1') AS DefaultRankingMeasurement
	FROM    
		dbo.PBActivity PA1
	INNER JOIN
		#temps T
		ON PA1.PBActivityId = T.PBActivityId; 
	--2	
	SELECT PA.PBActivityId, PA.UseSet AS UseSet                        
	FROM
		[dbo].[EventMeta] EM 
	INNER JOIN
		[dbo].[PBTemplate] PT
		ON PT.PBTemplateId = EM.ProgramTemplateId
	INNER JOIN
		[dbo].[PBTemplateActivityGroup] PAG
		ON PT.PBTemplateId = PAG.PBTemplateId
	INNER JOIN
		[dbo].[PBTemplateActivitySection] PAS
		ON PAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
	INNER JOIN
		[dbo].[PBtemplateActivity] PA
		ON PAS.PBTemplateActivitySectionId = PA.PBTemplateActivitySectionId
	INNER JOIN
		#temps T
		ON PA.PBActivityId = T.PBActivityId
	WHERE
		EM.EventMetaId = @EventMetaId*/
		
	--3
	SELECT  PA.PBActivityId ,
			PA.ActivityName ,
			PTA.UseSet ,
			T.TryoutId ,
			EM.EventMetaId ,
			PTA.PBTemplateActivityId ,
			T.UserId ,
			UI.FullName AS PlayerName ,
			PAM.EvaluationPoint,
			(SELECT UnitDataType FROM MeasurementUnit WHERE MeasurementId = PA.MeasurementUnitId) AS UnitDataType1,
			(SELECT UnitDataType FROM MeasurementUnit WHERE MeasurementId = PA.MeasurementUnitId2) AS UnitDataType2,
			(SELECT UnitDataType FROM MeasurementUnit WHERE MeasurementId = PA.MeasurementUnitId3) AS UnitDataType3,
			(CASE WHEN PA.DefaultRankingMeasurement = '2' THEN PA.IsLowestBest2 
									WHEN PA.DefaultRankingMeasurement = '3' THEN PA.IsLowestBest3
									ELSE PA.IsLowestBest1 END) AS IsLowestBest,
		ISNULL(PA.DefaultRankingMeasurement,'1') AS DefaultRankingMeasurement
	INTO    #tempActivity
	FROM    
		dbo.PBActivity PA
	INNER JOIN
		#temps T1
		ON PA.PBActivityId = T1.PBActivityId
	INNER JOIN 
		dbo.PBTemplateActivity PTA 
		ON PA.PBActivityId = PTA.PBActivityId
	INNER JOIN 
		dbo.PBTemplateActivitySection PAS 
		ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
	INNER JOIN 
		dbo.PBTemplateActivityGroup PTAG 
		ON PTAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
	INNER JOIN 
		dbo.PBTemplate PT 
		ON PT.PBTemplateId = PTAG.PBTemplateId
	INNER JOIN 
		dbo.EventMeta EM 
		ON EM.ProgramTemplateId = PT.PBTemplateId
	INNER JOIN 
		dbo.Tryouts T 
		ON T.EventMetaId = EM.EventMetaId
	INNER JOIN 
		dbo.VW_UserProfile UI 
		ON T.UserId = UI.UserId
	INNER JOIN 
		dbo.EditionCategory EC
		ON UI.EditionCategoryId = EC.EditionCategoryId
	LEFT JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
		AND T.TryoutId = PAM.TryoutId
	WHERE   
		EM.OwnerOrganizationId = @OrganizationId
		AND EC.ShortName = 'PL'
		AND EM.EventMetaId = @EventMetaId
		AND PA.DeletedDate IS NULL
		AND PTA.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND T.DeletedDate IS NULL;
	
	-- 4
	-- For Set Used
	;WITH CTE AS
	(SELECT 
		TAP.UserId ,
		TAP.PlayerName ,
		TAP.ActivityName,
		TAP.PBActivityId,
		(CASE WHEN TAP.DefaultRankingMeasurement = 1 THEN
				(CASE WHEN TAP.IsLowestBest = 1 THEN MIN(PAS.MeasuredValue) ELSE MAX(PAS.MeasuredValue) END)
			
		WHEN TAP.DefaultRankingMeasurement = 2 THEN
				(CASE WHEN TAP.IsLowestBest = 1 THEN MIN(PAS.MeasuredValue2) ELSE MAX(PAS.MeasuredValue2) END)
			
		WHEN TAP.DefaultRankingMeasurement = 3 THEN
				(CASE WHEN TAP.IsLowestBest = 1 THEN MIN(PAS.MeasuredValue3) ELSE MAX(PAS.MeasuredValue3) END) 
					END) AS MeasuredValue
		,MAX(TAP.EvaluationPoint) AS EvaluationPoint
		,(CASE WHEN TAP.DefaultRankingMeasurement = 1 THEN MAX(TAP.UnitDataType1)
			WHEN TAP.DefaultRankingMeasurement = 2 THEN MAX(TAP.UnitDataType2)
			WHEN TAP.DefaultRankingMeasurement = 3 THEN MAX(TAP.UnitDataType3) END) AS UnitDataType
		,TAP.IsLowestBest
	FROM    
		#tempActivity TAP				
	LEFT JOIN 
		dbo.PlayerActivitySet PAS 
		ON TAP.PBTemplateActivityId = PAS.PBTemplateActivityId
		AND TAP.TryoutId = PAS.TryOutId 
	WHERE
		TAP.UseSet = 1
	GROUP BY
		TAP.UserId, TAP.PlayerName, TAP.ActivityName, TAP.PBActivityId,TAP.DefaultRankingMeasurement,TAP.IsLowestBest)			
	
	SELECT
		UserId
		,PlayerName
		,ActivityName
		,PBActivityId
		,MeasuredValue
		,(CASE WHEN MeasuredValue IS NOT NULL THEN (CASE WHEN IsLowestBest = 1  THEN RANK() OVER (PARTITION BY PBActivityId ORDER BY -MeasuredValue DESC) 
			ELSE RANK() OVER (PARTITION BY PBActivityId ORDER BY MeasuredValue DESC) END) ELSE 
			(SELECT COUNT(DISTINCT t.UserId) FROM #tempActivity t WHERE t.PBActivityId = cte.PBActivityId) END) AS ActivityRank
		,EvaluationPoint
		,UnitDataType
	INTO 
		#TmpUserActivity 
	FROM
		CTE;
	--select * from 		#TmpUserActivity
	INSERT INTO #tempPlayer
	(UserId,PlayerName,ActivityName	,PBActivityId ,MeasuredValue, ActivityRank, EvaluationPoint, ColorCode, UnitDataType)
	SELECT UserId,PlayerName,ActivityName	,PBActivityId ,MeasuredValue, RANK() OVER (PARTITION BY PBActivityId ORDER BY ActivityRank) AS ActivityRank, EvaluationPoint
	,(SELECT EvaluationColor
		FROM
			EvaluationScoreSettings ES
		INNER JOIN
			EvaluationScoreColor EC
			ON ES.EvaluationScoreSettingsId = EC.EvaluationScoreSettingsId
		WHERE
			ES.OrganizationId = @OrganizationId
			AND EC.EvaluationPoint = T.EvaluationPoint
			AND ES.DeletedDate IS NULL
			AND EC.DeletedDate IS NULL) AS ColorCode
	,UnitDataType
	FROM #TmpUserActivity T;
	
	DROP TABLE #TmpUserActivity;
	
	;WITH CTE AS
	(SELECT 
		TAP.UserId ,
		TAP.PlayerName ,
		TAP.ActivityName,
		TAP.PBActivityId,
		(CASE WHEN TAP.DefaultRankingMeasurement = 1 THEN
				(CASE WHEN TAP.IsLowestBest = 1 THEN MIN(PAM.MeasuredValue) ELSE MAX(PAM.MeasuredValue) END)
			WHEN TAP.DefaultRankingMeasurement = 2 THEN
				(CASE WHEN TAP.IsLowestBest = 1 THEN MIN(PAM.MeasuredValue2) ELSE MAX(PAM.MeasuredValue2) END)
			WHEN TAP.DefaultRankingMeasurement = 3 THEN
				(CASE WHEN TAP.IsLowestBest = 1 THEN MIN(PAM.MeasuredValue3) ELSE MAX(PAM.MeasuredValue3) END) END) AS MeasuredValue
		,MAX(TAP.EvaluationPoint) AS EvaluationPoint
		,(CASE WHEN TAP.DefaultRankingMeasurement = 1 THEN MAX(TAP.UnitDataType1)
			WHEN TAP.DefaultRankingMeasurement = 2 THEN MAX(TAP.UnitDataType2)
			WHEN TAP.DefaultRankingMeasurement = 3 THEN MAX(TAP.UnitDataType3) END) AS UnitDataType
		,TAP.IsLowestBest
	FROM    
		#tempActivity TAP				
	LEFT JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON TAP.PBTemplateActivityId = PAM.PBTemplateActivityId
		AND TAP.TryoutId = PAM.TryOutId 
	WHERE
		TAP.UseSet = 0 OR TAP.UseSet IS NULL
	GROUP BY
		TAP.UserId, TAP.PlayerName, TAP.ActivityName, TAP.PBActivityId,TAP.DefaultRankingMeasurement,TAP.IsLowestBest	)		
	SELECT
		UserId
		,PlayerName
		,ActivityName
		,PBActivityId
		,MeasuredValue
		,(CASE WHEN MeasuredValue IS NOT NULL THEN (CASE WHEN IsLowestBest = 1  THEN RANK() OVER (PARTITION BY PBActivityId ORDER BY -MeasuredValue DESC) 
			ELSE RANK() OVER (PARTITION BY PBActivityId ORDER BY MeasuredValue DESC) END) ELSE 
			(SELECT COUNT(distinct t.UserId) FROM #tempActivity t WHERE t.PBActivityId = cte.PBActivityId) END) AS ActivityRank
		,EvaluationPoint
		,UnitDataType
	INTO #TmpUserActivity1
	FROM
		CTE;
	
	--select * from #TmpUserActivity1
	
		
	INSERT INTO #tempPlayer
	(UserId,PlayerName,ActivityName	,PBActivityId ,MeasuredValue, ActivityRank, EvaluationPoint, ColorCode,UnitDataType)
	SELECT UserId,PlayerName,ActivityName	,PBActivityId ,MeasuredValue,  RANK() OVER (PARTITION BY PBActivityId ORDER BY ActivityRank) AS ActivityRank, EvaluationPoint
	,(SELECT EvaluationColor
		FROM
			EvaluationScoreSettings ES
		INNER JOIN
			EvaluationScoreColor EC
			ON ES.EvaluationScoreSettingsId = EC.EvaluationScoreSettingsId
		WHERE
			ES.OrganizationId = @OrganizationId
			AND EC.EvaluationPoint = T.EvaluationPoint
			AND ES.DeletedDate IS NULL
			AND EC.DeletedDate IS NULL) AS ColorCode
	,UnitDataType
	FROM #TmpUserActivity1 T;
	
	
	
	SELECT UserId ,
              PBActivityId,
              ActivityName,
              PlayerName ,
              FORMAT(MeasuredValue,ISNULL(UnitDataType,'')) AS MeasuredValue ,
              EvaluationPoint ,
			  ColorCode,
			  ActivityRank 	
			,UnitDataType
	FROM #TempPlayer ORDER BY  ActivityName;

	DROP TABLE #TmpUserActivity1;
	DROP TABLE #tempActivity;
	DROP TABLE #tempPlayer;
	DROP TABLE #temps;
	
	
END; 