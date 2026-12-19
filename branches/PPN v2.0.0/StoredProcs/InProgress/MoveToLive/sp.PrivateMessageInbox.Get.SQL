/* This Procedure is used to Get list of PrivateMessage in Inbox
Created by: Manoj Kumar Shrestha
Created Date: 02-Jun-2015


Test: 
EXEC [dbo].[sp.PrivateMessageInbox.Get]
	@UserId = 4
	,@IsRead = null
	,@IsDeletedByReceiver = 0
	,@PageNumber	 = 1
	,@PageSize		 = 20
	,@ShowAll		 = 1
*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PrivateMessageInbox.Get]
(
	@UserId 	INT
	,@IsRead	BIT = NULL
	,@IsDeletedByReceiver	BIT = 0
	,@PageNumber		INT = 1
	,@PageSize			INT = 20
	,@ShowAll			INT = 1
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	
	SELECT (ROW_NUMBER() OVER (ORDER BY PM.ID DESC)) AS RowNumber
		,PM.Id PrivateMessageId ,PM.AuthorId, GUID
		,(UI.FirstName + ' '+UI.LastName) As AuthorName
		, PM.Subject
		, (SUBSTRING(LTRIM(RTRIM([dbo].fn_RemoveHTMLFromText(SUBSTRING(PM.Text,1,200)))),1,50)+ '...')   AS Message
		, PM.SentOnUtc, I.ReadOnUtc
	Into #Tmp_PrivateMessageInbox
	FROM 
		[dbo].[PrivateMessage] PM WITH (NOLOCK)
	INNER JOIN
		[dbo].[PrivateMessageIndividual] I WITH (NOLOCK)
		ON PM.Id = I.PrivateMessageId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON PM.AuthorId = UI.UserId
	WHERE 
		I.UserId = @UserId
		AND ISNULL(I.ReadOnUtc, GETDATE()+1) = CASE WHEN @IsRead IS NULL THEN ISNULL(I.ReadOnUTC,GETDATE()+1) WHEN @IsRead = 0 THEN GETDATE()+1 ELSE I.ReadOnUtc END
		AND ISNULL(I.IsDeletedByReceiver,0) = ISNULL(@IsDeletedByReceiver,0);
	
		
		
	SELECT  RowNumber,AuthorId, GUID
		, AuthorName
		, Subject, Message, SentOnUtc, ReadOnUtc FROM #Tmp_PrivateMessageInbox
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 

	--Finally Bind Pagination Info	 
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_PrivateMessageInbox

	 IF (@ShowAll <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END;

	DROP TABLE #Tmp_PrivateMessageInbox;
END;


