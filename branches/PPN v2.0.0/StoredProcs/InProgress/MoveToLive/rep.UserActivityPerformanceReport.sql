
/* THIS PROCEDURE IS USED FOR Report for Activity
@Created By: Manoj Kumar Shrestha
Created Date: 13-Nov-2017

Test: 

Exec [dbo].[rep.UserActivityPerformanceReport]
	@EventMetaId = 92445
	,@UserId = 1336
	,@RequestingUserId = 335

	
*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/

--drop PROCEDURE [dbo].[rep.UserPerformanceReport]
ALTER PROCEDURE [dbo].[rep.UserActivityPerformanceReport]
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
	, ISNULL(PA.DefaultRankingMeasurement,'1') AS DefaultRankingMeasurement
	,TAG.DisplayOrder AS GroupDisplayOrder, TAS.DisplayOrder AS SectionDisplayOrder, PTA.DisplayOrder AS ActivityDisplayOrder,
	(SELECT UnitDataType FROM MeasurementUnit WHERE MeasurementId = PA.MeasurementUnitId) AS UnitDataType1,
	(SELECT UnitDataType FROM MeasurementUnit WHERE MeasurementId = PA.MeasurementUnitId2) AS UnitDataType2,
	(SELECT UnitDataType FROM MeasurementUnit WHERE MeasurementId = PA.MeasurementUnitId3) AS UnitDataType3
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
		SetOrder 		INT,
		MeasuredValue NVARCHAR(40) ,
		MeasuredValue2 NVARCHAR(40) ,
		MeasuredValue3 NVARCHAR(40),
		MeasuredDate DATETIME,
		DefaultRankingMeasurement VARCHAR(10),
		GroupDisplayOrder INT,
		SectionDisplayOrder INT,
		ActivityDisplayOrder INT
		,UnitDataType1	VARCHAR(10)
		,UnitDataType2	VARCHAR(10)
		,UnitDataType3	VARCHAR(10)
	);
	--SELECT * FROM #Tmp_PBTemplateActivity;
	--====== Activity Measured value from PlayerActivitySet
	INSERT INTO #Tmp_ActivityMeasurement
	( 
		ActivityName,
		PBActivityId,
		SetOrder,
		MeasuredValue ,
		MeasuredValue2,
		MeasuredValue3,
		MeasuredDate,
		DefaultRankingMeasurement,
		GroupDisplayOrder,
		SectionDisplayOrder,
		ActivityDisplayOrder
		,UnitDataType1
		,UnitDataType2
		,UnitDataType3
	) 
	SELECT
		TA.ActivityName,
		TA.PBActivityId,
		PAS.SetOrder,
		FORMAT(PAS.MeasuredValue,ISNULL(TA.UnitDataType1,'N2')) AS MeasuredValue,
		FORMAT(PAS.MeasuredValue2,ISNULL(TA.UnitDataType2,'N2')) AS MeasuredValue2,
		FORMAT(PAS.MeasuredValue3,ISNULL(TA.UnitDataType3,'N2')) AS MeasuredValue3
		,PAS.CreatedDate AS MeasuredDate
		, TA.DefaultRankingMeasurement
		,TA.GroupDisplayOrder,
		TA.SectionDisplayOrder,
		TA.ActivityDisplayOrder
		,TA.UnitDataType1
		,TA.UnitDataType2
		,TA.UnitDataType3
	FROM    
		#Tmp_PBTemplateActivity TA
	INNER JOIN 
		dbo.PlayerActivitySet PAS 
		ON TA.PBTemplateActivityId = PAS.PBTemplateActivityId
		AND TA.TryoutId = PAS.TryOutId 
		AND (PAS.MeasuredValue <> 0 OR PAS.MeasuredValue2 <> 0 OR PAS.MeasuredValue3 <> 0 );
		
	
	
	--=========	Activity Measured Value from PlayerActivityMeasurement
	INSERT INTO #Tmp_ActivityMeasurement
	( 
		ActivityName,
		PBActivityId,
		MeasuredValue ,
		MeasuredValue2,
		MeasuredValue3,
		MeasuredDate,
		DefaultRankingMeasurement,
		GroupDisplayOrder,
		SectionDisplayOrder,
		ActivityDisplayOrder
		,UnitDataType1
		,UnitDataType2
		,UnitDataType3
	) 
	SELECT
		TA.ActivityName,
		TA.PBActivityId,
		FORMAT(PAM.MeasuredValue,ISNULL(TA.UnitDataType1,'N2')) AS MeasuredValue,
		FORMAT(PAM.MeasuredValue2,ISNULL(TA.UnitDataType2,'N2')) AS MeasuredValue2,
		FORMAT(PAM.MeasuredValue3,ISNULL(TA.UnitDataType3,'N2')) AS MeasuredValue3,
		PAM.CreatedDate AS MeasuredDate
		,TA.DefaultRankingMeasurement,
		TA.GroupDisplayOrder,
		TA.SectionDisplayOrder,
		TA.ActivityDisplayOrder
		,TA.UnitDataType1
		,TA.UnitDataType2
		,TA.UnitDataType3
	FROM    
		#Tmp_PBTemplateActivity TA
	INNER JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON TA.PBTemplateActivityId = PAM.PBTemplateActivityId
		AND TA.TryoutId = PAM.TryOutId 
		AND (PAM.MeasuredValue <> 0 OR PAM.MeasuredValue2 <> 0 OR PAM.MeasuredValue3 <> 0 );
	
	--=============	Unit of Measurement for Event Activities
	SELECT DISTINCT PA.PBActivityId ,
		PA.ActivityName ,
		MT1.MeasurementName AS MeasurementName ,
		MT2.MeasurementName AS MeasurementName2 ,
		MT3.MeasurementName AS MeasurementName3 ,
		ISNULL(MU1.ShortName, MU1.UnitName) AS MeasurementUnitName ,
		ISNULL(MU2.ShortName, MU2.UnitName) AS MeasurementUnitName2 ,
		ISNULL(MU3.ShortName, MU3.UnitName) AS MeasurementUnitName3,
		PA.IsLowestBest1,
		PA.IsLowestBest2,
		PA.IsLowestBest3
		,FORMAT(V1.AvgValue1, ISNULL(TPA.UnitDataType1,'N2')) AS AvgValue1
		,FORMAT(V1.MaxValue1, ISNULL(TPA.UnitDataType1,'N2')) AS MaxValue1
		,FORMAT(V1.MinValue1, ISNULL(TPA.UnitDataType1,'N2')) AS MinValue1
		,FORMAT(V2.AvgValue2, ISNULL(TPA.UnitDataType1,'N2')) AS AvgValue2
		,FORMAT(V2.MaxValue2, ISNULL(TPA.UnitDataType1,'N2')) AS MaxValue2
		,FORMAT(V2.MinValue2, ISNULL(TPA.UnitDataType1,'N2')) AS MinValue2
		,FORMAT(V3.AvgValue3, ISNULL(TPA.UnitDataType1,'N2')) AS AvgValue3
		,FORMAT(V3.MaxValue3, ISNULL(TPA.UnitDataType1,'N2')) AS MaxValue3
		,FORMAT(V3.MinValue3, ISNULL(TPA.UnitDataType1,'N2')) AS MinValue3
		,TPA.GroupDisplayOrder,
		TPA.SectionDisplayOrder,
		TPA.ActivityDisplayOrder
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
    ORDER BY TPA.GroupDisplayOrder,
		TPA.SectionDisplayOrder,
		TPA.ActivityDisplayOrder,ActivityName;
	
	
	--===== User Activity measurement for the Event
	SELECT PBActivityId,
		SetOrder,
		MeasuredValue ,
		MeasuredValue2,
		MeasuredValue3,
		DefaultRankingMeasurement
		,UnitDataType1
		,UnitDataType2
		,UnitDataType3
	FROM #Tmp_ActivityMeasurement 
	ORDER BY GroupDisplayOrder,
		SectionDisplayOrder,
		ActivityDisplayOrder,ActivityName, SetOrder,MeasuredDate;
	
	DROP TABLE #Tmp_ActivityMeasurement;
	DROP TABLE #Tmp_PBTemplateActivity;
		
	--==========================
			
  END; 