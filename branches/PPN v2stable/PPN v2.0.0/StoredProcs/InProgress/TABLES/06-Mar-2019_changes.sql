--=========== 06-Mar-2019 =============
ALTER TABLE OrgMembershipPaymentSetting ADD EnableMultipleMembership BIT;

-- 08-Mar-2019 =========
ALTER TABLE OrgMembershipPaymentRefund ADD RefundRemarks VARCHAR(MAX);

--========
ALTER VIEW VW_OrgMembershipBaseAmountRefund AS
SELECT  P.OrgMembershipPaymentId,P.OrgMembershipBillId , P.BillAmount AS PaidBaseAmt
	, (CASE WHEN SIGN(P.BillAmount - ISNULL(SUM(R.RefundedAmount),0)) = -1 THEN P.BillAmount
			ELSE ISNULL(SUM(R.RefundedAmount),0) END) AS RefundedBaseAmt
FROM
	OrgMembershipPayment P
LEFT JOIN
	OrgMembershipPaymentRefund R
	ON P.OrgMembershipPaymentId = R.OrgMembershipPaymentId
GROUP BY 
	 P.OrgMembershipPaymentId,P.OrgMembershipBillId,P.BillAmount
	 
--========= 12-Mar-2019 ============
ALTER TABLE OrgSeasonTeam ADD CutoffMonth INT, CutoffDay INT;

