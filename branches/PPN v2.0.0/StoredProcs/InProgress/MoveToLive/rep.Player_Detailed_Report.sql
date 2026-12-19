
-- =============================================
-- Author:		Raj Silwal
-- Create date: 07/04/2016
-- Description:	<Description,,>

/*Test: 

Exec [dbo].[rep.Player_Detailed_Report]
	@OrganizationId = 2 ,
      @SeasonTeamId = 111,
	  @UserId = 4 ,
      @ActivityId = 1206 ,
	  @StartDate = NULL,
	  @EndDate = NULL,
      @RequestingUserId = 3
    */
-- =============================================
ALTER PROCEDURE [dbo].[rep.Player_Detailed_Report]
	-- Add the parameters for the stored procedure here
    (
      @OrganizationId INT ,
      @ActivityId INT ,
      @UserId VARCHAR(500) ,
      @StartDate DATETIME = NULL ,
      @EndDate DATETIME = NULL ,
      @SeasonTeamId INT ,
      @RequestingUserId INT = NULL
	 )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE @i INT = 1 ,
            @useSet INT;
			 SELECT  PA.PBActivityId ,
                PA.ActivityName ,
				PA.SuggestedDuration,
				PA.TotalSets,
				PA.TotalReps,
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

        SELECT  @useSet = PA1.UseSet
        FROM    dbo.PBActivity PA1
        WHERE   PA1.PBActivityId = @ActivityId;
        CREATE TABLE #tempPlayer
            (
              UserId INT ,
              PBActivityId INT ,
              SeasonTeamId INT ,
              OrganisationId INT ,
              ActivityName VARCHAR(100) ,
              PlayerName VARCHAR(100) ,
              MeasuredValue DECIMAL ,
              MeasuredValue2 DECIMAL ,
              MeasuredValue3 DECIMAL ,
              EvaluationPoint DECIMAL
            );

        SELECT  PA.PBActivityId ,
                PA.ActivityName ,
                PA.UseSet ,
                T.TryoutId ,
                EM.EventMetaId ,
                EM.OwnerOrganizationId ,
                EM.SeasonTeamId ,
				EM.EventTitle,
				EM.StartDate,
				EM.EndDate,
                PTA.PBTemplateActivityId ,
                T.UserId ,
                UI.FirstName + ' ' + UI.LastName AS PlayerName ,
                PAM.EvaluationPoint
        INTO    #tempActivity
        FROM    dbo.PBActivity PA
                INNER JOIN dbo.PBTemplateActivity PTA ON PA.PBActivityId = PTA.PBActivityId
                INNER JOIN dbo.PBTemplateActivitySection PAS ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
                INNER JOIN dbo.PBTemplateActivityGroup PTAG ON PTAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
                INNER JOIN dbo.PBTemplate PT ON PT.PBTemplateId = PTAG.PBTemplateId
                INNER JOIN dbo.EventMeta EM ON EM.ProgramTemplateId = PT.PBTemplateId
                INNER JOIN dbo.Tryouts T ON T.EventMetaId = EM.EventMetaId
                INNER JOIN dbo.UserInfo UI ON T.UserId = UI.UserId
                INNER JOIN dbo.PlayerActivityMeasurement PAM ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                             AND T.TryoutId = PAM.TryoutId
        WHERE   PA.PBActivityId = @ActivityId
                AND EM.OwnerOrganizationId = @OrganizationId
                --AND ( ISNULL(@StartDate, 0) = 0
                --      OR EM.StartDate < @StartDate
                --    )
                --AND ( ISNULL(@EndDate, 0) = 0
                --      OR EM.EndDate > @EndDate
                --    )
                        --AND ( ISNULL(@EventMetaId, 0) = 0
                        --      OR EM.EventMetaId = @EventMetaId
                        --    )
                        --AND ( ISNULL(@SeasonId, 0) = 0
                        --      OR EM.SeasonId = @SeasonId
                        --    )
                AND ( ISNULL(@SeasonTeamId, 0) = 0
                      OR EM.SeasonTeamId = @SeasonTeamId
                    )
                AND ( ISNULL(@UserId, 0) = 0
                      OR T.UserId = @UserId
                    )
                AND PA.DeletedDate IS NULL
                AND PTA.DeletedDate IS NULL
                AND EM.DeletedDate IS NULL
                AND T.DeletedDate IS NULL
                AND UI.DeletedDate IS NULL;

				select * from #tempActivity

        DECLARE @sql1 NVARCHAR(MAX)= 'Insert into #tempPlayer( UserId ,
					      OrganisationId,
				          SeasonTeamId,
                          playerName ,
						  ActivityName,
						  PBActivityId,
                          MeasuredValue ,
						  MeasuredValue2,
						  MeasuredValue3,
						  EvaluationPoint
                        ) 
						SELECT TAP.UserId ,
						TAP.OwnerOrganizationId,
						TAP.SeasonTeamId,
                        TAP.PlayerName ,
						TAP.ActivityName,
						TAP.PBActivityId,
                        PAS.MeasuredValue AS MeasuredValue,
                        PAS.MeasuredValue2 AS MeasuredValue2,
                        PAS.MeasuredValue3 AS MeasuredValue3,
                        TAP.EvaluationPoint AS EvaluationPoint
                FROM    #tempActivity TAP
                        INNER JOIN dbo.PlayerActivitySet PAS ON TAP.PBTemplateActivityId = PAS.PBTemplateActivityId
                                                              AND TAP.TryoutId = PAS.TryOutId 
															  order by MeasuredValue ';

        DECLARE @sql2 NVARCHAR(MAX) = 'Insert into #tempPlayer( UserId ,
				          OrganisationId,
				          SeasonTeamId,
                          playerName ,
						  ActivityName,
						  PBActivityId,
                          MeasuredValue ,
						  MeasuredValue2,
						  MeasuredValue3,
						  EvaluationPoint
                        ) 
						SELECT TAP.UserId ,
						TAP.OwnerOrganizationId,
						TAP.SeasonTeamId,
                        TAP.PlayerName ,
						TAP.ActivityName,
						TAP.PBActivityId,
                        PAM.MeasuredValue AS MeasuredValue,
                        PAM.MeasuredValue2 AS MeasuredValue2,
                        PAM.MeasuredValue3 AS MeasuredValue3,
                        TAP.EvaluationPoint AS EvaluationPoint
                FROM    #tempActivity TAP
                        INNER JOIN dbo.PlayerActivityMeasurement PAM ON TAP.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                              AND TAP.TryoutId = PAM.TryOutId
															  order by MeasuredValue ';
        IF ( @useSet = 1 )
            BEGIN
                EXECUTE sp_executesql @sql1;
            END;
        ELSE
            BEGIN
                EXECUTE sp_executesql @sql2;
            END;
        SELECT  *
        FROM    #tempPlayer;
        DROP TABLE #tempActivity;
        DROP TABLE #tempPlayer;
    -- Insert statements for procedure here
	
    END;
