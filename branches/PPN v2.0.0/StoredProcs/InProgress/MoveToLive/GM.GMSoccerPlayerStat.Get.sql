/*  THIS IS USED TO GET THE PLAYER GAME STAT (for Soccer only)
Created by:      Deepshikha Khadgi
Created Date:    17th May, 2016
Desc:            To Get Data From [dbo].[GMSoccerPlayerStat] 
Test: 
EXEC [dbo].[GM.GMSoccerPlayerStat.Get]
@SoccerPlayerStatId = 0
,@GameRosterId = 3004
,@PlayerId = 320
,@RequestingUserId = 3
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

 Alter PROCEDURE [dbo].[GM.GMSoccerPlayerStat.Get]
(
	@SoccerPlayerStatId INT = 0
	,@GameRosterId BIGINT = 0
	,@PlayerId INT = 0
		,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY G.[SoccerPlayerStatId]))  AS RowNumber
	,G.SoccerPlayerStatId
	FROM
	[dbo].[GMSoccerPlayerStat] G WITH(NOLOCK)
	WHERE 
		(ISNULL(@SoccerPlayerStatId,0) = 0 OR G.SoccerPlayerStatId = @SoccerPlayerStatId)
		AND (G.GameRosterId = @GameRosterId)
		AND ( G.PlayerId = @PlayerId)
		
		AND (G.DeletedDate IS NULL )
	)
	SELECT
		RowNumber
		,G.[SoccerPlayerStatId] AS SoccerPlayerStatId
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
	INTO #TBL_GMSoccerPlayerStat
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[GMSoccerPlayerStat] G  WITH(NOLOCK) 
		ON G.SoccerPlayerStatId = T.SoccerPlayerStatId

	SELECT * FROM #TBL_GMSoccerPlayerStat
	
	-- DROPPING TEMPORARY TABLE
	DROP TABLE #TBL_GMSoccerPlayerStat;
END;

