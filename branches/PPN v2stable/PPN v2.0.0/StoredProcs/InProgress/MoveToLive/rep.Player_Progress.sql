-- =============================================
-- Author:		Raj Silwal
-- Create date: 2016-07-01
-- Description:	Player Progress Report
/*

Test: 

Exec [dbo].[rep.Player_Progress]
	@OrganizationId = 2 ,
      --@SeasonTeamId = 111,
	  @UserId = 7 ,
      @ActivityId = 1206 ,
	  @CompareToOrganizationId = 2,
      @CompareToSeasonTeamId = 111 ,
	  @CompareToUserId = 335 ,
      @RequestingUserId = 3
    
*/
-- =============================================
ALTER PROCEDURE [dbo].[rep.Player_Progress]
	-- Add the parameters for the stored procedure here
    (
      @OrganizationId INT ,
      @CompareToOrganizationId INT ,
      @ActivityId INT ,
      @UserId INT = NULL ,
      @CompareToUserId INT = NULL ,
      @SeasonTeamId INT = NULL ,
      @CompareToSeasonTeamId INT = NULL ,
      @RequestingUserId INT = NULL
    
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE @i INT = 1 ,
            @useSet INT ,
            @tempSeasonTeamID INT = NULL ,
            @tempUserId INT = NULL ,
            @tempOrganizationId INT = NULL;


        

        SELECT  @useSet = PA1.UseSet
        FROM    dbo.PBActivity PA1
        WHERE   PA1.PBActivityId = @ActivityId;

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

        CREATE TABLE #FinalOutputTable
            (
              ID INT ,
              Name VARCHAR(200) ,
              MeasuredValue DECIMAL(10,3) ,
              MeasuredValue2 DECIMAL (10,3),
              MeasuredValue3 DECIMAL(10,3) ,
              EvaluationPoint DECIMAL(10,3)
            );

        WHILE ( @i < 3 )
            BEGIN
                CREATE TABLE #tempPlayer
                    (
                      UserId INT ,
                      PBActivityId INT ,
                      SeasonTeamId INT ,
                      OrganisationId INT ,
                      ActivityName VARCHAR(100) ,
                      PlayerName VARCHAR(100) ,
                      MeasuredValue DECIMAL(9,2) ,
                      MeasuredValue2 DECIMAL(9,2) ,
                      MeasuredValue3 DECIMAL(9,2) ,
                      EvaluationPoint DECIMAL
                    );
                IF ( @i = 1 )
                    BEGIN
                        SET @tempOrganizationId = @OrganizationId;
                        SET @tempSeasonTeamID = @SeasonTeamId;
                        SET @tempUserId = @UserId;
						--SELECT @tempOrganizationId, @tempSeasonTeamID, @tempUserId,@useSet,@ActivityId
                    END;
                ELSE
                    BEGIN
                        SET @tempOrganizationId = @CompareToOrganizationId;
                        SET @tempSeasonTeamID = @CompareToSeasonTeamId;
                        SET @tempUserId = @CompareToUserId;
						--SELECT @tempOrganizationId, @tempSeasonTeamID, @tempUserId ,@useSet,@ActivityId
                    END;
            
                SELECT  PA.PBActivityId ,
                        PA.ActivityName ,
                        PA.UseSet ,
                        T.TryoutId ,
                        EM.EventMetaId ,
                        EM.OwnerOrganizationId ,
                        EM.SeasonTeamId ,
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
                        AND EM.OwnerOrganizationId = @tempOrganizationId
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
                        AND ( ISNULL(@tempSeasonTeamID, 0) = 0
                              OR EM.SeasonTeamId = @tempSeasonTeamID
                            )
                        AND ( ISNULL(@tempUserId, 0) = 0
                              OR T.UserId = @tempUserId
                            )
                        AND PA.DeletedDate IS NULL
                        AND PTA.DeletedDate IS NULL
                        AND EM.DeletedDate IS NULL
                        AND T.DeletedDate IS NULL;
      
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
               
                IF ( ISNULL(@tempUserId, 0) != 0
                     AND ISNULL(@tempOrganizationId, 0) != 0
                   )
                    BEGIN
                        INSERT  INTO #FinalOutputTable
                                ( ID ,
                                  Name ,
                                  MeasuredValue ,
                                  MeasuredValue2 ,
                                  MeasuredValue3 ,
                                  EvaluationPoint
					            )
                                SELECT  UserId AS ID ,
                                        PlayerName AS Name ,
                                        AVG(MeasuredValue) AS MeasuredValue ,
                                        AVG(MeasuredValue2) AS MeasuredValue2 ,
                                        AVG(MeasuredValue3) AS MeasuredValue3 ,
                                        AVG(EvaluationPoint) AS EvaluationPoint
                                FROM    #tempPlayer
                                GROUP BY UserId ,
                                        PlayerName;
                    END;
                ELSE
                    IF ( ISNULL(@tempSeasonTeamID, 0) != 0
                         AND ISNULL(@tempOrganizationId, 0) != 0
                         AND ISNULL(@tempUserId, 0) = 0
                       )
                        BEGIN
                            INSERT  INTO #FinalOutputTable
                                    ( ID ,
                                      Name ,
                                      MeasuredValue ,
                                      MeasuredValue2 ,
                                      MeasuredValue3 ,
                                      EvaluationPoint
					                )
                                    SELECT  Tmp.SeasonTeamId AS ID ,
                                            OST.SeasonTeamName AS Name ,
                                            AVG(Tmp.MeasuredValue) AS MeasuredValue ,
                                            AVG(Tmp.MeasuredValue2) AS MeasuredValue2 ,
                                            AVG(Tmp.MeasuredValue3) AS MeasuredValue3 ,
                                            AVG(Tmp.EvaluationPoint) AS EvaluationPoint
                                    FROM    #tempPlayer Tmp
                                            INNER JOIN dbo.OrgSeasonTeam OST ON Tmp.SeasonTeamId = OST.SeasonTeamId
                                    GROUP BY Tmp.SeasonTeamId ,
                                            OST.SeasonTeamName;
                        END;
                    ELSE
                        IF ( ISNULL(@tempOrganizationId, 0) != 0
                             AND ISNULL(@tempSeasonTeamID, 0) = 0
                             AND ISNULL(@tempUserId, 0) = 0
                           )
                            BEGIN
                                INSERT  INTO #FinalOutputTable
                                        ( ID ,
                                          Name ,
                                          MeasuredValue ,
                                          MeasuredValue2 ,
                                          MeasuredValue3 ,
                                          EvaluationPoint
					                    )
                                        SELECT  OrganisationId AS ID ,
                                                OI.OrganizationName AS Name ,
                                                AVG(Tmp.MeasuredValue) AS MeasuredValue ,
                                                AVG(Tmp.MeasuredValue2) AS MeasuredValue2 ,
                                                AVG(Tmp.MeasuredValue3) AS MeasuredValue3 ,
                                                AVG(Tmp.EvaluationPoint) AS EvaluationPoint
                                        FROM    #tempPlayer Tmp
                                                INNER JOIN dbo.OrganizationInfo OI ON Tmp.OrganisationId = OI.OrganizationId
                                        GROUP BY Tmp.OrganisationId ,
                                                OI.OrganizationName;
                            END;
                        
                DROP TABLE #tempActivity;
                DROP TABLE #tempPlayer;
                SET @i = @i + 1;
            END;
        SELECT  *
        FROM    #FinalOutputTable ORDER BY Name;
        DROP TABLE #FinalOutputTable;
    END;
