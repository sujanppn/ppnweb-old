/*
Created by:      Sunil
Created Date:    7/1/2015
Desc:            To Get Data From [dbo].[ProgramType] 
Test: 
EXEC [dbo].[sp.ProgramType.Get]
@ProgramTypeId = 0
,@EventTypeId = 0
,@ProgramTypeCode = ''
,@ProgramTypeName = ''
,@IsEvaluationRequired = 1
,@RequestingUserId  = 3
,@CreatedDate = ''
,@DeletedDate = ''
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 30-Dec-2015
Desc: RequestingUserId parameter added and show different program type for player and coach
*/

ALTER PROCEDURE [dbo].[sp.ProgramType.Get]
(
	@ProgramTypeId INT = 0
	,@EventTypeId INT = 0
	,@ProgramTypeCode VARCHAR(20) = ''
	,@ProgramTypeName VARCHAR(100) = ''
	,@IsEvaluationRequired BIT = 1
	,@RequestingUserId INT = 0
	,@CreatedDate DATETIME = ''
	,@DeletedDate DATETIME = ''
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0, @EditionCategoryName VARCHAR(20);
	
	-- checking for player or Coach 
	SELECT @EditionCategoryName = EditionCategoryName
	FROM 
		[dbo].[UserInfo] UI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId
		--AND EC.EditionCategoryName = 'Player'
		AND UI.DeletedDate IS NULL
		AND EC.DeletedDate IS NULL;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY P.[ProgramTypeName]))  AS RowNumber
	,P.ProgramTypeId
	FROM
	[dbo].[ProgramType] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@ProgramTypeId,0) = 0 OR P.ProgramTypeId = @ProgramTypeId)
		AND (ISNULL(@EventTypeId,0) = 0 OR P.EventTypeId = @EventTypeId)
		AND (ISNULL(@ProgramTypeCode,'') = '' OR P.ProgramTypeCode = @ProgramTypeCode)
		AND (ISNULL(@ProgramTypeName,'') = '' OR P.ProgramTypeName = @ProgramTypeName)
		AND (ISNULL(@IsEvaluationRequired,1) = 1 OR P.IsEvaluationRequired = @IsEvaluationRequired)
		AND ISNULL(IsForPlayer,0) = (CASE WHEN @EditionCategoryName = 'Player' THEN 1 ELSE ISNULL(IsForPlayer,0) END)
		AND ISNULL(IsForCoach,0) = (CASE WHEN @EditionCategoryName = 'Coach' THEN 1 ELSE ISNULL(IsForCoach,0) END)
		AND (ISNULL(@CreatedDate,'') = '' OR P.CreatedDate = @CreatedDate)
		AND (ISNULL(@DeletedDate,'') = '' OR P.DeletedDate = @DeletedDate)
	)
	SELECT
		RowNumber
		,ISNULL(P.[ProgramTypeId],0) AS ProgramTypeId
		,ISNULL(P.[EventTypeId],0) AS EventTypeId
		,ISNULL(P.[ProgramTypeCode],'') AS ProgramTypeCode
		,ISNULL(P.[ProgramTypeName],'') AS ProgramTypeName
		,ISNULL(P.[IsEvaluationRequired],1) AS IsEvaluationRequired
		,ISNULL(CONVERT(VARCHAR(10),P.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(CONVERT(VARCHAR(10),P.[DeletedDate],1),'') AS DeletedDate
	
	INTO #TBL_ProgramType
	FROM 
	TMP_TBL T

	 INNER JOIN 

	[dbo].[ProgramType] P  WITH(NOLOCK) ON P.ProgramTypeId = T.ProgramTypeId

	 SELECT * FROM #TBL_ProgramType
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 ORDER BY RowNumber;
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_ProgramType

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END


