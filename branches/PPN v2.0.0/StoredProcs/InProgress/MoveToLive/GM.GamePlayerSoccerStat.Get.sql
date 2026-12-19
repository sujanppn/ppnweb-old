
/*  THIS IS USED TO GET Each player's game stat for GameRoster
Created by:     Deepshikha Khadgi
Created Date:    17-May-2016
Desc:            To Get Data From [dbo].[GM.GamePlayerSoccerStat.Get]
Test: 
EXEC [dbo].[GM.GamePlayerSoccerStat.Get]
@GameRosterId = 3004
,@RequestingUserId = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.GamePlayerSoccerStat.Get]
(
	@GameRosterId	BIGINT 
	,@RequestingUserId INT  = NUll
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;		

	-- selecting individual Player game Stat
	SELECT  G.GameRosterId
		, UI.UserId
		, UI.FullName AS PlayerName
		,G.PlayerId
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
		--,G.[GamePlayed] AS GamePlayed
		,G.[Shots] AS Shots
		,G.[FoulsSuffered] AS FoulsSuffered
		,G.[Tackles] AS Tackles
		,G.[OpponentShotsOnGoal] AS OpponentShotsOnGoal
		,G.[GoalSaves] AS GoalSaves
		,G.[PenaltySaves] AS PenaltySaves
		,G.[SavePercentage] AS SavePercentage
		,ISNULL(G.Comments,'') AS Comments
		,([dbo].[GM.GamewinLoss](G.GameRosterId)) AS GamewinLoss
	FROM
		[dbo].[GMSoccerPlayerStat] G  WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON G.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	WHERE
		G.GameRosterId = @GameRosterId
		AND G.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
	ORDER BY UI.FullName;
END;