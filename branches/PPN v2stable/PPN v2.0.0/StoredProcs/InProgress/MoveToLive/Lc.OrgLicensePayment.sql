
/* This procedure is used to save the payment information and update the bill state OF OrgLicense
Created by:      Manoj Kumar Shrestha
Created Date:   09-Jun-2017
Desc:            Update Data to [dbo].[OrgLicensePayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @PaymentGUID VARCHAR(100)

EXEC [dbo].[Lc.OrgLicensePayment]
	@OrgLicensePaymentId = 0
	,@OrganizationId = 0
	,@OrgLicenseBillIds = ''
	,@BillTotal = 0.0
	,@PaidDate = ''
	,@PaidBy = 0
	,@Remarks = ''
	,@PaymentStatusId = 0
	,@PaymentMethodSystemName = 'cashcheck'
	,@BillingAddressId = 0
	,@VatNumber = ''
	,@VatBillNumber = ''
	,@TaxAmount = 0.0
	,@DiscountAmt = 0.0
	,@CardType = ''
	,@CardName = ''
	,@CardNumber = ''
	,@MaskedCreditCardNumber = ''
	,@CardCvv2 = ''
	,@CardExpirationMonth = ''
	,@CardExpirationYear = ''
	,@AuthorizationTransactionId = ''
	,@AuthorizationTransactionCode = ''
	,@AuthorizationTransactionResult = ''
	,@CaptureTransactionId = ''
	,@CaptureTransactionResult = ''
	,@PaymentGUID = @PaymentGUID OUTPUT
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID ,@PaymentGUID

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 12-Oct-2017
Desc: if bill is paid throw the error msg, if bill payment is pending bypass all the process and goto end of sp. If bill is new or bill payment is cancel then create new payment.
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicensePayment]
(
	@OrgLicensePaymentId INT = 0
	,@OrganizationId INT = 0
	,@OrgLicenseBillIds	VARCHAR(MAX) = ''
	,@BillTotal NUMERIC(12,2) = 0.0
	,@PaidDate DATETIME = ''
	,@PaidBy INT = 0
	,@Remarks VARCHAR(MAX) = ''
	,@PaymentStatusId INT = 0
	,@PaymentMethodSystemName VARCHAR(MAX) = ''
	,@BillingAddressId INT = 0
	,@VatNumber VARCHAR(30) = ''
	,@VatBillNumber VARCHAR(30) = ''
	,@TaxAmount MONEY = 0.0
	,@DiscountAmt MONEY = 0.0
	,@CardType NVARCHAR(MAX) = ''
	,@CardName NVARCHAR(MAX) = ''
	,@CardNumber NVARCHAR(MAX) = ''
	,@MaskedCreditCardNumber NVARCHAR(MAX) = ''
	,@CardCvv2 NVARCHAR(MAX) = ''
	,@CardExpirationMonth NVARCHAR(MAX) = ''
	,@CardExpirationYear NVARCHAR(MAX) = ''
	,@AuthorizationTransactionId NVARCHAR(MAX) = ''
	,@AuthorizationTransactionCode NVARCHAR(MAX) = ''
	,@AuthorizationTransactionResult NVARCHAR(MAX) = ''
	,@CaptureTransactionId NVARCHAR(MAX) = ''
	,@CaptureTransactionResult NVARCHAR(MAX) = ''
	,@PaymentGUID		UNIQUEIDENTIFIER = NULL OUTPUT
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDateTime DATETIME = GETUTCDATE(), @OrgLicenseBillId INT;
	DECLARE @TotalAmount NUMERIC(12,2);
	DECLARE @OrgLicensePaymentOUTPUT TABLE (Id INT, PaymentGuid UNIQUEIDENTIFIER);
	
	SET @ReturnPrimaryID = '';
	SET @PaymentGUID =cast(cast(0 as binary) as uniqueidentifier);
	SET @MsgType = 'ERROR'
	SET @MsgText = ''
	
	
	IF @PaymentStatusId = 0
		SET @PaymentStatusId = NULL;
	IF @BillingAddressId = 0
		SET @BillingAddressId = NULL	;


	
		
	-- Eventsids store in tabular form
	SELECT 
		items AS OrgLicenseBillId
	INTO #Tmp_OrgLicenseBill
	FROM [dbo].[SplitBy](@OrgLicenseBillIds,',');
	
	--========== VALIDATION CHECK ===========
	-- CHECK ALL BILLS ARE OF SAME ORGANIZATION
	IF (SELECT COUNT(DISTINCT OL.OrganizationId) FROM OrgLicenseBill OLB WITH (NOLOCK)
		INNER JOIN
			#Tmp_OrgLicenseBill T
			ON T.OrgLicenseBillId = OLB.OrgLicenseBillId
		INNER JOIN OrgLicense OL WITH (NOLOCK)
		ON OL.OrgLicenseId = OLB.OrgLicenseId) > 1
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'All bills are not of same organization'
		RETURN;
	END;
	
	-- CHECK ALL BILLS ARE ALREADY PAID OR NOT
	SELECT @TotalAmount = SUM(OLB.TotalAmount) FROM OrgLicenseBill OLB WITH (NOLOCK)
		INNER JOIN
			#Tmp_OrgLicenseBill T
			ON T.OrgLicenseBillId = OLB.OrgLicenseBillId;
	
	IF @TotalAmount <> @BillTotal
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Amount entered is not matched with actual bills amount'
		RETURN;
	END;
	
	IF ISNULL(@OrgLicensePaymentId,0) = 0 
	AND EXISTS(SELECT 1 FROM OrgLicenseBill OLB WITH (NOLOCK)
			INNER JOIN
				#Tmp_OrgLicenseBill T
				ON T.OrgLicenseBillId = OLB.OrgLicenseBillId
			INNER JOIN 
				OrgLicensePaymentDtl OLPD WITH (NOLOCK)
				ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
			INNER JOIN
				OrgLicensePayment OLP WITH (NOLOCK)
				ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
			INNER JOIN
				PaymentStatus PS
				ON PS.PaymentStatusId = OLP.PaymentStatusId
			WHERE
				PS.LookUpName = 'pending'
				)
	BEGIN
		SELECT @OrgLicensePaymentId = OLP.OrgLicensePaymentId, @PaymentGUID = OLP.PaymentGuid
		FROM OrgLicenseBill OLB WITH (NOLOCK)
			INNER JOIN
				#Tmp_OrgLicenseBill T
				ON T.OrgLicenseBillId = OLB.OrgLicenseBillId
			INNER JOIN 
				OrgLicensePaymentDtl OLPD WITH (NOLOCK)
				ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
			INNER JOIN
				OrgLicensePayment OLP WITH (NOLOCK)
				ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
			INNER JOIN
				PaymentStatus PS
				ON PS.PaymentStatusId = OLP.PaymentStatusId
			WHERE
				PS.LookUpName = 'pending'		
				
		GOTO Return_stmt		
	END;
		
		
	BEGIN TRANSACTION SaveData;
	
	-- IF paymentId is not given insert new data in billpayment table
	IF ISNULL(@OrgLicensePaymentId,0) = 0
	BEGIN
	
		
		IF ISNULL(@OrganizationId,0) = 0 
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'OrganizationId should not  be null'
			ROLLBACK TRANSACTION SaveData;
			RETURN;
		END;
		
		
		-- CHECK ALL BILLS ARE ALREADY PAID OR NOT
		IF EXISTS(SELECT 1 FROM OrgLicenseBill OLB WITH (NOLOCK)
			INNER JOIN
				#Tmp_OrgLicenseBill T
				ON T.OrgLicenseBillId = OLB.OrgLicenseBillId
			INNER JOIN 
				OrgLicensePaymentDtl OLPD WITH (NOLOCK)
				ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
			INNER JOIN
				OrgLicensePayment OLP WITH (NOLOCK)
				ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
			INNER JOIN
				PaymentStatus PS
				ON PS.PaymentStatusId = OLP.PaymentStatusId
			WHERE
				PS.LookUpName = 'paid'
				)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Some bills are already paid'
			ROLLBACK TRANSACTION SaveData;
			RETURN;
		END;
		
		
		BEGIN TRY	
			/*SELECT @PrevPaymentStatusId = PaymentStatusId
			FROM 
				[dbo].[BillPayment]
			WHERE
				BillPaymentId = @BillPaymentId;*/
					
			INSERT INTO [dbo].[OrgLicensePayment]
			(
				[OrganizationId]
				,[BillTotal]
				,[PaymentStatusId]
				,[PaymentMethodSystemName]
				,[BillingAddressId]
				,[VatNumber]
				,[VatBillNumber]
				,[TaxAmount]
				,[DiscountAmt]
				,[CardType]
				,[CardName]
				,[CardNumber]
				,[MaskedCreditCardNumber]
				,[CardCvv2]
				,[CardExpirationMonth]
				,[CardExpirationYear]
				,[AuthorizationTransactionId]
				,[AuthorizationTransactionCode]
				,[AuthorizationTransactionResult]
				,[CaptureTransactionId]
				,[CaptureTransactionResult]
				,[PaidDate]
				,[PaidBy]
				,[Remarks]	
			)
			OUTPUT inserted.OrgLicensePaymentId, inserted.PaymentGUID INTO @OrgLicensePaymentOUTPUT
			VALUES
			(
				@OrganizationId
				,@BillTotal
				,@PaymentStatusId
				,@PaymentMethodSystemName
				,@BillingAddressId
				,@VatNumber
				,@VatBillNumber
				,@TaxAmount
				,@DiscountAmt
				,@CardType
				,@CardName
				,@CardNumber
				,@MaskedCreditCardNumber
				,@CardCvv2
				,@CardExpirationMonth
				,@CardExpirationYear
				,@AuthorizationTransactionId
				,@AuthorizationTransactionCode
				,@AuthorizationTransactionResult
				,@CaptureTransactionId
				,@CaptureTransactionResult
				,@PaidDate
				,@PaidBy
				,@Remarks
			);
			SELECT @OrgLicensePaymentId= Id, @PaymentGUID = PaymentGuid FROM @OrgLicensePaymentOUTPUT;
			
			-- Detail of payment (billid and amount)
			INSERT INTO OrgLicensePaymentDtl
			(OrgLicensePaymentId, OrgLicenseBillId, BillAmount)
			SELECT @OrgLicensePaymentId, T.OrgLicenseBillId, OL.TotalAmount
			FROM
				#Tmp_OrgLicenseBill T
			INNER JOIN
				OrgLicenseBill OL
				ON OL.OrgLicenseBillId = T.OrgLicenseBillId;
		
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving payment information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.OrgLicensePayment',
			'Data Insert error in OrgLicensePayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH
	END;
	ELSE
	BEGIN

		BEGIN TRY
		UPDATE 
			[dbo].[OrgLicensePayment]
		SET
			PaymentStatusId = @PaymentStatusId
			,PaymentMethodSystemName = @PaymentMethodSystemName
			,BillingAddressId = @BillingAddressId
			,VatNumber = @VatNumber
			,VatBillNumber = @VatBillNumber
			,TaxAmount = @TaxAmount
			,DiscountAmt = @DiscountAmt
			,CardType = @CardType
			,CardName = @CardName
			,CardNumber = @CardNumber
			,MaskedCreditCardNumber = @MaskedCreditCardNumber
			,CardCvv2 = @CardCvv2
			,CardExpirationMonth = @CardExpirationMonth
			,CardExpirationYear = @CardExpirationYear
			,AuthorizationTransactionId = @AuthorizationTransactionId
			,AuthorizationTransactionCode = @AuthorizationTransactionCode
			,AuthorizationTransactionResult = @AuthorizationTransactionResult
			,CaptureTransactionId = @CaptureTransactionId
			,CaptureTransactionResult = @CaptureTransactionResult
		WHERE
			OrgLicensePaymentId = @OrgLicensePaymentId;

		SELECT @PaymentGUID = PaymentGUID FROM [dbo].[OrgLicensePayment]
		WHERE
			OrgLicensePaymentId = @OrgLicensePaymentId;
			
			
		-- BILL IS NOT REGULAR BILL AND PAYMENT IS SUCCESS (ie paid)
		IF EXISTS (SELECT 1 FROM PaymentStatus 
					WHERE PaymentStatusId = @PaymentStatusId 
						AND LookupName = 'paid')
			AND EXISTS (SELECT 1
							FROM
								OrgLicensePaymentDtl OLPD
							INNER JOIN
								OrgLicenseBill OLB
								ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
							WHERE
								OLPD.OrgLicensePaymentId = @OrgLicensePaymentId
								AND ISNULL(OLB.IsRegularBill,0) = 0)
		BEGIN
			--GET OrgLicenseBillId
			SELECT @OrgLicenseBillId= OLPD.OrgLicenseBillId
			FROM
				OrgLicensePaymentDtl OLPD
			WHERE
				OLPD.OrgLicensePaymentId = @OrgLicensePaymentId
		
			EXEC [dbo].[sp.OrgLicenseUpdateOnPaymentFailure]
			@OrgLicenseBillId		= @OrgLicenseBillId
			,@OrgLicensePaymentId = @OrgLicensePaymentId
			,@IsPaymentsuccess = 1
			,@MsgType	=	@MsgType OUTPUT
			,@MsgText	=	@MsgText OUTPUT	
		END;

		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving card information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.OrgLicensePayment',
			'Data update error in OrgLicensePayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
	END;

	COMMIT TRANSACTION SaveData;
	Return_stmt:
	SET @ReturnPrimaryID = CAST(@OrgLicensePaymentId AS VARCHAR(20));
	SET @MsgType='OK'
	SET @MsgText='Data added successfully.'
			
END;
