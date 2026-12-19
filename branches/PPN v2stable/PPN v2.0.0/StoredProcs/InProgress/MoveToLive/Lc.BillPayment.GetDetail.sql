
/* To get Detail of bill payment
Created by:      Manoj Kumar Shrestha
Created Date:    24-Aug-2016
Desc:            To Get Data From [dbo].[BillPaymentDtl] , PPNBill, AdvancePayment
Test: 
EXEC [dbo].[Lc.BillPayment.GetDetail]
	@BillPaymentId = 28
	,@RequestingUserId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Lc.BillPayment.GetDetail]
(
	@BillPaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
	, @RequestingUserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@BillPaymentId,0) = 0
	BEGIN
		SELECT @BillPaymentId = BillPaymentId 
		FROM
			[dbo].[BillPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@BillPaymentId,0) = 0
		RETURN;

	
	--=== payment detail ====
	SELECT 	PayFor, DetailId, BillId, PaidAmount, Remarks,BillType, BillEffectiveFromDate, BillEffectiveToDate, BillDate
	FROM
	(SELECT 'Bill Payment' AS PayFor, BP.BillPaymentDtlId AS DetailId, BP.PPNBillId As BillId
		, BP.PaidAmount AS PaidAmount,  BP.Remarks AS Remarks
		, PB.BillType
		, (CASE WHEN PB.BillType = 'PPNLICENSE' THEN 'PPNLicense' 
			WHEN PB.BillType = 'ACTIVEPLAYER' THEN 'Player Activation' END) AS BillOf
		, PB.EffectiveFromDate AS BillEffectiveFromDate
		,PB.EffectiveToDate AS BillEffectiveToDate, PB.BillDate AS BillDate
	FROM
		[dbo].[BillPaymentDtl] BP WITH (NOLOCK)
	INNER JOIN
		[dbo].[PPNBill] PB WITH (NOLOCK)
		ON BP.PPNBillId = PB.PPNBillId
	WHERE
		BP.BillPaymentId = @BillPaymentId
	UNION ALL
	SELECT 'Advance Payment' AS PayFor, AdvancePaymentId AS DetailId, NULL AS BillId
	, AdvanceAmount AS PaidAmount, NULL AS Remarks
	, NULL AS BillType, NULL AS BillOf, NULL AS BillEffectiveFromDate
	, NULL AS BillEffectiveToDate , NULL AS BillDate
	FROM
		[dbo].[AdvancePayment] WITH (NOLOCK)
	WHERE
		BillPaymentId = @BillPaymentId) a;
		
	
		
END;