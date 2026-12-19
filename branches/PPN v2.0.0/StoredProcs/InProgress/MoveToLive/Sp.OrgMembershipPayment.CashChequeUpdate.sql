/* This procedure is used to update payment status and cheque number for cash/cheque payment
Created by:      Manoj Kumar Shrestha
Created Date:   08-Aug-2018
Desc:            To Get Data From [dbo].[OrgMembershipPayment]
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.OrgMembershipPayment.CashChequeUpdate]
	@OrgMembershipPaymentId = 28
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

ALTER Procedure [dbo].[Sp.OrgMembershipPayment.CashChequeUpdate]
(
	@OrgMembershipPaymentId	INT = NULL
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
	
	DECLARE @PaymentMethodSystemName VARCHAR(50), @CurDate DATETIME = GETUTCDATE(),@OrgMembershipBillId INT
		,@BillDueAmount	NUMERIC(12,2),@PrevPaidAmount NUMERIC(12,2);
	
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
	
	SELECT @PaymentMethodSystemName = PaymentMethodSystemName 
		,@OrgMembershipBillId = OrgMembershipBillId,@PrevPaidAmount = PaidAmount
	FROM 
		[dbo].[OrgMembershipPayment] WITH (NOLOCK)
	WHERE 
		OrgMembershipPaymentId = @OrgMembershipPaymentId;
		
	SELECT @BillDueAmount = BillDueAmount
	FROM
		VW_OrgMembershipBillDueAmt
	WHERE 
		OrgMembershipBillId = @OrgMembershipBillId;
		
	IF @ChequeAmount > (@PrevPaidAmount + @BillDueAmount)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Cash/check amount is greater than the bill due amount'
		RETURN; 
	END;
	
	IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipPayment] WITH (NOLOCK)
				WHERE OrgMembershipPaymentId = @OrgMembershipPaymentId
				AND PaymentMethodSystemName = 'Cashcheck')
				
	BEGIN
		UPDATE 
			[dbo].[OrgMembershipPayment]
		SET 
			PaymentStatusId = @PaymentStatusId
			,CheckNumber = @ChequeNumber
			,PaidAmount = @ChequeAmount
			,PaidDate = @CurDate
		WHERE
			OrgMembershipPaymentId = @OrgMembershipPaymentId
		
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