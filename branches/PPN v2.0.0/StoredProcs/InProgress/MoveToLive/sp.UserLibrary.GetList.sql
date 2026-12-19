
/* To get User Library list
Created by:      Manoj Kumar Shrestha
Created Date:    16-Jan-2019
Desc:            To Get Data From [dbo].[UserLibrary] 
Test: 
EXEC [dbo].[sp.UserLibrary.GetList]
	@UserId = 1185	
	,@FileType		 = ''   -- 'V', 'I'
	,@FileCategoryId  = NULL  -- 'skilled','other'
	,@OrganizationId  = 0
	,@SportsId		 = 3
	,@GetVideosOfYear  = 0
	,@GetVideosOfMonth  = 0
	,@SearchText  = ''
	,@RequestingUserId  = 1517
	,@PageNumber = 1
	,@PageSize = 20
	,@ShowAll = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserLibrary.GetList]
(
	@UserId INT 
	,@FileType		CHAR(1) = ''
	,@FileCategoryId INT = NULL
	,@SportsId 		INT = NULL
	,@GetVideosOfYear INT = NULL
	,@GetVideosOfMonth INT = NULL
	,@OrganizationId INT = NULL
	,@SearchText VARCHAR(300) = ''
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE() ;
	
	IF ISNULL(@SportsId,0) = 0
	BEGIN
		SELECT @SportsId = DefaultSportsId FROM OrganizationInfo OI
		WHERE	
			OI.OrganizationId = @OrganizationId;
	END;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY U.CreatedDate DESC))  AS RowNumber1
	,U.UserLibraryId
	FROM
	[dbo].[UserLibrary] U WITH(NOLOCK)
	WHERE
		U.UserId =@UserId
		-- AND U.SportsId = @SportsId
		AND U.FileType = (CASE WHEN ISNULL(@FileType,'') = '' THEN U.FileType ELSE @FileType END)
		AND ISNULL(U.FileCategoryId,0) = (CASE WHEN ISNULL(@FileCategoryId,0) = 0 THEN ISNULL(U.FileCategoryId,0) ELSE @FileCategoryId END)
		AND ISNULL(U.FileTitle,'') LIKE '%'+ ISNULL(@SearchText,'') + '%'
		AND U.DeletedDate IS NULL
		
	)
	SELECT
		RowNumber1
		,U.UserLibraryId
		,U.FileName
		,U.FileType
		,U.FileExtension
		,U.MimeType
		,U.Codec
		,U.FilePath
		,U.FilesizeInBytes
		,U.ShowInProfile
		,U.IsPublic
		,U.FileGuid
		,U.FileTitle
		,U.FileUrl
		,U.IsUrl
		,U.DisplayOrder
		,U.IsPrimary
		,U.Description
		,U.SportsId
		,U.ThumbnailPath
		,U.FileCategoryId
		,U.CreatedDate
		,U.UpdatedDate
	INTO #TBL_UserLibrary
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[UserLibrary] U  WITH(NOLOCK) 
		ON U.UserLibraryId = T.UserLibraryId
	--ORDER BY U.CreatedDate DESC

	IF(@GetVideosOfYear > 0)
	BEGIN
		DELETE FROM #TBL_UserLibrary WHERE YEAR(CreatedDate) <> @GetVideosOfYear
	END

	IF(@GetVideosOfMonth > 0)
	BEGIN
		DELETE FROM #TBL_UserLibrary WHERE MONTH(CreatedDate) <> @GetVideosOfMonth 
	END
		
	ALTER TABLE #TBL_UserLibrary ADD RowNumber INT IDENTITY(1,1);

	SELECT * FROM #TBL_UserLibrary
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_UserLibrary

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #TBL_UserLibrary
	
END
