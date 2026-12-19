
/*
Created by:      Raj Silwal
Created Date:    8/16/2016
Desc:            To Get Data From [dbo].[OrganizationApp] 
Test: 
EXEC [dbo].[sp.OrganizationApp.Get]
@OrganizationAppId = 0
,@Name = ''
,@URL = ''
,@ImageURL = ''
,@OrganizationId = 0
,@CreatedBy = 0
,@CreatedOnUTC = ''
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrganizationApp.Get]
(
	@OrganizationAppId INT = NULL
	,@Name VARCHAR(300) = ''
	,@URL VARCHAR(300) = ''
	,@ImageURL VARCHAR(300) = ''
	,@OrganizationId INT = NULL
	,@CreatedBy INT = NULL
	,@CreatedOnUTC DATETIME = ''
	
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[Name]))  AS RowNumber
	,O.OrganizationAppId
	FROM
	[dbo].[OrganizationApp] O WITH(NOLOCK)
	WHERE 
		(ISNULL(@OrganizationAppId,0) = 0 OR O.OrganizationAppId = @OrganizationAppId)
		AND (ISNULL(@Name,'') = '' OR O.Name = @Name)
		AND (ISNULL(@URL,'') = '' OR O.URL = @URL)
		AND (ISNULL(@ImageURL,'') = '' OR O.ImageURL = @ImageURL)
		AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
		AND (ISNULL(@CreatedBy,0) = 0 OR O.CreatedBy = @CreatedBy)
		AND (ISNULL(@CreatedOnUTC,'') = '' OR O.CreatedOnUTC = @CreatedOnUTC)
		
	)


	SELECT
		RowNumber
		,ISNULL(O.[OrganizationAppId],0) AS OrganizationAppId
		,ISNULL(O.[Name],'') AS Name
		,ISNULL(O.[URL],'') AS URL
		,ISNULL(O.[ImageURL],'') AS ImageURL
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		--,ISNULL(O.[CreatedBy],0) AS CreatedBy
		--,ISNULL(CONVERT(VARCHAR(10),O.[CreatedOnUTC],1),'') AS CreatedOnUTC
	
	INTO #TBL_OrganizationApp
	FROM 
	TMP_TBL T

	 INNER JOIN 

	[dbo].[OrganizationApp] O  WITH(NOLOCK) ON O.OrganizationAppId = T.OrganizationAppId



	 SELECT * FROM #TBL_OrganizationApp ORDER BY RowNumber;
	 
	 DROP TABLE #TBL_OrganizationApp;
END
