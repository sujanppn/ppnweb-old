
/*  THIS IS USED TO GET THE PLAYER GAME STAT (for Baseball only)
Created by:      Manoj Kumar Shrestha
Created Date:    18-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.GMBaseballPlayerStat.Get]
@BaseballPlayerStatId = 0
,@GameRosterId = 0
,@PlayerId = 0
,@AtBat = 0
,@BatHits = 0
,@QABs = 0
--,@Average = 0
,@PitchCount = 0
,@PitchHits = 0
,@BB = 0
,@K = 0
,@Runs = 0
,@Innings = 0
,@Errors = 0
,@Assists = 0
,@TotalChances = 0
,@RequestingUserId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GM.GMBaseballPlayerStat.Get]
(
	@BaseballPlayerStatId INT = 0
	,@GameRosterId BIGINT = 0
	,@PlayerId INT = 0
	,@AtBat INT = 0
	,@BatHits INT = 0
	,@QABs INT = 0
	--,@Average NUMERIC = 0
	,@PitchCount INT = 0
	,@PitchHits INT = 0
	,@BB INT = 0
	,@K INT = 0
	,@Runs INT = 0
	,@Innings NUMERIC = 0
	,@Errors INT = 0
	,@Assists INT = 0
	,@TotalChances INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY G.[BaseballPlayerStatId]))  AS RowNumber
	,G.BaseballPlayerStatId
	FROM
	[dbo].[GMBaseballPlayerStat] G WITH(NOLOCK)
	WHERE 
		(ISNULL(@BaseballPlayerStatId,0) = 0 OR G.BaseballPlayerStatId = @BaseballPlayerStatId)
		AND (ISNULL(@GameRosterId,0) = 0 OR G.GameRosterId = @GameRosterId)
		AND (ISNULL(@PlayerId,0) = 0 OR G.PlayerId = @PlayerId)
		AND (ISNULL(@AtBat,0) = 0 OR G.AtBat = @AtBat)
		AND (ISNULL(@BatHits,0) = 0 OR G.BatHits = @BatHits)
		AND (ISNULL(@QABs,0) = 0 OR G.QABs = @QABs)
		--AND (ISNULL(@Average,0) = 0 OR G.Average = @Average)
		AND (ISNULL(@PitchCount,0) = 0 OR G.PitchCount = @PitchCount)
		AND (ISNULL(@PitchHits,0) = 0 OR G.PitchHits = @PitchHits)
		AND (ISNULL(@BB,0) = 0 OR G.BB = @BB)
		AND (ISNULL(@K,0) = 0 OR G.K = @K)
		AND (ISNULL(@Runs,0) = 0 OR G.Runs = @Runs)
		AND (ISNULL(@Innings,0) = 0 OR G.Innings = @Innings)
		AND (ISNULL(@Errors,0) = 0 OR G.Errors = @Errors)
		AND (ISNULL(@Assists,0) = 0 OR G.Assists = @Assists)
		AND (ISNULL(@TotalChances,0) = 0 OR G.TotalChances = @TotalChances)
		AND (G.DeletedDate IS NULL )
	)
	SELECT
		RowNumber
		,G.[BaseballPlayerStatId] AS BaseballPlayerStatId
		,G.[GameRosterId] AS GameRosterId
		,G.[PlayerId] AS PlayerId
		,G.[AtBat] AS AtBat
		,G.[BatHits] AS BatHits
		,G.[QABs] AS QABs
		,CASE WHEN AtBat = 0 THEN '' ELSE ISNULL(CAST(CAST(ROUND((BatHits*1.0/AtBat),3) AS NUMERIC(4,3)) AS VARCHAR(5)),'') END AS Average
		,G.[PitchCount] AS PitchCount
		,G.[PitchHits] AS PitchHits
		,G.[BB] AS BB
		,G.[K] AS K
		,G.[Runs] AS Runs
		,G.[Innings] AS Innings
		,G.[Errors] AS Errors
		,G.[Assists] AS Assists
		,G.[TotalChances] AS TotalChances
		,ISNULL(G.Comments,'') AS Comments
		,([dbo].[GM.GamewinLoss](G.GameRosterId)) AS GamewinLoss
	INTO #TBL_GMBaseballPlayerStat
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[GMBaseballPlayerStat] G  WITH(NOLOCK) 
		ON G.BaseballPlayerStatId = T.BaseballPlayerStatId

	SELECT RowNumber, BaseballPlayerStatId, GameRosterId, PlayerId, AtBat, BatHits, QABs,
		CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average,  -- to remove Zero before Decimal Point
		PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances, Comments, GamewinLoss 
		FROM #TBL_GMBaseballPlayerStat
	
	-- DROPPING TEMPORARY TABLE
	DROP TABLE #TBL_GMBaseballPlayerStat;
END;

