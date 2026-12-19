/* check if PPN has enough payable amount to Organization. so that organization can do refund for the EventPayment
Created by:      Manoj Kumar Shrestha
Created Date:   05-Sep-2017
Desc:            To Get Data From [dbo].[EventPayment], EventPaymentRefund
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.EventPaymentRefund.Check]
	@EventPaymentId = 28
	--,@PaymentGUID = null
	,@RefundedAmount  = 0
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Sp.EventPaymentRefund.Check]
(
	@EventPaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
	,@RefundedAmount NUMERIC(14,2) = 0
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId INT, @ActualAmount NUMERIC(12,2), @PaymentMethodSystemName VARCHAR(20), @IsSettled BIT ;
	
	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@EventPaymentId,0) = 0
	BEGIN
		SELECT @EventPaymentId = EventPaymentId, @PaymentMethodSystemName = PaymentMethodSystemName, @IsSettled = IsSettled
		FROM
			[dbo].[EventPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@EventPaymentId,0) = 0
		RETURN;
		
	
	SELECT @OrganizationId = EM.OwnerOrganizationId 
	FROM
		EventPayment EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EM.EventMetaId = EP.EventMetaId
	WHERE
		EP.EventPaymentId = @EventPaymentId;
		
	IF  @IsSettled = 1 
	BEGIN
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
		RETURN;
	END;
		
	--====	
	IF @PaymentMethodSystemName = 'creditcard' 
	BEGIN
	
		-- calculating amount from EventPayments (PAYABLE AMOUNT BY PPN TO Organization)
		SET @ActualAmount = (SELECT  SUM((CASE WHEN EP.PaymentMethodSystemName = 'creditcard' 
						THEN (ISNULL(EP.CheckoutPrice,0) - ISNULL(EP.TransactionFee,0)  -
						ISNULL(EP.CreditCardFee,0) + ISNULL(EP.OrgCommission,0) - ISNULL(EP.RefundedAmount,0.00)) 
						ELSE  (ISNULL(EP.OrgCommission,0) - ISNULL(EP.TransactionFee,0)) END))
						FROM 
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventMeta] EM WITH (NOLOCK)
							ON EM.EventMetaId = EP.EventMetaId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON  EP.PaymentStatusId=PS.PaymentStatusId
						WHERE
							EM.OwnerOrganizationId = @OrganizationId
							AND PS.LookupName IN ('paid','partiallyrefunded')
							AND ISNULL(EP.IsSettled,0) <> 1);
							
							
		IF @ActualAmount >= @RefundedAmount
		BEGIN
			SET @MsgType = 'OK'
			SET @MsgText = 'OK'
		END;
		ELSE
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'You do not have sufficient amount to refund'
		END;
	END;
	ELSE 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You can''t refund amount for cash/check payment'
	END;
	
	
	
END;


