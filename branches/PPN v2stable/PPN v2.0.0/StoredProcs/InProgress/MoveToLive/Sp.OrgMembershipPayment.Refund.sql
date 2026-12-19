


/* To keep the OrgMembership Payment refunded amount, date log
Created by:      Manoj Kumar Shrestha
Created Date:    27-Apr-2017
Desc:            To Get Data From [dbo].[OrgMembershipPayment], OrgMembershipPaymentRefund
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[Sp.OrgMembershipPayment.Refund]
	@OrgMembershipPaymentId = 28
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

ALTER Procedure [dbo].[Sp.OrgMembershipPayment.Refund]
(
	@OrgMembershipPaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
	,@RefundedAmount NUMERIC(14,2) = 0
	,@AuthorizationTransactionCode NVARCHAR(MAX) = NULL
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PaidAmount  NUMERIC(14,2), @PrevRefundedAmount NUMERIC(14,2), @PaymentStatus VARCHAR(30)
		,@RemainingAmount NUMERIC(14,2), @CurDate DATETIME =GETUTCDATE()

	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@OrgMembershipPaymentId,0) = 0
	BEGIN
		SELECT @OrgMembershipPaymentId = OrgMembershipPaymentId 
		FROM
			[dbo].[OrgMembershipPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@OrgMembershipPaymentId,0) = 0
		RETURN;
		
	
	IF ISNULL(@RefundedAmount,0) > 0
	BEGIN
		SELECT @PaidAmount = ISNULL(OMP.PaidAmount,0)
			, @PaymentStatus = PS.LookUpName
		FROM
			[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
		INNER JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON OMP.PaymentStatusId = PS.PaymentStatusId
		WHERE
			OMP.OrgMembershipPaymentId = @OrgMembershipPaymentId;
			
		SELECT @PrevRefundedAmount = SUM(RefundedAmount)
		FROM
			[dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK)
		WHERE
			OrgMembershipPaymentId = @OrgMembershipPaymentId;
			
		IF @PaymentStatus IN ('paid','partiallyrefunded')
		BEGIN
		
			SET @RemainingAmount = @PaidAmount - ISNULL(@PrevRefundedAmount,0) - ISNULL(@RefundedAmount,0);
					
			IF @RemainingAmount > 0 
			BEGIN
				UPDATE 
					[dbo].[OrgMembershipPayment]
				SET
					PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK) WHERE LookUpName = 'partiallyrefunded')
				WHERE
					OrgMembershipPaymentId = @OrgMembershipPaymentId;			
				
			END
			ELSE
			BEGIN
				UPDATE 
					[dbo].[OrgMembershipPayment]
				SET
					PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK) WHERE LookUpName = 'refunded')
				WHERE
					OrgMembershipPaymentId = @OrgMembershipPaymentId;
			END;
			
			INSERT INTO [dbo].[OrgMembershipPaymentRefund]
			(OrgMembershipPaymentId, AuthorizationTransactionCode, RefundedAmount, RefundedDate)
			VALUES
			(@OrgMembershipPaymentId, @AuthorizationTransactionCode, @RefundedAmount, @CurDate)
			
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
			SET @MsgText = 'No requried to refund'
			RETURN; 
		END;
	END;
		
END;