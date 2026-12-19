/*
Created by:      Manoj Kumar Shrestha
Created Date:    12-May-2017
Desc:            To Get Data From [dbo].[OrgPlayerNote] 
Test: 
EXEC [dbo].[sp.OrgPlayerNote.Get]
	@PlayerId = 320
	,@UserId 	 = 0
	,@OrganizationId  = 0
	,@RequestingUserId = 0
	,@PageNumber = 5
	,@PageSize = 10
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerNote.Get]
(
	@PlayerId INT = 0
	,@UserId 	INT = 0
	,@OrganizationId INT = 0
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
		
	DECLARE @TotalRecords INT = 0;
	
	IF ISNULL(@PlayerId,0) = 0
	BEGIN
		SELECT @PlayerId = PlayerId 
		FROM OrgPlayer
		WHERE
			OrganizationId = @OrganizationId
			AND UserId = @UserId;
	END;
	
	IF ISNULL(@PlayerId,0) = 0
	BEGIN
		RETURN;
	END;
	
	IF @ShowAll = 0 
	BEGIN
		SELECT
			Id
			, NoteType
			,ISNULL([PlayerId],0) AS PlayerId
			,ISNULL([Note],'') AS Note
			,ISNULL([CreatedBy],0) AS CreatedBy
			,CreatedByName AS CreatedByName
			,[CreatedDate] AS CreatedDate	
		FROM 
			VWPlayerNotes
		WHERE
			PlayerId = (CASE WHEN ISNULL(@PlayerId,0) = 0 THEN PlayerId ELSE @PlayerId END)
		ORDER BY CreatedDate DESC
		OFFSET @PageSize * (@PageNumber - 1) ROWS
		FETCH NEXT @PageSize ROWS ONLY OPTION (RECOMPILE);
	END;
	ELSE
	BEGIN
		SELECT
			Id
			, NoteType
			,ISNULL([PlayerId],0) AS PlayerId
			,ISNULL([Note],'') AS Note
			,ISNULL([CreatedBy],0) AS CreatedBy
			,CreatedByName AS CreatedByName
			,[CreatedDate] AS CreatedDate	
		FROM 
			VWPlayerNotes
		WHERE
			PlayerId = (CASE WHEN ISNULL(@PlayerId,0) = 0 THEN PlayerId ELSE @PlayerId END)
		ORDER BY CreatedDate DESC
	END;
	
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM VWPlayerNotes WHERE
		PlayerId = (CASE WHEN ISNULL(@PlayerId,0) = 0 THEN PlayerId ELSE @PlayerId END)

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	--DROP TABLE #TBL_OrgPlayerNote;
END
