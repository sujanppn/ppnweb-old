

ALTER VIEW VW_OrgMembershipBillDueAmt
AS
--=== 21-Mar-2019 ===== calculate bill Due Amt, UnverifiedPaidAmt, PaidAmount
SELECT
	OMB.OrgMembershipBillId
	,OMB.TotalAmt AS BillAmt
	,ISNULL(P.PaidBillAmount,0) AS PaidBillAmount
	,ISNULL(U.UnverifiedAmount,0) AS UnverifiedAmount
	,ISNULL(R.RefundedBaseAmt,0) AS RefundedAmount
	,(OMB.TotalAmt - ISNULL(P.PaidBillAmount,0) - ISNULL(U.UnverifiedAmount,0) + ISNULL(R.RefundedBaseAmt,0)) AS BillDueAmount
FROM
	[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
LEFT JOIN
	(SELECT OMP.OrgMembershipBillId, SUM(OMP.BillAmount) AS PaidBillAmount
	FROM
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	WHERE 
		OMP.PaymentStatusId IN (SELECT PaymentStatusId FROM PaymentStatus 
									WHERE LookupName IN ('paid','refunded','partiallyrefunded'))
	GROUP BY OMP.OrgMembershipBillId) AS P 
	ON P.OrgMembershipBillId = OMB.OrgMembershipBillId
LEFT JOIN
	(SELECT OMP1.OrgMembershipBillId, SUM(OMP1.BillAmount) AS UnverifiedAmount
	FROM
		[dbo].[OrgMembershipPayment] OMP1 WITH (NOLOCK)
	WHERE
		OMP1.PaymentMethodSystemName = 'cashcheck'
		AND OMP1.PaymentStatusId IN (SELECT PaymentStatusId FROM PaymentStatus 
										WHERE LookupName ='pending') 
	GROUP BY OMP1.OrgMembershipBillId) AS U									
	ON U.OrgMembershipBillId = OMB.OrgMembershipBillId
LEFT JOIN
	(SELECT VR.OrgMembershipBillId,  SUM(VR.RefundedBaseAmt) AS RefundedBaseAmt
	FROM
		VW_OrgMembershipBaseAmountRefund VR
	GROUP BY OrgMembershipBillId)	R
	ON R.OrgMembershipBillId = OMB.OrgMembershipBillId


--==========

ALTER VIEW VW_PlayerActivitySet_AvgMeasurement
AS
-- 22-Mar-2019 ==== to calculate the average measurement from Activity set 
SELECT
PAS.TryoutId, PAS.PBTemplateActivityId
,AVG(PAS.MeasuredValue) AS AvgMeasuredValue
,AVG(PAS.MeasuredValue2) AS AvgMeasuredValue2
,AVG(PAS.MeasuredValue3) AS AvgMeasuredValue3
FROM
	PlayerActivitySet PAS
WHERE
	PAS.DeletedDate IS NULL
GROUP BY 
	PAS.TryoutId, PAS.PBTemplateActivityId


