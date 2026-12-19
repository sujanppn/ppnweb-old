
/*get the top ranking player amoung the group (Leader board)
--Latest Jersey Number selected
@Created By: Manoj Kumar Shrestha
Created Date: 28-Dec-2017
Test: 

--DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);
EXEC [dbo].[Sp.OrgLeaderBoard.TypewiseGet]
	@OrganizationId = 2
	, @SeasonId  = 51
	,@SeasonTeamId		 = 0
	,@IsActivityOrStat	= 'S'
	,@RequestingUserId = 2
	,@PageSize  = 20
	,@ShowAll  = 0
	

*/

/*
Updated By: 
Change Log Date: 
Desc:
*/

ALTER PROCEDURE [dbo].[Sp.OrgLeaderBoard.TypewiseGet]
(
	@OrganizationId 	INT = 0
	,@SeasonId			INT = 0
	,@SeasonTeamId		INT = 0
	,@IsActivityOrStat	CHAR(1) = ''
	,@RequestingUserId	INT = 0
	,@RootURL VARCHAR(300) = 'https://api.ppnsports.com'
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	IF @SeasonTeamId = 0
		SET @SeasonTeamId = NULL;
		
	IF ISNULL(@OrganizationId ,0) = 0
	BEGIN
		SELECT @OrganizationId = OrganizationId FROM dbo.OrgSeasonTeam
		WHERE
			SeasonTeamId = @SeasonTeamId;
	END;
	
	--Leader board from the Activity
	IF @IsActivityOrStat = 'A'
	BEGIN
		DECLARE @IsLowestBest BIT = CAST(0 AS BIT)
		SELECT 
			OL.OrgLeaderBoardSettingId
			,OL.IsActivityOrStat
			,PA.PBActivityId AS IteamId
			,PA.ActivityName AS ItemName
			--,IsLowestBest1 AS IsLowestBest
			,'[' + (CASE WHEN IsLowestBest1 = 1 THEN
					(ISNULL((SELECT STUFF(( SELECT  TOP ((CASE WHEN @ShowAll = 0 THEN @PageSize ELSE 1000 END)) ', '
						+ '{"PlayerName":"' + UP.FullName1 + '",'
						+ '"ProfileImage":"' +(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) + '",'
						+ '"GraduationYear":"' + ISNULL(CAST(UP.HighSchoolGraduation AS VARCHAR(6)),'') + '",'
						+ '"JerseyNumber":"' + ISNULL(CAST(PJ.JerseyNumber AS VARCHAR(6)),'') + '",'
						+ '"MeasuredValue":' + CAST(ISNULL(M.MeasuredValue,0) AS VARCHAR(10)) + ','
						+ '"MeasurementUnitName":"' + ISNULL(MU.ShortName,'') + '"}' 
					FROM
						(SELECT UserId, MeasurementUnitId, MIN(MeasuredValue) AS MeasuredValue FROM
						(SELECT  T.UserId, P1.MeasurementUnitId,MIN(PAM.MeasuredValue) AS MeasuredValue
						FROM 
							dbo.EventMeta EM
						INNER JOIN
							dbo.PBTemplate P
							ON P.PBTemplateId = EM.ProgramTemplateId
						INNER JOIN
							dbo.PBTemplateActivityGroup PAG
							ON P.PBTemplateId = PAG.PBTemplateId
						INNER JOIN
							dbo.PBTemplateActivitySection PAS
							ON PAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
						INNER JOIN
							PBTemplateActivity PTA
							ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
						INNER JOIN
							PBActivity P1
							ON P1.PBActivityId = PTA.PBActivityId
						INNER JOIN
							dbo.Tryouts T
							ON EM.EventMetaId = T.EventMetaId	
						INNER JOIN
							dbo.PlayerActivityMeasurement PAM
							ON PAM.TryoutId = T.TryoutId
							AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
						WHERE
							PTA.PBActivityId = PA.PBActivityId
							AND ((EM.OwnerOrganizationId = @OrganizationId
								AND EM.SeasonId = @SeasonId)
								OR EM.SeasonTeamId = @SeasonTeamId
								OR EM.EventMetaId IN (SELECT EventMetaId FROM  EventInvitees EI WHERE InviteeType = 'T' AND InviteeCode = @SeasonTeamId))
							AND T.InviteStatus = 'J'
							AND EM.DeletedDate IS NULL
							AND P.DeletedDate IS NULL
							AND PAG.DeletedDate IS NULL
							AND PAS.DeletedDate IS NULL
							AND PTA.DeletedDate IS NULL
							AND T.DeletedDate IS NULL
						GROUP BY T.UserId, P1.MeasurementUnitId
						UNION ALL
						SELECT  T.UserId, P1.MeasurementUnitId, MIN(PAS1.MeasuredValue) AS MeasuredValue
						FROM 
							dbo.EventMeta EM
						INNER JOIN
							dbo.PBTemplate P
							ON P.PBTemplateId = EM.ProgramTemplateId
						INNER JOIN
							dbo.PBTemplateActivityGroup PAG
							ON P.PBTemplateId = PAG.PBTemplateId
						INNER JOIN
							dbo.PBTemplateActivitySection PAS
							ON PAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
						INNER JOIN
							PBTemplateActivity PTA
							ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
						INNER JOIN
							PBActivity P1
							ON P1.PBActivityId = PTA.PBActivityId
						INNER JOIN
							dbo.Tryouts T
							ON EM.EventMetaId = T.EventMetaId	
						INNER JOIN
							dbo.PlayerActivitySet PAS1
							ON PAS1.TryoutId = T.TryoutId
							AND PAS1.PBTemplateActivityId = PTA.PBTemplateActivityId
						WHERE
							PTA.PBActivityId = PA.PBActivityId
							AND ((EM.OwnerOrganizationId = @OrganizationId
								AND EM.SeasonId = @SeasonId)
								OR EM.SeasonTeamId = @SeasonTeamId
								OR EM.EventMetaId IN (SELECT EventMetaId FROM  EventInvitees EI WHERE InviteeType = 'T' AND InviteeCode = @SeasonTeamId))
							AND T.InviteStatus = 'J'
							AND EM.DeletedDate IS NULL
							AND P.DeletedDate IS NULL
							AND PAG.DeletedDate IS NULL
							AND PAS.DeletedDate IS NULL
							AND PTA.DeletedDate IS NULL
							AND T.DeletedDate IS NULL
						GROUP BY T.UserId, P1.MeasurementUnitId) AS A
						GROUP BY A.UserId, A.MeasurementUnitId) AS M
					INNER JOIN 
						VW_UserProfile UP
						ON UP.UserId = M.UserId
					INNER JOIN
						OrgPlayer OP
						ON UP.UserId = OP.UserId
					INNER JOIN
						VWPlayerJersey PJ
						ON OP.PlayerId = PJ.PlayerId
					LEFT JOIN
						MeasurementUnit MU
						ON MU.MeasurementId = M.MeasurementUnitId
					WHERE
						OP.OrganizationId = @OrganizationId
					ORDER BY M.MeasuredValue ASC
					FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),''))
					ELSE
					(ISNULL((SELECT STUFF(( SELECT  TOP ((CASE WHEN @ShowAll = 0 THEN @PageSize ELSE 1000 END)) ', '
						+ '{"PlayerName":"' + UP.FullName1 + '",'
						+ '"ProfileImage":"' +(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) + '",'
						+ '"GraduationYear":"' + ISNULL(CAST(UP.HighSchoolGraduation AS VARCHAR(6)),'') + '",'
						+ '"JerseyNumber":"' + ISNULL(CAST(PJ.JerseyNumber AS VARCHAR(6)),'') + '",'
						+ '"MeasuredValue":' + CAST(ISNULL(M.MeasuredValue,0) AS VARCHAR(10)) + ','
						+ '"MeasurementUnitName":"' + ISNULL(MU.ShortName,'') + '"}' 
					FROM
						(SELECT UserId, MeasurementUnitId, MAX(MeasuredValue) AS MeasuredValue FROM
						(SELECT  T.UserId, P1.MeasurementUnitId,MAX(PAM.MeasuredValue) AS MeasuredValue
						FROM 
							dbo.EventMeta EM
						INNER JOIN
							dbo.PBTemplate P
							ON P.PBTemplateId = EM.ProgramTemplateId
						INNER JOIN
							dbo.PBTemplateActivityGroup PAG
							ON P.PBTemplateId = PAG.PBTemplateId
						INNER JOIN
							dbo.PBTemplateActivitySection PAS
							ON PAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
						INNER JOIN
							PBTemplateActivity PTA
							ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
						INNER JOIN
							PBActivity P1
							ON P1.PBActivityId = PTA.PBActivityId
						INNER JOIN
							dbo.Tryouts T
							ON EM.EventMetaId = T.EventMetaId	
						INNER JOIN
							dbo.PlayerActivityMeasurement PAM
							ON PAM.TryoutId = T.TryoutId
							AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
						WHERE
							PTA.PBActivityId = PA.PBActivityId
							AND ((EM.OwnerOrganizationId = @OrganizationId
								AND EM.SeasonId = @SeasonId)
								OR EM.SeasonTeamId = @SeasonTeamId
								OR EM.EventMetaId IN (SELECT EventMetaId FROM  EventInvitees EI WHERE InviteeType = 'T' AND InviteeCode = @SeasonTeamId))
							AND T.InviteStatus = 'J'
							AND EM.DeletedDate IS NULL
							AND P.DeletedDate IS NULL
							AND PAG.DeletedDate IS NULL
							AND PAS.DeletedDate IS NULL
							AND PTA.DeletedDate IS NULL
							AND T.DeletedDate IS NULL
						GROUP BY T.UserId, P1.MeasurementUnitId
						UNION ALL
						SELECT  T.UserId, P1.MeasurementUnitId, MAX(PAS1.MeasuredValue) AS MeasuredValue
						FROM 
							dbo.EventMeta EM
						INNER JOIN
							dbo.PBTemplate P
							ON P.PBTemplateId = EM.ProgramTemplateId
						INNER JOIN
							dbo.PBTemplateActivityGroup PAG
							ON P.PBTemplateId = PAG.PBTemplateId
						INNER JOIN
							dbo.PBTemplateActivitySection PAS
							ON PAG.PBTemplateActivityGroupId = PAS.PBTemplateActivityGroupId
						INNER JOIN
							PBTemplateActivity PTA
							ON PTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
						INNER JOIN
							PBActivity P1
							ON P1.PBActivityId = PTA.PBActivityId
						INNER JOIN
							dbo.Tryouts T
							ON EM.EventMetaId = T.EventMetaId	
						INNER JOIN
							dbo.PlayerActivitySet PAS1
							ON PAS1.TryoutId = T.TryoutId
							AND PAS1.PBTemplateActivityId = PTA.PBTemplateActivityId
						WHERE
							PTA.PBActivityId = PA.PBActivityId
							AND ((EM.OwnerOrganizationId = @OrganizationId
								AND EM.SeasonId = @SeasonId)
								OR EM.SeasonTeamId = @SeasonTeamId
								OR EM.EventMetaId IN (SELECT EventMetaId FROM  EventInvitees EI WHERE InviteeType = 'T' AND InviteeCode = @SeasonTeamId))
							AND T.InviteStatus = 'J'
							AND EM.DeletedDate IS NULL
							AND P.DeletedDate IS NULL
							AND PAG.DeletedDate IS NULL
							AND PAS.DeletedDate IS NULL
							AND PTA.DeletedDate IS NULL
							AND T.DeletedDate IS NULL
						GROUP BY T.UserId, P1.MeasurementUnitId) AS A
						GROUP BY A.UserId, A.MeasurementUnitId) AS M
					INNER JOIN 
						VW_UserProfile UP
						ON UP.UserId = M.UserId
					INNER JOIN
						OrgPlayer OP
						ON UP.UserId = OP.UserId
					INNER JOIN
						VWPlayerJersey PJ
						ON OP.PlayerId = PJ.PlayerId
					LEFT JOIN
						MeasurementUnit MU
						ON MU.MeasurementId = M.MeasurementUnitId
					WHERE
						OP.OrganizationId = @OrganizationId
					ORDER BY M.MeasuredValue DESC
					FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),''))
					END)
				+ ']' AS PlayerMeasuredValue
		FROM
			dbo.OrgLeaderBoardSetting OL
		INNER JOIN
			dbo.PBActivity PA 
			ON PA.PBActivityId = OL.PBActivityId
		WHERE 
			OL.OrganizationId = @OrganizationId
			AND OL.IsActive = 1;
	END;
	-- Leader Board from Statistics
	ELSE IF @IsActivityOrStat = 'S'
	BEGIN
		
			
		CREATE TABLE #Tmp_PlayerGameStat
		(
			PlayerId 	INT
			,TotalValue NUMERIC(12,2)
			,GameStatisticsId INT
		);
		
		DECLARE @MappedColumnName VARCHAR(200) , @GameStatisticsId INT, @SportsName VARCHAR(30)
		DECLARE @SQL NVARCHAR(MAX) = ''
		-- CURSOR DECLARATION
		DECLARE db_MappedCol CURSOR FOR  
		SELECT 
			GS.GameStatisticsId 
			,GS.MappedColumnName
			,S.DefSportsId
		FROM
			dbo.OrgLeaderBoardSetting OL
		INNER JOIN
			dbo.GameStatistics GS
			ON GS.GameStatisticsId = OL.GameStatisticsId
		INNER JOIN 
			PPNStatType P
			ON GS.StatTypeId = P.StatTypeId
		INNER JOIN
			SportsType S
			ON S.SportsId = P.SportsId
		WHERE 
			OL.OrganizationId = @OrganizationId
			AND OL.IsActive = 1;
			
		OPEN db_MappedCol
		FETCH NEXT FROM db_MappedCol INTO @GameStatisticsId, @MappedColumnName, @SportsName
		
		-- ITERATION START
		WHILE @@FETCH_STATUS = 0  
		BEGIN
			IF @SportsName = 'baseball'
			BEGIN
				SET @SQL = @SQL + N' INSERT INTO #Tmp_PlayerGameStat
				(PlayerId, TotalValue, GameStatisticsId) 
				SELECT TOP (' + CAST((CASE WHEN @ShowAll = 0 THEN @PageSize ELSE 1000 END) AS VARCHAR(10)) +') GB.PlayerId, SUM(CAST(GB.'+ @MappedColumnName + ' AS INT)), '+ CAST(@GameStatisticsId AS VARCHAR(10)) + '
				FROM
					dbo.GMBaseballPlayerStat GB
				INNER JOIN
					dbo.GameRoster G
					ON G.GameRosterId = GB.GameRosterId
				INNER JOIN
					dbo.EventMeta EM
					ON EM.EventMetaId = G.GameRosterId
				WHERE
					((EM.OwnerOrganizationId = CAST(' + CAST(@OrganizationId AS VARCHAR(10))+ ' AS INT)
					AND EM.SeasonId = CAST(' +  CAST(@SeasonId AS VARCHAR(10)) + ' AS INT))
						OR G.SeasonTeamId = CAST(' +  CAST(ISNULL(@SeasonTeamId,0) AS VARCHAR(10)) + ' AS INT)) 
					AND EM.DeletedDate IS NULL
				GROUP BY 
					GB.PlayerId
				ORDER BY 
					SUM(CAST(GB.'+ @MappedColumnName + ' AS INT)) DESC;'
			END;
			ELSE IF @SportsName = 'soccer'
			BEGIN
				SET @SQL = @SQL +  N' INSERT INTO #Tmp_PlayerGameStat
				(PlayerId, TotalValue, GameStatisticsId) 
				SELECT  TOP (' + CAST((CASE WHEN @ShowAll = 0 THEN @PageSize ELSE 1000 END) AS VARCHAR(10)) +') GB.PlayerId, SUM(CAST(GB.'+ @MappedColumnName  + ' AS INT)) , '+ CAST(@GameStatisticsId AS VARCHAR(10)) + '
				FROM
					dbo.GMSoccerPlayerStat GB
				INNER JOIN
					dbo.GameRoster G
					ON G.GameRosterId = GB.GameRosterId
				INNER JOIN
					dbo.EventMeta EM
					ON EM.EventMetaId = G.GameRosterId
				WHERE
					((EM.OwnerOrganizationId = CAST(' + CAST(@OrganizationId AS VARCHAR(10))+ ' AS INT)
					AND EM.SeasonId = CAST(' +  CAST(@SeasonId AS VARCHAR(10)) + ' AS INT))
						OR G.SeasonTeamId = CAST(' +  CAST(ISNULL(@SeasonTeamId ,0) AS VARCHAR(10)) + ' AS INT)) 
					AND EM.DeletedDate IS NULL
				GROUP BY 
					GB.PlayerId
				ORDER BY 
					SUM(CAST(GB.'+ @MappedColumnName + ' AS INT)) DESC;'
			END;
		
			FETCH NEXT FROM db_MappedCol INTO @GameStatisticsId, @MappedColumnName, @SportsName
		END;
		
		CLOSE db_MappedCol  
		DEALLOCATE db_MappedCol
		
		--select @Sql
		-- EXECUTING DYNAMIC SQL
		EXECUTE sp_executeSQL   @SQL   -- Dynamic T-SQL
		
		SELECT 
			OL.OrgLeaderBoardSettingId
			,OL.IsActivityOrStat
			,GS.GameStatisticsId AS IteamId
			,GS.StatName AS ItemName
			--, S.DefSportsId AS SportsName
			--, GS.MappedColumnName
			,'[' + ISNULL((SELECT STUFF(( SELECT  TOP ((CASE WHEN @ShowAll = 0 THEN @PageSize ELSE 1000 END)) ', '
						+ '{"PlayerName":"' + UP.FullName1 + '",'
						+ '"ProfileImage":"' +(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) + '",'
						+ '"GraduationYear":"' + ISNULL(CAST(UP.HighSchoolGraduation AS VARCHAR(6)),'') + '",'
						+ '"JerseyNumber":"' + ISNULL(CAST(PJ.JerseyNumber AS VARCHAR(6)),'') + '",'
						+ '"MeasuredValue":' + CAST(ISNULL(T.TotalValue,0) AS VARCHAR(10))  + '}' 
						
					FROM
						#Tmp_PlayerGameStat T
					INNER JOIN
						dbo.OrgPlayer OP
						ON OP.PlayerId = T.PlayerId
					INNER JOIN
						VW_UserProfile UP
						ON OP.UserId = UP.UserId
					INNER JOIN
						VWPlayerJersey PJ
						ON OP.PlayerId = PJ.PlayerId
					WHERE
						T.GameStatisticsId = GS.GameStatisticsId
					ORDER BY T.TotalValue DESC
					FOR XML PATH ('') , root('MyString'), type 
						).value('/MyString[1]','varchar(max)'),1,2,'')),'')	
				+ ']' AS PlayerMeasuredValue
		FROM
			dbo.OrgLeaderBoardSetting OL
		INNER JOIN
			dbo.GameStatistics GS
			ON GS.GameStatisticsId = OL.GameStatisticsId
		INNER JOIN 
			PPNStatType P
			ON GS.StatTypeId = P.StatTypeId
		INNER JOIN
			SportsType S
			ON S.SportsId = P.SportsId
		WHERE 
			OL.OrganizationId = @OrganizationId
			AND OL.IsActive = 1
		
		
	END;
	
	--***************************=========================
	/*
	-- Leader Board from Statistics
	ELSE IF @IsActivityOrStat = 'S'
	BEGIN	
		SELECT @SportsName =  S.DefSportsId, @MappedColumnName = G.MappedColumnName
		FROM 
			GameStatistics  G
		INNER JOIN 
			PPNStatType P
			ON G.StatTypeId = P.StatTypeId
		INNER JOIN
			SportsType S
			ON S.SportsId = P.SportsId
		WHERE 
			G.GameStatisticsId = @ItemId;
			
		CREATE TABLE #Tmp_PlayerGameStat
		(
			PlayerId 	INT
			,TotalValue	VARCHAR(13)
			,TotalValue1 NUMERIC(12,2)
		);
		--select @MappedColumnName  as MappedColumnName, @OrganizationId as OrganizationId, @SeasonId as SeasonId, @SeasonTeamId as SeasonTeamId
		-- GET DATA FROM GMBaseballPlayerStat
		IF @SportsName = 'baseball'
		BEGIN
			SET @SQL = N'INSERT INTO #Tmp_PlayerGameStat
			(PlayerId, TotalValue, TotalValue1) 
			SELECT GB.PlayerId, SUM(CAST(GB.'+ @MappedColumnName + ' AS INT)), SUM(CAST(GB.'+ @MappedColumnName + ' AS INT))
			FROM
				dbo.GMBaseballPlayerStat GB
			INNER JOIN
				dbo.GameRoster G
				ON G.GameRosterId = GB.GameRosterId
			INNER JOIN
				dbo.EventMeta EM
				ON EM.EventMetaId = G.GameRosterId
			WHERE
				((EM.OwnerOrganizationId = CAST(' + CAST(@OrganizationId AS VARCHAR(10))+ ' AS INT)
				AND EM.SeasonId = CAST(' +  CAST(@SeasonId AS VARCHAR(10)) + ' AS INT))
					OR G.SeasonTeamId = CAST(' +  CAST(ISNULL(@SeasonTeamId,0) AS VARCHAR(10)) + ' AS INT)) 
				AND EM.DeletedDate IS NULL
			GROUP BY 
				GB.PlayerId';
		END;
		ELSE IF @SportsName = 'soccer'
		BEGIN
			--select @MappedColumnName , CAST(@OrganizationId AS VARCHAR(10)), CAST(@SeasonId AS VARCHAR(10)), CAST(@SeasonTeamId AS VARCHAR(10))
			SET @SQL = N'INSERT INTO #Tmp_PlayerGameStat
			(PlayerId, TotalValue, TotalValue1) 
			SELECT GB.PlayerId, SUM(CAST(GB.'+ @MappedColumnName  + ' AS INT)) , SUM(CAST(GB.'+ @MappedColumnName  + ' AS INT))
			FROM
				dbo.GMSoccerPlayerStat GB
			INNER JOIN
				dbo.GameRoster G
				ON G.GameRosterId = GB.GameRosterId
			INNER JOIN
				dbo.EventMeta EM
				ON EM.EventMetaId = G.GameRosterId
			WHERE
				((EM.OwnerOrganizationId = CAST(' + CAST(@OrganizationId AS VARCHAR(10))+ ' AS INT)
				AND EM.SeasonId = CAST(' +  CAST(@SeasonId AS VARCHAR(10)) + ' AS INT))
					OR G.SeasonTeamId = CAST(' +  CAST(ISNULL(@SeasonTeamId ,0) AS VARCHAR(10)) + ' AS INT)) 
				AND EM.DeletedDate IS NULL
			GROUP BY 
				GB.PlayerId';
		END;
		--select @Sql
		-- EXECUTING DYNAMIC SQL
		EXECUTE sp_executeSQL   @SQL   -- Dynamic T-SQL
			
		--===== 
		SELECT
			ROW_NUMBER() OVER(ORDER BY T.TotalValue1 DESC ) AS RowNumber
				, UP.FullName1 AS PlayerName
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
				,CAST(UP.HighSchoolGraduation AS VARCHAR(6))AS GraduationYear
				,PJ.JerseyNumber AS JerseyNumber
				,T.TotalValue AS MeasuredValue
		INTO #Tmp_LeaderBoard
		FROM
			#Tmp_PlayerGameStat T
		INNER JOIN
			dbo.OrgPlayer OP
			ON OP.PlayerId = T.PlayerId
		INNER JOIN
			VW_UserProfile UP
			ON OP.UserId = UP.UserId
		INNER JOIN
			VWPlayerJersey PJ
			ON OP.PlayerId = PJ.PlayerId
		
		-- ADDED FOR SORTING PURPOSE ONLY ====== END
		SELECT * FROM #Tmp_LeaderBoard
		WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber;
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_LeaderBoard;
		
		-- ONLY WHEN SHOW ALL IS 0
		IF @ShowAll <> 1 
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END;
		
		DROP TABLE #Tmp_LeaderBoard;
		DROP TABLE #Tmp_PlayerGameStat;
	END;*/
	
	
	

END;