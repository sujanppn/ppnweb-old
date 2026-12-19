
/* TO SAVE Membership Bill Payment (consideration of Partial payment)
Created by:      Manoj Kumar Shrestha
Created Date:    08-Mar-2019
Desc:            Update Data to [dbo].[OrgMembershipPayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgMembershipPayment.update_Partial]
@OrgMembershipPaymentId = 0
,@OrgMembershipBillId = 0
,@PaidAmount = 0.0
,@PaidDate = ''
,@PaidBy = 0
,@Remarks = ''
,@BaseAmount = 100
,@PaymentStatusId = 1
,@PaymentMethodSystemName = ''
,@BillingAddressId = 0
,@VatNumber = ''
,@VatBillNumber = ''
,@VatAmount = 0.0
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
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@PaymentGUID = @PaymentGUID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 	
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipPayment.update_Partial]
(
	@OrgMembershipPaymentId INT = 0
	,@OrgMembershipBillId	INT = 0
	,@PaidDate DATETIME = ''
	,@PaidBy	INT = 0
	,@Remarks VARCHAR(500) = ''
	--,@TransactionFee	NUMERIC(12,2) = 0
	--,@CreditCardFee		NUMERIC(12,2) = 0
	--,@BillAmount 	NUMERIC(12,2) = 0
	,@BaseAmount 	NUMERIC(12,2) = 0
	,@PaidAmount 	NUMERIC(12,2) = 0
	,@PaymentStatusId INT = 0
	,@PaymentMethodSystemName VARCHAR(MAX) = ''
	,@BillingAddressId INT = 0
	,@VatNumber VARCHAR(30) = ''
	,@VatBillNumber VARCHAR(30) = ''
	,@VatAmount NUMERIC(12,2) = 0.0
	,@CheckNumber VARCHAR(50) = ''
	--,@DiscountAmt NUMERIC(12,2) = 0.0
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
	,@RequestingUserId 	INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@PaymentGUID VARCHAR(500) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrgMembershipPaymentIdOUTPUT TABLE (Id INT, PaymentGUID VARCHAR(500));
	DECLARE @PaidStatusId INT,@PreOrgMembershipPaymentId INT, @PrePaymentMethodSystemName VARCHAR(50), @IsSettled BIT;
	DECLARE @BillAmount NUMERIC(12,2),@OrganizationId INT, @CreditCardPercent NUMERIC(5,2) = 3.5, @OrgCommission NUMERIC(12,2); 
	DECLARE @TransactionFee NUMERIC(12,2),@CreditCardFee NUMERIC(12,2),@NetPayAmt NUMERIC(12,2), @PreTransactionFee NUMERIC(12,2), @PreNetPayAmt NUMERIC(12,2)
		,@PreOrgCommission NUMERIC(12,2),@TCandCCPaidByPlayer BIT, @PrevBaseAmtPaid NUMERIC(12,2)
		,@RefundedBaseAmt NUMERIC(12,2);
	
	SET @ReturnPrimaryID = ''
	SET @PaymentGUID = ''
			
	
	SET @PaidStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK)
							WHERE
								LookUpName = 'paid')
	
	BEGIN TRANSACTION SaveData;
	
	-- IF PAYMENT ID IS NOT GIVEN 
	IF ISNULL(@OrgMembershipPaymentId,0) = 0
	BEGIN
		
		-- get the bill amount
		SELECT @BillAmount = OMB.TotalAmt, @OrganizationId = OMR.OrganizationId
		, @TCandCCPaidByPlayer = OMR.TCandCCPaidByPlayer
		FROM
			OrgMembershipBill OMB WITH (NOLOCK)
		INNER JOIN
			OrgMembershipRegistration OMR WITH (NOLOCK)
			ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
		WHERE
			OMB.OrgMembershipBillId = @OrgMembershipBillId;
			
		-- coach entered the Payment detail then mark payment as 'paid'
		IF EXISTS (SELECT 1 FROM dbo.OrganizationCoach 
					WHERE 
						OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId
						AND DeletedDate IS NULL)
			AND @PaymentMethodSystemName = 'CashCheck'
		BEGIN
			SET @PaymentStatusId = @PaidStatusId;
		END;
			
		-- Transaction fee and CreditcardFee are calculated assuming both fee will pay by organization	
		IF 	@BaseAmount = 0 
		BEGIN
			SET @TransactionFee = 0;
			SET @CreditCardFee = 0 ;
			SET @PaidAmount = 0;
		END;
		ELSE
		BEGIN
			SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@BaseAmount);
			SET @CreditCardFee = ((@BaseAmount + @TransactionFee) * @CreditCardPercent/100) + 0.30 ;
		END;
		
		IF @PaymentMethodSystemName = 'creditcard'
		BEGIN
			
			SET @OrgCommission = [dbo].[fn.OrgComission.Get] (@BaseAmount, @OrganizationId);
			SET @CheckNumber = '';
			
			IF @TCandCCPaidByPlayer = 1 
			BEGIN
				-- PPN pays back to the Organization
				SET @NetPayAmt = @PaidAmount ;
			END;
			ELSE
			BEGIN
				-- PPN pays back to the Organization
				SET @NetPayAmt = @PaidAmount - @TransactionFee - @CreditCardFee;
			END;
			
		END;
		ELSE
		BEGIN
			SET @CreditCardFee = 0;			
			SET @PaidAmount = @PaidAmount;
			SET @TransactionFee = 0;
			
			SET @OrgCommission = 0;			
			SET @NetPayAmt = 0 ;
		END;
		
		-- total paid amount (base amount) should not be greater then bill amount
		SELECT @PrevBaseAmtPaid = SUM(PaidBaseAmt) , @RefundedBaseAmt = SUM(RefundedBaseAmt)
		FROM 
			VW_OrgMembershipBaseAmountRefund WITH (NOLOCK)
		WHERE 
			OrgMembershipBillId = @OrgMembershipBillId;
		
		
		
		-- Payment Amount should not be greater than bill Amount
		IF (@PrevBaseAmtPaid + @BaseAmount - @RefundedBaseAmt) > @BillAmount
		BEGIN
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Please check the due amount of bill. Amount paid is greater than bill amount.'
			ROLLBACK TRANSACTION;
			RETURN;
		END;
		
		BEGIN TRY
			INSERT INTO [dbo].[OrgMembershipPayment]
			(
				OrgMembershipBillId
				,[PaidDate]
				,TransactionFee
				,CreditCardFee
				,OrgCommission
				,BillAmount
				,[PaidBy]
				,PaidAmount
				,[Remarks]
				,[PaymentStatusId]
				,[PaymentMethodSystemName]
				,[BillingAddressId]
				,[VatNumber]
				,[VatBillNumber]
				,[VatAmount]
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
				,NetPayAmt
				,CheckNumber
			)
			OUTPUT inserted.OrgMembershipPaymentId, inserted.PaymentGUID INTO @OrgMembershipPaymentIdOUTPUT
			VALUES
			(
				@OrgMembershipBillId	
				,@PaidDate
				,@TransactionFee
				,@CreditCardFee
				,@OrgCommission
				,@BaseAmount
				,@PaidBy
				,@PaidAmount
				,@Remarks
				,@PaymentStatusId
				,@PaymentMethodSystemName
				,@BillingAddressId
				,@VatNumber
				,@VatBillNumber
				,@VatAmount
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
				,@NetPayAmt
				,(CASE WHEN @PaymentMethodSystemName = 'cashcheck' THEN @CheckNumber ELSE '' END)
			);
			
			SELECT @ReturnPrimaryID = Id, @PaymentGUID = PaymentGUID FROM @OrgMembershipPaymentIdOUTPUT
			
			
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving OrgMembership payment information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgMembershipPayment.update',
			'Data Insert error in OrgMembership payment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH
		
	END;
	ELSE
	BEGIN
		
		BEGIN TRY
		UPDATE [dbo].[OrgMembershipPayment]
		SET
			PaidDate = @PaidDate
			,PaidAmount = @PaidAmount
			--,TransactionFee = @TransactionFee
			--,CreditCardFee = @CreditCardFee
			--,BillAmount = @BillAmount
			,Remarks = @Remarks
			,PaymentStatusId = @PaymentStatusId
			,PaymentMethodSystemName = @PaymentMethodSystemName
			,BillingAddressId = @BillingAddressId
			,VatNumber = @VatNumber
			,VatBillNumber = @VatBillNumber
			,VatAmount = @VatAmount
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
			, CaptureTransactionResult= @CaptureTransactionResult
			,NetPayAmt = @NetPayAmt
			,CheckNumber = @CheckNumber
		WHERE 
			OrgMembershipPaymentId = @OrgMembershipPaymentId;
			
		SELECT @ReturnPrimaryID = OrgMembershipPaymentId, @PaymentGUID = PaymentGUID 
		FROM 
			[dbo].[OrgMembershipPayment] WITH (NOLOCK)
		WHERE
			OrgMembershipPaymentId = @OrgMembershipPaymentId;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving membership payment information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgMembershipPayment.update',
			'Data update error in OrgMembershipPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
	END;
	COMMIT TRANSACTION SaveData;
	SET @MsgType = 'OK'
	SET @MsgText = 'Data added successfully'
	
END;