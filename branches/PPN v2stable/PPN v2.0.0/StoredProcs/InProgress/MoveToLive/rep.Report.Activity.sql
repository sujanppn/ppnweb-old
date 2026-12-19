
/* THIS PROCEDURE IS USED FOR Report for Activity
@Created By: Deepshikha Khadgi
Created Date: 06-10-2016

Test: 

Exec [dbo].[rep.Report.Activity]
	@OrganizationId	= 2,
	@ActivityId = 151
*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/

ALTER PROCEDURE [dbo].[rep.Report.Activity]
    (
      @OrganizationId INT = NULL ,
      @ActivityId INT ,
      @EventMetaId INT = NULL ,
      @SeasonId INT = NULL ,
      @SeasonTeamId INT = NULL ,
	  @UserId INT = NULL,
      @RequestingUserId INT = NULL ,
      @PageNumber INT = 1 ,
      @ShowDeleted SMALLINT = 0 ,
      @PageSize INT = 20 ,
      @ShowAll INT = 1 ,
      @Field VARCHAR(50) = NULL ,
      @Dir VARCHAR(6) = NULL
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
        SET NOCOUNT ON;
        DECLARE @TotalRecords INT = 0;
        --DECLARE @UseSet INT;

        --SELECT  @UseSet = UseSet
        --FROM    dbo.PBActivity
        --WHERE   PBActivityId = @ActivityId

        CREATE TABLE #tmp_activityplayers
            (
              PBActivityId INT ,
              TryoutId INT ,
              EventMetaId INT ,
              PBTemplateActivityId INT ,
              UserId INT ,
              PlayerName VARCHAR(200) ,
              EvaluationPoint DECIMAL
            );

        INSERT  INTO #tmp_activityplayers
                ( PBActivityId ,
                  TryoutId ,
                  EventMetaId ,
                  PBTemplateActivityId ,
                  UserId ,
                  PlayerName ,
                  EvaluationPoint
		        )
                SELECT  PA.PBActivityId ,
                        T.TryoutId ,
                        EM.EventMetaId ,
                        PTA.PBTemplateActivityId ,
                        T.UserId ,
                        UI.FullName AS PlayerName ,
                        PAM.EvaluationPoint
                FROM    dbo.PBActivity PA
                        INNER JOIN dbo.PBTemplateActivity PTA ON PA.PBActivityId = PTA.PBActivityId
                        INNER JOIN
							[dbo].[PBTemplateActivitySection] PAS WITH (NOLOCK)
							ON PAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
						INNER JOIN
							[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
							ON PAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
                        INNER JOIN dbo.PBTemplate PT ON PT.PBTemplateId = PTAG.PBTemplateId
                        INNER JOIN dbo.EventMeta EM ON EM.ProgramTemplateId = PT.PBTemplateId
                        INNER JOIN dbo.Tryouts T ON T.EventMetaId = EM.EventMetaId
                        INNER JOIN dbo.VW_UserProfile UI ON T.UserId = UI.UserId
                        INNER JOIN dbo.PlayerActivityMeasurement PAM ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
                                                              AND T.TryoutId = PAM.TryoutId
                WHERE   PA.PBActivityId = @ActivityId
                        AND EM.OwnerOrganizationId = @OrganizationId
                        AND ( ISNULL(@EventMetaId, 0) = 0
                              OR EM.EventMetaId = @EventMetaId
                            )
                        AND ( ISNULL(@SeasonId, 0) = 0
                              OR EM.SeasonId = @SeasonId
                            )
                        AND ( ISNULL(@SeasonTeamId, 0) = 0
                              OR EM.SeasonTeamId = @SeasonTeamId
                            )
							AND
                            (ISNULL(@UserId,0)=0 OR T.UserId = @UserId)
                        AND PA.DeletedDate IS NULL
                        AND PTA.DeletedDate IS NULL
                        AND EM.DeletedDate IS NULL
                        AND T.DeletedDate IS NULL
                        AND PAM.DeletedDate IS NULL;
        DECLARE @Order VARCHAR(10) ,
            @Sum INT = 0;

        SELECT  @Sum = BestScore - WorstScore
        FROM    dbo.EvaluationScoreSettings
        WHERE   OrganizationId = @OrganizationId;
        IF ( @Sum > 0 )
            BEGIN 
                SET @Order = 'DESC';
            END;
        ELSE
            BEGIN 
                SET @Order = 'ASC';
            END;
		--SELECT * FROM #tmp_activityplayers
		--SELECT @sum , @Order
        CREATE TABLE #tmp_FinalPlayers
            (
              RowNumber INT IDENTITY(1, 1) ,
              UserId INT ,
              PlayerName VARCHAR(200) ,
              EvaluationPoint DECIMAL
            );
        DECLARE @SQL NVARCHAR(MAX)= N'
        INSERT  INTO #tmp_FinalPlayers
                ( UserId ,
                  PlayerName ,
                  EvaluationPoint
		        )
                SELECT  *
                FROM    ( SELECT    UserId ,
                                    PlayerName ,
                                    MAX(EvaluationPoint) AS EvaluationPoint
                          FROM      #tmp_activityplayers
                          GROUP BY  UserId ,
                                    PlayerName
                        ) A
                ORDER BY A.EvaluationPoint ' + @Order;

        EXECUTE sp_executesql -- Dynamic T-SQL
            @SQL;

		--	SELECT @SQL

        SELECT  UserId ,
                PlayerName ,
                EvaluationPoint
        FROM    #tmp_FinalPlayers
        WHERE   ( @ShowAll = 1
                  OR ( RowNumber > ( ( @PageNumber - 1 ) * @PageSize ) )
                )
                AND ( (@ShowAll = 1
                      OR RowNumber <= ( ( @PageNumber - 1 ) * @PageSize )
                      + @PageSize)
                    ) ORDER BY PlayerName;
		
		
					-- Finally Bind Pagination Info
        SELECT  @TotalRecords = COUNT(1)
        FROM    #tmp_FinalPlayers;

        IF ( ISNULL(@ShowAll, 0) <> 1 )
            BEGIN
                SELECT  @PageNumber AS PageNumber ,
                        @PageSize AS PageSize ,
                        @TotalRecords AS TotalRecords ,
                        CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;
            END;


        --CREATE TABLE #tempPlayer
        --    (
        --      playerName VARCHAR(100) ,
        --      MeasuredVal1 DECIMAL ,
        --      MeasuredVal2 DECIMAL ,
        --      MeasuredVal3 DECIMAL ,
        --      Evaluation DECIMAL ,
        --      TryOutID INT
        --    );				

   --     IF @UseSet = 1
   --         BEGIN
			----Select from PlayerActivtySet
   --             INSERT  INTO #tempPlayer
   --                     ( playerName ,
   --                       MeasuredVal1 ,
   --                       MeasuredVal2 ,
   --                       MeasuredVal3 ,
   --                       Evaluation ,
   --                       TryOutID
   --                     )
   --                     SELECT  TAP.PlayerName ,
   --                             PAS.MeasuredValue ,
   --                             PAS.MeasuredValue2 ,
   --                             PAS.MeasuredValue3 ,
   --                             TAP.EvaluationPoint ,
   --                             TAP.TryoutId
   --                     FROM    #tmp_activityplayers TAP
   --                             LEFT JOIN dbo.PlayerActivitySet PAS ON TAP.PBTemplateActivityId = PAS.PBTemplateActivityId
   --                                                           AND TAP.TryoutId = PAS.TryOutId;
   --         END;
   --     ELSE
   --         BEGIN 
			----Select from PlayerActivity Measurement
   --             INSERT  INTO #tempPlayer
   --                     ( playerName ,
   --                       MeasuredVal1 ,
   --                       MeasuredVal2 ,
   --                       MeasuredVal3 ,
   --                       Evaluation ,
   --                       TryOutID
   --                     )
   --                     SELECT  TAP.PlayerName ,
   --                             PAM.MeasuredValue ,
   --                             PAM.MeasuredValue2 ,
   --                             PAM.MeasuredValue3 ,
   --                             TAP.EvaluationPoint ,
   --                             TAP.TryoutId
   --                     FROM    #tmp_activityplayers TAP
   --                             LEFT JOIN dbo.PlayerActivityMeasurement PAM ON TAP.PBTemplateActivityId = PAM.PBTemplateActivityId
   --                                                           AND TAP.TryoutId = PAM.TryoutId;
   --         END;

						
   --     SELECT  *
   --     FROM    #tempPlayer;					

        DROP TABLE #tmp_activityplayers;
     --   DROP TABLE #tempPlayer;																	
  


    END; 