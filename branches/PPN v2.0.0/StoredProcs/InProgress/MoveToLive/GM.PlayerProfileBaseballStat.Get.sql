

/*  THIS IS USED TO GET THE PLAYER GAME STAT for public profile (Player's TEAMWISE SUMMARY OF STAT FOR THE YEAR)
Summary of Game stat of team for Year 

Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.PlayerProfileBaseballStat.Get]
@SeasonId = 0
,@UserId = 335
,@RequestingUserId = 335


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.PlayerProfileBaseballStat.Get]
(
	@SeasonId	INT = 2
	,@UserId	INT = NULL
	,@RequestingUserId INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*IF ISNULL(@CurYear,0) = 0
		SET @CurYear = Year(GETUTCDATE());*/
		
	DECLARE @UserType VARCHAR(10),@IsParent BIT = 0;
	
	-- checking requesting user is player or coach
	SELECT @UserType = EC.ShortName
	FROM 
		[dbo].[UserInfo] UI WITH (NOLOCK)
	INNER JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId 
		AND UI.DeletedDate IS NULL;
		
	IF @UserType = 'PR' 
		AND EXISTS (SELECT 1 FROM ParentPlayerMap
					WHERE
						ParentUserId = @RequestingUserId
						AND PlayerUserId = @UserId
						AND CancelledDate IS NULL)
	BEGIN
		SET @IsParent = CAST(1 AS BIT);
	END;
	
	-- IF Requesting user is Player 
	IF @UserType = 'PL' AND @UserId = @RequestingUserId
		OR @IsParent = 1
	BEGIN
		-- FIND OUT GAME WIN/LOSS
		SELECT  GS.SeasonTeamId,(CASE WHEN GS.TeamScore IS NULL THEN 'NoResult' 
				WHEN GS.OpponentScore IS NULL THEN 'NoResult'
				WHEN GS.TeamScore = GS.OpponentScore THEN 'Draw'
				WHEN GS.TeamScore > GS.OpponentScore THEN 'Win'
				WHEN GS.TeamScore < GS.OpponentScore THEN 'Loss' END) AS WIN
		INTO #Tmp_Win			
		FROM
			[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN
			[dbo].[GMGameStat] GS WITH (NOLOCK)
			ON BPS.GameRosterId = GS.GameRosterId
		/*INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GS.GameRosterId = EM.EventMetaId	*/
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON BPS.PlayerId = OP.PlayerId
		INNER JOIN
			VWUserCurrentSeason VUC
			ON OP.PlayerId = VUC.PlayerId
			AND GS.SeasonTeamId = VUC.SeasonTeamId
		WHERE
			OP.UserId = @UserId
			--AND GR.SeasonTeamId = @SeasonTeamId
			--AND YEAR(EM.StartDate) = @CurYear
			AND BPS.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL
			--AND EM.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			
		-- SELECTING PLAYER ALL TEAMS
		SELECT VUC.SeasonTeamId, VUC.SeasonTeamName
		INTO #TMP_PlayerAllTeam
		FROM
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
		INNER JOIN
			VWUserCurrentSeason VUC
			ON OP.PlayerId = VUC.PlayerId
		INNER JOIN
			OrganizationInfo OI
			ON OI.OrganizationId = OP.OrganizationId
		INNER JOIN
			SportsType ST
			ON ST.SportsId = OI.DefaultSportsId
		WHERE
			OP.UserId = @UserId
			AND ST.DefSportsId = 'baseball';
			
		-- selecting season team wise game stat
		SELECT  T.SeasonTeamId
			,(SELECT SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId = T.SeasonTeamId AND DeletedDate IS NULL) TeamName
			,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
			,CASE WHEN SUM(AtBat) = 0 THEN '' ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND((SUM(BatHits)*1.0/SUM(AtBat)),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,5),'') END AS Average
			,SUM(PitchCount) AS PitchCount, SUM(PitchHits) AS PitchHits, SUM(BB) AS BB, SUM(K) As K, SUM(Runs) AS Runs
			,SUM(Innings) AS Innings, SUM(Errors) AS Errors, SUM(Assists) AS Assists, SUM(TotalChances) AS TotalChances
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Win') AS Win
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Loss') AS Loss
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Draw') AS Draw
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'NoResult') AS NoResult
		INTO 
			#Tmp_PlayerStat
		FROM
			[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN
			[dbo].[GameRoster] GR WITH (NOLOCK)
			ON BPS.GameRosterId = GR.GameRosterId
			AND BPS.DeletedDate IS NULL
			AND GR.DeletedDate IS NULL
		/*INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GR.GameRosterId = EM.EventMetaId	*/
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON BPS.PlayerId = OP.PlayerId
			AND OP.UserId = @UserId
			AND OP.DeletedDate IS NULL
		INNER JOIN
			VWUserCurrentSeason VUC
			ON OP.PlayerId = VUC.PlayerId
			AND GR.SeasonTeamId = VUC.SeasonTeamId	
		RIGHT JOIN
			#TMP_PlayerAllTeam T
			ON T.SeasonTeamId = GR.SeasonTeamId
		GROUP BY  T.SeasonTeamId;
		
		
		SELECT SeasonTeamId, TeamName, AtBat, BatHits, QABs, CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average , PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances, Win, Loss, Draw, NoResult FROM #Tmp_PlayerStat;
		
		DROP TABLE #Tmp_Win;
		DROP TABLE #TMP_PlayerAllTeam
		DROP TABLE #Tmp_PlayerStat;

	END;
	-- IF REQUESTING USER IS COACH
	ELSE IF @UserType = 'CO' 
	BEGIN
		-- FIND OUT GAME WIN/LOSS
		SELECT  GS.SeasonTeamId,(CASE WHEN GS.TeamScore IS NULL THEN 'NoResult' 
				WHEN GS.OpponentScore IS NULL THEN 'NoResult'
				WHEN GS.TeamScore = GS.OpponentScore THEN 'Draw'
				WHEN GS.TeamScore > GS.OpponentScore THEN 'Win'
				WHEN GS.TeamScore < GS.OpponentScore THEN 'Loss' END) AS WIN
		INTO #Tmp_Win1		
		FROM
			[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN
			[dbo].[GMGameStat] GS WITH (NOLOCK)
			ON BPS.GameRosterId = GS.GameRosterId
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON BPS.PlayerId = OP.PlayerId
		INNER JOIN
			VWUserCurrentSeason VUC
			ON OP.PlayerId = VUC.PlayerId
			AND GS.SeasonTeamId = VUC.SeasonTeamId
		WHERE
			OP.UserId = @UserId
			AND VUC.SeasonId = @SeasonId
			AND BPS.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			
		-- SELECTING PLAYER ALL TEAMS
		SELECT VUC.SeasonTeamId, VUC.SeasonTeamName
		INTO #TMP_PlayerAllTeamCoach
		FROM
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
		INNER JOIN
			VWUserCurrentSeason VUC
			ON OP.PlayerId = VUC.PlayerId
		INNER JOIN
			OrganizationInfo OI
			ON OI.OrganizationId = OP.OrganizationId
		INNER JOIN
			SportsType ST
			ON ST.SportsId = OI.DefaultSportsId
		WHERE
			OP.UserId = @UserId
			AND ST.DefSportsId = 'baseball'
			AND VUC.SeasonId = @SeasonId;
		
			
			
		-- selecting season team wise game stat
		SELECT  T.SeasonTeamId
			,(SELECT SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId = T.SeasonTeamId AND DeletedDate IS NULL) TeamName
			,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
			,CASE WHEN SUM(AtBat) = 0 THEN '' ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND((SUM(BatHits)*1.0/SUM(AtBat)),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,5),'') END AS Average
			,SUM(PitchCount) AS PitchCount, SUM(PitchHits) AS PitchHits, SUM(BB) AS BB, SUM(K) As K, SUM(Runs) AS Runs
			,SUM(Innings) AS Innings, SUM(Errors) AS Errors, SUM(Assists) AS Assists, SUM(TotalChances) AS TotalChances
			,(SELECT COUNT(*) FROM #Tmp_Win1 WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Win') AS Win
			,(SELECT COUNT(*) FROM #Tmp_Win1 WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Loss') AS Loss
			,(SELECT COUNT(*) FROM #Tmp_Win1 WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Draw') AS Draw
			,(SELECT COUNT(*) FROM #Tmp_Win1 WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'NoResult') AS NoResult
		INTO 
			#Tmp_PlayerStat1
		FROM
			[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN
			[dbo].[GameRoster] GR WITH (NOLOCK)
			ON BPS.GameRosterId = GR.GameRosterId
			AND BPS.DeletedDate IS NULL
			AND GR.DeletedDate IS NULL
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON BPS.PlayerId = OP.PlayerId
			AND OP.UserId = @UserId
			AND OP.DeletedDate IS NULL
		INNER JOIN
			VWUserCurrentSeason VUC
			ON OP.PlayerId = VUC.PlayerId
			AND GR.SeasonTeamId = VUC.SeasonTeamId	
			AND VUC.SeasonId = @SeasonId
		RIGHT JOIN
			#TMP_PlayerAllTeamCoach T
			ON T.SeasonTeamId = GR.SeasonTeamId
		GROUP BY  T.SeasonTeamId;
		
		
		SELECT SeasonTeamId, TeamName, AtBat, BatHits, QABs, CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average , PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances, Win, Loss, Draw, NoResult FROM #Tmp_PlayerStat1;
	
		DROP TABLE #Tmp_Win1;
		DROP TABLE #Tmp_PlayerStat1;
		DROP TABLE #TMP_PlayerAllTeamCoach
	END;
	

END;