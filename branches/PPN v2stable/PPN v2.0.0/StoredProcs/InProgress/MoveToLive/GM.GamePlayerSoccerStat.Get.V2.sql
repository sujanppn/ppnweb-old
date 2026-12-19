/*  THIS IS USED TO GET Each player's Soccer game stat for mobile
 GameRoster
Created by:     KRISHNA PRASAD BELBASE
Created Date:    28-NOV-2017
Desc:            To Get Data From [dbo].[GM.GamePlayerSoccerStat.Get.V2]
Test: 
EXEC [dbo].[GM.GamePlayerSoccerStat.Get.V2]
@sportId=3,
@OrgSeasonTeamId=172,
@UserId =1056

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GM.GamePlayerSoccerStat.Get.V2]
(@SportId         INT,
 @OrgSeasonTeamId INT,
 @UserId          INT
)
AS
	    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
		   SET NOCOUNT ON;

		   SELECT *
		   INTO [#TEMPDATA]
		   FROM
		   (
			  SELECT [GR].[SeasonTeamId] AS [SeasonTeamId],
				    [GR].[GameRosterId] AS [GameRosterId],
				    [GP].[PlayerId] AS     [PlayerId],
				    [OP].[UserId] AS       [UserId], --,[OPP].[PositionId] AS     [PlayerPostion] 
				    [TP].[PositionId],
				    [P].[PositionName],
				    [P].[ShortName]
			  FROM [OrgPlayer] AS [OP]
			  JOIN [dbo].[OrgSeasonTeamRosterPlayerPosition] AS [TP] ON([TP].[PlayerId] = [OP].[PlayerId])
			  JOIN [Position] AS [P] ON([P].[PositionId] = [TP].[PositionId])
			  JOIN [GameRosterPlayer] AS [GP] ON([OP].[PlayerId] = [GP].[PlayerId])
			  JOIN [GameRoster] AS [GR] ON([GP].[GameRosterId] = [GR].[GameRosterId])
			  WHERE [GR].[SeasonTeamId] = @OrgSeasonTeamId
				   AND [OP].[UserId] = @UserId
---AND [TP].[PositionId] = 17		   
		   ) AS [X]

--DECLARE @PLAYERID INT=
--(
--SELECT DISTINCT
--   [PlayerId]
--FROM [#TEMPDATA]
--WHERE [UserId] = @UserId
--  AND [SeasonTeamId] = @OrgSeasonTeamId
--)
-- selecting individual Player game Stat
		   SELECT [G].[CreatedDate],
				[G].[GameRosterId],
				[G].[PlayerId],
				[TP].[ShortName],
				[G].[GameStarted] AS                            [GameStarted],
				[G].[MinutesPlayed] AS                          [MinutesPlayed],
				ISNULL([G].[Goals], 0) AS                       [Goals],
				ISNULL([G].[Assists], 0) AS                     [Assists],
				ISNULL([G].[PenaltyMissed], 0) AS               [PenaltyMissed],
				ISNULL([G].[YellowCards], 0) AS                 [YellowCards],
				ISNULL([G].[RedCards], 0) AS                    [RedCards],
				ISNULL([G].[ShotsOnGoal], 0) AS                 [ShotsOnGoal],
				ISNULL([G].[FoulsCommitted], 0) AS              [FoulsCommitted],
				ISNULL([G].[OwnGoal], 0) AS                     [OwnGoal], ---,G.[GamePlayed] AS GamePlayed
				ISNULL([G].[Shots], 0) AS                       [Shots],
				ISNULL([G].[FoulsSuffered], 0) AS               [FoulsSuffered],
				ISNULL([G].[Tackles], 0) AS                     [Tackles],
				ISNULL([G].[OpponentShotsOnGoal], 0) AS         [OpponentShotsOnGoal],
				ISNULL([G].[GoalSaves], 0) AS                   [GoalSaves],
				ISNULL([G].[PenaltySaves], 0) AS                [PenaltySaves],
				ISNULL([G].[SavePercentage], 0) AS              [SavePercentage],
				ISNULL([G].[Comments], '') AS                   [Comments],
				([dbo].[GM.GamewinLoss]([G].[GameRosterId])) AS [GamewinLoss]
		   INTO [#TBL_GMSoccerPlayerStat]
		   FROM [dbo].[GMSoccerPlayerStat] AS [G] WITH (NOLOCK)
		   JOIN [#TEMPDATA] AS [TP] ON [G].[GameRosterId] = [TP].[GameRosterId]
--WHERE [TP].[UserId] = @UserId
--  AND [TP].[SeasonTeamId] = @OrgSeasonTeamId
--  AND [G].[PlayerId] = @PLAYERID
		   SELECT 'GM'+CAST(ROW_NUMBER() OVER(ORDER BY [CreatedDate]) AS NVARCHAR(3)) AS [GAMES],
				*
		   FROM [#TBL_GMSoccerPlayerStat]
		   DECLARE @PlayerPosition NVARCHAR(3);
		   SET @PlayerPosition=
		   (
			  SELECT TOP 1 [ShortName]
			  FROM [#TBL_GMSoccerPlayerStat]
		   );
		   IF(@PlayerPosition = 'GK')
			  BEGIN
				 SELECT COUNT(*) AS         [GamePlayed],
					   SUM([GoalSaves]) AS [GoalSaves]
				 FROM [#TBL_GMSoccerPlayerStat]
			  END
			  ELSE
			  BEGIN
				 SELECT COUNT(*) AS     [GamePlayed],
					   SUM([Goals]) AS [Goals]
				 FROM [#TBL_GMSoccerPlayerStat]
			  END

-- DROPPING TEMPORARY TABLE
		   DROP TABLE [#TBL_GMSoccerPlayerStat];
		   DROP TABLE [#TEMPDATA];
	    END;