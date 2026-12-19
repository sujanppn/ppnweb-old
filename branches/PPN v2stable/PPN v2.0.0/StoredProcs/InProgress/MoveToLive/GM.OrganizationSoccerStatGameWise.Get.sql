/*  THIS IS USED TO GET Organization Team's Gamewise summary Soccer stat
Created by:      Vivek Shrestha
Created Date:    20-May-2016
Desc:            To Get Data From [dbo].[GMSoccerPlayerStat] 
Test:

EXEC [dbo].[GM.OrganizationSoccerStatGameWise.Get]
@SeasonTeamId = 107
,@RequestingUserId = 1022

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.OrganizationSoccerStatGameWise.Get]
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

	WITH TMP_TeamGameStat as
	(
		SELECT GR.SeasonTeamId
			,ST.SeasonTeamName AS TeamName
			,GR.GameRosterId AS GameRosterId
			,ISNULL(GR.RosterName,'') AS RosterName
			,(EM.OpponentTeamId) AS OpponentTeamId
			,(CASE WHEN EM.OpponentTeamId IS NOT NULL THEN ST1.SeasonTeamName ELSE
									ISNULL(EM.Opponent,'')  END ) AS OpponentTeamName
			--,ISNULL(GS.OpponentTeamName,'') AS OpponentTeamName
			,EM.StartDate AS GameDate
			,SUM(ISNULL(Assists,0)) AS Assists
			,SUM(ISNULL(PenaltyMissed,0)) AS PenaltyMissed
			,SUM(ISNULL(YellowCards,0)) AS YellowCards
			,SUM(ISNULL(RedCards,0)) AS RedCards
			,SUM(ISNULL(ShotsOnGoal,0)) AS ShotsOnGoal
			,SUM(ISNULL(FoulsCommitted,0)) AS FoulsCommitted
			,SUM(ISNULL(OwnGoal,0)) AS OwnGoal
			,SUM(ISNULL(Shots,0)) AS Shots
			,SUM(ISNULL(FoulsSuffered,0)) AS FoulsSuffered
			,SUM(ISNULL(OpponentShotsOnGoal,0)) AS OpponentShotsOnGoal
			,SUM(ISNULL(Tackles,0)) AS Tackles
			,SUM(ISNULL(GoalSaves,0)) AS GoalSaves
			,SUM(ISNULL(PenaltySaves,0)) AS PenaltySaves
			,SUM(ISNULL(Goals,0)) AS GoalsFor
			,GS.OpponentScore AS GoalsAgainst
			,([dbo].[GM.GamewinLoss] (GR.GameRosterId)) AS WinLoss
		FROM
			[dbo].[GMSoccerPlayerStat] BPS WITH (NOLOCK)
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
		LEFT JOIN
			[dbo].[OrgSeasonTeam] ST1 WITH (NOLOCK)
			ON EM.OpponentTeamId = ST1.SeasonTeamId
		WHERE
			 GR.SeasonTeamId = @SeasonTeamId
			AND BPS.DeletedDate IS NULL
			AND GR.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
		GROUP BY GR.SeasonTeamId, ST.SeasonTeamName,GR.GameRosterId, GR.RosterName,EM.OpponentTeamId,ST1.SeasonTeamName, EM.Opponent,EM.StartDate, GS.OpponentScore
	)
	SELECT T.SeasonTeamId
		,T.GameRosterId
		,T.RosterName
		,T.TeamName
		,T.OpponentTeamId
		,T.OpponentTeamName
		,T.GameDate
		,T.Assists
		,T.PenaltyMissed
		,T.YellowCards
		,T.RedCards
		,T.Shots
		,T.ShotsOnGoal
		,T.FoulsCommitted
		,T.FoulsSuffered
		,T.OwnGoal
		,T.OpponentShotsOnGoal
		,T.Tackles
		,T.GoalsFor
		,T.GoalsAgainst
		,T.GoalsFor - T.GoalsAgainst GoalDifference
		,T.WinLoss

	INTO 
		#Tmp_TeamGameStat
	FROM TMP_TeamGameStat T
		
	SELECT * FROM #Tmp_TeamGameStat;
	
	DROP TABLE #Tmp_TeamGameStat;
		
END;