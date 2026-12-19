/* This procedure is used to search season wise player
Created by:      Manoj Shrestha
Created Date:    28-Jan-2016
Desc:            To Get Data From [dbo].[SeasonPlayer] 
Test: 
EXEC [dbo].[sp.SeasonPlayer.Get]
@SeasonPlayerId = 0
,@SeasonId = 0
,@PlayerId = 0
,@RequestingUserId = 3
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

ALTER PROCEDURE [dbo].[sp.SeasonPlayer.Get]
(
	@SeasonPlayerId INT = 0
	,@SeasonId INT = 0
	,@PlayerId INT = 0
	,@RequestingUserId INT = NULL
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
	(ROW_NUMBER() OVER(ORDER BY S.[SeasonPlayerId]))  AS RowNumber
	,S.SeasonPlayerId
	FROM
	[dbo].[SeasonPlayer] S WITH(NOLOCK)
	WHERE 
		(ISNULL(@SeasonPlayerId,0) = 0 OR S.SeasonPlayerId = @SeasonPlayerId)
		AND (ISNULL(@SeasonId,0) = 0 OR S.SeasonId = @SeasonId)
		AND (ISNULL(@PlayerId,0) = 0 OR S.PlayerId = @PlayerId)
		AND (S.DeletedDate IS NULL OR (@ShowDeleted = 1)
		AND S.IsActive = 1)
	)
	SELECT
		(ROW_NUMBER() OVER(ORDER BY UI.FullName))  AS RowNumber
		,ISNULL(S.[SeasonPlayerId],0) AS SeasonPlayerId
		,ISNULL(S.[SeasonId],0) AS SeasonId
		,ISNULL(S.[PlayerId],0) AS PlayerId
		,ISNULL(OS.SeasonName,'') AS SeasonName
		, (UI.FullName) AS PlayerName	
	INTO #TBL_SeasonPlayer
	FROM 
		[dbo].[SeasonPlayer] S  WITH(NOLOCK) 
	INNER JOIN
		[dbo].[OrgSeason] OS WITH(NOLOCK)
		ON s.SeasonId = OS.SeasonId
	INNER JOIN
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON S.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	WHERE 
		(ISNULL(@SeasonPlayerId,0) = 0 OR S.SeasonPlayerId = @SeasonPlayerId)
		AND (ISNULL(@SeasonId,0) = 0 OR S.SeasonId = @SeasonId)
		AND (ISNULL(@PlayerId,0) = 0 OR S.PlayerId = @PlayerId)
		AND (S.DeletedDate IS NULL OR (@ShowDeleted = 1)
		AND S.IsActive = 1)
		AND OS.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
	

	SELECT * FROM #TBL_SeasonPlayer
	WHERE 
		@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_SeasonPlayer

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_SeasonPlayer;
END
