
/*  THIS IS USED TO GET THE PLAYER GAME STAT for public profile (Player's Individual game stat of the Team for the year)
Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMSoccerPlayerStat] 
Test: 
EXEC [dbo].[GM.PlayerSoccerstatTeamwise.Get]
@CurYear = 2015
,@UserId = 19
,@SeasonTeamId = 10
,@RequestingUserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.PlayerSoccerstatTeamwise.Get]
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
		,G.[GameRosterId] AS GameRosterId
		,G.[PlayerId] AS PlayerId
		,G.[GameStarted] AS GameStarted
		,G.[MinutesPlayed] AS MinutesPlayed
		,G.[Goals] AS Goals
		,G.[Assists] AS Assists
		,G.[PenaltyMissed] As PenaltyMissed
		,G.[YellowCards] AS YellowCards
		,G.[RedCards] AS RedCards
		,G.[ShotsOnGoal] AS ShotsOnGoal
		,G.[FoulsCommitted] AS FoulsCommitted
		,G.[OwnGoal] AS OwnGoal
		,G.[Shots] AS Shots
		,G.[FoulsSuffered] AS FoulsSuffered
		,G.[Tackles] AS Tackles
		,G.[OpponentShotsOnGoal] AS OpponentShotsOnGoal
		,G.[GoalSaves] AS GoalSaves
		,G.[PenaltySaves] AS PenaltySaves
		,G.[SavePercentage] AS SavePercentage
		,ISNULL(G.Comments,'') AS Comments
		,([dbo].[GM.GamewinLoss](G.GameRosterId)) AS WinLoss
		,EM.StartDate AS GameDate
	INTO 
		#Tmp_PlayerStat
	FROM
		[dbo].[GMSoccerPlayerStat] G WITH (NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON G.GameRosterId = GR.GameRosterId
	INNER JOIN
		[dbo].[GMGameStat] GS WITH (NOLOCK)
		ON G.GameRosterId = GS.GameRosterId
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON GR.GameRosterId = EM.EventMetaId	
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON G.PlayerId = OP.PlayerId
	WHERE
		OP.UserId = @UserId
		AND GR.SeasonTeamId = @SeasonTeamId
		AND G.DeletedDate IS NULL
		AND GR.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND GS.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL;
		
	SELECT * FROM #Tmp_PlayerStat;
	
	DROP TABLE #Tmp_PlayerStat;
		
		
	
	
	

END;