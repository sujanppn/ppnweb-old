
/* To get List of Bill payment
Created by:      Manoj Kumar Shrestha
Created Date:    24-Aug-2016
Desc:            To Get Data From [dbo].[BillPayment] 
Test: 
EXEC [dbo].[Lc.BillPayment.GetList]
@BillPaymentId = 0
,@OrganizationId = 0
,@UserId = 0
,@PaymentStatusId = 0
,@RequestingUserId = 0
,@FromDate = NULL
,@ToDate = NULL
,@Field = NULL
,@Dir = NULL
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.BillPayment.GetList]
(
	@BillPaymentId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@FromDate 	DATETIME = NULL
	,@ToDate	DATETIME = NULL
	,@Field			VARCHAR(50) = NULL
	,@Dir		VARCHAR(6) = NULL
	,@PaymentStatusId INT = 0
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	IF ISNULL(@OrganizationId,0) <> 0
		SET @UserId = NULL;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY B.[BillPaymentId]))  AS RowNumber
	,B.BillPaymentId
	FROM
	[dbo].[BillPayment] B WITH(NOLOCK)
	WHERE 
		(ISNULL(@BillPaymentId,0) = 0 OR B.BillPaymentId = @BillPaymentId)
		AND (ISNULL(@OrganizationId,0) = 0 OR B.OrganizationId = @OrganizationId)
		AND (ISNULL(@UserId,0) = 0 OR B.UserId = @UserId)
		AND (ISNULL(@PaymentStatusId,0) = 0 OR B.PaymentStatusId = @PaymentStatusId)
		AND B.PaidDate BETWEEN ISNULL(@FromDate,B.PaidDate) AND ISNULL(@ToDate, B.PaidDate)
	)
	SELECT
		RowNumber
		,ISNULL(B.[BillPaymentId],0) AS BillPaymentId
		, B.PaymentGUID AS PaymentGUID
		,ISNULL(B.[OrganizationId],0) AS OrganizationId
		,ISNULL(B.[UserId],0) AS UserId
		,ISNULL(B.[TotalAmount],0.0) AS TotalAmount
		,B.[PaidDate] AS PaidDate
		,ISNULL(B.[PaidBy],0) AS PaidBy
		,(UI.FirstName + ' '+ UI.LastName) AS PaidByFullName
		,ISNULL(B.[Remarks],'') AS Remarks
		,ISNULL(B.[PaymentStatusId],0) AS PaymentStatusId	
		,PS.PaymentStatusName AS PaymentStatusName
		,B.PaymentMethodSystemName AS PaymentMethod
		,B.CardType AS CardType
		,B.AuthorizationTransactionCode AS AuthorizationCode
		,'' AS Type
		,B.BillingAddress
		,B.MaskedCreditCardNumber 
		,B.AuthorizationTransactionCode
	INTO #TBL_BillPayment
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[BillPayment] B  WITH(NOLOCK) 
		ON B.BillPaymentId = T.BillPaymentId
	LEFT JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON B.PaymentStatusId = PS.PaymentStatusId
	LEFT JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON B.PaidBy = UI.UserId
		
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #TBL_BillPayment1 FROM #TBL_BillPayment WHERE 1 = 0;
	
	ALTER TABLE #TBL_BillPayment1 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_BillPayment1
									SELECT * FROM #TBL_BillPayment ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
			@SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END

	--=====
	SELECT * FROM #TBL_BillPayment1
	WHERE 
		(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_BillPayment

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
END
