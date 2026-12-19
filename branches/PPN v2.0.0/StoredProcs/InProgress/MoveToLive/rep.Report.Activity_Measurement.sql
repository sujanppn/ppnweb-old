
/* THIS PROCEDURE IS USED FOR Report for Activity
@Created By: Raj Silwal
Created Date: 06-28-2016

Test: 

Exec [dbo].[rep.Report.Activity_Measurement]
	@OrganizationId	= 2,
	@ActivityId = '130',
	@EventMetaId = 817563
	,@NumOfRow= 10


	,@UserId = 335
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
@Updated By : 
Updated Date : 
Changed Remarks : 
*/

--DROP PROC rep.NHLReport.Activity_Measurement
ALTER PROCEDURE [dbo].[rep.Report.Activity_Measurement]
    (
      @OrganizationId INT ,
      @ActivityId VARCHAR(500) ,
      @EventMetaId INT ,
      @UserId INT = NULL ,
      @RequestingUserId INT = NULL ,
      @NumOfRow INT = 10
    
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE @useset INT ,
            @IsLowestBest INT ,@IsLowestBest2 INT ,@IsLowestBest3 INT ,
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

        --SELECT  *
        --FROM    #temps;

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
              MeasuredValue DECIMAL(12,4) ,
              MeasuredValue2 DECIMAL(12,4) ,
              MeasuredValue3 DECIMAL(12,4) ,
              EvaluationPoint DECIMAL(9,2)
            );

        SELECT  @j = MAX(rownum)
        FROM    #temps;
        WHILE @i <= @j
            BEGIN

				SELECT  @useset = (SELECT TOP 1 PTA.UseSet FROM PBActivity PA
								INNER JOIN dbo.PBTemplateActivity PTA ON PA.PBActivityId = PTA.PBActivityId
								INNER JOIN dbo.PBTemplateActivitySection PAS ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
								INNER JOIN dbo.PBTemplateActivityGroup PTAG ON PTAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
								INNER JOIN dbo.PBTemplate PT ON PT.PBTemplateId = PTAG.PBTemplateId
								INNER JOIN dbo.EventMeta EM ON EM.ProgramTemplateId = PT.PBTemplateId
								WHERE EM.EventMetaId=@EventMetaId AND PA.PBActivityId IN  ( SELECT  pbactivityID
																							  FROM  #temps
																							  WHERE rownum = @i ));

                SELECT
                        @IsLowestBest = PA1.IsLowestBest1
						,@IsLowestBest2 = PA1.IsLowestBest2
						,@IsLowestBest3 = PA1.IsLowestBest3
                FROM    dbo.PBActivity PA1
                WHERE   PA1.PBActivityId IN ( SELECT    pbactivityID
                                              FROM      #temps
                                              WHERE     rownum = @i );
                SELECT  PA.PBActivityId ,
                        PA.ActivityName ,
                        PA.UseSet ,
                        T.TryoutId ,
                        EM.EventMetaId ,
                        PTA.PBTemplateActivityId ,
                        T.UserId ,
                        UI.FullName AS PlayerName ,
                        PAM.EvaluationPoint
						,PA.DefaultRankingMeasurement
                INTO    #tempActivity
                FROM    dbo.PBActivity PA
                        INNER JOIN dbo.PBTemplateActivity PTA ON PA.PBActivityId = PTA.PBActivityId
                        INNER JOIN dbo.PBTemplateActivitySection PAS ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
                        INNER JOIN dbo.PBTemplateActivityGroup PTAG ON PTAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
                        INNER JOIN dbo.PBTemplate PT ON PT.PBTemplateId = PTAG.PBTemplateId
                        INNER JOIN dbo.EventMeta EM ON EM.ProgramTemplateId = PT.PBTemplateId
                        INNER JOIN dbo.Tryouts T ON T.EventMetaId = EM.EventMetaId
                        INNER JOIN dbo.VW_UserProfile UI ON T.UserId = UI.UserId
                        INNER JOIN dbo.PlayerActivityMeasurement PAM ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                              AND T.TryoutId = PAM.TryoutId
                WHERE   PA.PBActivityId IN ( SELECT pbactivityID
                                             FROM   #temps
                                             WHERE  rownum = @i )
                        AND EM.OwnerOrganizationId = @OrganizationId
                        AND ( ISNULL(@EventMetaId, 0) = 0
                              OR EM.EventMetaId = @EventMetaId
                            )
                        --AND ( ISNULL(@SeasonId, 0) = 0
                        --      OR EM.SeasonId = @SeasonId
                        --    )
                        --AND ( ISNULL(@SeasonTeamId, 0) = 0
                        --      OR EM.SeasonTeamId = @SeasonTeamId
                        --    )
                        AND ( ISNULL(@UserId, 0) = 0
                              OR T.UserId = @UserId
                            )
                        AND PA.DeletedDate IS NULL
                        AND PTA.DeletedDate IS NULL
                        AND EM.DeletedDate IS NULL
                        AND T.DeletedDate IS NULL
        --SELECT  *
        --FROM    #tempActivity;
       
                DECLARE @sql1 NVARCHAR(MAX)= 'Insert into #tempPlayer( UserId ,
                          playerName ,
						  ActivityName,
						  PBActivityId,
                          MeasuredValue ,
						  MeasuredValue2,
						  MeasuredValue3,
						  EvaluationPoint
                        ) 
						SELECT' + CASE WHEN @NumOfRow = 0 THEN ' '
                                       ELSE +' TOP '
                                            + CONVERT(VARCHAR, @NumOfRow)
                                  END
                    + ' TAP.UserId ,
                        TAP.PlayerName ,
						TAP.ActivityName,
						TAP.PBActivityId,
                        (CASE WHEN ' + CAST(@IsLowestBest AS VARCHAR(2)) +' = 1 THEN MIN(PAS.MeasuredValue) ELSE MAX(PAS.MeasuredValue) END ) AS MeasuredValue,
                        (CASE WHEN ' + CAST(@IsLowestBest2 AS VARCHAR(2)) +' = 1 THEN MIN(PAS.MeasuredValue2) ELSE MAX(PAS.MeasuredValue2) END ) AS MeasuredValue2,
                        (CASE WHEN ' + CAST(@IsLowestBest3 AS VARCHAR(2)) +' = 1 THEN MIN(PAS.MeasuredValue3) ELSE MAX(PAS.MeasuredValue3) END ) AS MeasuredValue3,
                        MAX(TAP.EvaluationPoint) AS EvaluationPoint
                FROM    #tempActivity TAP
                        INNER JOIN dbo.PlayerActivitySet PAS ON TAP.PBTemplateActivityId = PAS.PBTemplateActivityId
                                                              AND TAP.TryoutId = PAS.TryOutId 
															  group by TAP.UserId, TAP.PlayerName, TAP.ActivityName, TAP.PBActivityId,TAP.EventMetaId
															  ,TAP.DefaultRankingMeasurement
															  order by 
					  ISNULL((CASE WHEN TAP.DefaultRankingMeasurement = 2 AND '
					  + CAST(ISNULL(@IsLowestBest2,0) AS VARCHAR(2)) +' = 0 THEN MAX(PAS.MeasuredValue2)
							WHEN TAP.DefaultRankingMeasurement = 3 AND '
					  + CAST(ISNULL(@IsLowestBest3,0) AS VARCHAR(2)) +' = 0 THEN MAX(PAS.MeasuredValue3)
							WHEN TAP.DefaultRankingMeasurement = 1 AND '
					  + CAST(ISNULL(@IsLowestBest,0) AS VARCHAR(2)) +' = 0 THEN MAX(PAS.MeasuredValue) END) ,1) DESC , 
					 ISNULL( (CASE WHEN TAP.DefaultRankingMeasurement = 2 AND '
					  + CAST(@IsLowestBest2 AS VARCHAR(2)) +' = 1 THEN MIN(PAS.MeasuredValue2)
							WHEN TAP.DefaultRankingMeasurement = 3 AND '
					  + CAST(@IsLowestBest3 AS VARCHAR(2)) +' = 1 THEN MIN(PAS.MeasuredValue3)
							WHEN TAP.DefaultRankingMeasurement = 1 AND '
					  + CAST(@IsLowestBest AS VARCHAR(2)) +' = 1 THEN MIN(PAS.MeasuredValue) END),1)  ASC'

                DECLARE @sql2 NVARCHAR(MAX) = 'Insert into #tempPlayer( UserId ,
                          playerName ,
						  ActivityName,
						  PBActivityId,
                          MeasuredValue ,
						  MeasuredValue2,
						  MeasuredValue3,
						  EvaluationPoint
                        ) 
						SELECT' + CASE WHEN @NumOfRow = 0 THEN ' '
                                       ELSE +' TOP '
                                            + CONVERT(VARCHAR, @NumOfRow)
                                  END
                    + '  TAP.UserId ,
                        TAP.PlayerName ,
						TAP.ActivityName,
						TAP.PBActivityId,
                        (CASE WHEN ' + CAST(@IsLowestBest AS VARCHAR(2)) +' = 1 THEN MIN(PAM.MeasuredValue) ELSE MAX(PAM.MeasuredValue) END ) AS MeasuredValue,
                        (CASE WHEN ' + CAST(@IsLowestBest2 AS VARCHAR(2)) +' = 1 THEN MIN(PAM.MeasuredValue2) ELSE MAX(PAM.MeasuredValue2) END ) AS MeasuredValue2,
                        (CASE WHEN ' + CAST(@IsLowestBest3 AS VARCHAR(2)) +' = 1 THEN MIN(PAM.MeasuredValue3) ELSE MAX(PAM.MeasuredValue3) END ) AS MeasuredValue3,
                        MAX(TAP.EvaluationPoint) AS EvaluationPoint
                FROM    #tempActivity TAP
                        INNER JOIN dbo.PlayerActivityMeasurement PAM ON TAP.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                              AND TAP.TryoutId = PAM.TryOutId group by TAP.UserId, TAP.PlayerName, TAP.ActivityName, TAP.PBActivityId, TAP.EventMetaId,
															  TAP.DefaultRankingMeasurement 
															  order by 
					ISNULL((CASE WHEN TAP.DefaultRankingMeasurement = 2 AND '
					  + CAST(ISNULL(@IsLowestBest2,0) AS VARCHAR(2)) +' = 0 THEN MAX(PAM.MeasuredValue2)
							WHEN TAP.DefaultRankingMeasurement = 3 AND '
					  + CAST(ISNULL(@IsLowestBest3,0) AS VARCHAR(2)) +' = 0 THEN MAX(PAM.MeasuredValue3)
							WHEN TAP.DefaultRankingMeasurement = 1 AND '
					  + CAST(ISNULL(@IsLowestBest,0) AS VARCHAR(2)) +' = 0 THEN MAX(PAM.MeasuredValue) END),1)  DESC , 
					 ISNULL( (CASE WHEN TAP.DefaultRankingMeasurement = 2 AND '
					  + CAST(@IsLowestBest2 AS VARCHAR(2)) +' = 1 THEN MIN(PAM.MeasuredValue2)
							WHEN TAP.DefaultRankingMeasurement = 3 AND '
					  + CAST(@IsLowestBest3 AS VARCHAR(2)) +' = 1 THEN MIN(PAM.MeasuredValue3)
							WHEN TAP.DefaultRankingMeasurement = 1 AND '
					  + CAST(@IsLowestBest AS VARCHAR(2)) +' = 1 THEN MIN(PAM.MeasuredValue) END),1)  ASC';
					  
				--select @sql1
				--SELECT @sql2
					  
                IF ( @useset = 1 )
                    BEGIN
                        EXECUTE sp_executesql @sql1;
                    END;
                ELSE
                    BEGIN
                        EXECUTE sp_executesql @sql2;
                    END;
                                     
        /* if(@IsLowestBest=1)
		BEGIN
		  Delete from #tempPlayer where MeasuredValue=0;
		  --select * from #tempplayer
		END;*/
                SET @i = @i + 1;
                DROP TABLE #tempActivity;
            END;
        SELECT  PA.PBActivityId ,
                PA.ActivityName ,
                MT1.MeasurementName AS MeasuredValue ,
                MT2.MeasurementName AS MeasuredValue2 ,
                MT3.MeasurementName AS MeasuredValue3 ,
                ISNULL(MU1.ShortName, MU1.UnitName) AS MeasuredValueUnit ,
                ISNULL(MU2.ShortName, MU2.UnitName) AS MeasuredValueUnit2 ,
                ISNULL(MU3.ShortName, MU3.UnitName) AS MeasuredValueUnit3
        FROM    dbo.PBActivity PA
                LEFT JOIN dbo.MeasurementType MT1 ON PA.MeasurementTypeId = MT1.TypeId
                LEFT JOIN dbo.MeasurementType MT2 ON PA.MeasurementTypeId2 = MT2.TypeId
                LEFT JOIN dbo.MeasurementType MT3 ON PA.MeasurementTypeId3 = MT3.TypeId
                LEFT JOIN dbo.MeasurementUnit MU1 ON PA.MeasurementUnitId = MU1.MeasurementId
                LEFT JOIN dbo.MeasurementUnit MU2 ON PA.MeasurementUnitId2 = MU2.MeasurementId
                LEFT JOIN dbo.MeasurementUnit MU3 ON PA.MeasurementUnitId3 = MU3.MeasurementId
        WHERE   PA.PBActivityId IN ( SELECT pbactivityID
                                     FROM   #temps ) ORDER BY ActivityName;
        --to remove the value with measured value zero
		
        SELECT   T.RowNumber,T.UserId,T.PBActivityId , T.ActivityName ,T.PlayerName,
            FORMAT(T.MeasuredValue,ISNULL(MU1.UnitDataType,'N2')) AS MeasuredValue ,
			FORMAT(T.MeasuredValue2,ISNULL(MU2.UnitDataType,'N2')) AS MeasuredValue2 ,
			FORMAT(T.MeasuredValue3,ISNULL(MU3.UnitDataType,'N2')) AS MeasuredValue3,
			T.EvaluationPoint ,
			MU1.UnitDataType AS UnitDataType1,
			MU2.UnitDataType AS UnitDataType2,
			MU3.UnitDataType AS UnitDataType3
        FROM    
			#tempPlayer T
		INNER JOIN
			PBActivity PA
			ON PA.PBActivityId = T.PBActivityId
		LEFT JOIN
			MeasurementUnit MU1
			ON MU1.MeasurementId = PA.MeasurementUnitId
		LEFT JOIN
			MeasurementUnit MU2
			ON MU2.MeasurementId = PA.MeasurementUnitId2
		LEFT JOIN
			MeasurementUnit MU3
			ON MU3.MeasurementId = PA.MeasurementUnitId3
		order by RowNumber;
        DROP TABLE #tempPlayer;
        DROP TABLE #temps;					
  


    END; 