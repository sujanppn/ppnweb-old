/* THIS PROCEDURE IS USED FOR Report for Activity
@Created By: Raj Silwal
Created Date: 06-28-2016

Test: 

Exec [dbo].[rep.Report.Activity_Measurement_Trial]
	@OrganizationId	= 2,
	@ActivityId = '1173',
	@EventMetaId = 3749

Exec [dbo].[rep.PlayerPerformanceForEvent]
	@OrganizationId	= 2,
	@ActivityId = '1206,1205',
	@EventMetaId = 3759
	,@UserId = 7
	,@ResultSet=1
	,@NumOfRow=0
	
	,@MeasurementTypeId = 1
	,@LowestValueAtTop=1
	,@SeasonTeamId=111
	,@SeasonId=51
	,@Field='Userid'

	--3489/1205,3511/1213
	--@MeasurementTypeId = 9,17
	--@ActivityId = 1199,1198,1197
*/
/*	
@Updated By : Manoj Kumar Shrestha
Updated Date : 22-Nov-2017
Changed Remarks : Use Set Check in PbTemplateActivity rather than PBActivity and Measured Value Zero is also consider as logged value
*/

--DROP PROC rep.NHLReport.Activity_Measurement
ALTER PROCEDURE [dbo].[rep.PlayerPerformanceForEvent]
    (
      @OrganizationId INT ,
      @ActivityId VARCHAR(500) ,
      @EventMetaId INT ,
      @UserId INT = NULL ,
      @RequestingUserId INT = NULL ,
      @NumOfRow INT = 10,
      @ResultSet Int=2
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
    SET NOCOUNT ON;
	
	/*print @OrganizationId 
	print @ActivityId
	print @EventMetaId
	print @UserId
	print @RequestingUserId
	print @NumOfRow 
	print @ResultSet*/

 
    SELECT CONVERT(INT, items) as PBActivityId into #temps FROM dbo.SplitBy(@ActivityId, ',');
	--select * from #temps
    CREATE TABLE #tempPlayer
        (
			RowNumber int Identity,
            UserId INT ,
            PBActivityId INT ,
            ActivityName VARCHAR(100) ,
            PlayerName VARCHAR(100) ,
            MeasuredValue NVARCHAR(40) ,
            MeasuredValue2 NVARCHAR(40) ,
            MeasuredValue3 NVARCHAR(40) ,
            EvaluationPoint DECIMAL(9,2),
			MeasurementType VARCHAR(50),
			MeasurementType2 VARCHAR(50),
			MeasurementType3 VARCHAR(50),
			MeasurementUnit VARCHAR(50),
			MeasurementUnit2 VARCHAR(50),
			MeasurementUnit3 VARCHAR(50),
			MeasuredDate	DATETIME2,
			ColorCode		VARCHAR(12),
			GroupDisplayOrder INT,
			SectionDisplayOrder INT,
			ActivityDisplayOrder INT
			,UnitDataType1 VARCHAR(10)
			,UnitDataType2 VARCHAR(10)
			,UnitDataType3 VARCHAR(10)
			--ActivityRank INT,
			--ActivityRank2 INT,
			--ActivityRank3 INT
        );

	Insert into #tempPlayer(PBActivityId, ActivityName, MeasurementType,MeasurementType2,MeasurementType3,MeasurementUnit,MeasurementUnit2,MeasurementUnit3,
	UserId, PlayerName, MeasuredValue, MeasuredValue2, MeasuredValue3, EvaluationPoint,MeasuredDate,ColorCode
	,GroupDisplayOrder,SectionDisplayOrder,ActivityDisplayOrder,UnitDataType1,UnitDataType2,UnitDataType3) 
    SELECT   PA.PBActivityId,
            PA.ActivityName,
			MT.MeasurementName,
			MT2.MeasurementName,
			MT3.MeasurementName,
			MU.ShortName,
			MU2.ShortName,
			MU3.ShortName,
            T.UserId ,
            UI.FullName AS PlayerName,
			/*(CASE WHEN PA.IsLowestBest1 = 1 THEN (CASE WHEN PAS.MeasuredValue is null THEN NULL ELSE PAS.MeasuredValue END )ElSE PAS.MeasuredValue END) AS MeasuredValue,*/
			FORMAT(PAS.MeasuredValue,ISNULL(MU.UnitDataType,'')) AS MeasuredValue,
			FORMAT(PAS.MeasuredValue2,ISNULL(MU2.UnitDataType,'')) AS MeasuredValue2,
            FORMAT(PAS.MeasuredValue3,ISNULL(MU3.UnitDataType,'')) AS MeasuredValue3,
            PAM.EvaluationPoint AS EvaluationPoint
			,PAS.CreatedDate AS MeasuredDate
			,EC.EvaluationColor AS ColorCode
			,PTAG.DisplayOrder AS GroupDisplayOrder
			,PTAS.DisplayOrder AS SectionDisplayOrder
			,PTA.DisplayOrder AS ActivityDisplayOrder
			,MU.UnitDataType AS UnitDataType1
			,MU2.UnitDataType AS UnitDataType2
			,MU3.UnitDataType AS UnitDataType3
			--CASE WHEN PA.IsLowestBest1 = 1 THEN ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAS.MeasuredValue) ELSE ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAS.MeasuredValue DESC) END,
			--CASE WHEN PA.IsLowestBest2 = 1 THEN ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAS.MeasuredValue2) ELSE ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAS.MeasuredValue2 DESC) END,
			--CASE WHEN PA.IsLowestBest3 = 1 THEN ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAS.MeasuredValue3) ELSE ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAS.MeasuredValue3 DESC) END
		FROM dbo.PBActivity PA
		    LEFT JOIN dbo.MeasurementType MT ON PA.MeasurementTypeId = MT.TypeId	
			LEFT JOIN dbo.MeasurementType MT2 ON PA.MeasurementTypeId2 = MT2.TypeId	
			LEFT JOIN dbo.MeasurementType MT3 ON PA.MeasurementTypeId3 = MT3.TypeId	
			LEFT JOIN dbo.MeasurementUnit MU ON PA.MeasurementUnitId = MU.MeasurementId	
			LEFT JOIN dbo.MeasurementUnit MU2 ON PA.MeasurementUnitId2 = MU2.MeasurementId	
			LEFT JOIN dbo.MeasurementUnit MU3 ON PA.MeasurementUnitId3 = MU3.MeasurementId	 
			INNER JOIN #temps Tmp on PA.PBActivityId = Tmp.pbactivityID
            INNER JOIN dbo.PBTemplateActivity PTA ON PA.PBActivityId = PTA.PBActivityId
            INNER JOIN dbo.PBTemplateActivitySection PTAS ON PTA.PBTemplateActivitySectionId = PTAS.PBTemplateActivitySectionId
            INNER JOIN dbo.PBTemplateActivityGroup PTAG ON PTAG.PBTemplateActivityGroupId = PTAS.PBTemplateActivityGroupId
            INNER JOIN dbo.PBTemplate PT ON PT.PBTemplateId = PTAG.PBTemplateId
            INNER JOIN dbo.EventMeta EM ON EM.ProgramTemplateId = PT.PBTemplateId
            INNER JOIN dbo.Tryouts T ON T.EventMetaId = EM.EventMetaId
            INNER JOIN dbo.VW_UserProfile UI ON T.UserId = UI.UserId
            INNER JOIN dbo.PlayerActivityMeasurement PAM ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                    AND T.TryoutId = PAM.TryoutId
			LEFT JOIN dbo.PlayerActivitySet PAS ON PTA.PBTemplateActivityId = PAS.PBTemplateActivityId
                                                    AND T.TryoutId = PAS.TryOutId
			LEFT JOIN
				EvaluationScoreSettings ES
				ON ES.OrganizationId = EM.OwnerOrganizationId
				AND ES.DeletedDate IS NULL
			LEFT JOIN
				EvaluationScoreColor EC
				ON ES.EvaluationScoreSettingsId = EC.EvaluationScoreSettingsId
				AND EC.EvaluationPoint = PAM.EvaluationPoint
				AND EC.DeletedDate IS NULL
			
			
        WHERE EM.OwnerOrganizationId = @OrganizationId
            AND ( ISNULL(@EventMetaId, 0) = 0
                    OR EM.EventMetaId = @EventMetaId)
            AND ( ISNULL(@UserId, 0) = 0
                    OR T.UserId = @UserId
                )
			AND PTA.UseSet = 1
			--AND PAS.MeasuredValue != 0
			--AND PAS.MeasuredValue2 != 0
			--AND PAS.MeasuredValue3 != 0
            AND PA.DeletedDate IS NULL
            AND PTA.DeletedDate IS NULL
            AND EM.DeletedDate IS NULL
			AND PAM.DeletedDate IS NULL
            AND T.DeletedDate IS NULL
		--GROUP by T.UserId, UI.FirstName, UI.LastName, PA.ActivityName, PA.PBActivityId,EM.EventMetaId, PA.IsLowestBest1, PA.IsLowestBest2, PA.IsLowestBest3

	UNION 
				
    SELECT   PA.PBActivityId ,
            PA.ActivityName ,
			MT.MeasurementName,
			MT2.MeasurementName,
			MT3.MeasurementName,
			MU.ShortName,
			MU2.ShortName,
			MU3.ShortName,
            T.UserId ,
            UI.FullName AS PlayerName,
			/*CASE WHEN PA.IsLowestBest1 = 1 THEN CASE WHEN PAM.MeasuredValue is null THEN NULL ELSE PAM.MeasuredValue END ElSE PAM.MeasuredValue END AS MeasuredValue,*/
			FORMAT((CASE WHEN PA.measurementtypeid is null THEN 0 ElSE PAM.MeasuredValue END),ISNULL(MU.UnitDataType,''))  AS MeasuredValue,
			FORMAT((CASE WHEN PA.measurementtypeid2 is null THEN 0 ElSE PAM.MeasuredValue2 END),ISNULL(MU2.UnitDataType,'')) AS MeasuredValue2,
            FORMAT((CASE WHEN PA.measurementtypeid3 is null THEN 0 ElSE PAM.MeasuredValue3 END),ISNULL(MU3.UnitDataType,'')) AS MeasuredValue3,
            PAM.EvaluationPoint AS EvaluationPoint
			,PAM.CreatedDate AS MeasuredDate
			,EC.EvaluationColor AS ColorCode
			,PTAG.DisplayOrder AS GroupDisplayOrder
			,PTAS.DisplayOrder AS SectionDisplayOrder
			,PTA.DisplayOrder AS ActivityDisplayOrder
			,MU.UnitDataType AS UnitDataType1
			,MU2.UnitDataType AS UnitDataType2
			,MU3.UnitDataType AS UnitDataType3
			--CASE WHEN PA.IsLowestBest1 = 1 THEN ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAM.MeasuredValue) ELSE ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAM.MeasuredValue DESC) END,
			--CASE WHEN PA.IsLowestBest2 = 1 THEN ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAM.MeasuredValue2) ELSE ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAM.MeasuredValue2 DESC) END,
			--CASE WHEN PA.IsLowestBest3 = 1 THEN ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAM.MeasuredValue3) ELSE ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAM.MeasuredValue3 DESC) END
		FROM dbo.PBActivity PA
		    LEFT JOIN dbo.MeasurementType MT ON PA.MeasurementTypeId = MT.TypeId	
			LEFT JOIN dbo.MeasurementType MT2 ON PA.MeasurementTypeId2 = MT2.TypeId	
			LEFT JOIN dbo.MeasurementType MT3 ON PA.MeasurementTypeId3 = MT3.TypeId	
			LEFT JOIN dbo.MeasurementUnit MU ON PA.MeasurementUnitId = MU.MeasurementId	
			LEFT JOIN dbo.MeasurementUnit MU2 ON PA.MeasurementUnitId2 = MU2.MeasurementId	
			LEFT JOIN dbo.MeasurementUnit MU3 ON PA.MeasurementUnitId3 = MU3.MeasurementId	 
			INNER JOIN #temps Tmp on PA.PBActivityId = Tmp.pbactivityID
            INNER JOIN dbo.PBTemplateActivity PTA ON PA.PBActivityId = PTA.PBActivityId
            INNER JOIN dbo.PBTemplateActivitySection PTAS ON PTA.PBTemplateActivitySectionId = PTAS.PBTemplateActivitySectionId
            INNER JOIN dbo.PBTemplateActivityGroup PTAG ON PTAG.PBTemplateActivityGroupId = PTAS.PBTemplateActivityGroupId
            INNER JOIN dbo.PBTemplate PT ON PT.PBTemplateId = PTAG.PBTemplateId
            INNER JOIN dbo.EventMeta EM ON EM.ProgramTemplateId = PT.PBTemplateId
            INNER JOIN dbo.Tryouts T ON T.EventMetaId = EM.EventMetaId
            INNER JOIN dbo.VW_UserProfile UI ON T.UserId = UI.UserId
			INNER JOIN dbo.PlayerActivityMeasurement PAM ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                    AND T.TryoutId = PAM.TryOutId 
			LEFT JOIN
				EvaluationScoreSettings ES
				ON ES.OrganizationId = EM.OwnerOrganizationId
				AND ES.DeletedDate IS NULL
			LEFT JOIN
				EvaluationScoreColor EC
				ON ES.EvaluationScoreSettingsId = EC.EvaluationScoreSettingsId
				AND EC.EvaluationPoint = PAM.EvaluationPoint
				AND EC.DeletedDate IS NULL
			
        WHERE EM.OwnerOrganizationId = @OrganizationId
            AND ( ISNULL(@EventMetaId, 0) = 0
                    OR EM.EventMetaId = @EventMetaId)
            AND ( ISNULL(@UserId, 0) = 0
                    OR T.UserId = @UserId
                )
			AND ISNULL(PTA.UseSet,0) = 0
			--AND PAM.MeasuredValue != 0
			--AND PAM.MeasuredValue2 != 0
			--AND PAM.MeasuredValue3 != 0
            AND PA.DeletedDate IS NULL
            AND PTA.DeletedDate IS NULL
            AND EM.DeletedDate IS NULL
            AND T.DeletedDate IS NULL
		--GROUP by T.UserId, UI.FirstName, UI.LastName, PA.ActivityName, PA.PBActivityId,EM.EventMetaId, PA.IsLowestBest1, PA.IsLowestBest2, PA.IsLowestBest3
		--order by UI.FirstName, UI.LastName

	--SELECT * FROM #tempPlayer order by PBActivityId, PlayerName
	
	--SELECT * into ##tmpplayer FROM #tempPlayer 
	
	SELECT USERID,PLAYERNAME,PBACTIVITYID,ACTIVITYNAME, MeasurementType,MeasurementType2,MeasurementType3,MeasurementUnit,MeasurementUnit2,MeasurementUnit3,
		'[' +
	STUFF((SELECT ',"' + ISNULL(MEASUREDVALUE,'N/A') + '"' FROM #TEMPPLAYER T1
	 WHERE T1.PBACTIVITYID=T3.PBACTIVITYID ORDER BY MeasuredDate
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
	),1,1,'') + ']' AS MEASUREDVALUE
	, '[' +
	STUFF((SELECT ',"' + ISNULL(MEASUREDVALUE2,'N/A') + '"'  FROM #TEMPPLAYER T1
	 WHERE T1.PBACTIVITYID=T3.PBACTIVITYID ORDER BY MeasuredDate
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
	),1,1,'') + ']' AS MEASUREDVALUE2
	, '[' +
	STUFF((SELECT ',"' + ISNULL(MEASUREDVALUE3,'N/A') + '"'   FROM #TEMPPLAYER T1
	 WHERE T1.PBACTIVITYID=T3.PBACTIVITYID ORDER BY MeasuredDate
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
	),1,1,'') + ']' AS MEASUREDVALUE3
	, '[' +
	STUFF((SELECT ',{ "Score":' + ISNULL(CAST(ISNULL(EVALUATIONPOINT,-1) AS VARCHAR),'N/A') + ', '
		+ '"Code":"' +ISNULL(ColorCode,'NULL') + '"}' FROM #TEMPPLAYER T1
	 WHERE T1.PBACTIVITYID=T3.PBACTIVITYID ORDER BY MeasuredDate
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
	),1,1,'') + ']' EVALUATIONPOINT
	,GroupDisplayOrder,SectionDisplayOrder,ActivityDisplayOrder, UnitDataType1, UnitDataType2, UnitDataType3
	/*, '[' +
	STUFF((SELECT ',"' + ISNULL(ColorCode,'NULL') + '"' FROM #TEMPPLAYER T1
	 WHERE T1.PBACTIVITYID=T3.PBACTIVITYID ORDER BY MeasuredDate
	FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
	),1,1,'') + ']' ColorCode*/
	 INTO #TEMPOUTPUT FROM #TEMPPLAYER T3 
	 
	SELECT DISTINCT * FROM #TEMPOUTPUT ORDER BY PlayerName;

	/*SELECT * FROM #TEMPOUTPUT GROUP BY USERID,PLAYERNAME,PBACTIVITYID,ACTIVITYNAME, MEASUREDVALUE,MEASUREDVALUE2,MEASUREDVALUE3,EVALUATIONPOINT, MeasurementType,MeasurementType2,MeasurementType3,MeasurementUnit,MeasurementUnit2,MeasurementUnit3
	,GroupDisplayOrder,SectionDisplayOrder,ActivityDisplayOrder
	ORDER BY PlayerName*/

	drop table #tempPlayer;
	DROP TABLE #TEMPOUTPUT;
END; 