
/* This procedure is used to get current due bill of Organization/User in list
Created by:      Manoj Kumar Shrestha
Created Date:    02-Sep-2016
Desc:            delete data from [dbo].[BillPayment] , PPNBill, AdvancePayment, BillPaymentDtl
Test: 

EXEC [dbo].[Lc.BillPayment.Delete]
	@BillPaymentId = 2
	,@RequestingUserId = NULL


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.BillPayment.Delete]
(
	@BillPaymentId INT = 0
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME  = GETUTCDATE();
	
	
	BEGIN TRANSACTION DataDelete;
	
	BEGIN TRY
		-- DELETE FROM Advance if any
		DELETE  FROM [dbo].[AdvancePayment] WHERE BillPaymentId = @BillPaymentId;
		
		-- update the bill for which payment is done
		UPDATE
			PB
		SET
			PB.RemainingAmount = PB.RemainingAmount + BPD.PaidAmount
			,PB.BillState = (CASE WHEN (PB.TotalAmount + PB.VatAmount) = BPD.PaidAmount THEN 'NEW' ELSE 'PARTIAL' END)
		FROM 
			[dbo].[PPNBill] PB WITH (NOLOCK)
		INNER JOIN
			[dbo].[BillPaymentDtl] BPD WITH (NOLOCK)
			ON PB.PPNBillId = BPD.PPNBillId
		WHERE
			BPD.BillPaymentId = @BillPaymentId;
			
		--==== Org License Activation cancel ====
		UPDATE 
			OD
		SET
			OD.IsActive = 0
		FROM
			[dbo].[OrgLicenseDtl] OD WITH (NOLOCK)
		INNER JOIN
			[dbo].[PPNBill] PB WITH (NOLOCK)
			ON OD.OrgLicenseDtlId = PB.LicenseDtlId
		INNER JOIN
			[dbo].[BillPaymentDtl] BPD WITH (NOLOCK)
			ON PB.PPNBillId = BPD.PPNBillId
		WHERE
			BPD.BillPaymentId = @BillPaymentId
			AND PB.BillType = 'ORGLICENSE';
		
		--=== Player License Activation cancel ====
		UPDATE 
			PD
		SET
			PD.IsActive = 0
		FROM
			[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
		INNER JOIN
			[dbo].[PPNBill] PB WITH (NOLOCK)
			ON PD.PlayerLicenseDtlId = PB.LicenseDtlId
		INNER JOIN
			[dbo].[BillPaymentDtl] BPD WITH (NOLOCK)
			ON PB.PPNBillId = BPD.PPNBillId
		WHERE
			BPD.BillPaymentId = @BillPaymentId
			AND PB.BillType = 'PLAYERLICENSE';
			
		--=== delete the payment detail
		DELETE FROM [dbo].[BillPaymentDtl] WHERE BillPaymentId = @BillPaymentId;
		
		--=== delete the payment bill =========
		DELETE FROM [dbo].[BillPayment] WHERE BillPaymentId = @BillPaymentId;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION DataDelete;
		RETURN;
	END CATCH
	
	COMMIT TRANSACTION DataDelete;
	
END;
	