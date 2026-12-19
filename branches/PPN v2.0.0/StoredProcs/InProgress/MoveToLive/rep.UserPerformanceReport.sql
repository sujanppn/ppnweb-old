

/* THIS PROCEDURE IS USED FOR Report for Activity
@Created By: Manoj Kumar Shrestha
Created Date: 13-Nov-2017

Test: 

Exec [dbo].[rep.UserPerformanceReport]
	@EventMetaId = 3551
	,@UserId = 335
	,@RequestingUserId = 335

	
*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/


ALTER PROCEDURE [dbo].[rep.UserPerformanceReport]
    (
      --@OrganizationId INT ,
      @EventMetaId INT ,
      @UserId INT = NULL ,
	 -- @FromDate	DATE = NULL,
	 -- @ToDate	DATE = NULL,
      @RequestingUserId INT = NULL 
    
    )
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @useset INT;
		
		
	--==========================
	-- find out activity of the event
	SELECT T.TryoutId, PTA.PBTemplateActivityId, PA.ActivityName , PA.PBActivityId, PAG.AgeGroupId, A.ShortName AS AgeGroupShortName
	INTO #Tmp_PBTemplateActivity
	FROM
		dbo.EventMeta E
	INNER JOIN
		dbo.PBTemplate P
		ON P.PBTemplateId = E.ProgramTemplateId
	INNER JOIN
		Tryouts T
		ON T.EventMetaId = E.EventMetaId
	INNER JOIN
		PBTemplateActivityGroup TAG
		ON P.PBTemplateId = TAG.PBTemplateId
	INNER JOIN
		PBTemplateActivitySection TAS
		ON TAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PTA
		ON TAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
	INNER JOIN
		PBActivity PA
		ON PA.PBActivityId = PTA.PBActivityId
	LEFT JOIN
		PBTemplateAgeGroup PAG
		ON P.PBTemplateId = PAG.PBTemplateId
		AND PAG.DeletedDate IS NULL
	LEFT JOIN
		AgeGroup A
		ON A.GroupId = PAG.AgeGroupId
	WHERE
		E.EventMetaId = @EventMetaId
		AND T.UserId = @UserId
		AND E.DeletedDate IS NULL
		AND P.DeletedDate IS NULL
		AND T.DeletedDate IS NULL
		AND PA.DeletedDate IS NULL;
		
	--============================= CALULATING AVERAGE VALUE, MAX VALUE OF ACTIVITY FOR THE SAME AGE GROUP ========
	--======= VALUE 1 ======
	SELECT PBActivityId, CAST(SUM(SumValue1)/SUM(MeasurementCnt1)  AS NUMERIC(12,2)) AS AvgValue1, MAX(MaxValue1) AS MaxValue1, MIN(MinValue1) AS MinValue1
	INTO #Tmp_Value1
	FROM
	(
	SELECT T.PBActivityId, SUM(PAS.MeasuredValue) AS SumValue1, 
		MAX(PAS.MeasuredValue) AS MaxValue1, 
		MIN(PAS.MeasuredValue) AS MinValue1, 
		COUNT(1) AS MeasurementCnt1
	FROM 
		dbo.PBTemplate P
	INNER JOIN
		PBTemplateActivityGroup TAG
		ON P.PBTemplateId = TAG.PBTemplateId
	INNER JOIN
		PBTemplateActivitySection TAS
		ON TAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PTA
		ON TAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
	INNER JOIN
		PBTemplateAgeGroup PAG
		ON PAG.PBTemplateId = P.PBTemplateId
	INNER JOIN
		#Tmp_PBTemplateActivity T
		ON T.PBActivityId =PTA.PBActivityId
		AND T.AgeGroupId = PAG.AgeGroupId
	INNER JOIN 
		dbo.PlayerActivitySet PAS 
		ON PTA.PBTemplateActivityId = PAS.PBTemplateActivityId
	WHERE 
		PAS.MeasuredValue <> 0 
		AND PAS.MeasuredValue IS NOT NULL
	GROUP BY T.PBActivityId
	UNION ALL
	SELECT T.PBActivityId, SUM(PAM.MeasuredValue) AS SumValue1,
		MAX(PAM.MeasuredValue) AS MaxValue1,
		MIN(PAM.MeasuredValue) AS MinValue1, 
		COUNT(1) AS MeasurementCnt1
	FROM 
		dbo.PBTemplate P
	INNER JOIN
		PBTemplateActivityGroup TAG
		ON P.PBTemplateId = TAG.PBTemplateId
	INNER JOIN
		PBTemplateActivitySection TAS
		ON TAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PTA
		ON TAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
	INNER JOIN
		PBTemplateAgeGroup PAG
		ON PAG.PBTemplateId = P.PBTemplateId
	INNER JOIN
		#Tmp_PBTemplateActivity T
		ON T.PBActivityId =PTA.PBActivityId
		AND T.AgeGroupId = PAG.AgeGroupId
	INNER JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
	WHERE
		PAM.MeasuredValue <> 0
		AND PAM.MeasuredValue IS NOT NULL
	GROUP BY T.PBActivityId) A
	GROUP BY PBActivityId
	
	--======= VALUE 2 ======
	SELECT PBActivityId, CAST(SUM(SumValue2)/SUM(MeasurementCnt2)  AS NUMERIC(12,2)) AS AvgValue2, MAX(MaxValue2) AS MaxValue2, MIN(MinValue2) AS MinValue2
	INTO #Tmp_Value2
	FROM
	(
	SELECT T.PBActivityId, SUM(PAS.MeasuredValue2) AS SumValue2, 
		MAX(PAS.MeasuredValue2) AS MaxValue2, 
		MIN(PAS.MeasuredValue2) AS MinValue2, 
		COUNT(1) AS MeasurementCnt2
	FROM 
		dbo.PBTemplate P
	INNER JOIN
		PBTemplateActivityGroup TAG
		ON P.PBTemplateId = TAG.PBTemplateId
	INNER JOIN
		PBTemplateActivitySection TAS
		ON TAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PTA
		ON TAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
	INNER JOIN
		PBTemplateAgeGroup PAG
		ON PAG.PBTemplateId = P.PBTemplateId
	INNER JOIN
		#Tmp_PBTemplateActivity T
		ON T.PBActivityId =PTA.PBActivityId
		AND T.AgeGroupId = PAG.AgeGroupId
	INNER JOIN 
		dbo.PlayerActivitySet PAS 
		ON PTA.PBTemplateActivityId = PAS.PBTemplateActivityId
	WHERE 
		PAS.MeasuredValue2 <> 0 
		AND PAS.MeasuredValue2 IS NOT NULL
	GROUP BY T.PBActivityId
	UNION ALL
	SELECT T.PBActivityId, SUM(PAM.MeasuredValue2) AS SumValue2,
		MAX(PAM.MeasuredValue2) AS MaxValue2,
		MIN(PAM.MeasuredValue2) AS MinValue2, 
		COUNT(1) AS MeasurementCnt2
	FROM 
		dbo.PBTemplate P
	INNER JOIN
		PBTemplateActivityGroup TAG
		ON P.PBTemplateId = TAG.PBTemplateId
	INNER JOIN
		PBTemplateActivitySection TAS
		ON TAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PTA
		ON TAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
	INNER JOIN
		PBTemplateAgeGroup PAG
		ON PAG.PBTemplateId = P.PBTemplateId
	INNER JOIN
		#Tmp_PBTemplateActivity T
		ON T.PBActivityId =PTA.PBActivityId
		AND T.AgeGroupId = PAG.AgeGroupId
	INNER JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
	WHERE
		PAM.MeasuredValue2 <> 0
		AND PAM.MeasuredValue2 IS NOT NULL
	GROUP BY T.PBActivityId) A
	GROUP BY PBActivityId
	
	--======= VALUE 3 ======
	SELECT PBActivityId, CAST(SUM(SumValue3)/SUM(MeasurementCnt3) AS NUMERIC(12,2)) AS AvgValue3, MAX(MaxValue3) AS MaxValue3, MIN(MinValue3) AS MinValue3
	INTO #Tmp_Value3
	FROM
	(
	SELECT T.PBActivityId, SUM(PAS.MeasuredValue3) AS SumValue3, 
		MAX(PAS.MeasuredValue3) AS MaxValue3, 
		MIN(PAS.MeasuredValue3) AS MinValue3, 
		COUNT(1) AS MeasurementCnt3
	FROM 
		dbo.PBTemplate P
	INNER JOIN
		PBTemplateActivityGroup TAG
		ON P.PBTemplateId = TAG.PBTemplateId
	INNER JOIN
		PBTemplateActivitySection TAS
		ON TAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PTA
		ON TAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
	INNER JOIN
		PBTemplateAgeGroup PAG
		ON PAG.PBTemplateId = P.PBTemplateId
	INNER JOIN
		#Tmp_PBTemplateActivity T
		ON T.PBActivityId =PTA.PBActivityId
		AND T.AgeGroupId = PAG.AgeGroupId
	INNER JOIN 
		dbo.PlayerActivitySet PAS 
		ON PTA.PBTemplateActivityId = PAS.PBTemplateActivityId
	WHERE 
		PAS.MeasuredValue3 <> 0 
		AND PAS.MeasuredValue3 IS NOT NULL
	GROUP BY T.PBActivityId
	UNION ALL
	SELECT T.PBActivityId, SUM(PAM.MeasuredValue3) AS SumValue3,
		MAX(PAM.MeasuredValue3) AS MaxValue3,
		MIN(PAM.MeasuredValue3) AS MinValue3, 
		COUNT(1) AS MeasurementCnt3
	FROM 
		dbo.PBTemplate P
	INNER JOIN
		PBTemplateActivityGroup TAG
		ON P.PBTemplateId = TAG.PBTemplateId
	INNER JOIN
		PBTemplateActivitySection TAS
		ON TAG.PBTemplateActivityGroupId = TAS.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PTA
		ON TAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
	INNER JOIN
		PBTemplateAgeGroup PAG
		ON PAG.PBTemplateId = P.PBTemplateId
	INNER JOIN
		#Tmp_PBTemplateActivity T
		ON T.PBActivityId =PTA.PBActivityId
		AND T.AgeGroupId = PAG.AgeGroupId
	INNER JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
	WHERE
		PAM.MeasuredValue3 <> 0
		AND PAM.MeasuredValue3 IS NOT NULL
	GROUP BY T.PBActivityId) A
	GROUP BY PBActivityId
	--=============================		
		
	CREATE TABLE #Tmp_ActivityMeasurement
	(
		PBActivityId INT ,
		ActivityName VARCHAR(100) ,
		MeasuredValue DECIMAL(9,2) ,
		MeasuredValue2 DECIMAL(9,2) ,
		MeasuredValue3 DECIMAL(9,2) 
	);
	
	--====== Activity Measured value from PlayerActivitySet
	INSERT INTO #Tmp_ActivityMeasurement
	( 
		ActivityName,
		PBActivityId,
		MeasuredValue ,
		MeasuredValue2,
		MeasuredValue3
	) 
	SELECT
		TA.ActivityName,
		TA.PBActivityId,
		PAS.MeasuredValue AS MeasuredValue,
		PAS.MeasuredValue2 AS MeasuredValue2,
		PAS.MeasuredValue3 AS MeasuredValue3
	FROM    
		#Tmp_PBTemplateActivity TA
	INNER JOIN 
		dbo.PlayerActivitySet PAS 
		ON TA.PBTemplateActivityId = PAS.PBTemplateActivityId
		AND TA.TryoutId = PAS.TryOutId ;
		
	
	
	--=========	Activity Measured Value from PlayerActivityMeasurement
	INSERT INTO #Tmp_ActivityMeasurement
	( 
		ActivityName,
		PBActivityId,
		MeasuredValue ,
		MeasuredValue2,
		MeasuredValue3
	) 
	SELECT
		TA.ActivityName,
		TA.PBActivityId,
		PAM.MeasuredValue AS MeasuredValue,
		PAM.MeasuredValue2 AS MeasuredValue2,
		PAM.MeasuredValue3 AS MeasuredValue3
	FROM    
		#Tmp_PBTemplateActivity TA
	INNER JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON TA.PBTemplateActivityId = PAM.PBTemplateActivityId
		AND TA.TryoutId = PAM.TryOutId ;
	
	--=============	Unit of Measurement for Event Activities
	SELECT  PA.PBActivityId ,
		PA.ActivityName ,
		MT1.MeasurementName AS MeasuredValue ,
		MT2.MeasurementName AS MeasuredValue2 ,
		MT3.MeasurementName AS MeasuredValue3 ,
		ISNULL(MU1.ShortName, MU1.UnitName) AS MeasuredValueUnit ,
		ISNULL(MU2.ShortName, MU2.UnitName) AS MeasuredValueUnit2 ,
		ISNULL(MU3.ShortName, MU3.UnitName) AS MeasuredValueUnit3,
		PA.IsLowestBest1,
		PA.IsLowestBest2,
		PA.IsLowestBest3
		,V1.AvgValue1
		,V1.MaxValue1
		,V1.MinValue1
		,V2.AvgValue2
		,V2.MaxValue2
		,V2.MinValue2
		,V3.AvgValue3
		,V3.MaxValue3
		,V3.MinValue3
	FROM    
		dbo.PBActivity PA
	INNER JOIN
		#Tmp_PBTemplateActivity TPA
		ON PA.PBActivityId = TPA.PBActivityId
	LEFT JOIN 
		dbo.MeasurementType MT1 
		ON PA.MeasurementTypeId = MT1.TypeId
	LEFT JOIN 
		dbo.MeasurementType MT2 
		ON PA.MeasurementTypeId2 = MT2.TypeId
	LEFT JOIN 
		dbo.MeasurementType MT3 
		ON PA.MeasurementTypeId3 = MT3.TypeId
	LEFT JOIN 
		dbo.MeasurementUnit MU1 
		ON PA.MeasurementUnitId = MU1.MeasurementId
	LEFT JOIN 
		dbo.MeasurementUnit MU2 
		ON PA.MeasurementUnitId2 = MU2.MeasurementId
	LEFT JOIN 
		dbo.MeasurementUnit MU3 
		ON PA.MeasurementUnitId3 = MU3.MeasurementId
	LEFT JOIN
		#Tmp_Value1 V1
		ON PA.PBActivityId = V1.PBActivityId
	LEFT JOIN
		#Tmp_Value2 V2
		ON PA.PBActivityId = V2.PBActivityId
	LEFT JOIN
		#Tmp_Value3 V3
		ON PA.PBActivityId = V3.PBActivityId
    ORDER BY ActivityName;
	
	
	--===== User Activity measurement for the Event
	SELECT PBActivityId,
		MeasuredValue ,
		MeasuredValue2,
		MeasuredValue3
	FROM #Tmp_ActivityMeasurement 
	ORDER BY ActivityName;
	
	DROP TABLE #Tmp_ActivityMeasurement;
	DROP TABLE #Tmp_PBTemplateActivity;
		
	--==========================
			
  END; 