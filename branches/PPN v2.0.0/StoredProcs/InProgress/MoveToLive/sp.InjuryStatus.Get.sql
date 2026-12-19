
/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Mar-2017
Desc:            To Get Data From [dbo].[InjuryStatus] 
Test: 
EXEC [dbo].[sp.InjuryStatus.Get]
	@InjuryStatusId = 0
	,@InjuryStatusName = ''
	,@SportsId = 0
	,@Color = ''
	,@LookUpName = ''
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.InjuryStatus.Get]
(
	@InjuryStatusId INT = 0
	,@InjuryStatusName VARCHAR(40) = ''
	,@SportsId INT = 0
	,@Color VARCHAR(10) = ''
	,@LookUpName VARCHAR(40) = ''
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 1
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY I.[InjuryStatusName]))  AS RowNumber
	,I.InjuryStatusId
	FROM
	[dbo].[InjuryStatus] I WITH(NOLOCK)
	WHERE 
		(ISNULL(@InjuryStatusId,0) = 0 OR I.InjuryStatusId = @InjuryStatusId)
		AND (ISNULL(@InjuryStatusName,'') = '' OR I.InjuryStatusName = @InjuryStatusName)
		AND (ISNULL(@SportsId,0) = 0 OR I.SportsId = @SportsId OR I.SportsId IS NULL)
		AND (ISNULL(@Color,'') = '' OR I.Color = @Color)
		AND (ISNULL(@LookUpName,'') = '' OR I.LookUpName = @LookUpName)
	)
	SELECT
		RowNumber
		,ISNULL(I.[InjuryStatusId],0) AS InjuryStatusId
		,ISNULL(I.[InjuryStatusName],'') AS InjuryStatusName
		,ISNULL(I.[SportsId],0) AS SportsId
		,ISNULL(ST.SportsName,'') AS SportsName
		,ISNULL(I.[Color],'') AS Color
		,ISNULL(I.[LookUpName],'') AS LookUpName	
	INTO #TBL_InjuryStatus
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[InjuryStatus] I  WITH(NOLOCK) 
		ON I.InjuryStatusId = T.InjuryStatusId
	LEFT JOIN
		[dbo].[SportsType] ST WITH (NOLOCK)
		ON ST.SportsId = I.SportsId

	SELECT * FROM #TBL_InjuryStatus
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber;
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_InjuryStatus

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
END
