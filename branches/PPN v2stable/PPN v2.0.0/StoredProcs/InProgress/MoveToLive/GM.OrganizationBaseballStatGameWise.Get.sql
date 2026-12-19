
/*  THIS IS USED TO GET Organization Team's Gamewise summary stat
Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.OrganizationBaseballStatGameWise.Get]
@SeasonTeamId = 10
,@RequestingUserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.OrganizationBaseballStatGameWise.Get]
(
	@SeasonTeamId INT
	,@RequestingUserId INT  = NULl
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*IF ISNULL(@CurYear,0) = 0
		SET @CurYear = Year(GETUTCDATE());*/
		
	-- selecting individual game stat
	SELECT  GR.SeasonTeamId
		,ST.SeasonTeamName AS TeamName
		,GR.GameRosterId AS GameRosterId
		,ISNULL(GR.RosterName,'') AS RosterName
		,ISNULL(GS.OpponentTeamName,'') AS OpponentTeamName
		,EM.StartDate AS GameDate
		,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
		,CASE WHEN SUM(AtBat) = 0 THEN '' ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND((SUM(BatHits)*1.0/SUM(AtBat)),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,5),'') END AS Average
		,SUM(PitchCount) AS PitchCount, SUM(PitchHits) AS PitchHits, SUM(BB) AS BB, SUM(K) As K, SUM(Runs) AS Runs
		,SUM(Innings) AS Innings, SUM(Errors) AS Errors, SUM(Assists) AS Assists, SUM(TotalChances) AS TotalChances
		,([dbo].[GM.GamewinLoss] (GR.GameRosterId)) AS WinLoss
	INTO 
		#Tmp_Teamgamestat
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
		[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
		ON GR.SeasonTeamId = ST.SeasonTeamId
	WHERE
		 GR.SeasonTeamId = @SeasonTeamId
		AND BPS.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND GS.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
	GROUP BY GR.SeasonTeamId, ST.SeasonTeamName,GR.GameRosterId, GR.RosterName, GS.OpponentTeamName,EM.StartDate;
		
	SELECT SeasonTeamId, TeamName, GameRosterId, RosterName, OpponentTeamName, GameDate, AtBat, BatHits, QABs,
		CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average ,
		PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances, WinLoss FROM #Tmp_Teamgamestat
	ORDER BY TeamName;
	
	DROP TABLE #Tmp_Teamgamestat;
		
END;