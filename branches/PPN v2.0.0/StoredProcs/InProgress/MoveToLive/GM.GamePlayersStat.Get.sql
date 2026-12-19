

/*  THIS IS USED TO GET Each player's game stat
Created by:      Manoj Kumar Shrestha
Created Date:    24-Jan-2018
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.GamePlayersStat.Get]
@GameRosterId = 3007
,@RequestingUserId = 335

*/
/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.GamePlayersStat.Get]
(
	@GameRosterId	BIGINT 
	,@RequestingUserId INT  = NULl
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @SportsLookupName VARCHAR(30) 
	
	SELECT @SportsLookupName = ST.DefSportsId
	FROM
		dbo.GameRoster GR 
	INNER JOIN
		dbo.OrgSeasonTeam OST
		ON OST.SeasonTeamId = GR.SeasonTeamId
	INNER JOIN
		dbo.SportsType ST
		ON ST.SportsId = OST.SportsId
	WHERE
		GR.GameRosterId = @GameRosterId;
		
	
	IF @SportsLookupName IN ('baseball', 'softball')
	BEGIN
			
		-- selecting individual Player game Stat
		SELECT  BPS.GameRosterId
			, UI.UserId
			, UI.FullName AS PlayerName
			, OP.PlayerId AS PlayerId
			,'[' + 
				'{ "Field":"AtBat",'
				+ '"Value":"' + ISNULL(CAST(AtBat AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"BatHits",'
				+ '"Value":"' + ISNULL(CAST(BatHits AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"QABs",'
				+ '"Value":"' + ISNULL(CAST(QABs AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Average",'
				+ '"Value":"' + (CASE WHEN AtBat = 0 THEN '' ELSE ISNULL((CASE WHEN SUBSTRING(CAST(CAST(ROUND((BatHits*1.0/AtBat),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,1) = '0' THEN
					SUBSTRING(CAST(CAST(ROUND((BatHits*1.0/AtBat),3) AS NUMERIC(4,3)) AS VARCHAR(5)),2,4)
					ELSE CAST(CAST(ROUND((BatHits*1.0/AtBat),3) AS NUMERIC(4,3)) AS VARCHAR(5)) END)
						,'') END)  + '"},'
				+'{ "Field":"PitchCount",'
				+ '"Value":"' + ISNULL(CAST(PitchCount AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"PitchHits",'
				+ '"Value":"' + ISNULL(CAST(PitchHits AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"BB",'
				+ '"Value":"' + ISNULL(CAST(BB AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"K",'
				+ '"Value":"' + ISNULL(CAST(K AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Runs",'
				+ '"Value":"' + ISNULL(CAST(Runs AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Innings",'
				+ '"Value":"' + ISNULL(CAST(Innings AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Errors",'
				+ '"Value":"' + ISNULL(CAST(Errors AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Assists",'
				+ '"Value":"' + ISNULL(CAST(Assists AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"TotalChances",'
				+ '"Value":"' + ISNULL(CAST(TotalChances AS VARCHAR(6)),'') + '"}'
			+']' AS PlayerStat
			
		--INTO #Tmp_PlayerStat
		FROM
			[dbo].[GMBaseballPlayerStat] BPS  WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON BPS.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE
			BPS.GameRosterId = @GameRosterId
			AND BPS.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
		ORDER BY UI.FullName ;
	END;
	
	ELSE IF @SportsLookupName = 'soccer'
	BEGIN
		-- selecting individual Player game Stat
		SELECT  PS.GameRosterId
			, UI.UserId
			, UI.FullName AS PlayerName
			, OP.PlayerId AS PlayerId
			,'[' + 
				'{ "Field":"GameStarted",'
				+ '"Value":"' + ISNULL(CAST(GameStarted AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"MinutesPlayed",'
				+ '"Value":"' + ISNULL(CAST(MinutesPlayed AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Goals",'
				+ '"Value":"' + ISNULL(CAST(Goals AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Assists",'
				+ '"Value":"' + ISNULL(CAST(Assists AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"PenaltyMissed",'
				+ '"Value":"' + ISNULL(CAST(PenaltyMissed AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"YellowCards",'
				+ '"Value":"' + ISNULL(CAST(YellowCards AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"RedCards",'
				+ '"Value":"' + ISNULL(CAST(RedCards AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"ShotsOnGoal",'
				+ '"Value":"' + ISNULL(CAST(ShotsOnGoal AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"FoulsCommitted",'
				+ '"Value":"' + ISNULL(CAST(FoulsCommitted AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"OwnGoal",'
				+ '"Value":"' + ISNULL(CAST(OwnGoal AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Shots",'
				+ '"Value":"' + ISNULL(CAST(Shots AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"FoulsSuffered",'
				+ '"Value":"' + ISNULL(CAST(FoulsSuffered AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Tackles",'
				+ '"Value":"' + ISNULL(CAST(Tackles AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"OpponentShotsOnGoal",'
				+ '"Value":"' + ISNULL(CAST(OpponentShotsOnGoal AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"GoalSaves",'
				+ '"Value":"' + ISNULL(CAST(GoalSaves AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"PenaltySaves",'
				+ '"Value":"' + ISNULL(CAST(PenaltySaves AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"SavePercentage",'
				+ '"Value":"' + ISNULL(CAST(SavePercentage AS VARCHAR(6)),'') + '"},'
				+'{ "Field":"Comments",'
				+ '"Value":"' + ISNULL(Comments,'') + '"},'
				+'{ "Field":"GamewinLoss",'
				+ '"Value": "' + ISNULL(([dbo].[GM.GamewinLoss](PS.GameRosterId)),'') + '"}'
			+']' AS PlayerStat
			
		--INTO #Tmp_PlayerStat
		FROM
			[dbo].[GMSoccerPlayerStat] PS  WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON PS.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE
			PS.GameRosterId = @GameRosterId
			AND PS.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
		ORDER BY UI.FullName ;
	
	END;
		
	
		
END;