

/* THIS PROCEDURE IS USED TO get OrgLicense Bills Payment list
Created by:      Manoj Kumar Shrestha
Created Date:    05-Aug-2016
Desc:            get data from  OrgLicenseBill, OrgLicenseExceedBill, LicensePayment
Test: 
EXEC [dbo].[Lc.OrgLicenseBillPayment.Get]
	@OrgLicenseId = 2
	,@PaidFromDate = NULL
	,@PaidToDate = NULL
	,@LastPaidBillOnly = 0
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicenseBillPayment.Get]
(
	@OrgLicenseId	INT = 0
	,@PaidFromDate	DATETIME = NULL
	,@PaidToDate		DATETIME = NULL
	,@LastPaidBillOnly BIT = 0
	,@RequestingUserId	INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATE = GETUTCDATE(),@TotalRecords INT;
	
	IF ISNULL(@OrgLicenseId,0) = 0 
		RETURN;
	
	IF @PaidFromDate IS NULL AND @PaidToDate IS NOT NULL
		SET @PaidFromDate = @PaidToDate
	ELSE IF @PaidFromDate IS NOT NULL AND @PaidToDate IS NULL
		SET @PaidToDate = @PaidFromDate
	ELSE IF @PaidFromDate IS NULL AND @PaidToDate IS NULL
	BEGIN
		SET @PaidToDate = @CurDate;
		SET @PaidFromDate = @CurDate;
	END;
	
	--IF @PaidFromDate > @PaidToDate 
		
	CREATE TABLE #Tmp_LicenseBillPayment 
	(RowNumber INT, OrgLicensePaymentId INT, BillTotal NUMERIC(12,2), PaymentStatusId INT, PaymentStatusName VARCHAR(60)
	, PaymentMethodSystemName VARCHAR(80), TransactionFee NUMERIC(12,2), CreditCardFee NUMERIC(12,2), CheckOutPrice NUMERIC(12,2)
	, PaidBy INT, PaidByName VARCHAR(300),PaidDate DATETIME
	, Remarks VARCHAR(MAX), PaymentDetail VARCHAR(MAX) )
	
	IF ISNULL(@LastPaidBillOnly,0) = 1
	BEGIN
		
		WITH TMP
		AS
		(SELECT ROW_NUMBER() OVER (ORDER BY PaidDate DESC) AS RowNumber
			,OrgLicensePaymentId
		FROM 
			OrgLicensePayment  WITH (NOLOCK)
		WHERE
			OrgLicenseId = @OrgLicenseId
			AND PaidDate BETWEEN @PaidFromDate AND @PaidToDate)
		SELECT RowNumber
		,OLP.OrgLicensePaymentId ,OLP.BillTotal 
		,OLP.PaymentStatusId, PS.PaymentStatusName 
		,OLP.PaymentMethodSystemName ,OLP.TransactionFee
		,OLP.CreditCardFee ,OLP.CheckOutPrice 
		,OLP.PaidBy , (UI.FirstName + ' ' + UI.LastName) AS PaidByName
		,OLP.PaidDate, OLP.Remarks
		,'[' +ISNULL((SELECT STUFF((SELECT ', ' 
								+ '{"DtlId":'+ CAST(OLPD.OrgLicensePaymentDtlId AS VARCHAR(10)) + ','
								+ '"OrgLicenseBillId":' + CAST(OLB.OrgLicenseBillId AS VARCHAR(10)) + ','
								+ '"BillAmount":' + CAST(ISNULL(OLPD.BillAmount,0) AS VARCHAR(20)) + ','
								+ '"BillFromDate":"' + CAST(OLB.BillFromDate AS VARCHAR(20)) + '",'
								+ '"BillToDate":"' + CAST(OLB.BillToDate AS VARCHAR(20)) + '"}'
					FROM 
						OrgLicensePaymentDtl OLPD WITH (NOLOCK)
					INNER JOIN
						OrgLicenseBill OLB WITH (NOLOCK)
						ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
					WHERE
						OLPD.OrgLicensePaymentId = OLP.OrgLicensePaymentId
					FOR XML PATH ('') , root('MyString'), type 
							 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
					+ ']' AS PaymentDetail
		INTO #Tmp_LicenseBillPayment1
		FROM
			OrgLicensePayment OLP WITH (NOLOCK)
		INNER JOIN
			TMP T
			ON T.OrgLicensePaymentId = OLP.OrgLicensePaymentId
		INNER JOIN
			UserInfo UI WITH (NOLOCK)
			ON UI.UserId = OLP.PaidBy
		LEFT JOIN
			PaymentStatus PS WITH (NOLOCK)
			ON PS.PaymentStatusId = OLP.PaymentStatusId
		WHERE
			T.RowNumber = 1;

		INSERT INTO #Tmp_LicenseBillPayment SELECT * FROM #Tmp_LicenseBillPayment1;
	END;
	
	ELSE
	BEGIN	
		INSERT INTO #Tmp_LicenseBillPayment 
		(RowNumber , OrgLicensePaymentId , BillTotal , PaymentStatusId , PaymentStatusName 
		, PaymentMethodSystemName , TransactionFee, CreditCardFee , CheckOutPrice 
		, PaidBy , PaidByName,PaidDate 
		, Remarks , PaymentDetail  )
		SELECT ROW_NUMBER() OVER (ORDER BY OLP.PaidDate DESC) AS RowNumber
		,OLP.OrgLicensePaymentId ,OLP.BillTotal 
		,OLP.PaymentStatusId, PS.PaymentStatusName 
		,OLP.PaymentMethodSystemName ,OLP.TransactionFee
		,OLP.CreditCardFee ,OLP.CheckOutPrice 
		,OLP.PaidBy , (UI.FirstName + ' ' + UI.LastName) AS PaidByName
		,OLP.PaidDate, OLP.Remarks
		,'[' +ISNULL((SELECT STUFF((SELECT ', ' 
								+ '{"DtlId":'+ CAST(OLPD.OrgLicensePaymentDtlId AS VARCHAR(10)) + ','
								+ '"OrgLicenseBillId":' + CAST(OLB.OrgLicenseBillId AS VARCHAR(10)) + ','
								+ '"BillAmount":' + CAST(ISNULL(OLPD.BillAmount,0) AS VARCHAR(20)) + ','
								+ '"BillFromDate":"' + CAST(OLB.BillFromDate AS VARCHAR(20)) + '",'
								+ '"BillToDate":"' + CAST(OLB.BillToDate AS VARCHAR(20)) + '"}'
					FROM 
						OrgLicensePaymentDtl OLPD WITH (NOLOCK)
					INNER JOIN
						OrgLicenseBill OLB WITH (NOLOCK)
						ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
					WHERE
						OLPD.OrgLicensePaymentId = OLP.OrgLicensePaymentId
					FOR XML PATH ('') , root('MyString'), type 
							 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
					+ ']' AS PaymentDetail
		FROM
			OrgLicensePayment OLP WITH (NOLOCK)
		INNER JOIN
			UserInfo UI WITH (NOLOCK)
			ON UI.UserId = OLP.PaidBy
		LEFT JOIN
			PaymentStatus PS WITH (NOLOCK)
			ON PS.PaymentStatusId = OLP.PaymentStatusId
		WHERE
			OLP.OrgLicenseId = @OrgLicenseId
			AND OLP.PaidDate BETWEEN @PaidFromDate AND @PaidToDate;
	END;
	
	
	-- Paging
	SELECT * FROM #Tmp_LicenseBillPayment
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_LicenseBillPayment

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_LicenseBillPayment;
END;