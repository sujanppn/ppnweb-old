/*
Created by:      Manoj Kumar Shrestha
Created Date:    15-May-2017
Desc:            To Get Data From [dbo].[UserInfo] 
Test: 
EXEC [dbo].[sp.UserList.Get]
	@FromDate = '1/1/2016'
	,@ToDate = '1/31/2016'
	,@RootURL  = 'https://api.ppnsports.com'
	,@RequestingUserId = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserList.Get]
(
	@FromDate DATETIME = ''
	,@ToDate DATETIME = ''
	,@RootURL VARCHAR(500) = 'https://api.ppnsports.com'
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE();
	
	SELECT 
		ROW_NUMBER() OVER (ORDER BY UI.FullName, UI.CreatedDate) AS RowNumber
		,(UI.FullName) AS UserFullName
		,UP.BirthDate AS DateofBirth
		,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
		,UI.UserEmail AS UserEmail
		,UI.CreatedDate AS CreatedDate
		, STUFF((SELECT ', ' + ISNULL(OI.OrganizationName,'') 
			FROM
				OrgPlayer OP WITH (NOLOCK)
			LEFT JOIN
				OrganizationInfo OI WITH (NOLOCK)
				ON OI.OrganizationId = OP.OrganizationId
				AND OI.DeletedDate IS NULL
			WHERE
				OP.UserId = UI.UserId
				AND OP.DeletedDate IS NULL
			--ORDER BY OI.OrganizationName
			FOR XML PATH(''),root('mystring'),type).value('/mystring[1]','VARCHAR(MAX)'),1,1,'') AS OrganizationName
	INTO 
		#Tmp_UserList
	FROM
		VW_UserProfile UI WITH (NOLOCK)
	INNER JOIN
		UserProfile UP WITH (NOLOCK)
		ON UP.UserId = UI.UserId
	WHERE
		CAST(UI.CreatedDate AS DATE) BETWEEN @FromDate AND @ToDate
		
	SELECT * FROM #Tmp_UserList
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_UserList

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_UserList;
		
	
END;