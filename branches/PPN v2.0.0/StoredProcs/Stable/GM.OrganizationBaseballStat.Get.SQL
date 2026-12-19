/*  THIS IS USED TO GET THE Organization Teamwise summary of game stat

Created by:      Manoj Kumar Shrestha
Created Date:    23-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.OrganizationBaseballTeamStat.Get]
@CurYear = 2015
,@OrganizationId = 2
,@RequestingUserId = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.OrganizationBaseballTeamStat.Get]
(
	@CurYear	INT = 2015
	,@OrganizationId	INT = NULL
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
		[dbo].[GMGameStat] GS WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON GS.GameRosterId = EM.EventMetaId	
	INNER JOIN
		[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
		ON GS.SeasonTeamId = ST.SeasonTeamId
	WHERE
		ST.OrganizationId = @OrganizationId
		AND YEAR(EM.StartDate) = @CurYear		
		AND GS.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL;
		
		
	-- selecting season team wise game stat summary 
	SELECT  GR.SeasonTeamId
		,ST.SeasonTeamName AS TeamName
		,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
		,CAST((SUM(BatHits)*1.0/SUM(AtBat)) AS NUMERIC(5,2)) AS Average
		,SUM(PitchCount) AS PitchCount, SUM(PitchHits) AS PitchHits, SUM(BB) AS BB, SUM(K) As K, SUM(Runs) AS Runs
		,SUM(Innings) AS Innings, SUM(Errors) AS Errors, SUM(Assists) AS Assists, SUM(TotalChances) AS TotalChances
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Win') AS Win
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Loss') AS Loss
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Draw') AS Draw
		,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'NoResult') AS NoResult
	INTO 
		#Tmp_OrgTeamStat
	FROM
		[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON BPS.GameRosterId = GR.GameRosterId
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON GR.GameRosterId = EM.EventMetaId	
	INNER JOIN
		[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
		ON GR.SeasonTeamId = ST.SeasonTeamId
	WHERE
		ST.OrganizationId = @OrganizationId
		AND YEAR(EM.StartDate) = @CurYear
		AND BPS.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
	GROUP BY  GR.SeasonTeamId,ST.SeasonTeamName;
	
	SELECT * FROM #Tmp_OrgTeamStat;
	
	DROP TABLE #Tmp_OrgTeamStat;
	
	DROP TABLE #Tmp_Win;
	
	
END;