/*  THIS IS USED TO GET THE PLAYER GAME STAT for public profile (Player's TEAMWISE SUMMARY OF STAT FOR THE YEAR)
Summary of Game stat of team for Year 

Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.PlayerProfileBaseballStat.Get]
@CurYear = 2015
,@UserId = 19
,@RequestingUserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.PlayerProfileBaseballStat.Get]
(
	@CurYear	INT = 2015
	,@UserId	INT = NULL
	,@RequestingUserId INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@CurYear,0) = 0
		SET @CurYear = Year(GETUTCDATE());
	
		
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
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON GS.GameRosterId = EM.EventMetaId	
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON BPS.PlayerId = OP.PlayerId
	WHERE
		OP.UserId = @UserId
		--AND GR.SeasonTeamId = @SeasonTeamId
		AND YEAR(EM.StartDate) = @CurYear
		AND BPS.DeletedDate IS NULL
		AND GS.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		
	-- selecting season team wise game stat
	SELECT  GR.SeasonTeamId
		,(SELECT SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId = GR.SeasonTeamId AND DeletedDate IS NULL) TeamName
		,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
		,  CAST((SUM(BatHits)*1.0/SUM(AtBat)) AS NUMERIC(5,2)) AS Average
		,SUM(PitchCount) AS PitchCount, SUM(PitchHits) AS PitchHits, SUM(BB) AS BB, SUM(K) As K, SUM(Runs) AS Runs
		,SUM(Innings) AS Innings, SUM(Errors) AS Errors, SUM(Assists) AS Assists, SUM(TotalChances) AS TotalChances
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Win') AS Win
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Loss') AS Loss
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Draw') AS Draw
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'NoResult') AS NoResult
	INTO 
		#Tmp_PlayerStat
	FROM
		[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON BPS.GameRosterId = GR.GameRosterId
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON GR.GameRosterId = EM.EventMetaId	
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON BPS.PlayerId = OP.PlayerId
	WHERE
		OP.UserId = @UserId
		--AND GR.SeasonTeamId = @SeasonTeamId
		AND YEAR(EM.StartDate) = @CurYear
		AND BPS.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
	GROUP BY  GR.SeasonTeamId;
	
	SELECT * FROM #Tmp_PlayerStat;
	
	DROP TABLE #Tmp_PlayerStat;
	
	DROP TABLE #Tmp_Win;
	
	/*
	SELECT SeasonTeamId
	INTO #Tmp_SeasonTeam
	FROM 
		[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgSeasonteam] ST WITH (NOLOCK)
		ON STR.SeasonTeamId = ST.SeasonTeamId 
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH(NOLOCK)
		ON STR.PlayerId = OP.PlayerId 
	WHERE
		OP.UserId = @UserId
		AND ST.SeasonYear = @CurYear
		AND STR.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		*/
	

END;