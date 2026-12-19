
/*
Created by: Manoj Kumar Shrestha
Created on: 10-Feb-2017
DESC: UPDATE DATA TO TABLE [dbo].[EventPayment] 
TEST: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[CashPaymentCancel]
@EventPaymentId = 123
,@EventMetaId = null
,@RequestingUserId = 0
,@MsgType			=	@MsgType OUTPUT
,@MsgText			=	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/


/*
Updated By: 
Change Log Date: 
Desc: 
*/


ALTER PROCEDURE [dbo].[CashPaymentCancel]
(
	@EventPaymentId 	INT = 0
	,@PaymentGUID	VARCHAR(50) = NULL
	,@EventMetaId		BIGINT = null  -- to know cancelled event incase of multiple payment
	,@RequestingUserId	INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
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
	
	-- CHECK EVENT PAYMENT IS CASH/CHEQUE OR NOT
	IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] WITH (NOLOCK) 
				WHERE EventPaymentId = @EventPaymentId
				AND PaymentMethodSystemName = 'CashCheck')
	BEGIN
	
		UPDATE
			[dbo].[EventPayment] 
		SET
			PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'cancel')
		WHERE
			EventPaymentId = @EventPaymentId;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Not a case of cash payment'
	END;
		

END;