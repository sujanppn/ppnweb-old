

/* PPN income Report
(Transaction amount - OrgCommission - SalesAgentCommission)  -- For EventPayment, Reservation, OrgMembership
(LicenseAmount - SalesAgentCommission) -- for License
Created by:      Manoj Kumar Shrestha
Created Date:    05-Mar-2018
Desc:            To Get Data From [dbo].[Eventpayment] , OrgLicensePayment, OrgMembershipPayment
Test: 

EXEC [dbo].[Rep.PPNIncomeOrganizationwise]
	@AccountYear  = 2018
	,@AccountMonth = 0
	,@RequestingUserId  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.PPNIncomeOrganizationwise]
(
	@AccountYear INT = 0
	,@AccountMonth INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	--==== Temporary Table
	CREATE TABLE #Tmp_Income
	(
		OrganizationId 	INT
		,IncomeAmt 	NUMERIC(12,2)
	);
	
	CREATE TABLE #Tmp_License_Income
	(
		OrganizationId 	INT
		,IncomeAmt 	NUMERIC(12,2)
		,RefundedAmount NUMERIC(12,2)
	);
	
	CREATE TABLE #Tmp_AgentCommission
	(
		OrganizationId INT
		,CommissionAmt NUMERIC(12,2)
	);
	
	-- Event Paid Case -- EVENT PAYMENT -- ===== Sales agent commission deduction
	INSERT INTO #Tmp_Income
	(OrganizationId, IncomeAmt)
	SELECT  EM.OwnerOrganizationId AS OrganizationId
	, SUM(ISNULL(EP.TransactionFee,0) - ISNULL(EP.OrgCommission,0)) AS IncomeAmt
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusId
	WHERE
		YEAR(EP.PaidDate)= @AccountYear
		AND MONTH(EP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(EP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName IN ('paid','refunded','partiallyrefunded') 
			OR (PS.LookUpName = 'pending' AND EP.PaymentMethodSystemName = 'cashcheck'))
	GROUP BY EM.OwnerOrganizationId;
	
	
	--================== OrgMembership Payment ========= start ======
	-- Credit card payment
	INSERT INTO #Tmp_Income
	(OrganizationId, IncomeAmt)
	SELECT OMR.OrganizationId AS OrganizationId
	, SUM(ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.OrgCommission,0) ) AS IncomeAmt
	FROM
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
		ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
	INNER JOIN
		[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
		ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON OMP.PaymentStatusId= PS.PaymentStatusId
	WHERE
		YEAR(OMP.PaidDate)= @AccountYear
		AND MONTH(OMP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OMP.PaidDate) ELSE @AccountMonth END)
		AND PS.LookUpName IN ('paid','refunded','partiallyrefunded') 
			AND OMP.PaymentMethodSystemName = 'CreditCard'
	GROUP BY OMR.OrganizationId;
	
	--================== Station Reservation Payment ========= start ======
	-- Credit Card payment case
	INSERT INTO #Tmp_Income
	(OrganizationId, IncomeAmt)
	SELECT R.OrganizationId AS OrganizationId
		,SUM(ISNULL(RP.TransactionFee,0) - ISNULL(RP.OrgCommission,0)) AS IncomeAmt
	FROM
		[dbo].[ReservationPayment] RP WITH (NOLOCK)
	INNER JOIN
		[dbo].[Reservation] R WITH (NOLOCK)
		ON R.ReservationId = RP.ReservationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON RP.PaymentStatusId= PS.PaymentStatusId
	WHERE
		YEAR(RP.PaidDate)= @AccountYear
		AND MONTH(RP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(RP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName IN ('paid','refunded','partiallyrefunded') 
			OR (PS.LookUpName = 'pending' AND RP.PaymentMethodSystemName = 'cashcheck'))
	GROUP BY R.OrganizationId;
	
	--======== License Payment ===============
	INSERT INTO #Tmp_License_Income
	(OrganizationId, IncomeAmt,RefundedAmount)
	SELECT OLP.OrganizationId AS OrganizationId
		,SUM (OLPD.BillAmount  ) AS IncomeAmt
		,(SELECT RefundedAmount FROM OrgLicensePaymentRefund WHERE OrgLicensePaymentId = OLP.OrgLicensePaymentId) AS RefundedAmount
	FROM
		dbo.OrgLicensePayment OLP
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON OLP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		dbo.OrgLicensePaymentDtl OLPD
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
	INNER JOIN
		dbo. OrgLicenseBill OLB
		ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
	LEFT JOIN
		dbo.OrgSalesAgent OSA 
		ON OSA.OrganizationId = OLP.OrganizationId
		AND OLB.BillFromDate >= OSA.EffectiveDate 
		AND OLB.BillFromDate <= ISNULL(OSA.EffectiveToDate,OLB.BillFromDate)
	LEFT JOIN
		dbo.OrgSalesAgentDtl OSAD
		ON OSA.OrgSalesAgentId = OSAD.OrgSalesAgentId
		AND OSAD.CommissionTypeId = (SELECT Id FROM CommissionType WHERE LookUpName = 'PPNLicense')
	WHERE
		YEAR(OLP.PaidDate)= @AccountYear
		AND MONTH(OLP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OLP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName IN ('paid','refunded','partiallyrefunded')
	GROUP BY OLP.OrganizationId, OLP.OrgLicensePaymentId;
	
	-- NOW INSERT LICENSE INCOME DEDUCTING REFUNDED AMOUNT
	INSERT INTO #Tmp_Income
	(OrganizationId, IncomeAmt) 
	SELECT OrganizationId, (SUM(IncomeAmt) - SUM(ISNULL(RefundedAmount,0))) AS IncomeAmt
	FROM 
		#Tmp_License_Income
	GROUP BY 
		OrganizationId;
	
	
	--=============== Agent Commission Calculation ============BEGIN ===========
	-- Event Paid Case -- EVENT PAYMENT -- ===== Sales agent commission deduction
	INSERT INTO #Tmp_AgentCommission
	(OrganizationId, CommissionAmt)
	SELECT  EM.OwnerOrganizationId AS OrganizationId
	, (ISNULL(EP.TransactionFee,0) * ISNULL(OSAD.CommissionPercent,0)/100) 
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusId
	LEFT JOIN
		dbo.OrgSalesAgent OSA 
		ON OSA.OrganizationId = EM.OwnerOrganizationId
		AND EP.PaidDate >= OSA.EffectiveDate 
		AND EP.PaidDate <= ISNULL(OSA.EffectiveToDate,EP.PaidDate)
	LEFT JOIN
		dbo.OrgSalesAgentDtl OSAD
		ON OSA.OrgSalesAgentId = OSAD.OrgSalesAgentId
		AND OSAD.CommissionTypeId = (SELECT Id FROM CommissionType WHERE LookUpName = 'TransactionFee')
	WHERE
		YEAR(EP.PaidDate)= @AccountYear
		AND MONTH(EP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(EP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND EP.PaymentMethodSystemName = 'cashcheck'))
	
	
	--================== OrgMembership Payment ========= start ======
	-- Credit card payment
	INSERT INTO #Tmp_AgentCommission
	(OrganizationId, CommissionAmt)
	SELECT OMR.OrganizationId AS OrganizationId
	, (ISNULL(OMP.TransactionFee,0) * ISNULL(OSAD.CommissionPercent,0)/100)
	FROM
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
		ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
	INNER JOIN
		[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
		ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON OMP.PaymentStatusId= PS.PaymentStatusId
	LEFT JOIN
		dbo.OrgSalesAgent OSA 
		ON OSA.OrganizationId = OMR.OrganizationId
		AND OMP.PaidDate >= OSA.EffectiveDate 
		AND OMP.PaidDate <= ISNULL(OSA.EffectiveToDate,OMP.PaidDate)
	LEFT JOIN
		dbo.OrgSalesAgentDtl OSAD
		ON OSA.OrgSalesAgentId = OSAD.OrgSalesAgentId
		AND OSAD.CommissionTypeId = (SELECT Id FROM CommissionType WHERE LookUpName = 'TransactionFee')
	WHERE
		YEAR(OMP.PaidDate)= @AccountYear
		AND MONTH(OMP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OMP.PaidDate) ELSE @AccountMonth END)
		AND PS.LookUpName = 'paid' 
		AND OMP.PaymentMethodSystemName = 'CreditCard'
			;
	
	--================== Station Reservation Payment ========= start ======
	-- Credit Card payment case
	INSERT INTO #Tmp_AgentCommission
	(OrganizationId, CommissionAmt)
	SELECT R.OrganizationId AS OrganizationId
		,(ISNULL(RP.TransactionFee,0) * ISNULL(OSAD.CommissionPercent,0)/100)
	FROM
		[dbo].[ReservationPayment] RP WITH (NOLOCK)
	INNER JOIN
		[dbo].[Reservation] R WITH (NOLOCK)
		ON R.ReservationId = RP.ReservationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON RP.PaymentStatusId= PS.PaymentStatusId
	LEFT JOIN
		dbo.OrgSalesAgent OSA 
		ON OSA.OrganizationId = R.OrganizationId
		AND RP.PaidDate >= OSA.EffectiveDate 
		AND RP.PaidDate <= ISNULL(OSA.EffectiveToDate,RP.PaidDate)
	LEFT JOIN
		dbo.OrgSalesAgentDtl OSAD
		ON OSA.OrgSalesAgentId = OSAD.OrgSalesAgentId
		AND OSAD.CommissionTypeId = (SELECT Id FROM CommissionType WHERE LookUpName = 'TransactionFee')
	WHERE
		YEAR(RP.PaidDate)= @AccountYear
		AND MONTH(RP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(RP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND RP.PaymentMethodSystemName = 'cashcheck'));
	
	--======== License Payment ===============
	INSERT INTO #Tmp_AgentCommission
	(OrganizationId, CommissionAmt)
	SELECT OLP.OrganizationId AS OrganizationId
		,(ISNULL(OLPD.BillAmount,0) * ISNULL(OSAD.CommissionPercent,0)/100) 
	FROM
		dbo.OrgLicensePayment OLP
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON OLP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		dbo.OrgLicensePaymentDtl OLPD
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
	INNER JOIN
		dbo. OrgLicenseBill OLB
		ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
	LEFT JOIN
		dbo.OrgSalesAgent OSA 
		ON OSA.OrganizationId = OLP.OrganizationId
		AND OLP.PaidDate >= OSA.EffectiveDate 
		AND OLP.PaidDate <= ISNULL(OSA.EffectiveToDate,OLP.PaidDate)
	LEFT JOIN
		dbo.OrgSalesAgentDtl OSAD
		ON OSA.OrgSalesAgentId = OSAD.OrgSalesAgentId
		AND OSAD.CommissionTypeId = (SELECT Id FROM CommissionType WHERE LookUpName = 'PPNLicense')
	WHERE
		YEAR(OLP.PaidDate)= @AccountYear
		AND MONTH(OLP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OLP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName = 'paid';
	
	--=============== Agent Commission Calculation ============END ===========
			
	--SELECT * FROM #Tmp_Account;
	
	SELECT OI.OrganizationId, OI.OrganizationName, (T.IncomeAmt - ISNULL(T1.CommissionAmt,0)) AS IncomeAmt
	FROM
		dbo.OrganizationInfo OI
	INNER JOIN
		(SELECT OrganizationId, Sum(IncomeAmt) AS IncomeAmt
		FROM
			#Tmp_Income
		GROUP BY OrganizationId) T
		ON OI.OrganizationId = T.OrganizationId
	LEFT JOIN
		(SELECT OrganizationId, Sum(CommissionAmt) AS CommissionAmt
		FROM
			#Tmp_AgentCommission
		GROUP BY OrganizationId) T1
		ON OI.OrganizationId = T1.OrganizationId
	
	
	
	DROP TABLE #Tmp_Income;
	DROP TABLE #Tmp_AgentCommission;
	
END;