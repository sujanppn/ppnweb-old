/* PPN to Organization Account Report
Created by:      Manoj Kumar Shrestha
Created Date:    14-Feb-2018
Desc:            To Get Data From [dbo].[OrgPayment] , Settlement
Test: 

EXEC [dbo].[Rep.PPNAccountWithOrganization]
	@AccountYear  = 2017
	,@AccountMonth = 0
	,@RequestingUserId  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.PPNAccountWithOrganization]
(
	@AccountYear INT = 0
	,@AccountMonth INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	--==== Temporary Table
	CREATE TABLE #Tmp_Account
	(
		OrganizationId 	INT
		,CollectedAmt 	NUMERIC(12,2)
		,PaidAmt		NUMERIC(12,2)
	);
	
	-- Event Paid Case -- EVENT PAYMENT -- Credit Payment
	INSERT INTO #Tmp_Account
	(OrganizationId, CollectedAmt)
	SELECT  EM.OwnerOrganizationId AS OrganizationId
	, SUM(ISNULL(EP.NetPayAmt,0) + ISNULL(EP.OrgCommission,0) - ISNULL(R.RefundedAmount,0)) AS CollectedAmt
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusID
	LEFT JOIN
		(SELECT EP1.EventPaymentId, SUM(EPR.RefundedAmount) AS RefundedAmount
		FROM
			EventPaymentRefund EPR
		INNER JOIN
			EventPayment EP1	
			ON EP1.EventPaymentId = EPR.EventPaymentId
		GROUP BY EP1.EventPaymentId) R
		ON R.EventPaymentId = EP.EventPaymentId
	WHERE
		YEAR(EP.PaidDate)= @AccountYear
		AND MONTH(EP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(EP.PaidDate) ELSE @AccountMonth END)
		AND PS.LookUpName IN ('paid','partiallyrefunded','refunded')
		AND EP.PaymentMethodSystemName = 'creditcard'
	GROUP BY EM.OwnerOrganizationId;
	
	-- payment done by cash/cheque case (Payment should be receive from Organizaiton in this case) (so -ve amt)
	INSERT INTO #Tmp_Account
	(OrganizationId, CollectedAmt)
	SELECT EM.OwnerOrganizationId AS OrganizationId
	,SUM(ISNULL(EP.OrgCommission,0) - ISNULL(EP.TransactionFee,0)) AS CollectedAmt
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		YEAR(EP.PaidDate)= @AccountYear
		AND MONTH(EP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(EP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
		AND EP.PaymentMethodSystemName = 'cashcheck'
	GROUP BY EM.OwnerOrganizationId;
	
	--================== OrgMembership Payment ========= start ======
	-- Credit card payment
	INSERT INTO #Tmp_Account
	(OrganizationId, CollectedAmt)
	SELECT OMR.OrganizationId AS OrganizationId
	, SUM(ISNULL(OMP.PaidAmount,0) - ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.CreditCardFee,0) + ISNULL(OMP.OrgCommission,0) - ISNULL(VR.RefundedBaseAmt,0)) AS CollectedAmt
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
		VW_OrgMembershipBaseAmountRefund VR
		ON VR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId
	WHERE
		YEAR(OMP.PaidDate)= @AccountYear
		AND MONTH(OMP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OMP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
		AND OMP.PaymentMethodSystemName = 'creditcard'
	GROUP BY OMR.OrganizationId;
	
	--===== CASh Payment
	INSERT INTO #Tmp_Account
	(OrganizationId, CollectedAmt)
	SELECT OMR.OrganizationId AS OrganizationId
	,SUM(ISNULL(OMP.OrgCommission,0) - ISNULL(OMP.TransactionFee,0)) AS CollectedAmt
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
		ON OMP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		YEAR(OMP.PaidDate)= @AccountYear
		AND MONTH(OMP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OMP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
		AND OMP.PaymentMethodSystemName = 'cashcheck'
	GROUP BY OMR.OrganizationId;
	
	--================== Station Reservation Payment ========= start ======
	-- Credit Card payment case
	INSERT INTO #Tmp_Account
	(OrganizationId, CollectedAmt)
	SELECT R.OrganizationId AS OrganizationId
		,SUM(ISNULL(RP.CheckoutPrice,0) - ISNULL(RP.TransactionFee,0) - ISNULL(RP.CreditCardFee,0) + ISNULL(RP.OrgCommission,0)- ISNULL(RR.RefundedAmount,0)) AS CollectedAmt
	FROM
		[dbo].[ReservationPayment] RP WITH (NOLOCK)
	INNER JOIN
		[dbo].[Reservation] R WITH (NOLOCK)
		ON R.ReservationId = RP.ReservationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON RP.PaymentStatusId= PS.PaymentStatusID
	LEFT JOIN
		(SELECT RP1.ReservationPaymentId, SUM(TotalAmount) AS RefundedAmount
		FROM
			ReservationPaymentRefund RPR
		INNER JOIN
			ReservationPayment RP1	
			ON RP1.ReservationPaymentId = RPR.ReservationPaymentId
		GROUP BY RP1.ReservationPaymentId) AS  RR
		ON RR.ReservationPaymentId = RP.ReservationPaymentId

	WHERE
		YEAR(RP.PaidDate)= @AccountYear
		AND MONTH(RP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(RP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
		AND RP.PaymentMethodSystemName = 'creditcard'
	GROUP BY R.OrganizationId;
	
	-- payment done by cash/cheque case
	INSERT INTO #Tmp_Account
	(OrganizationId, CollectedAmt)
	SELECT R.OrganizationId AS OrganizationId
		,SUM(ISNULL(RP.OrgCommission,0) - ISNULL(RP.TransactionFee,0)) AS CollectedAmt
	FROM
		[dbo].[ReservationPayment] RP WITH (NOLOCK)
	INNER JOIN
		[dbo].[Reservation] R WITH (NOLOCK)
		ON R.ReservationId = RP.ReservationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON RP.PaymentStatusId= PS.PaymentStatusID
	WHERE
		YEAR(RP.PaidDate)= @AccountYear
		AND MONTH(RP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(RP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
		AND RP.PaymentMethodSystemName = 'cashcheck'
	GROUP BY R.OrganizationId;
	
	--========= Payment to Organization By PPN  -- 
	-- payment for OrgMembership and EventPayment
	INSERT INTO #Tmp_Account
	(OrganizationId, PaidAmt)
	SELECT OrganizationId
	, SUM(ISNULL(Amount,0)) AS PaidAmt
	FROM
		[dbo].[OrgPayment] WITH (NOLOCK)
	WHERE
		YEAR(PaidDate)= @AccountYear
		AND MONTH(PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(PaidDate) ELSE @AccountMonth END)
	GROUP BY 
		OrganizationId;
		
	-- Payment For Reservation
	INSERT INTO #Tmp_Account
	(OrganizationId, PaidAmt)
	SELECT OrganizationId
	, SUM(ISNULL(Amount,0)) AS PaidAmt
	FROM
		[dbo].[Settlement] WITH (NOLOCK)
	WHERE
		YEAR(PaidDate)= @AccountYear
		AND MONTH(PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(PaidDate) ELSE @AccountMonth END)
	GROUP BY 
		OrganizationId;
		
	--SELECT * FROM #Tmp_Account;
	
	SELECT OI.OrganizationId, OI.OrganizationName, Sum(T.CollectedAmt) AS CollectedAmt, SUM(T.PaidAmt) AS PaidAmt
	FROM #Tmp_Account T
	INNER JOIN
		dbo.OrganizationInfo OI
		ON T.OrganizationId = OI.OrganizationId
	GROUP BY OI.OrganizationId, OI.OrganizationName;
	
	DROP TABLE #Tmp_Account;
	
END;