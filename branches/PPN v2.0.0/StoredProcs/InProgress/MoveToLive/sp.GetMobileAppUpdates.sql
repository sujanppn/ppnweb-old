
/*
 Author:		Amrit Nepal
 Create date:	January 27, 2020
 Description:	Get the list of mobile app updates

 Test:
		EXEC [dbo].[sp.GetMobileAppUpdates]
		@PageNumber = 1,
		@PageSize = 50

*/


ALTER PROCEDURE  [dbo].[sp.GetMobileAppUpdates]
(
	@PageNumber		INT = 1
	,@PageSize		INT = 20
	,@ShowAll		INT = 0   
)
AS
BEGIN
	
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;

	SET @PageNumber=1; SET @PageSize = 10;	-- This is for temporary purpose: In mobile app, need to fix pagination and then this can be removed

	SELECT TOP 10 ROW_NUMBER() OVER (ORDER BY PublishedDate DESC) AS ResultId,
	VersionNumber, PublishedDate, UpdatesDetails, UpdateStatus
	INTO #Tmp_FinalOutput
	FROM MobileAppUpdates
	WHERE UpdatesDetails IS NOT NULL
	AND UpdateStatus IS NOT NULL

	ALTER TABLE #Tmp_FinalOutput ADD RowNumber INT IDENTITY;

	SELECT VersionNumber, PublishedDate, UpdatesDetails, UpdateStatus
	FROM #Tmp_FinalOutput
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_FinalOutput

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

	DROP TABLE #Tmp_FinalOutput;

END
