/*  THIS IS USED TO GET Organization Team's Gamewise summary stat
Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.OrganizationBaseballStatGameWise.Get]
@CurYear = 2015
,@OrganizationId = 2
,@SeasonTeamId = 10
,@RequestingUserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.OrganizationBaseballStatGameWise.Get]
(
	@CurYear	INT = 2015
	,@OrganizationId	INT 
	,@SeasonTeamId INT
	,@RequestingUserId INT  = NULl
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@CurYear,0) = 0
		SET @CurYear = Year(GETUTCDATE());
		
	-- selecting individual game stat
	SELECT  GR.SeasonTeamId
		,ST.SeasonTeamName AS TeamName
		,GR.GameRosterId AS GameRosterId
		,ISNULL(GR.RosterName,'') AS RosterName
		,ISNULL(GS.OpponentTeamName,'') AS OpponentTeamName
		,EM.StartDate AS GameDate
		,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
		,CAST((SUM(BatHits)*1.0/SUM(AtBat)) AS NUMERIC(5,2)) AS Average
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
		ST.OrganizationId = @OrganizationId
		AND GR.SeasonTeamId = @SeasonTeamId
		AND YEAR(EM.StartDate) = @CurYear
		AND BPS.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND GS.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
	GROUP BY GR.SeasonTeamId, ST.SeasonTeamName,GR.GameRosterId, GR.RosterName, GS.OpponentTeamName,EM.StartDate;
		
	SELECT * FROM #Tmp_Teamgamestat;
	
	DROP TABLE #Tmp_Teamgamestat;
		
END;