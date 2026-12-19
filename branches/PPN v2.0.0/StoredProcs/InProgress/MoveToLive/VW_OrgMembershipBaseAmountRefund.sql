ALTER VIEW [dbo].[VW_OrgMembershipBaseAmountRefund] AS
SELECT  A.OrgMembershipPaymentId,A.OrgMembershipBillId , A.PaidBaseAmt
	,A.RefundedBaseAmt, A.RefundedAmount
FROM
(SELECT P.OrgMembershipPaymentId,P.OrgMembershipBillId , P.BillAmount AS PaidBaseAmt
	, (CASE WHEN SIGN(P.BillAmount - ISNULL(SUM(R.RefundedAmount),0)) = -1 THEN P.BillAmount
			ELSE ISNULL(SUM(R.RefundedAmount),0) END) AS RefundedBaseAmt
	-- calculating refunded amount based on Bill payment base amount
	, ISNULL(SUM(R.RefundedAmount),0) AS RefundedAmount
FROM
	OrgMembershipPayment P
INNER JOIN
	PaymentStatus PS
	ON PS.PaymentStatusId = P.PaymentStatusId
LEFT JOIN
	OrgMembershipPaymentRefund R
	ON P.OrgMembershipPaymentId = R.OrgMembershipPaymentId
WHERE	
	PS.LookupName IN ('paid','refunded','partiallyrefunded')
GROUP BY 
	 P.OrgMembershipPaymentId,P.OrgMembershipBillId,P.BillAmount
	 
UNION ALL
SELECT P.OrgMembershipPaymentId,P.OrgMembershipBillId , P.BillAmount AS PaidBaseAmt
	, (CASE WHEN SIGN(P.BillAmount - ISNULL(SUM(R.RefundedAmount),0)) = -1 THEN P.BillAmount
			ELSE ISNULL(SUM(R.RefundedAmount),0) END) AS RefundedBaseAmt
	-- calculating refunded amount based on Bill payment base amount
	, ISNULL(SUM(R.RefundedAmount),0) AS RefundedAmount
FROM
	OrgMembershipPayment P
INNER JOIN
	PaymentStatus PS
	ON PS.PaymentStatusId = P.PaymentStatusId
LEFT JOIN
	OrgMembershipPaymentRefund R
	ON P.OrgMembershipPaymentId = R.OrgMembershipPaymentId
WHERE	
	P.PaymentMethodSystemName = 'cashcheck'
	AND PS.LookupName = 'pending'
GROUP BY 
	 P.OrgMembershipPaymentId,P.OrgMembershipBillId,P.BillAmount) A



