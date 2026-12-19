/* This procedure is used to update payment status and cheque number for cash/cheque payment
Created by:      Manoj Kumar Shrestha
Created Date:   11-Nov-2016
Desc:            To Get Data From [dbo].[EventPayment]
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.EventPayment.CashChequeUpdate]
	@EventPaymentId = 28
	,@PaymentStatusId  = 1
	,@PaymentGUID = ''
	,@ChequeNumber	 = 'asdfas'
	,@ChequeAmount	 = 0
	,@RequestingUserId  = 0
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Sp.EventPayment.CashChequeUpdate]
(
	@EventPaymentId	INT = NULL
	,@PaymentStatusId INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
	,@ChequeNumber	VARCHAR(50) = ''
	,@ChequeAmount	NUMERIC(14,2) = 0
	,@RequestingUserId INT = 0
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PaymentMethodSystemName VARCHAR(50), @CurDate DATETIME = GETUTCDATE(),@EventMetaId BIGINT
	,@EventFee NUMERIC(12,2);
	
	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@EventPaymentId,0) = 0
	BEGIN
		SELECT @EventPaymentId = EventPaymentId 
		FROM
			[dbo].[EventPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@EventPaymentId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Data not found'
		RETURN; 
	END;
	
	SELECT @PaymentMethodSystemName = PaymentMethodSystemName, @EventMetaId = EventMetaId
	FROM 
		[dbo].[EventPayment] WITH (NOLOCK)
	WHERE 
		EventPaymentId = @EventPaymentId;
	
	IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] WITH (NOLOCK)
				WHERE EventPaymentId = @EventPaymentId
				AND PaymentMethodSystemName = 'Cashcheck')
				
	BEGIN
		SELECT @EventFee = FeeAmount
		FROM	
			EventMeta
		WHERE 
			EventMetaId = @EventMetaId;
			
		IF @ChequeAmount > @EventFee
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Check amount is greater than Eventfee'
			RETURN;
		END;
		
		UPDATE 
			[dbo].[EventPayment]
		SET 
			PaymentStatusId = @PaymentStatusId
			,ChequeNumber = @ChequeNumber
			,CheckoutPrice = @ChequeAmount
			,PaidDate = @CurDate
		WHERE
			EventPaymentId = @EventPaymentId
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Data updated sucessfully'
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Payment method is not in Cash/check'
		RETURN; 
	END;
			
END;