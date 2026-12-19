/* THIS PROCEDURE IS USED TO GET THE DETAIL OF GAME STAT INFO OF THE GAME EVENT
Created by:      Manoj Kumar Shrestha
Created Date:    24-Nov-2014
Desc:            To Get Data From [dbo].[GMGameStat] 
Test: 

EXEC [dbo].[GM.GMGameStat.GetDetail]
@GameRosterId = 2137
,@RootURL  =''
,@RequestingUserId  = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[GM.GMGameStat.GetDetail]
(
	@GameRosterId BIGINT 
	,@RootURL VARCHAR(200) = ''
	,@RequestingUserId INT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	
	/*WITH TMP_TBL AS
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
	*/

	SELECT
		(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
		,ISNULL(G.[GameRosterId],E.[EventMetaId]) AS GameRosterId
		,ISNULL(G.[GameTypeId],0) AS GameTypeId
		,ISNULL(G.[SeasonTeamId],E.[SeasonTeamId]) AS SeasonTeamId
		,(SELECT SeasonTeamName FROM OrgSeasonTeam WHERE SeasonTeamId = E.SeasonTeamId) AS SeasonTeamName
		,ISNULL(G.[OpponentTeamId],E.OpponentTeamId) AS OpponentTeamId
		,(CASE WHEN E.OpponentTeamId IS NOT NULL THEN ST1.SeasonTeamName ELSE
									ISNULL(E.Opponent,'')  END ) AS OpponentTeamName									
		,G.[IsHomeGame] AS IsHomeGame
		,G.[TeamScore] AS TeamScore
		,G.[OpponentScore] AS OpponentScore
		,ISNULL(G.[ShortNotes],'') AS ShortNotes
		,ISNULL(G.[Notes],'') AS Notes
		,ISNULL(E.[ArrivalTime],0) AS ArrivalTime
		,[dbo].[fn.ArrivalTime](ISNULL(E.[ArrivalTime],0))  AS ArrivalTimeName
		,ISNULL(E.[StartDate],'') AS EventDate
		,ISNULL(E.[EventTitle],'') AS EventTitle
		,CASE WHEN ST.[RosterPhoto] IS NOT NULL AND ST.[RosterPhoto] <> '' THEN @RootURL+ST.[RosterPhoto] ELSE '' END AS TeamImage
		,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
		, GR.GameRosterStatus AS GameRosterStatus
	INTO #TBL_GMGameStat
	FROM
		[dbo].[EventMeta] E WITH (NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON E.EventMetaId = GR.GameRosterId
	INNER JOIN
		[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
		ON e.SeasonTeamId = ST.SeasonTeamId
	LEFT JOIN 
		[dbo].[GMGameStat] G  WITH(NOLOCK) 
		ON G.GameRosterId = E.EventMetaId
	LEFT JOIN
		[dbo].[OrgSeasonTeam] ST1 WITH (NOLOCK)
		ON e.OpponentTeamId = ST1.SeasonTeamId
	WHERE 
		E.EventMetaId = @GameRosterId
		AND GR.DeletedDate IS NULL
		AND E.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
		AND G.DeletedDate IS NULL;
	

	/*SELECT * FROM #TBL_GMGameStat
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
	END*/
	
	SELECT * FROM #TBL_GMGameStat;
	
	DROP TABLE #TBL_GMGameStat;

END

