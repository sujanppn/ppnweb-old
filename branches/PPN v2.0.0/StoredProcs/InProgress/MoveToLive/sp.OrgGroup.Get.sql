
/*
Created by:      RAJ SILWAL
Created Date:    9/9/2016
Desc:            To Get Data From [dbo].[OrgGroup] 
Test: 
EXEC [dbo].[sp.OrgGroup.Get]
@OrgGroupId = 0
,@OrganizationId = 2
,@GroupGUID = ''
--,@SearchText ='dallas'
,@Name = ''
,@ShortName = ''
,@PageNumber = 1
,@PageSize = 20
,@ShowAll = 0
,@Field='Name'
,@Dir='ASC'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgGroup.Get]
(
	@OrgGroupId INT = 0
	,@GroupGUID VARCHAR(MAX) =  NULL
	,@OrganizationId INT = 0
	,@Name VARCHAR(300) = NULL
	,@ShortName VARCHAR(100) = NULL
	,@SearchText VARCHAR(100)=NULL
	,@PageNumber INT = 1
	,@RequestingUserId INT = NULL
	,@PageSize INT = 20
	,@ShowAll INT = 0
	,@Field VARCHAR(50)= NULL
	,@Dir VARCHAR(25)=NULL
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;

	IF @GroupGUID = ''
		SET @GroupGUID = NULL;
	
	
	WITH TMP_TBL AS
	(
	SELECT
	--(ROW_NUMBER() OVER(ORDER BY O.[Name]))  AS RowNumber

	--,CASE WHEN @Field IS NULL THEN 
	--	CASE WHEN @Dir IS NULL THEN ROW_NUMBER() OVER(ORDER BY Name ) 
	--	ELSE
	--	   CASE WHEN @Dir = 'ASC' THEN
	--		ROW_NUMBER() OVER(ORDER BY Name ASC) 
	--	   ELSE
	--		ROW_NUMBER() OVER(ORDER BY Name DESC) END 
	--  ELSE ROW_NUMBER() OVER (PARTITION BY PA.PBActivityId ORDER BY PAS.MeasuredValue DESC) END
		O.OrgGroupId
	FROM
	[dbo].[OrgGroup] O WITH(NOLOCK)
	WHERE 
		(ISNULL(@OrgGroupId,0) = 0 OR O.OrgGroupId = @OrgGroupId)
		AND (ISNULL(@GroupGUID,'') = '' OR O.GroupGUID = @GroupGUID)
		AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
		AND (ISNULL(@Name,'') = '' OR O.Name = @Name)
		AND (ISNULL(@ShortName,'') = '' OR O.ShortName = @ShortName)
		AND (O.DeletedDate IS NULL )
	)
	SELECT
		(ROW_NUMBER() OVER(ORDER BY O.[Name]))  AS RowNumber
		,ISNULL(O.[OrgGroupId],0) AS OrgGroupId
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		,ISNULL(OI.[DefaultSportsId],0) AS OrgSportsId
		,OI.OrganizationName AS OrganizationName
		,ISNULL(O.[Name],'') AS Name
		,ISNULL(O.[ShortName],'') AS ShortName
		,GroupGUID
		,URLActiveFrom
		,URLActiveTo
		,ISNULL(CONVERT(VARCHAR(10),O.[CreatedDate],1),'') AS CreatedDate
		,(SELECT COUNT(*) FROM OrgGroupMember WHERE OrgGroupId = O.OrgGroupId) AS MemberCount	
	INTO #TBL_OrgGroup
	FROM 
		TMP_TBL T
    INNER JOIN 
		[dbo].[OrgGroup] O  WITH(NOLOCK) 
		ON O.OrgGroupId = T.OrgGroupId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH(NOLOCK) 
		ON O.OrganizationId = OI.OrganizationId
	WHERE 
		O.Name LIKE (CASE WHEN ISNULL(@SearchText,'') = '' THEN '%%' ELSE '%'+ @SearchText +'%' END)
	--AND (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	--AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	print	'man1'
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgGroup
	print	'man5'
	 DECLARE @SQL NVARCHAR(MAX) = N'SELECT * FROM #TBL_OrgGroup WHERE 
									(' + CAST(@ShowAll  AS VARCHAR(2))+ '=1 OR (RowNumber > ' 
										+CAST(((@PageNumber-1) * @PageSize) AS VARCHAR(10))+'))
									AND  (('+ CAST(@ShowAll AS VARCHAR(2)) +' = 1 OR RowNumber <=' 
									+ CAST((((@PageNumber-1) * @PageSize) +@PageSize) AS VARCHAR(10)) + '))
									ORDER BY ' + CASE WHEN ISNULL(@Field,'') = '' THEN 'Name' ELSE @Field END  + ' '+
										(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 

	 EXECUTE sp_executeSQL      -- Dynamic T-SQL
				@SQL
		print	'man2'
	 --SELECT * FROM #TBL_OrgGroup
	 -- WHERE 
	 --(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 --AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 ---- Finally Bind Pagination Info
	 --SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgGroup

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages

END


