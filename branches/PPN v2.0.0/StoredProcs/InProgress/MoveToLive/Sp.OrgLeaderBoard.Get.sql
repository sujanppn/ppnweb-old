
/*get the top ranking player amoung the group (Leader board)
--Latest Jersey Number selected
@Created By: Manoj Kumar Shrestha
Created Date: 28-Dec-2017
Test: 

--DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);
EXEC [dbo].[Sp.OrgLeaderBoard.Get]
	@OrganizationId = 1398
	, @SeasonId  = 1911
	,@SeasonTeamId		 = 0
	,@IsActivityOrStat	= 'A'
	,@ItemId			 =	2067	--1619
	,@RequestingUserId = 2
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0
	

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 28-Jan-2019
Desc: if Activity's defaultRankingMeasurement is null take it as '1'
*/
--DROP PROCEDURE [Sp.OrganizationLeaderBoard.Get]
ALTER PROCEDURE [dbo].[Sp.OrgLeaderBoard.Get]
(
	@OrganizationId 	INT = 0
	,@SeasonId			INT = 0
	,@SeasonTeamId		INT = 0
	,@IsActivityOrStat	CHAR(1) = ''
	,@ItemId			INT = 0
	--,@PBActivityId		INT = 0
	--,@GameStatisticsId	INT = 0
	,@RequestingUserId	INT = 0
	,@RootURL VARCHAR(300) = 'https://api.ppnsports.com'
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @IsLowestBest BIT = CAST(0 AS BIT),@TotalRecords INT = 0, @SportsName VARCHAR(30)
		,@IsLowestBest2 BIT = CAST(0 AS BIT), @IsLowestBest3 BIT = CAST(0 AS BIT);
	DECLARE @SQL NVARCHAR(MAX), @MappedColumnName VARCHAR(100)
	
	IF @SeasonTeamId = 0
		SET @SeasonTeamId = NULL;
	
	--Leader board from the Activity
	IF @IsActivityOrStat = 'A'
	BEGIN
		--====== check is measurement Lowest value is best or not
		SELECT @IsLowestBest = IsLowestBest1,@IsLowestBest2 = IsLowestBest2, @IsLowestBest3 = IsLowestBest3
		FROM 
			dbo.PBActivity
		WHERE 
			PBActivityId = @ItemId
			
		CREATE TABLE #Tmp_Tryout
		(
			UserId INT
			,MeasurementUnitId INT
			,MeasuredValue NUMERIC(12,3)
		);
	
		-- FIND OUT THE HOW MANY USERS ARE INVOLVED IN THE GIVEN Activity for the given season
		INSERT INTO #Tmp_Tryout
		(UserId,  MeasurementUnitId, MeasuredValue)
		SELECT  T.UserId
		,(CASE WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 1 THEN MAX(P1.MeasurementUnitId) 
				WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 2 THEN  MAX(P1.MeasurementUnitId2)
				WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 3 THEN  MAX(P1.MeasurementUnitId3) END) AS MeasurementUnitId
		,(CASE WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 1 THEN 
			(CASE WHEN @IsLowestBest = 1 THEN MIN(PAM.MeasuredValue) ELSE	MAX(PAM.MeasuredValue) END)
			WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 2 THEN 
			(CASE WHEN @IsLowestBest2 = 1 THEN MIN(PAM.MeasuredValue2) ELSE	MAX(PAM.MeasuredValue2) END)
			WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 3 THEN 
			(CASE WHEN @IsLowestBest3 = 1 THEN MIN(PAM.MeasuredValue3) ELSE	MAX(PAM.MeasuredValue3) END) END)
			AS MeasuredValue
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
			PBTemplateActivity PA
			ON PA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
		INNER JOIN
			PBActivity P1
			ON P1.PBActivityId = PA.PBActivityId
		INNER JOIN
			dbo.Tryouts T
			ON EM.EventMetaId = T.EventMetaId	
		INNER JOIN
			dbo.PlayerActivityMeasurement PAM
			ON PAM.TryoutId = T.TryoutId
			AND PAM.PBTemplateActivityId = PA.PBTemplateActivityId
		WHERE
			PA.PBActivityId = @ItemId
			AND ((EM.OwnerOrganizationId = @OrganizationId
				AND EM.SeasonId = @SeasonId)
				OR EM.SeasonTeamId = @SeasonTeamId
				--OR EM.EventMetaId IN (SELECT EventMetaId FROM  EventInvitees EI WHERE InviteeType = 'T' AND InviteeCode = @SeasonTeamId)
				)
			AND T.InviteStatus = 'J'
			AND EM.DeletedDate IS NULL
			AND P.DeletedDate IS NULL
			AND PAG.DeletedDate IS NULL
			AND PAS.DeletedDate IS NULL
			AND PA.DeletedDate IS NULL
			AND T.DeletedDate IS NULL
		GROUP BY T.UserId, P1.MeasurementUnitId,ISNULL(P1.DefaultRankingMeasurement,1)
		
		-- FIND OUT THE HOW MANY USERS ARE INVOLVED IN THE GIVEN Activity for the given season
		INSERT INTO #Tmp_Tryout
		(UserId,  MeasurementUnitId, MeasuredValue)
		SELECT  T.UserId
		, (CASE WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 1 THEN MAX(P1.MeasurementUnitId) 
				WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 2 THEN MAX(P1.MeasurementUnitId2)
				WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 3 THEN MAX(P1.MeasurementUnitId3) END) AS MeasurementUnitId
		, (CASE WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 1 THEN 
			(CASE WHEN @IsLowestBest = 1 THEN MIN(PAS1.MeasuredValue) ELSE	MAX(PAS1.MeasuredValue) END)
			WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 2 THEN 
			(CASE WHEN @IsLowestBest2 = 1 THEN MIN(PAS1.MeasuredValue2) ELSE	MAX(PAS1.MeasuredValue2) END)
			WHEN ISNULL(P1.DefaultRankingMeasurement,1) = 3 THEN 
			(CASE WHEN @IsLowestBest3 = 1 THEN MIN(PAS1.MeasuredValue3) ELSE	MAX(PAS1.MeasuredValue3) END) END)
			AS MeasuredValue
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
			PBTemplateActivity PA
			ON PA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
		INNER JOIN
			PBActivity P1
			ON P1.PBActivityId = PA.PBActivityId
		INNER JOIN
			dbo.Tryouts T
			ON EM.EventMetaId = T.EventMetaId	
		INNER JOIN
			dbo.PlayerActivitySet PAS1
			ON PAS1.TryoutId = T.TryoutId
			AND PAS1.PBTemplateActivityId = PA.PBTemplateActivityId
		WHERE
			PA.PBActivityId = @ItemId
			AND ((EM.OwnerOrganizationId = @OrganizationId
				AND EM.SeasonId = @SeasonId)
				OR EM.SeasonTeamId = @SeasonTeamId
				--OR EM.EventMetaId IN (SELECT EventMetaId FROM  EventInvitees EI WHERE InviteeType = 'T' AND InviteeCode = @SeasonTeamId)
				)
			AND T.InviteStatus = 'J'
			AND EM.DeletedDate IS NULL
			AND P.DeletedDate IS NULL
			AND PAG.DeletedDate IS NULL
			AND PAS.DeletedDate IS NULL
			AND PA.DeletedDate IS NULL
			AND T.DeletedDate IS NULL
		GROUP BY T.UserId, P1.MeasurementUnitId,ISNULL(P1.DefaultRankingMeasurement,1)
		
				
		/*SELECT UserId, MeasurementUnitId, (CASE WHEN @IsLowestBest = 1 THEN MIN(MeasuredValue) ELSE MAX(MeasuredValue) END) AS MeasuredValue
		INTO #Tmp_Tryout1
		FROM
			#Tmp_Tryout 
		  GROUP BY UserId, MeasurementUnitId*/
		--select * from #Tmp_Tryout 
		--===================

		DELETE FROM #Tmp_Tryout WHERE MeasuredValue IS NULL

		SELECT 
			ROW_NUMBER() OVER(ORDER BY (CASE WHEN @IsLowestBest = 1 THEN T.MeasuredValue ELSE 0 END) ASC,
				(CASE WHEN @IsLowestBest = 0 THEN T.MeasuredValue ELSE 0 END) DESC ) AS RowNumber
			, UP.FullName1 AS PlayerName
			,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
			,CAST(UP.HighSchoolGraduation AS VARCHAR(6))AS GraduationYear
			,PJ.JerseyNumber AS JerseyNumber
			,FORMAT(T.MeasuredValue, ISNULL(MU.UnitDataType,'N2')) AS MeasuredValue
			,MU.ShortName AS MeasurementUnitName
			,MU.UnitDataType 
			,OP.UserId as UserId
		INTO #Tmp_Leader
		FROM
			#Tmp_Tryout T
		INNER JOIN 
			VW_UserProfile UP
			ON UP.UserId = T.UserId
		INNER JOIN
			OrgPlayer OP
			ON UP.UserId = OP.UserId
		INNER JOIN
			VWPlayerJersey PJ
			ON OP.PlayerId = PJ.PlayerId
		LEFT JOIN
			MeasurementUnit MU
			ON MU.MeasurementId = T.MeasurementUnitId
		WHERE
			OP.OrganizationId = @OrganizationId
			
		--ORDER BY  (CASE WHEN @IsLowestBest = 1 THEN PAM.MeasuredValue ELSE 0 END) ASC,
		--(CASE WHEN @IsLowestBest = 0 THEN PAM.MeasuredValue ELSE 0 END) DESC 
		
		
		-- ADDED FOR SORTING PURPOSE ONLY ====== END
		SELECT * FROM #Tmp_Leader
		WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber;
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_Leader;
		
		-- ONLY WHEN SHOW ALL IS 0
		IF @ShowAll <> 1 
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END;
		
		DROP TABLE #Tmp_Leader;
		DROP TABLE #Tmp_Tryout;
		--DROP TABLE #Tmp_Tryout1;
		
	END;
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
			,TotalValue1 NUMERIC(12,3)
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
				,OP.UserId as UserId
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
	END;
	
	
	

END;