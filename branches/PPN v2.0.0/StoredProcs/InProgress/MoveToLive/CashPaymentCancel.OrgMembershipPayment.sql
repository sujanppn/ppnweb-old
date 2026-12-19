/*
Created by: Manoj Kumar Shrestha
Created on: 08-Aug-2018
DESC: UPDATE DATA TO TABLE [dbo].[OrgMembershipPayment] 
TEST: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[CashPaymentCancel.OrgMembershipPayment]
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


ALTER PROCEDURE [dbo].[CashPaymentCancel.OrgMembershipPayment]
(
	@OrgMembershipPaymentId 	INT = 0
	,@PaymentGUID	VARCHAR(50) = NULL
	,@RequestingUserId	INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@OrgMembershipPaymentId,0) = 0
	BEGIN
		SELECT @OrgMembershipPaymentId = OrgMembershipPaymentId 
		FROM
			[dbo].[OrgMembershipPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@OrgMembershipPaymentId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Data not found'
		RETURN; 
	END;
	
	-- CHECK EVENT PAYMENT IS CASH/CHEQUE OR NOT
	IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipPayment] WITH (NOLOCK) 
				WHERE OrgMembershipPaymentId = @OrgMembershipPaymentId
				AND PaymentMethodSystemName = 'CashCheck')
	BEGIN
	
		UPDATE
			[dbo].[OrgMembershipPayment] 
		SET
			PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'cancel')
		WHERE
			OrgMembershipPaymentId = @OrgMembershipPaymentId;
			
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Not a case of cash payment'
	END;
		

END;