
/* To track refund amount log of Org License
Created by:      Manoj Kumar Shrestha
Created Date:    16-Feb-2018
Desc:            To Get Data From [dbo].[OrgLicensepaymentDtl], OrgLicenseBill
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.OrgLicense.Refund]
	@OrgLicenseBillId = 28
	,@RefundedAmount  = 0
	,@RefundRemarks = 'check'
	,@RequestingUserId = 3
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Sp.OrgLicense.Refund]
(
	@OrgLicenseBillId	INT 
	,@RefundedAmount NUMERIC(14,2) = 0
	,@RefundRemarks  VARCHAR(500) = ''
	,@RequestingUserId INT = 0
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE(), @BillAmount Numeric(12,2);
	--
    IF @RequestingUserId = 0 
	   SET @RequestingUserId = NULL
	   
	-- check bill is paid or not to Refund money
	IF NOT EXISTS (SELECT 1 FROM dbo.OrgLicensePaymentdtl OLPD
				INNER JOIN 
					dbo.OrgLicensePayment OLP
					ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
				INNER JOIN
					dbo.PaymentStatus PS
					ON PS.PaymentStatusId = OLP.PaymentStatusId
				WHERE
					OLPD.OrgLicenseBillId = @OrgLicenseBillId
					AND PS.LookUpName = 'paid'
					AND OLPD.RefundedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Payment for bill may be not paid or already refunded'
		RETURN; 		
	END;
	
	SELECT @BillAmount = TotalAmount
	FROM 
		dbo.OrgLicenseBill
	WHERE
		OrgLicenseBillId = @OrgLicenseBillId;
		
	IF @BillAmount < ISNULL(@RefundedAmount,0)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Refund amount is greater than bill amount.'
		RETURN; 
	END;

	-- Log the Refund Money
	IF ISNULL(@RefundedAmount,0) > 0
	BEGIN
		
		UPDATE 
			OLPD
		SET
			OLPD.RefundedAmount = @RefundedAmount
			,OLPD.RefundRemarks = @RefundRemarks
			,OLPD.RefundedBy = @RequestingUserId
			,OLPD.RefundedDate = @CurDate
		FROM 
			dbo.OrgLicensePaymentdtl OLPD
		INNER JOIN
			dbo.OrgLicensePayment OLP
			ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
		INNER JOIN
			dbo.PaymentStatus PS
			ON PS.PaymentStatusId = OLP.PaymentStatusId
		WHERE
			OLPD.OrgLicenseBillId = @OrgLicenseBillId
			AND PS.LookUpName = 'paid'
			AND OLPD.RefundedDate IS NULL;
			
		UPDATE 
			OLP
		SET
			OLP.PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'refunded')
		FROM 
			dbo.OrgLicensePaymentdtl OLPD
		INNER JOIN
			dbo.OrgLicensePayment OLP
			ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
		INNER JOIN
			dbo.PaymentStatus PS
			ON PS.PaymentStatusId = OLP.PaymentStatusId
		WHERE
			OLPD.OrgLicenseBillId = @OrgLicenseBillId
			AND PS.LookUpName = 'paid';
			
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
			
	END;
		
END;