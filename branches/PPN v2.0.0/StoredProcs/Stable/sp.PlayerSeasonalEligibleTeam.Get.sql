/*
Created by:      Manoj Shrestha
Created Date:    28-Jan-2016
Desc:            To Get Data From [dbo].[PlayerSeasonalEligibleTeam] 
Test: 
EXEC [dbo].[sp.PlayerSeasonalEligibleTeam.Get]
@SeasonalEligibleId = 0
,@PlayerId = 0
,@SeasonId = 0
,@EligibleSeasonTeamId = 0
,@RequestingUserId = Null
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

ALTER PROCEDURE [dbo].[sp.PlayerSeasonalEligibleTeam.Get]
(
	@SeasonalEligibleId INT = 0
	,@PlayerId INT = 0
	,@SeasonId INT = 0
	,@EligibleSeasonTeamId INT = 0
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
	(ROW_NUMBER() OVER(ORDER BY P.[SeasonalEligibleId]))  AS RowNumber
	,P.SeasonalEligibleId
	FROM
	[dbo].[PlayerSeasonalEligibleTeam] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@SeasonalEligibleId,0) = 0 OR P.SeasonalEligibleId = @SeasonalEligibleId)
		AND (ISNULL(@PlayerId,0) = 0 OR P.PlayerId = @PlayerId)
		AND (ISNULL(@SeasonId,0) = 0 OR P.SeasonId = @SeasonId)
		AND (ISNULL(@EligibleSeasonTeamId,0) = 0 OR P.EligibleSeasonTeamId = @EligibleSeasonTeamId)
		AND (P.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	SELECT
		RowNumber
		,ISNULL(P.[SeasonalEligibleId],0) AS SeasonalEligibleId
		,ISNULL(P.[PlayerId],0) AS PlayerId
		,ISNULL(P.[SeasonId],0) AS SeasonId
		,ISNULL(P.[EligibleSeasonTeamId],0) AS EligibleSeasonTeamId
		,ISNULL(OST.SeasonTeamName,'') AS EligibleSeasonTeam	
	INTO #TBL_PlayerSeasonalEligibleTeam
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[PlayerSeasonalEligibleTeam] P  WITH(NOLOCK) 
		ON P.SeasonalEligibleId = T.SeasonalEligibleId
	INNER JOIN
		[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
		ON P.EligibleSeasonTeamId = OST.SeasonTeamId
	WHERE 
		OST.DeletedDate IS NULL;

	SELECT * FROM #TBL_PlayerSeasonalEligibleTeam
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_PlayerSeasonalEligibleTeam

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
