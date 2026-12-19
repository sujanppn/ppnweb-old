/* To keep the refund amount, date log
Created by:      Manoj Kumar Shrestha
Created Date:    21-Sep-2016
Desc:            To Get Data From [dbo].[EventPayment], EventPaymentRefund
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.EventPayment.RefundUpdate]
	@EventPaymentId = 28
	,@PaymentGUID = null
	,@RefundedAmount  = 0
	,@AuthorizationTransactionCode = NULL
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Sp.EventPayment.RefundUpdate]
(
	@EventPaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
	,@RefundedAmount NUMERIC(14,2) = 0
	,@AuthorizationTransactionCode NVARCHAR(MAX) = NULL
	,@RequestingUserId INT = 0
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CheckOutPrice  NUMERIC(14,2), @PrevRefundedAmount NUMERIC(14,2), @PaymentStatus VARCHAR(30)
		,@RemainingAmount NUMERIC(14,2), @CurDate DATETIME =GETUTCDATE()
	DECLARE @PrePaymentMethodSystemName VARCHAR(80), @IsSettled BIT, @PreNetPayAmt NUMERIC(12,2),@PreOrgCommission NUMERIC(12,2)
		,@PreTransactionFee NUMERIC(12,2), @PreCreditCardFeesByInvitee BIT, @PreTransactionFeesByInvitee BIT,@EventMetaId BIGINT, @PaidStatusId INT
		,@EventFee NUMERIC(12,2), @PaidBy INT;

    IF @RequestingUserId = 0 
	   SET @RequestingUserId = NULL

	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@EventPaymentId,0) = 0
	BEGIN
		SELECT @EventPaymentId = EventPaymentId 
		FROM
			[dbo].[EventPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@EventPaymentId,0) = 0
		RETURN;
		
	
	IF ISNULL(@RefundedAmount,0) > 0
	BEGIN
		SELECT @CheckOutPrice = ISNULL(EP.CheckOutPrice,0)
			, @PaymentStatus = PS.LookUpName, @IsSettled = EP.IsSettled, @EventMetaId = EP.EventMetaId
		FROM
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE
			EP.EventPaymentId = @EventPaymentId;
			
		SELECT @PrevRefundedAmount = SUM(RefundedAmount)
		FROM
			[dbo].[EventPaymentRefund] WITH (NOLOCK)
		WHERE
			EventPaymentId = @EventPaymentId;
			
		IF @PaymentStatus IN ('paid','partiallyrefunded')
		BEGIN
		
			SET @RemainingAmount = @CheckOutPrice - ISNULL(@PrevRefundedAmount,0) - ISNULL(@RefundedAmount,0);
					
			IF @RemainingAmount > 0 
			BEGIN
				UPDATE 
					[dbo].[EventPayment]
				SET
					PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK) WHERE LookUpName = 'partiallyrefunded')
				WHERE
					EventPaymentId = @EventPaymentId;			
				
			END
			ELSE
			BEGIN
				UPDATE 
					[dbo].[EventPayment]
				SET
					PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK) WHERE LookUpName = 'refunded')
				WHERE
					EventPaymentId = @EventPaymentId;
			END;
			
			INSERT INTO [dbo].[EventPaymentRefund]
			(EventPaymentId, AuthorizationTransactionCode, RefundedAmount, RefundedDate)
			VALUES
			(@EventPaymentId, @AuthorizationTransactionCode, @RefundedAmount, @CurDate)
			
			IF @IsSettled = 1 
			BEGIN
				SET @PaidStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK)
				WHERE
					LookUpName = 'paid');
			
				SELECT @PrePaymentMethodSystemName = PaymentMethodSystemName
					, @PreNetPayAmt = NetPayAmt, @PreOrgCommission = OrgCommission
					,@PreTransactionFee = TransactionFee, @PreCreditCardFeesByInvitee = CreditCardFeesByInvitee
					,@PreTransactionFeesByInvitee = TransactionFeesByInvitee
					,@EventFee = EP.EventFee, @PaidBy = ep.PaidBy
				FROM 
					[dbo].[EventPayment] ep
				WHERE
					EP.EventPaymentId = @EventPaymentId
					
				-- MARK refunded Event as Reverse
				UPDATE
					[dbo].[EventPayment] 
				SET
					IsReversed = 1
					,ReverseRemarks = 'Payment Refunded'
				WHERE
					EventPaymentId = @EventPaymentId;
				
				-- create new Event Payment Record for the Refunded amount by Organization
				INSERT INTO [dbo].[EventPayment]
				(
					[EventMetaId]
					,[EventFee]
					,[PaidDate]
					,[PaidBy]
					,[Remarks]
					,[PaymentStatusId]
					,[PaymentMethodSystemName]
					,[ChequeNumber]
					,[BillingAddressId]
					,[VatNumber]
					,[VatBillNumber]
					,[VatAmount]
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
					,TransactionFee
					,CreditCardFee
					,CheckOutPrice
					,NetPayAmt
					,OrgCommission
					,CreditCardFeesByInvitee
					,TransactionFeesByInvitee
					,DiscountAmount
					,ReverseId
					,Isreversed
					,ReverseRemarks
					,CreatedBy
				)
				VALUES
				(
					@EventMetaId
					,@EventFee
					,@CurDate
					,@PaidBy
					,'payment refund'
					,@PaidStatusId
					,@PrePaymentMethodSystemName
					,''
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,NULL
					,0
					,0
					,(0 - @RefundedAmount)
					,(0 - @RefundedAmount)
					,0
					,1
					,1
					,0
					,@EventpaymentId
					,1
					,'Payment Refund. Reverse transaction generated'
					,@RequestingUserId
				);
			END;
			
			SET @MsgType = 'OK'
			SET @MsgText = 'Payment refunded sucessfully'
			RETURN; 
				
		END;
		ELSE IF @PaymentStatus = 'refunded'
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Payment already refunded'
			RETURN; 
		END;
		ELSE 
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Not required to refund'
			RETURN; 
		END;
	END;
		
END;