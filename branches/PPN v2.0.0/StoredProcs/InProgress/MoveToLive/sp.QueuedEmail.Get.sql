
/*
Created by:      Prashant
Created Date:    2/16/2015
Desc:            To Get Data From [dbo].[QueuedEmail] 
Test: 

EXEC [dbo].[sp.QueuedEmail.Get]
@Id = 0
,@SentTries = 5
,@PageSize = 4
,@PageNumber = 1
,@LoadNotSentItemsOnly = 1
--,@CreatedFromUtc = '1/1/2014'
--,@CreatedToUtc = '1/1/2015'
--,@To = 'vivek@ppnsports.com'
--,@From = 'prashant@ppnsports.com'


*/

/*
Updated By: Amrit Nepal
Change Log Date: December 31, 2019
Desc: Getting daily sent emails from email accounts - this is used to send emails if quota is filled by using Amazon SES mail service
*/

ALTER PROCEDURE [dbo].[sp.QueuedEmail.Get]
(
	@Id						INT = 0
	,@From					VARCHAR(500) = NULL
	,@To					VARCHAR(500) = NULL
	,@CreatedFromUtc		DATETIME = NULL
	,@CreatedToUtc			DATETIME = NULL
	,@LoadNotSentItemsOnly	BIT = 1
	,@LoadNewest			BIT = NULL
	,@SentTries				INT = -1
	,@PageNumber			INT = 1
	,@PageSize				INT = 20
	,@ShowAll				INT = 0
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @FromDate DATE
	DECLARE @Todate DATE
	
	IF ISDATE(@CreatedFromUtc)=1
		SET @FromDate = CAST(@CreatedFromUtc AS DATE)
	ELSE
		SET @FromDate = '1990-01-01'
		
	IF ISDATE(@CreatedToUtc)=1
		SET @Todate = CAST(@CreatedToUtc as DATE)
	ELSE
		SET @Todate = '2100-01-01'


		
	DECLARE @TotalRecords INT = 0;
	
	

	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY CASE WHEN @LoadNewest = 1 THEN Q.[CreatedOnUtc]  ELSE Q.[Priority] END))  AS RowNumber
	,Q.Id
	FROM
	[dbo].[QueuedEmail] Q WITH(NOLOCK)
	WHERE 
		--(Q.Id = 2222)
		(ISNULL(@Id,0) = 0 OR Q.Id = @Id)
		AND Q.[To] <> 'noemail@ppnsports.com'
		AND (Q.[SentTries] <= @SentTries OR (@SentTries = -1))
		AND ((Q.CreatedOnUtc BETWEEN @FromDate AND @Todate))
		AND (@LoadNotSentItemsOnly = 1 AND SentOnUtc IS NULL) OR (@LoadNotSentItemsOnly = 0)
		AND (ISNULL(@From,'') = '' OR Q.[From] = @From)
		AND (ISNULL(@To,'') = '' OR Q.[To] = @To)
	)
	
	SELECT
		RowNumber
		,ISNULL(Q.[Id],0) AS Id
		,ISNULL(Q.[Priority],0) AS [Priority]
		,ISNULL(Q.[From],'') AS [From]
		,ISNULL(Q.[FromName],'') AS FromName
		,ISNULL(Q.[To],'') AS [To]
		,ISNULL(Q.[ToName],'') AS ToName
		,ISNULL(Q.[ReplyTo],'') AS ReplyTo
		,ISNULL(Q.[ReplyToName],'') AS ReplyToName
		,ISNULL(Q.[CC],'') AS CC
		,ISNULL(Q.[Bcc],'') AS Bcc
		,ISNULL(Q.[Subject],'') AS Subject
		,ISNULL(Q.[Body],'') AS Body
		,ISNULL(Q.[AttachmentFilePath],'') AS AttachmentFilePath
		,ISNULL(Q.[AttachmentFileName],'') AS AttachmentFileName
		,ISNULL(CONVERT(VARCHAR(10),Q.[CreatedOnUtc],1),'') AS CreatedOnUtc
		,ISNULL(Q.[SentTries],0) AS SentTries
		,ISNULL(CONVERT(VARCHAR(10),Q.[SentOnUtc],1),'') AS SentOnUtc
		,ISNULL(Q.[EmailAccountId],0) AS EmailAccountId
		,ISNULL(E.[Email],'') AS Email
		,ISNULL(E.[DisplayName],'') AS DisplayName
		,ISNULL(E.[Host],'') AS Host
		,ISNULL(E.[Port],0) AS Port
		,ISNULL(E.[Username],'') AS Username
		,ISNULL(E.[Password],'') AS [Password]
		,ISNULL(E.[EnableSsl],1) AS EnableSsl
		,ISNULL(E.[UseDefaultCredentials],1) AS UseDefaultCredentials
	
	INTO #TBL_QueuedEmail
	FROM 
		TMP_TBL T
	 INNER JOIN
		[dbo].[QueuedEmail] Q  WITH(NOLOCK) ON Q.Id = T.Id
	LEFT JOIN
		OrganizationInfo OI 
		ON Q.OrganizationId = OI.OrganizationId
	LEFT JOIN  
		[dbo].[EmailAccount] E WITH(NOLOCK) 
		ON (CASE WHEN OI.HasEmailAccount = 1 THEN E.OrganizationId ELSE E.Id END) 
			= (CASE WHEN OI.HasEmailAccount = 1 THEN Q.OrganizationId ELSE Q.EmailAccountId END)
		
	--ON E.Id = Q.EmailAccountId
	

		
	SELECT * FROM #TBL_QueuedEmail
	 WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_QueuedEmail

	SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;

	-- Getting total send emails from email accounts Today
	DECLARE @TotalSendFromEmailAccount1 INT = (SELECT ISNULL(SUM(TotalRecipients),0)
	FROM QueuedEmail QE 
	INNER JOIN EmailAccount EA
	ON QE.EmailAccountId = EA.Id
	WHERE SentOnUtc IS NOT NULL AND SentOnUtc BETWEEN DATEADD(d, 0, DATEDIFF(d, 0, GETUTCDATE())) AND  DATEADD(d, 1, DATEDIFF(d, 0, GETUTCDATE())) 
	AND EA.Email='no-reply@ppnsports.com')

	DECLARE @TotalSendFromEmailAccount2 INT = (SELECT ISNULL(SUM(TotalRecipients),0) 
	FROM QueuedEmail QE 
	INNER JOIN EmailAccount EA
	ON QE.EmailAccountId = EA.Id
	WHERE SentOnUtc IS NOT NULL AND SentOnUtc BETWEEN DATEADD(d, 0, DATEDIFF(d, 0, GETUTCDATE())) AND  DATEADD(d, 1, DATEDIFF(d, 0, GETUTCDATE())) 
	AND EA.Email='no-reply1@ppnsports.com')

	SELECT @TotalSendFromEmailAccount1 AS TotalSendFromEmail1, @TotalSendFromEmailAccount2  AS TotalSendFromEmail2
		
	DROP TABLE #TBL_QueuedEmail;
END






