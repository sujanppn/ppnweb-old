/* THIS PROCEDURE IS USED TO GET THE GAME STAT INFO OF THE GAME EVENT
Created by:      Manoj Kumar Shrestha
Created Date:    24-Nov-2014
Desc:            To Get Data From [dbo].[GMGameStat] 
Test: 
EXEC [dbo].[GM.GMGameStat.Get]
@GameStatId = 0
,@GameRosterId = ''
,@GameId = 0
,@SeasonTeamId = 0
,@OpponentTeamName = ''
,@IsHomeGame = 1
,@TeamScore = 0
,@OpponentScore = 0
,@ShortNotes = ''
,@Notes = ''
,@RequestingUserId INT = ''
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GM.GMGameStat.Get]
(
	@GameStatId INT = 0
	,@GameRosterId BIGINT = ''
	,@GameTypeId INT = 0
	,@SeasonTeamId INT = 0
	,@OpponentTeamName VARCHAR(100) = ''
	,@IsHomeGame BIT = 1
	,@TeamScore INT = 0
	,@OpponentScore INT = 0
	,@ShortNotes VARCHAR(25) = ''
	,@Notes VARCHAR(250) = ''
	,@RequestingUserId INT
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY G.[GameStatId]))  AS RowNumber
	,G.GameStatId
	FROM
	[dbo].[GMGameStat] G WITH(NOLOCK)
	WHERE 
		(ISNULL(@GameStatId,0) = 0 OR G.GameStatId = @GameStatId)
		AND (ISNULL(@GameRosterId,'') = '' OR G.GameRosterId = @GameRosterId)
		AND (ISNULL(@GameTypeId,0) = 0 OR G.GameTypeId = @GameTypeId)
		AND (ISNULL(@SeasonTeamId,0) = 0 OR G.SeasonTeamId = @SeasonTeamId)
		AND (ISNULL(@OpponentTeamName,'') = '' OR G.OpponentTeamName = @OpponentTeamName)
		AND (ISNULL(@IsHomeGame,1) = 1 OR G.IsHomeGame = @IsHomeGame)
		AND (ISNULL(@TeamScore,0) = 0 OR G.TeamScore = @TeamScore)
		AND (ISNULL(@OpponentScore,0) = 0 OR G.OpponentScore = @OpponentScore)
		AND (ISNULL(@ShortNotes,'') = '' OR G.ShortNotes = @ShortNotes)
		AND (ISNULL(@Notes,'') = '' OR G.Notes = @Notes)
		AND (G.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)


	SELECT
		RowNumber
		,ISNULL(G.[GameStatId],0) AS GameStatId
		,ISNULL(G.[GameRosterId],'') AS GameRosterId
		,ISNULL(G.[GameTypeId],0) AS GameTypeId
		,ISNULL(G.[SeasonTeamId],0) AS SeasonTeamId
		--,(SELECT SeasonTeamName FROM OrgSeasonTeam WHERE SeasonTeamId = G.SeasonTeamId) AS SeasonTeamName
		,ISNULL(G.[OpponentTeamName],'') AS OpponentTeamName
		,ISNULL(G.[IsHomeGame],1) AS IsHomeGame
		,ISNULL(G.[TeamScore],0) AS TeamScore
		,ISNULL(G.[OpponentScore],0) AS OpponentScore
		,ISNULL(G.[ShortNotes],'') AS ShortNotes
		,ISNULL(G.[Notes],'') AS Notes
		,ISNULL(E.[ArrivalTime],0) AS ArrivalTime
		,ISNULL(E.[StartDate],'') AS EventDate
		,ISNULL(E.[EventTitle],'') AS EventTitle
	INTO #TBL_GMGameStat
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[GMGameStat] G  WITH(NOLOCK) 
		ON G.GameStatId = T.GameStatId
	INNER JOIN
		[dbo].[EventMeta] E WITH (NOLOCK)
		ON G.GameRosterId = E.EventMetaId

	SELECT * FROM #TBL_GMGameStat
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_GMGameStat
	 
	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_GMGameStat;

END
