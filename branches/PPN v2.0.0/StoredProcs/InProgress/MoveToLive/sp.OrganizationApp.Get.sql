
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
,@OrganizationId = 29
,@Userid=944
,@CreatedBy = 0
,@CreatedOnUTC = ''
*/

/*
Updated By: AMRIT NEPAL
Change Log Date: DEC 10, 2019
Desc: For Normal coaches, display only those link which are enabled to be shared with child org (DisplayinChildOrg  = true).
For admin and executive coaches, display all links (i.e currently logged in org shared and non-shared links)
*/

ALTER PROCEDURE [dbo].[sp.OrganizationApp.Get]
(
	@OrganizationAppId INT = NULL
	,@UserId INT = 0
	,@Name VARCHAR(300) = ''
	,@URL VARCHAR(300) = ''
	,@ImageURL VARCHAR(300) = ''
	,@OrganizationId INT = NULL
	,@CreatedBy INT = NULL
	,@CreatedOnUTC DATETIME = ''
	,@DisplayInChildOrg BIT = NULL
	
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0, @ParentId INT =0, @IsAdmin BIT = 0;

	-- Checking if User id Admin, Executive or Normal Coach
	IF ((SELECT [dbo].[Fn.IsOrgAdmin] (@UserId,@OrganizationId) AS IsAdmin)=1 OR (SELECT [dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId) AS IsAdmin) =1)
	BEGIN
		SET @IsAdmin=1
	END
	ELSE
	BEGIN
		SET @IsAdmin=0
	END

	SET @ParentId = (SELECT ParentId FROM OrganizationInfo WHERE OrganizationId= @OrganizationId);
	IF(@ParentId = NULL)
	BEGIN
		SET @ParentId = @OrganizationId
	END;
	PRINT @ParentId;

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
		AND (ISNULL(@DisplayInChildOrg,0) = 0 OR O.DisplayInChildOrg = @DisplayInChildOrg)
		OR (O.OrganizationId = @ParentId AND DisplayInChildOrg = 1)
	)


	SELECT
		RowNumber
		,ISNULL(O.[OrganizationAppId],0) AS OrganizationAppId
		,ISNULL(O.[Name],'') AS Name
		,ISNULL(O.[URL],'') AS URL
		,ISNULL(O.[ImageURL],'') AS ImageURL
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		,ISNULL(O.[DisplayInChildOrg],0) AS DisplayInChildOrg
	INTO #TBL_OrganizationApp
	FROM 
	TMP_TBL T
	 INNER JOIN 
	[dbo].[OrganizationApp] O  WITH(NOLOCK) ON O.OrganizationAppId = T.OrganizationAppId

	 IF(@IsAdmin=1)
	 BEGIN
		 SELECT * FROM #TBL_OrganizationApp ORDER BY RowNumber;
	 END
	 ELSE IF (@IsAdmin=0)
	 BEGIN
		SELECT * FROM #TBL_OrganizationApp WHERE DisplayInChildOrg = 1 ORDER BY RowNumber;
	 END
	 
	 DROP TABLE #TBL_OrganizationApp;
END
