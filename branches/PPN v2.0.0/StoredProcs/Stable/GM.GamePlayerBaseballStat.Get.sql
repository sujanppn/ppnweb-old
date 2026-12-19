/*  THIS IS USED TO GET Each player's game stat
Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.GamePlayerBaseballStat.Get]
@GameRosterId = 10
,@RequestingUserId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.GamePlayerBaseballStat.Get]
(
	@GameRosterId	BIGINT 
	,@RequestingUserId INT  = NULl
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
			
	-- selecting individual Player game Stat
	SELECT  BPS.GameRosterId
		, UI.UserId
		, (UI.FirstName + ' ' + UI.LastName) AS PlayerName
		,AtBat AS AtBat, BatHits AS BatHits, QABs AS QABs
		,CAST((BatHits*1.0/AtBat) AS NUMERIC(5,2)) AS Average
		,PitchCount AS PitchCount, PitchHits AS PitchHits, BB AS BB, K As K, Runs AS Runs
		,Innings AS Innings, Errors AS Errors, Assists AS Assists, TotalChances AS TotalChances
	INTO #Tmp_PlayerStat
	FROM
		[dbo].[GMBaseballPlayerStat] BPS  WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON BPS.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	WHERE
		BPS.GameRosterId = @GameRosterId
		AND BPS.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL;
		
	SELECT * FROM #Tmp_PlayerStat;
	
	DROP TABLE #Tmp_PlayerStat;
		
END;