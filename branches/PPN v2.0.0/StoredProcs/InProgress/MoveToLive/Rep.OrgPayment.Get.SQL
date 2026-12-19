/*
Created by:      RAJ SILWAL
Created Date:    9/30/2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.OrgPayment.Get]
	@OrganizationId  = 2
	,@StartDate ='2017/1/1'
	,@EndDate =NULL
	,@RequestingUserId  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.OrgPayment.Get]
(
	@OrganizationId INT = 0
	,@StartDate DATETIME=NULL
	,@EndDate DATETIME=NULL
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
    CREATE TABLE #Tmp_PaymentTable
	(
		 RowNumber Int
		,YearNumber INT
		,MonthName VARCHAR(20)
		,MonthNumber INT
		,OrganizationName VARCHAR(200)
		,PreviousBalance NUMERIC(12,2)
		,CollectedByPPN MONEY
		,ReceivedFromPPN MONEY
		,Balance MONEY
	);


	

	DECLARE @TEMPOrganizationName VARCHAR(200);
	SELECT @TEMPOrganizationName =  OrganizationName FROM OrganizationInfo Where OrganizationId=@OrganizationId;
	
	DECLARE @PlayerPaidAmt DECIMAL(18,2), @PaymentCancelCharge DECIMAL(18,2), @CashNChequeCharge DECIMAL(18,2)

	DECLARE @MNTH INT = 1, @TOTALAMNT DECIMAL(18,2)=0, @TotalAmntFrmPPN DECIMAL(18,2)=0, @Balance DECIMAL(18,2)=0
		,@PreviousBalance NUMERIC(12,2);
	
	SET @StartDate = CAST(CAST(YEAR(@StartDate) AS VARCHAR(4)) + '-01-01' AS DATE)
	
	--=============== TO CALCULATE Previous Balance ===============
	-- Event Paid Case
	SELECT @PlayerPaidAmt = ISNULL(SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0)),0)
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
	AND	PS.LookUpName='paid'
	AND EP.PaymentMethodSystemName = 'creditcard'
	AND EP.PaidDate < @StartDate;
	
	
	-- Event Partially refunded case
	SELECT @PlayerPaidAmt = @PlayerPaidAmt + ISNULL(SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0)),0)
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
	AND	PS.LookUpName='partiallyrefunded'
	AND EP.PaymentMethodSystemName = 'creditcard'
	AND (EP.CheckOutPrice - EP.RefundedAmount) >= (EP.TransactionFee + EP.CreditCardFee)
	AND EP.PaidDate < @StartDate;
	
	-- payment done by cash/cheque case
	SELECT @CashNChequeCharge = ISNULL(SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0)),0)
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
	AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
	AND EP.PaymentMethodSystemName = 'cashcheck'
	AND EP.PaidDate < @StartDate;
	
	-- Event Refunded case (transactionfee and credit card fee will pay by organization)
	SELECT @PaymentCancelCharge = ISNULL(SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0)),0)
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
	AND	PS.LookUpName='refunded'
	AND EP.PaymentMethodSystemName = 'creditcard'
	AND EP.PaidDate < @StartDate;
	
	-- Event Partially Refunded case 
	SELECT @PaymentCancelCharge = @PaymentCancelCharge + ISNULL(SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0)),0)
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
	AND	PS.LookUpName='partiallyrefunded'
	AND EP.PaymentMethodSystemName = 'creditcard'
	AND (EP.CheckOutPrice - EP.RefundedAmount) < (EP.TransactionFee + EP.CreditCardFee)
	AND EP.PaidDate < @StartDate;

	--SELECT @PlayerPaidAmt, @PaymentCancelCharge, @CashNChequeCharge
	SET @TOTALAMNT = @PlayerPaidAmt - @PaymentCancelCharge - @CashNChequeCharge
	
	SELECT @TotalAmntFrmPPN = ISNULL(SUM(ISNULL(Amount,0)),0)
	FROM 
		[dbo].[OrgPayment] WITH (NOLOCK)
	WHERE
	   OrganizationId = @OrganizationId
		AND PaidDate < @StartDate;
		

	SET @PreviousBalance = @TotalAmnt - @TotalAmntFrmPPN;
	
	

	--=============== TO CALCULATE Previous Balance =============== END
	

	WHILE(@MNTH<=12)
	BEGIN
			--SET @EndDate=DATEADD(day,-1,DATEADD(month,1,@StartDate))
			--select @StartDate , @EndDate
		
		IF (DATEPART(Year,getutcdate()) < (DATEPART(Year,@StartDate)))
			BREAK;

		ELSE IF (DATEPART(Year,getutcdate()) = (DATEPART(Year,@StartDate)))
		BEGIN
			IF(datepart(month,getutcdate())<@MNTH)
				BREAK;
		END;

		-- Event Paid Case
		SELECT @PlayerPaidAmt = ISNULL(SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0) - ISNULL(EP.RefundedAmount,0) ),0)
		FROM
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON EP.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId= PS.PaymentStatusID
		WHERE
			EM.OwnerOrganizationId = @OrganizationId
		AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
		AND EP.PaymentMethodSystemName = 'creditcard'
		AND datepart(month,EP.PaidDate)= @Mnth
		AND datepart(year,EP.PaidDate)=datepart(year,@StartDate);
		
		
		-- Event Partially refunded case
		/*SELECT @PlayerPaidAmt = @PlayerPaidAmt + ISNULL(SUM(ISNULL(NetPayAmt,0) + ISNULL(OrgCommission,0)),0)
		FROM
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON EP.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId= PS.PaymentStatusID
		WHERE
			EM.OwnerOrganizationId = @OrganizationId
		AND	PS.LookUpName='partiallyrefunded'
		AND EP.PaymentMethodSystemName = 'creditcard'
		AND (EP.CheckOutPrice - EP.RefundedAmount) >= (EP.TransactionFee + EP.CreditCardFee)
		AND datepart(month,EP.PaidDate)=@Mnth
		AND datepart(year,EP.PaidDate)=datepart(year,@StartDate);*/
		
		-- payment done by cash/cheque case
		SELECT @CashNChequeCharge = ISNULL(SUM(ISNULL(TransactionFee,0) - ISNULL(OrgCommission,0)),0)
		FROM
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON EP.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId= PS.PaymentStatusID
		WHERE
			EM.OwnerOrganizationId = @OrganizationId
		AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
		AND EP.PaymentMethodSystemName = 'cashcheck'
		AND datepart(month,EP.PaidDate)= @Mnth
		AND datepart(year,EP.PaidDate)=datepart(year,@StartDate);
		
		-- Event Refunded case (transactionfee and credit card fee will pay by organization)
		/*SELECT @PaymentCancelCharge = ISNULL(SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0)),0)
		FROM
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON EP.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId= PS.PaymentStatusID
		WHERE
			EM.OwnerOrganizationId = @OrganizationId
		AND	PS.LookUpName='refunded'
		AND EP.PaymentMethodSystemName = 'creditcard'
		AND datepart(month,EP.PaidDate)=@Mnth
		AND datepart(year,EP.PaidDate)=datepart(year,@StartDate);*/
		
		-- Event Partially Refunded case 
	/*	SELECT @PaymentCancelCharge = @PaymentCancelCharge + ISNULL(SUM(ISNULL(TransactionFee,0) + ISNULL(CreditCardFee,0)),0)
		FROM
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON EP.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId= PS.PaymentStatusID
		WHERE
			EM.OwnerOrganizationId = @OrganizationId
		AND	PS.LookUpName='partiallyrefunded'
		AND EP.PaymentMethodSystemName = 'creditcard'
		AND (EP.CheckOutPrice - EP.RefundedAmount) < (EP.TransactionFee + EP.CreditCardFee)
		AND datepart(month,EP.PaidDate)=@Mnth
		AND datepart(year,EP.PaidDate)=datepart(year,@StartDate);*/

		--SELECT @PlayerPaidAmt, @PaymentCancelCharge, @CashNChequeCharge
		SET @TOTALAMNT = @PlayerPaidAmt  - @CashNChequeCharge; -- - @PaymentCancelCharge
		
		SELECT @TotalAmntFrmPPN = ISNULL(SUM(ISNULL(Amount,0)),0)
		FROM 
			[dbo].[OrgPayment] WITH (NOLOCK)
		WHERE
		   OrganizationId = @OrganizationId
			--AND CreatedDate between @startDate and @EndDate
			AND datepart(month,PaidDate)=@Mnth
			AND datepart(year,PaidDate)=datepart(year,@StartDate)
			

		SET @Balance = @PreviousBalance + @TotalAmnt - @TotalAmntFrmPPN;

		DECLARE @MonthName VARCHAR(20);
		SELECT @MonthName =   DATENAME(month,@StartDate);

		INSERT INTO #Tmp_PaymentTable (RowNumber,YearNumber,  MonthName, MonthNumber, OrganizationName
			,PreviousBalance, CollectedByPPN,ReceivedFromPPN, Balance)  
		VALUES (@MNTH,Year(@StartDate), @MonthName, MONTH(@StartDate) ,@TEMPOrganizationName
			,@PreviousBalance, @TOTALAMNT, @TotalAmntFrmPPN, @Balance)
			
		SET @PreviousBalance = @Balance;
		
		SET @StartDate= DATEADD(month, 1, @StartDate);
		SET @MNTH = @MNTH + 1;
	END

	 SELECT RowNumber 
		,YearNumber
		,MonthName
		,MonthNumber
		,OrganizationName 
		,CONVERT(VARCHAR(20),CAST(PreviousBalance AS NUMERIC(16,2))) AS PreviousBalance
		,CONVERT(VARCHAR(20),CAST(CollectedByPPN AS NUMERIC(16,2))) AS CollectedByPPN
		,CONVERT(VARCHAR(20),CAST(ReceivedFromPPN  AS NUMERIC(16,2)) ) AS ReceivedFromPPN
		,CONVERT(VARCHAR(20),CAST(Balance  AS NUMERIC(16,2))) AS Balance
	FROM 
	#Tmp_PaymentTable
	ORDER BY RowNumber;


	DROP TABLE #Tmp_PaymentTable;
		
	
END
