

/* THIS PROCEDURE IS USED FOR Report for Activity
@Created By: Raj Silwal
Created Date: 06-28-2016

Test: 

Exec [dbo].[rep.Activity_History]
	@OrganizationId = 2 ,
    @ActivityId = 126 ,
	@SeasonTeamId = 111,
    @UserId = null ,
	@EndDate = null
	,@RequestingUserId = 3
	,@StartDate = null
    --@StartDate DATETIME = NULL ,
    --@EndDate DATETIME = NULL ,
    
*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/

--DROP PROC rep.Activity_History
ALTER PROCEDURE [dbo].[rep.Activity_History]
    (
      @OrganizationId INT ,
      @ActivityId INT ,
      @UserId VARCHAR(500)= '',
      @StartDate DATETIME = NULL ,
      @EndDate DATETIME = NULL ,
      @SeasonTeamId INT ,
      @RequestingUserId INT = NULL
    
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE @useset INT;
        CREATE TABLE #tempPlayer
            (
              UserId INT ,
              PBActivityId INT ,
              ActivityName VARCHAR(100) ,
              PlayerName VARCHAR(100) ,
              MeasuredValue DECIMAL(9,2) ,
              MeasuredValue2 DECIMAL(9,2) ,
              MeasuredValue3 DECIMAL(9,2) ,
              EvaluationPoint DECIMAL,
			  CreatedDate DATETIME
            );

        SELECT  @useset = PA1.UseSet
        FROM    dbo.PBActivity PA1
        WHERE   PA1.PBActivityId = @ActivityId;

        --SELECT  @j = MAX(rownum)
        --FROM    #temps;
        
                
        SELECT  PA.PBActivityId ,
                PA.ActivityName ,
                PA.UseSet ,
                T.TryoutId ,
                EM.EventMetaId ,
                PTA.PBTemplateActivityId ,
                T.UserId ,
                UI.FullName AS PlayerName ,
                PAM.EvaluationPoint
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
        WHERE   PA.PBActivityId = @ActivityId
                AND EM.OwnerOrganizationId = @OrganizationId
                AND ( ISNULL(@StartDate, 0) = 0
                      OR EM.StartDate < @StartDate
                    )
                AND ( ISNULL(@EndDate, 0) = 0
                      OR EM.EndDate > @EndDate
                    )
                        --AND ( ISNULL(@EventMetaId, 0) = 0
                        --      OR EM.EventMetaId = @EventMetaId
                        --    )
                        --AND ( ISNULL(@SeasonId, 0) = 0
                        --      OR EM.SeasonId = @SeasonId
                        --    )
                AND ( ISNULL(@SeasonTeamId, 0) = 0
                      OR EM.SeasonTeamId = @SeasonTeamId
                    )
                        AND ( ISNULL(@UserId,'')=''
                             OR T.UserId in (SELECT  CONVERT(INT, items)
                FROM    dbo.SplitBy(@UserId, ',')))
                        --    )
                AND PA.DeletedDate IS NULL
                AND PTA.DeletedDate IS NULL
                AND EM.DeletedDate IS NULL
                AND T.DeletedDate IS NULL;
      
       
        DECLARE @sql1 NVARCHAR(MAX)= 'Insert into #tempPlayer( UserId ,
                          playerName ,
						  ActivityName,
						  PBActivityId,
                          MeasuredValue ,
						  MeasuredValue2,
						  MeasuredValue3,
						  EvaluationPoint,
						  CreatedDate
                        ) 
						SELECT TAP.UserId ,
                        TAP.PlayerName ,
						TAP.ActivityName,
						TAP.PBActivityId,
                        PAS.MeasuredValue AS MeasuredValue,
                        PAS.MeasuredValue2 AS MeasuredValue2,
                        PAS.MeasuredValue3 AS MeasuredValue3,
                        TAP.EvaluationPoint AS EvaluationPoint,
						PAS.CreatedDate
                FROM    #tempActivity TAP
                        INNER JOIN dbo.PlayerActivitySet PAS ON TAP.PBTemplateActivityId = PAS.PBTemplateActivityId
                                                              AND TAP.TryoutId = PAS.TryOutId 
															  order by MeasuredValue ';

        DECLARE @sql2 NVARCHAR(MAX) = 'Insert into #tempPlayer( UserId ,
                          playerName ,
						  ActivityName,
						  PBActivityId,
                          MeasuredValue ,
						  MeasuredValue2,
						  MeasuredValue3,
						  EvaluationPoint,
						  CreatedDate
                        ) 
						SELECT TAP.UserId ,
                        TAP.PlayerName ,
						TAP.ActivityName,
						TAP.PBActivityId,
                        PAM.MeasuredValue AS MeasuredValue,
                        PAM.MeasuredValue2 AS MeasuredValue2,
                        PAM.MeasuredValue3 AS MeasuredValue3,
                        TAP.EvaluationPoint AS EvaluationPoint,
						PAM.CreatedDate
                FROM    #tempActivity TAP
                        INNER JOIN dbo.PlayerActivityMeasurement PAM ON TAP.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                              AND TAP.TryoutId = PAM.TryOutId
															  order by MeasuredValue ';
        IF ( @useset = 1 )
            BEGIN
                EXECUTE sp_executesql @sql1;
            END;
        ELSE
            BEGIN
                EXECUTE sp_executesql @sql2;
            END;
                                     
         
                --SET @i = @i + 1;
				
         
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
        WHERE   PA.PBActivityId = @ActivityId;

		SELECT  UserId ,
                PlayerName
        FROM    #tempActivity
        GROUP BY UserId ,
                PlayerName
	   ORDER BY PlayerName;

        SELECT  UserId ,
                MeasuredValue ,
                MeasuredValue2 ,
                MeasuredValue3 ,
                EvaluationPoint,
				CreatedDate
        FROM    #tempPlayer;
        
		DROP TABLE #tempActivity;
        DROP TABLE #tempPlayer;
    END; 