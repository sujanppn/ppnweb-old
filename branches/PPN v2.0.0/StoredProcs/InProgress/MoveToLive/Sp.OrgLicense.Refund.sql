/* To track refund amount log of Org License
Created by:      Manoj Kumar Shrestha
Created Date:    16-Feb-2018
Desc:            To Get Data From [dbo].[OrgLicensepaymentDtl], OrgLicenseBill
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.OrgLicense.Refund]
	@OrgLicensePaymentId = 28
	,@PaymentGUID = ''
	,@RefundedAmount  = 0
	,@RefundRemarks = 'check'
	,@RequestingUserId = 3
	,@AuthorizationTransactionCode = ''
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 16-Apr-2019
Desc: Refund is done base on payment not based on license bill and refund is allowed only one time for the payment
*/

ALTER Procedure [dbo].[Sp.OrgLicense.Refund]
(
	@OrgLicensePaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
	,@RefundedAmount NUMERIC(14,2) = 0
	,@RefundRemarks  VARCHAR(500) = ''
	,@RequestingUserId INT = 0
	,@AuthorizationTransactionCode NVARCHAR(MAX) = NULL
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE(), @PaidAmount Numeric(12,2);
	--
    IF @RequestingUserId = 0 
	   SET @RequestingUserId = NULL
	   
	   
	IF ISNULL(@PaymentGUID,'') <> '' AND  ISNULL(@OrgLicensePaymentId,0) = 0
	BEGIN
		SELECT @OrgLicensePaymentId = OrgLicensePaymentId
		FROM
			OrgLicensePayment
		WHERE	
			PaymentGUID = @PaymentGUID;
	END;
	
	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@OrgLicensePaymentId,0) = 0
		RETURN;
	   
	   
	
	SELECT @PaidAmount = BillTotal
	FROM 
		dbo.OrgLicensePayment
	WHERE
		OrgLicensePaymentId = @OrgLicensePaymentId;
		
	IF @PaidAmount < ISNULL(@RefundedAmount,0)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Refund amount is greater than paid amount.'
		RETURN; 
	END;
	
	IF EXISTS (SELECT 1 FROM OrgLicensePayment OP
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = OP.PaymentStatusId
				WHERE
					OP.OrgLicensePaymentId = @OrgLicensePaymentId
					AND PS.LookUpName IN ('refunded','partiallyrefunded'))
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'This payment is already refunded.'
		RETURN;
	END;

	-- Log the Refund Money
	IF ISNULL(@RefundedAmount,0) > 0
		AND EXISTS (SELECT 1 FROM OrgLicensePayment OP
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = OP.PaymentStatusId
				WHERE
					OP.OrgLicensePaymentId = @OrgLicensePaymentId
					AND PS.LookUpName = 'paid')
	BEGIN
	
		IF @PaidAmount > @RefundedAmount 
		BEGIN
			UPDATE 
				[dbo].[OrgLicensePayment]
			SET
				PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK) WHERE LookUpName = 'partiallyrefunded')
			WHERE
				OrgLicensePaymentId = @OrgLicensePaymentId;			
			
		END
		ELSE
		BEGIN
			UPDATE 
				[dbo].[OrgLicensePayment]
			SET
				PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK) WHERE LookUpName = 'refunded')
			WHERE
				OrgLicensePaymentId = @OrgLicensePaymentId;
		END;
		
		INSERT INTO [dbo].[OrgLicensePaymentRefund]
		(OrgLicensePaymentId, AuthorizationTransactionCode, RefundedAmount, RefundedDate,Remarks)
		VALUES
		(@OrgLicensePaymentId, @AuthorizationTransactionCode, @RefundedAmount, @CurDate,@RefundRemarks)
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Payment refunded sucessfully'
		RETURN; 
		
		
			
	END;
		
END;