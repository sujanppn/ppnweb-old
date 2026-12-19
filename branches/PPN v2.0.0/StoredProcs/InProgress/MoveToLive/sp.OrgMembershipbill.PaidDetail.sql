/* THIS PROCEDURE IS USED TO GET List of Payment detail of Membership Bill
Created by:      Manoj Kumar Shrestha
Created Date:    18-Mar-2019
Desc:            To Get Data From [dbo].[OrgMembershipBillPayment] 
Test: 
-- @GetFor = 'Unverified'  -- list the bill payment which are paid in cash and in pending state
		'Failed' -- list the bill payment which are paid in creditcard and in pending state
		'paid' -- list the bill payment with 'paid' state
EXEC [dbo].[sp.OrgMembershipbill.PaidDetail]
	@OrgMembershipBillId = 10
	,@GetFor = NULL
	,@RequestingUserId  = 1517
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.OrgMembershipbill.PaidDetail]
(
	@OrgMembershipBillId 	INT 
	,@GetFor	VARCHAR(30) = NULL
	,@RequestingUserId 		INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	IF @GetFor = 'Unverified'
	BEGIN
		SELECT 
			OMP.OrgMembershipPaymentId
			,OMP.PaymentMethodSystemName
			,OMP.PaymentStatusId
			,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' AND PS.LookUpName= 'pending' THEN 'Unverified'
				WHEN OMP.PaymentMethodSystemName = 'creditcard' AND PS.LookUpName= 'pending' THEN 'Failed'
				ELSE PS.PaymentStatusName END) AS PaymentStatusName
			,PS.LookUpName AS PaymentStatusLookUpName
			,OMP.BillAmount AS PaidBaseAmount, OMP.PaidAmount AS PaidAmount
			,ISNULL(VR.RefundedBaseAmt,0) AS RefundedAmount
			, OMP.PaidDate AS PaidDate
		FROM
			OrgMembershipPayment OMP
		INNER JOIN
			PaymentStatus PS
			ON PS.PaymentStatusId = OMP.PaymentStatusId
		LEFT JOIN
			VW_OrgMembershipBaseAmountRefund VR
			ON VR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId
		WHERE
			OMP.OrgMembershipBillId = @OrgMembershipBillId
			AND OMP.PaymentMethodSystemName = 'cashcheck'
			AND PS.LookUpName= 'pending'
		ORDER BY OMP.PaidDate;
	END;
	ELSE IF @GetFor = 'Failed'
	BEGIN
		SELECT 
			OMP.OrgMembershipPaymentId
			,OMP.PaymentMethodSystemName
			,OMP.PaymentStatusId
			,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' AND PS.LookUpName= 'pending' THEN 'Unverified'
				WHEN OMP.PaymentMethodSystemName = 'creditcard' AND PS.LookUpName= 'pending' THEN 'Failed'
				ELSE PS.PaymentStatusName END) AS PaymentStatusName
			,PS.LookUpName AS PaymentStatusLookUpName
			,OMP.BillAmount AS PaidBaseAmount, OMP.PaidAmount AS PaidAmount
			,ISNULL(VR.RefundedBaseAmt,0) AS RefundedAmount
			, OMP.PaidDate AS PaidDate
		FROM
			OrgMembershipPayment OMP
		INNER JOIN
			PaymentStatus PS
			ON PS.PaymentStatusId = OMP.PaymentStatusId
		LEFT JOIN
			VW_OrgMembershipBaseAmountRefund VR
			ON VR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId
		WHERE
			OMP.OrgMembershipBillId = @OrgMembershipBillId
			AND OMP.PaymentMethodSystemName = 'creditcard'
			AND PS.LookUpName= 'pending'
		ORDER BY OMP.PaidDate;
	END;
	ELSE IF @GetFor = 'Paid'
	BEGIN
		SELECT 
			OMP.OrgMembershipPaymentId
			,OMP.PaymentMethodSystemName
			,OMP.PaymentStatusId
			,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' AND PS.LookUpName= 'pending' THEN 'Unverified'
				WHEN OMP.PaymentMethodSystemName = 'creditcard' AND PS.LookUpName= 'pending' THEN 'Failed'
				ELSE PS.PaymentStatusName END) AS PaymentStatusName
			,PS.LookUpName AS PaymentStatusLookUpName
			,OMP.BillAmount AS PaidBaseAmount, OMP.PaidAmount AS PaidAmount
			,ISNULL(VR.RefundedBaseAmt,0) AS RefundedAmount
			, OMP.PaidDate AS PaidDate
		FROM
			OrgMembershipPayment OMP
		INNER JOIN
			PaymentStatus PS
			ON PS.PaymentStatusId = OMP.PaymentStatusId
		LEFT JOIN
			VW_OrgMembershipBaseAmountRefund VR
			ON VR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId
		WHERE
			OMP.OrgMembershipBillId = @OrgMembershipBillId
			AND PS.LookUpName= 'paid'
		ORDER BY OMP.PaidDate;
	END;
	ELSE
	BEGIN
		SELECT 
			OMP.OrgMembershipPaymentId
			,OMP.PaymentMethodSystemName
			,OMP.PaymentStatusId
			,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' AND PS.LookUpName= 'pending' THEN 'Unverified'
				WHEN OMP.PaymentMethodSystemName = 'creditcard' AND PS.LookUpName= 'pending' THEN 'Failed'
				ELSE PS.PaymentStatusName END) AS PaymentStatusName
			,PS.LookUpName AS PaymentStatusLookUpName
			,OMP.BillAmount AS PaidBaseAmount, OMP.PaidAmount AS PaidAmount
			,ISNULL(VR.RefundedBaseAmt,0) AS RefundedAmount
			, OMP.PaidDate AS PaidDate
		FROM
			OrgMembershipPayment OMP
		INNER JOIN
			PaymentStatus PS
			ON PS.PaymentStatusId = OMP.PaymentStatusId
		LEFT JOIN
			VW_OrgMembershipBaseAmountRefund VR
			ON VR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId
		WHERE
			OMP.OrgMembershipBillId = @OrgMembershipBillId
		ORDER BY OMP.PaidDate;
	END;
	
END;