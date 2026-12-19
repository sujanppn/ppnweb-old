
/*  THIS IS USED TO GET THE PLAYER GAME STAT for public profile (Player's Individual game stat of the Team for the year)
Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.PlayerBaseballstatTeamwise.Get]
@UserId = 19
,@SeasonTeamId = 10
,@RequestingUserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.PlayerBaseballstatTeamwise.Get]
(
	@UserId	INT 
	,@SeasonTeamId INT
	,@RequestingUserId INT  = NULl
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- selecting individual game stat
	SELECT  GR.SeasonTeamId
		,(SELECT SeasonTeamName FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) WHERE SeasonTeamId = GR.SeasonTeamId AND DeletedDate IS NULL) TeamName
		,ISNULL(GR.RosterName,'') AS RosterName
		,ISNULL(GS.OpponentTeamName,'') AS OpponentTeamName
		,AtBat AS AtBat, BatHits AS BatHits, QABs AS QABs
		,CASE WHEN AtBat = 0 THEN '' ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND((BatHits*1.0/AtBat),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,5),'') END AS Average
		,PitchCount AS PitchCount, PitchHits AS PitchHits, BB AS BB, K As K, Runs AS Runs
		,Innings AS Innings, Errors AS Errors, Assists AS Assists, TotalChances AS TotalChances
		,EM.StartDate AS GameDate
		,([dbo].[GM.GamewinLoss] (BPS.GameRosterId)) AS WinLoss
	INTO 
		#Tmp_PlayerStat
	FROM
		[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON BPS.GameRosterId = GR.GameRosterId
	INNER JOIN
		[dbo].[GMGameStat] GS WITH (NOLOCK)
		ON BPS.GameRosterId = GS.GameRosterId
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON GR.GameRosterId = EM.EventMetaId	
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON BPS.PlayerId = OP.PlayerId
	WHERE
		OP.UserId = @UserId
		AND GR.SeasonTeamId = @SeasonTeamId
		AND BPS.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND GS.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL;
		
	SELECT SeasonTeamId, TeamName, RosterName, OpponentTeamName, AtBat, BatHits, QABs, CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average , PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances, GameDate,WinLoss FROM #Tmp_PlayerStat;
	
	DROP TABLE #Tmp_PlayerStat;
		
		
	
	
	

END;