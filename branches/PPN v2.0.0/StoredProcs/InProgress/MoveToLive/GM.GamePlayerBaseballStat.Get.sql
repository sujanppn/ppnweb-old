
/*  THIS IS USED TO GET Each player's game stat
Created by:      Manoj Kumar Shrestha
Created Date:    21-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.GamePlayerBaseballStat.Get]
@GameRosterId = 3007
,@RequestingUserId = 335

*/
--Select * from GameRoster order by 1 desc

--Select * from GMBaseballPlayerStat Where GameRosterId = 3007 and PlayerId = 11
--Update GMBaseballPlayerStat Set BatHits = 5 where BaseballPlayerStatId = 15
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
		, UI.FullName AS PlayerName
		,AtBat AS AtBat, BatHits AS BatHits, QABs AS QABs
		,CASE WHEN AtBat = 0 THEN '' ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND((BatHits*1.0/AtBat),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,5),'') END AS Average
		,PitchCount AS PitchCount, PitchHits AS PitchHits, BB AS BB, K As K, Runs AS Runs
		,Innings AS Innings, Errors AS Errors, Assists AS Assists, TotalChances AS TotalChances
	INTO #Tmp_PlayerStat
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
		AND OP.DeletedDate IS NULL;
		
	SELECT GameRosterId, UserId, PlayerName, AtBat, BatHits, QABs, CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average , PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances FROM #Tmp_PlayerStat
	ORDER BY PlayerName;
	
	DROP TABLE #Tmp_PlayerStat;
		
END;