
/* THIS PROCEDURE IS USED TO  GET TRANSACTION BALANCE OF ORGANIZATION
@Created By: Manoj Kumar Shrestha
Created Date: 29-AUG-2015 

Test: 


EXEC [dbo].[Lc.OrgTransactionBook]
	@OrganizationId	= 2
	,@FromDate	 = '2016-08-20 12:02:02.753'
	,@ToDate	 = '29-aug-2016'
	,@RequestingUserId=0
	



*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/


ALTER PROCEDURE [dbo].[Lc.OrgTransactionBook]
(
	@FromDate 	DATETIME = NULL
	,@ToDate		DATETIME = NULL
	,@OrganizationId 	INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @BillAmt MONEY,@PaidAmt MONEY, @IniBalanceAmt MONEY, @VatAmt MONEY;
	
	
	SELECT @BillAmt = SUM(TotalAmount), @VatAmt = SUM(VatAmount)
	FROM
		[dbo].[PPNBill] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND BillFor = 'ORGANIZATION'
		AND BillDate < @FromDate;
		
	SELECT @PaidAmt = SUM(TotalAmount)
	FROM
		[dbo].[BillPayment] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND PaidFor = 'ORGANIZATION'
		AND PaidDate < @FromDate;
		
	SET @IniBalanceAmt = (@BillAmt + @VatAmt) - @PaidAmt;
	
	SELECT ISNULL(@IniBalanceAmt,0) AS InitialBalance
	
	SELECT Remarks, Amt As Amount,TransactionDate, TransactionType
	FROM
	(
	SELECT Remarks, (TotalAmount + VatAmount) AS Amt, BillDate AS TransactionDate, 'Bill' AS TransactionType
	FROM
		[dbo].[PPNBill] PB WITH (NOLOCK)
	WHERE
		PB.OrganizationId = @OrganizationId
		AND PB.BillFor = 'ORGANIZATION'
		AND PB.BillDate BETWEEN @FromDate AND @ToDate
	UNION ALL
	SELECT Remarks, TotalAmount AS Amt, PaidDate AS TransactionDate, 'Payment' AS TransactionType
	FROM
		[dbo].[BillPayment] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND PaidFor = 'ORGANIZATION'
		AND PaidDate BETWEEN @FromDate AND @ToDate) A
	ORDER BY TransactionDate;

END;