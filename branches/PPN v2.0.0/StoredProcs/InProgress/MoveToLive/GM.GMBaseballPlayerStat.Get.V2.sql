

/*  THIS IS USED TO GET THE PLAYER GAME STAT (for mobile Baseball only) 
Created by:     KRISHNA PRASAD BELBASE
Created Date:    28-NOV-2017
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat.V2] 
Test: 
EXEC [dbo].[GM.GMBaseballPlayerStat.Get.V2]
@sportId=1,
@OrgSeasonTeamId=111
,@UserId =335
*/

----SELECT * FROM [dbo].[SportsType]
/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GM.GMBaseballPlayerStat.Get.V2]
(@sportId         INT,
 @OrgSeasonTeamId INT,
 @UserId          INT
)
AS
	    BEGIN

		   SET NOCOUNT ON;

		   DECLARE @TotalRecords INT=0;

		   SELECT *
		   INTO [#TEMPDATA]
		   FROM
		   (
			  SELECT [GR].[SeasonTeamId] AS [SeasonTeamId],
				    [GR].[GameRosterId] AS [GameRosterId],
				    [GP].[PlayerId] AS     [PlayerId],
				    [OP].[UserId] AS       [UserId]
			  FROM [OrgPlayer] AS [OP]
			  JOIN [GameRosterPlayer] AS [GP] ON([OP].[PlayerId] = [GP].[PlayerId])
			  JOIN [GameRoster] AS [GR] ON([GP].[GameRosterId] = [GR].[GameRosterId])
			  WHERE [GR].[SeasonTeamId] = @OrgSeasonTeamId
				   AND [OP].[UserId] = @UserId
		   ) AS [X]

		   DECLARE @PLAYERID INT=
		   (
			  SELECT DISTINCT
				    [PlayerId]
			  FROM [#TEMPDATA]
			  WHERE [UserId] = @UserId
				   AND [SeasonTeamId] = @OrgSeasonTeamId
		   )

		   SELECT [G].[CreatedDate],
				[G].[BaseballPlayerStatId] AS                   [BaseballPlayerStatId],
				ISNULL([G].[GameRosterId], 0) AS                [GameRosterId],
				ISNULL([G].[PlayerId], 0) AS                    [PlayerId],
				ISNULL([G].[AtBat], 0) AS                       [AtBat],
				ISNULL([G].[BatHits], 0) AS                     [BatHits],
				ISNULL([G].[QABs], 0) AS                        [QABs],
				CASE
				    WHEN [AtBat] = 0
				    THEN ''
				    ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND(([BatHits] * 1.0 / [AtBat]), 3) AS NUMERIC(4, 3)) AS VARCHAR(5)), 1, 5), '')
									END AS                 [Average],
				ISNULL([G].[PitchCount], 0) AS                  [PitchCount],
				ISNULL([G].[PitchHits], 0) AS                   [PitchHits],
				ISNULL([G].[BB], 0) AS                          [BB],
				ISNULL([G].[K], 0) AS                           [K],
				ISNULL([G].[Runs], 0) AS                        [Runs],
				ISNULL([G].[Innings], 0) AS                     [Innings],
				ISNULL([G].[Errors], 0) AS                      [Errors],
				ISNULL([G].[Assists], 0) AS                     [Assists],
				ISNULL([G].[TotalChances], 0) AS                [TotalChances],
				ISNULL([G].[Comments], '') AS                   [Comments],
				([dbo].[GM.GamewinLoss]([G].[GameRosterId])) AS [GamewinLoss]
		   INTO [#TBL_GMBaseballPlayerStat]
		   FROM [#TEMPDATA] AS [TP]
		   INNER JOIN [dbo].[GMBaseballPlayerStat] AS [G] WITH (NOLOCK) ON [G].[GameRosterId] = [TP].[GameRosterId]
		   WHERE [TP].[UserId] = @UserId
			    AND [TP].[SeasonTeamId] = @OrgSeasonTeamId

		   SELECT 'GM'+CAST(ROW_NUMBER() OVER(ORDER BY [CreatedDate]) AS nvarchar(3) )AS GAMES,
				[CreatedDate],
				[BaseballPlayerStatId],
				[GameRosterId],
				[PlayerId],
				[AtBat],
				[BatHits],
				[QABs],
				[Average],
--CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average,
				[PitchCount],
				[PitchHits],
				[BB],
				[K],
				[Runs],
				[Innings],
				[Errors],
				[Assists],
				[TotalChances],
				[Comments],
				[GamewinLoss]
		   FROM [#TBL_GMBaseballPlayerStat]
		   WHERE [PlayerId] = @PlayerId
 SELECT COUNT(*) as GamePlayed,SUM(AtBat) as AtBat,SUM(BatHits) as BatHits,sum(QABs) as QABs,sum(BB) as BB,sum(Runs) as Runs,SUBSTRING(CAST(round((SUM(BatHits*1.0)/SUM(AtBat)),3) AS varchar(12)),1,5) as BattingAverage FROM [#TBL_GMBaseballPlayerStat]  WHERE [PlayerId] = @PlayerId
-- DROPPING TEMPORARY TABLE
		   DROP TABLE [#TBL_GMBaseballPlayerStat];
		   DROP TABLE [#TEMPDATA];
 END;

