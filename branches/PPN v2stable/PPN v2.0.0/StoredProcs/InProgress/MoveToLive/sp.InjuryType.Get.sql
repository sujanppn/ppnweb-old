
/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Mar-2017
Desc:            To Get Data From [dbo].[InjuryType] 
Test: 
EXEC [dbo].[sp.InjuryType.Get]
	@InjuryTypeId = 0
	,@InjuryTypeName = ''
	,@SportsId = 0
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

ALTER PROCEDURE [dbo].[sp.InjuryType.Get]
(
	@InjuryTypeId INT = 0
	,@InjuryTypeName VARCHAR(100) = ''
	,@SportsId INT = 0
	,@LookUpName VARCHAR(100) = ''
	,@PageNumber INT = 1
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
	(ROW_NUMBER() OVER(ORDER BY I.[InjuryTypeName]))  AS RowNumber
	,I.InjuryTypeId
	FROM
	[dbo].[InjuryType] I WITH(NOLOCK)
	WHERE 
		(ISNULL(@InjuryTypeId,0) = 0 OR I.InjuryTypeId = @InjuryTypeId)
		AND (ISNULL(@InjuryTypeName,'') = '' OR I.InjuryTypeName = @InjuryTypeName)
		AND (ISNULL(@SportsId,0) = 0 OR I.SportsId = @SportsId OR I.SportsId IS NULL)
		AND (ISNULL(@LookUpName,'') = '' OR I.LookUpName = @LookUpName)
	)
	SELECT
		RowNumber
		,ISNULL(I.[InjuryTypeId],0) AS InjuryTypeId
		,ISNULL(I.[InjuryTypeName],'') AS InjuryTypeName
		,ISNULL(I.[SportsId],0) AS SportsId
		,ISNULL(ST.SportsName,'') AS SportsName
		,ISNULL(I.[LookUpName],'') AS LookUpName	
	INTO #TBL_InjuryType
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[InjuryType] I  WITH(NOLOCK) 
		ON I.InjuryTypeId = T.InjuryTypeId
	LEFT JOIN
		[dbo].[SportsType] ST WITH (NOLOCK)
		ON ST.SportsId = I.SportsId
	

	SELECT * FROM #TBL_InjuryType
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber;
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_InjuryType

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
END
