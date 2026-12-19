
/* USE TO LIST THE OrgPayment
Created by:      Manoj Kumar Shrestha
Created Date:    03-Oct-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[sp.OrgPayment.GetList]
	@OrgPaymentId  = 0
	,@OrganizationId  = 2
	,@StartDate = '2016/1/1'
	,@EndDate = NULL
	,@RequestingUserId  = 0
	,@PageNumber  = 1
	,@PageSize  = 1
	,@ShowAll  = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPayment.GetList]
(
	@OrgPaymentId INT = 0
	,@OrganizationId INT = 0
	,@StartDate DATETIME=NULL
	,@EndDate DATETIME=NULL
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 1
	,@ShowAll INT = 1
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	IF ISNULL(@EndDate,'') = ''
		SET @EndDate = GETUTCDATE();
		
	CREATE TABLE #TBL_OrgPayment
	(
		RowNumber INT
		,OrgPaymentId INT
		,OrganizationId	INT
		,OrganizationName 	VARCHAR(200)
		,Amount MONEY
		,ReferenceFile VARCHAR(MAX)
		,ReferenceFileCode VARCHAR(200)
		,PaidDateString VARCHAR(10)
		,CreatedDate DATETIME
		,PaidDate DATETIME
		, PaidBy INT
		, ApprovedBy INT
		, ApprovedDate DATETIME
		, PaymentType VARCHAR(30)
		,PaymentTypeName VARCHAR(40)
		, TransactionNo VARCHAR(50)
		, BankName VARCHAR(100)
		, AccountName VARCHAR(50)
		, BankBranchAddress VARCHAR(500)
		, AccountNumber VARCHAR(50)
	);
	
	IF ISNULL(@OrgPaymentId,0) <> 0
	BEGIN	
		INSERT INTO #TBL_OrgPayment (RowNumber, OrgPaymentId, OrganizationId, OrganizationName, Amount
							,ReferenceFile, ReferenceFileCode, PaidDateString,PaidBy
					,PaidDate,CreatedDate,ApprovedBy,ApprovedDate,PaymentType, PaymentTypeName,TransactionNo
					, BankName, AccountName, BankBranchAddress, AccountNumber)
		SELECT
			ROW_NUMBER() OVER ( ORDER BY OI.OrganizationName, OPA.PaidDate) AS RowNumber
			,ISNULL(OPA.[OrgPaymentId],0) AS OrgPaymentId
			, OI.OrganizationId AS OrganizationId
			,ISNULL(OI.OrganizationName,'') AS OrganizationName
			,ISNULL(OPA.[Amount],0.0) AS Amount
			,ISNULL(OPA.[ReferenceFile],'') AS ReferenceFile
			,ISNULL(OPA.[ReferenceFileCode],'') AS ReferenceFileCode
			,ISNULL(CONVERT(VARCHAR(10),OPA.[PaidDate],1),'') AS PaidDateString
			,OPA.PaidBy
			,OPA.PaidDate
			,OPA.CreatedDate
			,OPA.ApprovedBy
			,OPA.ApprovedDate
			,OPA.PaymentType
			, (CASE WHEN OPA.PaymentType = 'W' THEN 'Wire Transfer' WHEN OPA.PaymentType = 'C' THEN 'Cheque' END ) AS PaymentTypeName
			,OPA.TransactionNo	
			,OPA.BankName
			, OPA.AccountName
			, OPA.BankBranchAddress
			, OPA.AccountNumber
		--INTO #TBL_OrgPayment
		FROM 
			[dbo].[OrgPayment] OPA 	 
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH(NOLOCK) 
			ON OPA.OrganizationId = OI.OrganizationId
		WHERE
			OPA.OrgPaymentId = @OrgPaymentId;
		
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_OrgPayment (RowNumber, OrgPaymentId, OrganizationId, OrganizationName, Amount
							,ReferenceFile, ReferenceFileCode, PaidDateString ,PaidBy
					,PaidDate,CreatedDate,ApprovedBy,ApprovedDate,PaymentType, PaymentTypeName,TransactionNo
					, BankName, AccountName, BankBranchAddress, AccountNumber)
		SELECT
			ROW_NUMBER() OVER ( ORDER BY OI.OrganizationName, OPA.PaidDate DESC) AS RowNumber
			,ISNULL(OPA.[OrgPaymentId],0) AS OrgPaymentId
			,OI.OrganizationId AS OrganizationId
			,ISNULL(OI.OrganizationName,'') AS OrganizationName
			,ISNULL(OPA.[Amount],0.0) AS Amount
			,ISNULL(OPA.[ReferenceFile],'') AS ReferenceFile
			,ISNULL(OPA.[ReferenceFileCode],'') AS ReferenceFileCode
			,ISNULL(CONVERT(VARCHAR(10),OPA.[PaidDate],1),'') AS PaidDateString	
		,OPA.PaidBy
			,OPA.PaidDate
			,OPA.CreatedDate
			,OPA.ApprovedBy
			,OPA.ApprovedDate
			,OPA.PaymentType
			, (CASE WHEN OPA.PaymentType = 'W' THEN 'Wire Transfer' WHEN OPA.PaymentType = 'C' THEN 'Cheque' END ) AS PaymentTypeName
			,OPA.TransactionNo
			,OPA.BankName
			, OPA.AccountName
			, OPA.BankBranchAddress
			, OPA.AccountNumber
		--INTO #TBL_OrgPayment
		FROM 
			[dbo].[OrgPayment] OPA 	 
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH(NOLOCK) 
			ON OPA.OrganizationId = OI.OrganizationId
		WHERE
			 OPA.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OPA.OrganizationId ELSE @OrganizationId END)
			AND OPA.PaidDate BETWEEN @StartDate AND @EndDate ;
	END;
		
	-- Paging
	SELECT * FROM #TBL_OrgPayment
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber;
		
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgPayment;
		 
	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #TBL_OrgPayment;
END;