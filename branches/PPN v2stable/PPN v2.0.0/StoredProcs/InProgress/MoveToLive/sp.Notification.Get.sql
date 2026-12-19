
/* Notification list received by user
Created by:      Manoj Kumar Shrestha
Created Date:    16-Jun-2017
Desc:            To Get Data From [dbo].[Notification], [NoticeReceiver]
Test: 
EXEC [dbo].[sp.Notification.Get]
	@UserId	 = 1560
	,@FromDate = null
	,@ToDate = null
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.Notification.Get]
(
	@UserId	INT = 0
	,@OrganizationId	INT = 0
	,@FromDate		DATE = NULL
	,@ToDate		DATE = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE();
	DECLARE @TotalRecords INT = 0;
	
	
	SELECT ROW_NUMBER() OVER( ORDER BY N.CreatedDate DESC) AS RowNumber
		,N.NotificationId, N.MessageFrom, N.FromType, N.ShortMessage, N.MessageDetail, N.MessageCategory,N.MessageDetailMobile
		,N.URL, N.MessageTo, N.ToType, N.EmailOn, N.CreatedDate, N.Module, N.[Action] AS Action, NR.ReadOn	
		,CAST((CASE WHEN NR.ReadOn IS NULL THEN 0 ELSE 1 END) AS BIT) AS SEEN
	INTO #Tmp_Notice
	FROM
		[dbo].[NoticeReceiver] NR WITH (NOLOCK)
	INNER JOIN
		[dbo].[Notification] N WITH (NOLOCK)
		ON N.NotificationId = NR.NotificationId
	WHERE
		NR.UserId = @UserId
		/*AND( N.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN N.OrganizationId ELSE @OrganizationId END)
			OR N.OrganizationId IS NULL)*/
		/*AND CAST(N.CreatedDate AS DATE) >= ISNULL(@FromDate, CAST(N.CreatedDate AS DATE))
		AND CAST(N.CreatedDate AS DATE) <= ISNULL(@ToDate,CAST(N.CreatedDate AS DATE))*/
		AND NR.DeletedDate IS NULL;
	
	-- Paging
	SELECT * FROM #Tmp_Notice
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Notice

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_Notice;	
	
	
END;

