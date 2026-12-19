

/*
EXEC [dbo].[sp.GameRoster.Get]
@GameRosterId = 0
,@SeasonTeamId = 0
,@RosterName = ''
,@GameRosterStatus = ''
,@CreatedBy = 0
,@UpdatedBy = 0
,@DeletedBy = 0
,@CreatedDate = ''
,@Updateddate = ''
,@DeletedDate = ''
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
@Created By:Anjana Tripathee
Created Date:8/21/2015
*/

ALTER Procedure [dbo].[sp.GameRoster.Get]
(
	@GameRosterId BIGINT = 0
	,@SeasonTeamId INT = 0
	,@RosterName VARCHAR(100) = ''
	,@GameRosterStatus CHAR(1) = 'N'
	,@CreatedBy INT = 0
	,@UpdatedBy INT = 0
	,@DeletedBy INT = 0
	,@CreatedDate DATETIME = ''
	,@Updateddate DATETIME = ''
	,@DeletedDate DATETIME = ''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
		SELECT
		(ROW_NUMBER() OVER(ORDER BY G.[GameRosterId]))  AS RowNumber
		,G.GameRosterId
	FROM
		[dbo].[GameRoster] G WITH(NOLOCK)
	WHERE 
		(ISNULL(@GameRosterId,0) = 0 OR G.GameRosterId = @GameRosterId)
		AND (ISNULL(@SeasonTeamId,0) = 0 OR G.SeasonTeamId = @SeasonTeamId)
		AND (ISNULL(@RosterName,'') = '' OR G.RosterName = @RosterName)
		AND (ISNULL(@GameRosterStatus,'') = '' OR G.GameRosterStatus = @GameRosterStatus)
		AND (ISNULL(@CreatedBy,0) = 0 OR G.CreatedBy = @CreatedBy)
		AND (ISNULL(@UpdatedBy,0) = 0 OR G.UpdatedBy = @UpdatedBy)
		AND (ISNULL(@DeletedBy,0) = 0 OR G.DeletedBy = @DeletedBy)
		AND (ISNULL(@CreatedDate,'') = '' OR G.CreatedDate = @CreatedDate)
		AND (ISNULL(@Updateddate,'') = '' OR G.Updateddate = @Updateddate)
		AND (ISNULL(@DeletedDate,'') = '' OR G.DeletedDate = @DeletedDate)
		AND (DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	
	SELECT
		RowNumber
		,ISNULL(G.[GameRosterId],0) AS GameRosterId
		,ISNULL(G.[SeasonTeamId],0) AS SeasonTeamId
		,ISNULL(G.[RosterName],'') AS RosterName
		,ISNULL(G.[GameRosterStatus],'') AS GameRosterStatus
		,ISNULL(G.RosterFormation,'') As RosterFormation
		,ISNULL(G.[CreatedBy],0) AS CreatedBy
		,ISNULL(G.[UpdatedBy],0) AS UpdatedBy
		,ISNULL(G.[DeletedBy],0) AS DeletedBy
		,ISNULL(CONVERT(VARCHAR(10),G.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(CONVERT(VARCHAR(10),G.[Updateddate],1),'') AS Updateddate
		,ISNULL(CONVERT(VARCHAR(10),G.[DeletedDate],1),'') AS DeletedDate
		, ISNULL((SELECT RosterStatus FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK) 
			WHERE SeasonTeamId = G.SeasonTeamId),'') AS TeamRosterStatus
	
	INTO #TBL_GameRoster
	FROM 
		TMP_TBL T
	INNER JOIN
		[dbo].[GameRoster] G  WITH(NOLOCK) 
		ON G.GameRosterId = T.GameRosterId

	 SELECT * FROM #TBL_GameRoster

	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_GameRoster

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END

