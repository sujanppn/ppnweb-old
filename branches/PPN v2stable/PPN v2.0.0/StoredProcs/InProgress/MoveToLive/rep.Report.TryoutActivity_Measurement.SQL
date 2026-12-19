
/* THIS PROCEDURE IS USED FOR Report for Activity
@Created By: Raj Silwal
Created Date: 06-28-2016

Test: 

Exec [dbo].[rep.Report.TryoutActivity_Measurement_V2]
	@OrganizationId	= 29
	,@ActivityId = '202,204,228,229,230,234,866,867,868,869'
	,@EventMetaId = 5979
	,@showAllPlayer = 1
	,@NumOfRow=0
	,@UserId = 335

	--3489/1205,3511/1213
	--@MeasurementTypeId = 9,17
	--@ActivityId = 1199,1198,1197
*/
--Select * from PBactivity Where PBactivityId = 127
--Update PBActivity Set IsLowestBest1 = 1 Where PBactivityId = 127
/*	
@Updated By : Manoj Kumar Shrestha
Updated Date : 	28-Aug-2017
Changed Remarks : UseSet check from PBTemplateActivity rather than PBActivity

@Updated By : 
Updated Date : 
Changed Remarks : 
*/

--DROP PROC rep.NHLReport.Activity_Measurement
ALTER PROCEDURE [dbo].[rep.Report.TryOutActivity_Measurement]
    (
      @OrganizationId INT ,
      @ActivityId VARCHAR(500) ,
      @EventMetaId INT ,
	  @showAllPlayer BIT = 1,
      @UserId INT = NULL ,
      @RequestingUserId INT = NULL ,
      @NumOfRow INT = 0
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE @useset INT ,
            @IsLowestBest INT ,
			@IsLowestBest2 INT ,
			@IsLowestBest3 INT ,
			@MeasurementTypeId2 INT,
			@MeasurementTypeId3 INT,
            @i INT ,
            @j INT;


        SET @i = 1;

        CREATE TABLE #temps
            (
              rownum INT IDENTITY(1, 1) ,
              pbactivityID INT
            );

 
        INSERT  INTO #temps
                ( pbactivityID
                )
                SELECT  CONVERT(INT, items)
                FROM    dbo.SplitBy(@ActivityId, ',');
		
      -- SELECT  * FROM    #temps;

        --SELECT  PA.PBActivityId ,
        --        PA.ActivityName ,
        --        MT1.MeasurementName AS MeasuredValue ,
        --        MT2.MeasurementName AS MeasuredValue2 ,
        --        MT3.MeasurementName AS MeasuredValue3 ,
        --        MU1.UnitName AS MeasuredValueUnit ,
        --        MU2.UnitName AS MeasuredValueUnit2 ,
        --        MU3.UnitName AS MeasuredValueUnit3
        --FROM    dbo.PBActivity PA
        --        LEFT JOIN dbo.MeasurementType MT1 ON PA.MeasurementTypeId = MT1.TypeId
        --        LEFT JOIN dbo.MeasurementType MT2 ON PA.MeasurementTypeId2 = MT2.TypeId
        --        LEFT JOIN dbo.MeasurementType MT3 ON PA.MeasurementTypeId3 = MT3.TypeId
        --        LEFT JOIN dbo.MeasurementUnit MU1 ON PA.MeasurementUnitId = MU1.MeasurementId
        --        LEFT JOIN dbo.MeasurementUnit MU2 ON PA.MeasurementUnitId2 = MU2.MeasurementId
        --        LEFT JOIN dbo.MeasurementUnit MU3 ON PA.MeasurementUnitId3 = MU3.MeasurementId
        --WHERE   PA.PBActivityId IN ( SELECT pbactivityID
        --                             FROM   #temps );

        CREATE TABLE #tempPlayer
            (
			  RowNumber int Identity,
              UserId INT ,
              PBActivityId INT ,
              ActivityName VARCHAR(100) ,
              PlayerName VARCHAR(100) ,
              MeasuredValue DECIMAL(9,2) ,
              MeasuredValue2 DECIMAL(9,2) ,
              MeasuredValue3 DECIMAL(9,2) ,
              EvaluationPoint DECIMAL(9,2),
			  ActivityRank INT,
			  ActivityRank2 INT,
			  ActivityRank3 INT,
			  DefaultRankingMeasurement VARCHAR(10),
			  IsLowestBest1	BIT,
			  IsLowestBest2	BIT,
			IsLowestBest3	BIT
            );
		CREATE TABLE #tempPlayer2
            (
              UserId INT ,
              PBActivityId INT ,
              ActivityName VARCHAR(100) ,
              PlayerName VARCHAR(100) ,
              MeasuredValue DECIMAL(9,2) ,
              MeasuredValue2 DECIMAL(9,2) ,
              MeasuredValue3 DECIMAL(9,2) ,
              EvaluationPoint DECIMAL(9,2),
			  ActivityRank INT,
			  ActivityRank2 INT,
			  ActivityRank3 INT,
			  DefaultRankingMeasurement VARCHAR(10),
			  IsLowestBest1	BIT,
			  IsLowestBest2	BIT,
			IsLowestBest3	BIT
            );
   
	/*SELECT  PA1.PBActivityId, PA1.IsLowestBest1,
			PA1.IsLowestBest2,
			PA1.IsLowestBest3,
			PA1.MeasurementTypeId2,
			PA1.MeasurementTypeId3
	FROM    dbo.PBActivity PA1
	WHERE   PA1.PBActivityId IN ( SELECT    PBactivityId
								  FROM      #temps);
								  
	SELECT PA.PBActivityId, PA.UseSet                         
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
	WHERE
		EM.EventMetaId = @EventMetaId
		AND PA.PBActivityId = ( SELECT    pbactivityID
								  FROM      #temps)*/
								  
								 
	SELECT  PA.PBActivityId ,
			PA.ActivityName ,
			PTA.UseSet ,
			T.TryoutId ,
			EM.EventMetaId ,
			PTA.PBTemplateActivityId ,
			T.UserId ,
			UI.FullName AS PlayerName ,
			PAM.EvaluationPoint,
			ISNULL(PA.DefaultRankingMeasurement,1) AS DefaultRankingMeasurement,
			PA.IsLowestBest1,
			PA.IsLowestBest2,
			PA.IsLowestBest3,
			PA.MeasurementTypeId,
			PA.MeasurementTypeId2,
			PA.MeasurementTypeId3
	INTO #tempActivity
	FROM    
		dbo.PBActivity PA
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
	INNER JOIN dbo.EditionCategory EC
		ON UI.EditionCategoryId = EC.EditionCategoryId
	LEFT JOIN 
		dbo.PlayerActivityMeasurement PAM 
		ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
		AND T.TryoutId = PAM.TryoutId
	WHERE   PA.PBActivityId IN ( SELECT pbactivityID
								 FROM   #temps)
			AND EM.OwnerOrganizationId = @OrganizationId
			AND EC.ShortName = 'PL'
			AND ( ISNULL(@EventMetaId, 0) = 0
				  OR EM.EventMetaId = @EventMetaId
				)
			AND PA.DeletedDate IS NULL
			AND PTA.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND T.DeletedDate IS NULL;
	
	-- GET FROM PlayerActivitySet
	Insert into #tempPlayer
	( UserId ,playerName ,ActivityName,PBActivityId,MeasuredValue ,MeasuredValue2,MeasuredValue3,EvaluationPoint,
	ActivityRank,ActivityRank2, ActivityRank3,DefaultRankingMeasurement,IsLowestBest1,IsLowestBest2,IsLowestBest3) 
	SELECT 
		TAP.UserId ,
		TAP.PlayerName ,
		TAP.ActivityName,
		TAP.PBActivityId,
		(CASE WHEN TAP.IsLowestBest1 = 1 THEN MIN(PAS.MeasuredValue) /*OVER (PARTITION BY TAP.PBActivityId,TAP.UserId)*/ 
			ELSE MAX(PAS.MeasuredValue) /*OVER (PARTITION BY TAP.PBActivityId,TAP.UserId)*/  END) AS MeasuredValue,
		(CASE WHEN TAP.IsLowestBest2 = 1 THEN MIN(PAS.MeasuredValue2)
		ELSE MAX(PAS.MeasuredValue2)  END) AS MeasuredValue2,
		(CASE WHEN TAP.IsLowestBest3 = 1 THEN MIN(PAS.MeasuredValue3) 
		ELSE MAX(PAS.MeasuredValue3)   END) AS MeasuredValue3,
		MAX(TAP.EvaluationPoint)   AS EvaluationPoint,
		null,
		null,
		null,
		TAP.DefaultRankingMeasurement,
		TAP.IsLowestBest1,
		TAP.IsLowestBest2,
		TAP.IsLowestBest3
	FROM    
		#tempActivity TAP
	LEFT JOIN 
		dbo.PlayerActivitySet PAS 
		ON TAP.PBTemplateActivityId = PAS.PBTemplateActivityId
		AND TAP.TryoutId = PAS.TryOutId 
	WHERE
		TAP.UseSet = 1
		--AND (CASE WHEN TAP.DefaultRankingMeasurement = 1 THEN TAP.IsLowestBest1  WHEN 
	GROUP BY TAP.UserId, TAP.PlayerName, TAP.ActivityName, TAP.PBActivityId,TAP.EventMetaId	,TAP.DefaultRankingMeasurement
		,TAP.IsLowestBest1,	TAP.IsLowestBest2,	TAP.IsLowestBest3
	
	--======== GET FROM PlayerActivityMeasurement
	Insert into #tempPlayer
	( UserId ,playerName ,ActivityName,PBActivityId,MeasuredValue ,MeasuredValue2,MeasuredValue3,EvaluationPoint,
	ActivityRank,ActivityRank2, ActivityRank3,DefaultRankingMeasurement,IsLowestBest1,IsLowestBest2,IsLowestBest3) 
	SELECT 
		TAP.UserId ,
		TAP.PlayerName ,
		TAP.ActivityName,
		TAP.PBActivityId,
		(CASE WHEN TAP.IsLowestBest1 = 1 THEN MIN(PAM.MeasuredValue) 
			ELSE MAX(PAM.MeasuredValue)   END) AS MeasuredValue,
		(CASE WHEN TAP.IsLowestBest2 = 1 THEN MIN(PAM.MeasuredValue2)  
		ELSE MAX(PAM.MeasuredValue2)  END) AS MeasuredValue2,
		(CASE WHEN TAP.IsLowestBest3 = 1 THEN MIN(PAM.MeasuredValue3) 
		ELSE MAX(PAM.MeasuredValue3)   END) AS MeasuredValue3,
		MAX(TAP.EvaluationPoint)  AS EvaluationPoint,
		null,
		null,
		null,
		TAP.DefaultRankingMeasurement,
		TAP.IsLowestBest1,
		TAP.IsLowestBest2,
		TAP.IsLowestBest3
	FROM    
		#tempActivity TAP
	LEFT JOIN dbo.PlayerActivityMeasurement PAM 
		ON TAP.PBTemplateActivityId = PAM.PBTemplateActivityId
        AND TAP.TryoutId = PAM.TryOutId
	WHERE
		TAP.UseSet = 0 OR TAP.UseSet IS NULL
		--AND (CASE WHEN TAP.DefaultRankingMeasurement = 1 THEN TAP.IsLowestBest1  WHEN 
	GROUP BY TAP.UserId, TAP.PlayerName, TAP.ActivityName, TAP.PBActivityId,TAP.EventMetaId	,TAP.DefaultRankingMeasurement
		,TAP.IsLowestBest1,	TAP.IsLowestBest2,	TAP.IsLowestBest3	
		
	-- TO GET DISTICT Activity and user's data (NOTE measured value and evaluation point may not be from same one data)
	Insert into #tempPlayer2
	( UserId ,playerName ,ActivityName,PBActivityId,MeasuredValue ,MeasuredValue2,MeasuredValue3,EvaluationPoint,
	ActivityRank,ActivityRank2, ActivityRank3,DefaultRankingMeasurement,IsLowestBest1,IsLowestBest2,IsLowestBest3) 
	SELECT UserId ,playerName ,ActivityName,PBActivityId
	,(CASE WHEN IsLowestBest1 = 1 THEN MIN(MeasuredValue) ELSE MAX(MeasuredValue) END)
	,(CASE WHEN IsLowestBest2 = 1 THEN MIN(MeasuredValue2) ELSE MAX(MeasuredValue2) END)
	,(CASE WHEN IsLowestBest3 = 1 THEN MIN(MeasuredValue3) ELSE MAX(MeasuredValue3) END)
	,MAX(EvaluationPoint),
	NULL,NULL, NULL
	,DefaultRankingMeasurement,IsLowestBest1,IsLowestBest2,IsLowestBest3
	FROM
		#tempPlayer
	GROUP BY UserId ,playerName ,ActivityName,PBActivityId,
	DefaultRankingMeasurement,IsLowestBest1,IsLowestBest2,IsLowestBest3
	
	--======== ADD RAKING ACCORDING TO MEASURED VALUE FOR EACH ACTIVITY=====
	
	SELECT UserId ,playerName ,ActivityName,PBActivityId,MeasuredValue ,MeasuredValue2,MeasuredValue3,EvaluationPoint,
	(CASE WHEN MeasuredValue IS NOT NULL THEN
		(CASE WHEN IsLowestBest1 = 1 
			THEN RANK() OVER (PARTITION BY PBActivityId ORDER BY (CASE WHEN MeasuredValue IS NULL THEN 1 ELSE 0 END) ASC, MeasuredValue ASC)
			ELSE RANK() OVER (PARTITION BY PBActivityId ORDER BY MeasuredValue DESC) END)
		ELSE COUNT(UserId) OVER (PARTITION BY PBActivityId) /*(SELECT COUNT(DISTINCT t.UserId) FROM #tempPlayer t WHERE t.PBActivityId = T2.PBActivityId)*/ END)	
		AS ActivityRank
	
	,(CASE WHEN MeasuredValue2 IS NOT NULL THEN
		(CASE WHEN IsLowestBest2 = 1 
			THEN RANK() OVER (PARTITION BY PBActivityId ORDER BY (CASE WHEN MeasuredValue2 IS NULL THEN 1 ELSE 0 END) ASC,MeasuredValue2 ASC)
			ELSE RANK() OVER (PARTITION BY PBActivityId ORDER BY MeasuredValue2 DESC) END)
		ELSE COUNT(UserId) OVER (PARTITION BY PBActivityId) END)		
		AS ActivityRank2
		
	,(CASE WHEN MeasuredValue3 IS NOT NULL THEN
		(CASE WHEN IsLowestBest3 = 1 
			THEN RANK() OVER (PARTITION BY PBActivityId ORDER BY (CASE WHEN MeasuredValue3 IS NULL THEN 1 ELSE 0 END) ASC, MeasuredValue3 ASC)
			ELSE RANK() OVER (PARTITION BY PBActivityId ORDER BY MeasuredValue3 DESC) END)
		ELSE COUNT(UserId) OVER (PARTITION BY PBActivityId) END)		
		AS ActivityRank3
	,DefaultRankingMeasurement,IsLowestBest1,IsLowestBest2,IsLowestBest3
	INTO 
		#tempPlayer3
	FROM
		#tempPlayer2 T2;
		
	SELECT UserId,PBActivityId, ActivityName,  PlayerName, MeasuredValue, MeasuredValue2, MeasuredValue3, EvaluationPoint
		,ActivityRank,ActivityRank2, ActivityRank3,DefaultRankingMeasurement
	FROM 
		#tempPlayer3
	WHERE
		( ISNULL(@UserId, 0) = 0
		   OR UserId = @UserId)
	ORDER BY  ActivityName;
	
	DROP TABLE #tempPlayer;
	DROP TABLE #tempPlayer2;
	DROP TABLE #tempPlayer3;
	DROP TABLE #tempActivity;
	
END;