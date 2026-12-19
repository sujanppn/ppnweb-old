

/* PPN income Report Detail ( Source wise total income)
Created by:      Manoj Kumar Shrestha
Created Date:    07-Mar-2018
Desc:            To Get Data From [dbo].[Eventpayment] , OrgLicensePayment, OrgMembershipPayment
Test: 

EXEC [dbo].[Rep.PPNIncomeDetail]
	@OrganizationId = 1345
	,@AccountYear  = 2018
	,@AccountMonth = 0
	,@RequestingUserId  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.PPNIncomeDetail]
(
	@OrganizationId INT
	,@AccountYear INT = 0
	,@AccountMonth INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	--==== Temporary Table
	CREATE TABLE #Tmp_Income
	(
		IncomeFrom		VARCHAR(100)
		,IncomeFromId	INT
		,Description 	VARCHAR(200)
		,UserFullName	VARCHAR(300)
		,UserId			INT
		,PaymentMethod	VARCHAR(100)
		,PaymentStatus	VARCHAR(500)
		,PaidDate		DATETIME
		,PaymentId		INT
		,IncomeAmt 	NUMERIC(12,2)
	);
	
	CREATE TABLE #Tmp_AgentCommissionEvent
	(
		EventMetaId  INT
		,UserId 	INT
		,CommissionAmt 	NUMERIC(12,2)
	);
	
	CREATE TABLE #Tmp_AgentCommissionOrgMember
	(
		OrgMembershipBillId  INT
		,UserId 	INT
		,CommissionAmt 	NUMERIC(12,2)
	);
	
	CREATE TABLE #Tmp_AgentCommissionReservation
	(
		ReservationId  INT
		,UserId 	INT
		,CommissionAmt 	NUMERIC(12,2)
	);
	CREATE TABLE #Tmp_AgentCommissionLicense
	(
		OrgLicenseBillId  INT
		,UserId 	INT
		,CommissionAmt 	NUMERIC(12,2)
	);
	
	-- Event Paid Case -- EVENT PAYMENT -- Credit Payment
	INSERT INTO #Tmp_Income
	(IncomeFromId,IncomeFrom,Description, UserFullName, UserId, PaymentMethod, PaymentStatus,PaidDate, PaymentId, IncomeAmt)
	SELECT  EM.EventMetaId
		,'Event' 
		,EM.EventTitle
		,UI.FullName
		,EP.PaidBy
		,EP.PaymentMethodSystemName
		,PS.PaymentStatusName
		,EP.PaidDate
		,EP.EventPaymentId
		, (ISNULL(EP.TransactionFee,0) - ISNULL(EP.OrgCommission,0)) AS IncomeAmt
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = EP.PaidBy
	WHERE
		EM.OwnerorganizationId = @OrganizationId
		AND YEAR(EP.PaidDate)= @AccountYear
		AND MONTH(EP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(EP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND EP.PaymentMethodSystemName = 'cashcheck'));
	
	--======= AgentCommission  from EventMeta--- (case handled if multiple sales agent exists)
	INSERT INTO #Tmp_AgentCommissionEvent
	(EventMetaId, UserId,CommissionAmt)
	SELECT  EM.EventMetaId
		,EP.PaidBy
		, SUM(ISNULL(EP.TransactionFee,0) * ISNULL(OSAD.CommissionPercent,0)/100) 
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON EP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = EP.PaidBy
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
		EM.OwnerorganizationId = @OrganizationId
		AND YEAR(EP.PaidDate)= @AccountYear
		AND MONTH(EP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(EP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND EP.PaymentMethodSystemName = 'cashcheck'))
	GROUP BY 
		EM.EventMetaId,EP.PaidBy ;
	
	--================== OrgMembership Payment ========= start ======
	-- Credit card payment
	INSERT INTO #Tmp_Income
	(IncomeFromId,IncomeFrom,Description, UserFullName, UserId, PaymentMethod, PaymentStatus,PaidDate, PaymentId, IncomeAmt)
	SELECT 
		OMB.OrgMembershipBillId
		,'OrgMembership'
		,OMFC.FeeCategory
		,UI.FullName
		,UI.UserId
		,OMP.PaymentMethodSystemName
		,PS.PaymentStatusName
		,OMP.PaidDate
		,OMP.OrgMembershipPaymentId
		, (ISNULL(OMP.TransactionFee,0) - ISNULL(OMP.OrgCommission,0) ) AS IncomeAmt
	FROM
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
		ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
	INNER JOIN
		[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
		ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
	INNER JOIN
		dbo.OrgMembershipFeeCategory OMFC
		ON OMFC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON OMP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = OMR.UserId
	WHERE
		OMR.organizationId = @OrganizationId
		AND YEAR(OMP.PaidDate)= @AccountYear
		AND MONTH(OMP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OMP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND OMP.PaymentMethodSystemName = 'cashcheck'));
			
	--======= AgentCommission  from OrgMembership--- (case handled if multiple sales agent exists)
	INSERT INTO #Tmp_AgentCommissionOrgMember
	(OrgMembershipBillId, UserId,CommissionAmt)
	SELECT 
		OMB.OrgMembershipBillId
		,UI.UserId
		, SUM(ISNULL(OMP.TransactionFee,0) * ISNULL(OSAD.CommissionPercent,0)/100)
	FROM
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
		ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
	INNER JOIN
		[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
		ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
	INNER JOIN
		dbo.OrgMembershipFeeCategory OMFC
		ON OMFC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON OMP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = OMR.UserId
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
		OMR.organizationId = @OrganizationId
		AND YEAR(OMP.PaidDate)= @AccountYear
		AND MONTH(OMP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OMP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND OMP.PaymentMethodSystemName = 'cashcheck'))
	GROUP BY 
		OMB.OrgMembershipBillId,UI.UserId;	
		
	--================== Station Reservation Payment ========= start ======
	-- Credit Card payment case
	INSERT INTO #Tmp_Income
	(IncomeFromId,IncomeFrom,Description, UserFullName, UserId, PaymentMethod, PaymentStatus,PaidDate, PaymentId, IncomeAmt)
	SELECT 
		R.ReservationId
		,'Reservation'
		,RT.ReservationTypename + ': '+ R.Title
		,UI.FullName
		,RP.PaidBy
		,RP.PaymentMethodSystemName
		,PS.PaymentStatusName
		,RP.PaidDate
		,RP.ReservationPaymentId
		,(ISNULL(RP.TransactionFee,0) - ISNULL(RP.OrgCommission,0)) AS IncomeAmt
	FROM
		[dbo].[ReservationPayment] RP WITH (NOLOCK)
	INNER JOIN
		[dbo].[Reservation] R WITH (NOLOCK)
		ON R.ReservationId = RP.ReservationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON RP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		dbo.ReservationType RT
		ON RT.ReservationTypeId = R.ReservationTypeId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = RP.PaidBy
	WHERE
		R.OrganizationId = @OrganizationId
		AND YEAR(RP.PaidDate)= @AccountYear
		AND MONTH(RP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(RP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND RP.PaymentMethodSystemName = 'cashcheck'));
	
	--======= AgentCommission  from Reservation--- (case handled if multiple sales agent exists)
	INSERT INTO #Tmp_AgentCommissionReservation
	(ReservationId, UserId,CommissionAmt)
	SELECT 
		R.ReservationId
		,RP.PaidBy
		,SUM(ISNULL(RP.TransactionFee,0) * ISNULL(OSAD.CommissionPercent,0)/100)
	FROM
		[dbo].[ReservationPayment] RP WITH (NOLOCK)
	INNER JOIN
		[dbo].[Reservation] R WITH (NOLOCK)
		ON R.ReservationId = RP.ReservationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON RP.PaymentStatusId= PS.PaymentStatusId
	INNER JOIN
		dbo.ReservationType RT
		ON RT.ReservationTypeId = R.ReservationTypeId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = RP.PaidBy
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
		R.OrganizationId = @OrganizationId
		AND YEAR(RP.PaidDate)= @AccountYear
		AND MONTH(RP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(RP.PaidDate) ELSE @AccountMonth END)
		AND (PS.LookUpName = 'paid' 
			OR (PS.LookUpName = 'pending' AND RP.PaymentMethodSystemName = 'cashcheck'))
	GROUP BY
		R.ReservationId, RP.PaidBy;
		
	
	--======== License Payment ===============
	INSERT INTO #Tmp_Income
	(IncomeFromId,IncomeFrom,Description, UserFullName, UserId, PaymentMethod, PaymentStatus,PaidDate, PaymentId, IncomeAmt)
	SELECT 
		OLB.OrgLicenseBillId	
		,'License'
		, LicenseTypeName
		,UI.FullName
		,UI.UserId
		,OLP.PaymentMethodSystemName
		,PS.PaymentStatusName
		,OLP.PaidDate
		,OLP.OrgLicensePaymentId
		,(OLP.BillTotal) AS IncomeAmt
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
	INNER JOIN
		dbo.OrgLicense OL
		ON OL.OrgLicenseId = OLB.OrgLicenseId
	INNER JOIN
		dbo.LicenseType LT
		On LT.LicenseTypeid = OL.LicenseTypeId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = OLP.PaidBy
	WHERE
		OLP.OrganizationId = @OrganizationId
		AND YEAR(OLP.PaidDate)= @AccountYear
		AND MONTH(OLP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OLP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName = 'paid';
		
	--======= AgentCommission  from License--- (case handled if multiple sales agent exists)
	INSERT INTO #Tmp_AgentCommissionLicense
	(OrgLicenseBillId, UserId,CommissionAmt)
	SELECT 
		OLB.OrgLicenseBillId	
		,UI.UserId
		,SUM(ISNULL(OLP.BillTotal,0) * ISNULL(OSAD.CommissionPercent,0)/100) 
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
	INNER JOIN
		dbo.OrgLicense OL
		ON OL.OrgLicenseId = OLB.OrgLicenseId
	INNER JOIN
		dbo.LicenseType LT
		On LT.LicenseTypeid = OL.LicenseTypeId
	INNER JOIN
		VW_UserProfile UI
		ON UI.UserId = OLP.PaidBy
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
		OLP.OrganizationId = @OrganizationId
		AND YEAR(OLP.PaidDate)= @AccountYear
		AND MONTH(OLP.PaidDate)= (CASE WHEN ISNULL(@AccountMonth,0) = 0 THEN MONTH(OLP.PaidDate) ELSE @AccountMonth END)
		AND	PS.LookUpName = 'paid'
	GROUP BY
		OLB.OrgLicenseBillId, UI.UserId;
		
	--SELECT * FROM #Tmp_Income;
	--SELECT * FROM #Tmp_AgentCommissionEvent;
	--SELECT * FROM #Tmp_AgentCommissionOrgMember;
	--SELECT * FROM #Tmp_AgentCommissionReservation;
	--SELECT * FROM #Tmp_AgentCommissionLicense;
	
	
			
	SELECT T.IncomeFrom,T.Description, T.UserFullName, T.UserId, T.PaymentMethod, T.PaymentStatus, T.PaidDate, T.PaymentId
		--,T.IncomeAmt, E.CommissionAmt AS EVNET, OM.CommissionAmt AS MEMBER, R.CommissionAmt AS RESERVE, L.CommissionAmt AS LICENSE
		, (T.IncomeAmt - ISNULL(E.CommissionAmt,0) - ISNULL(OM.CommissionAmt,0) - ISNULL(R.CommissionAmt,0) - ISNULL(L.CommissionAmt,0) ) AS IncomeAmt
	FROM 
		#Tmp_Income T
	LEFT JOIN
		#Tmp_AgentCommissionEvent E
		ON T.IncomeFromId = E.EventMetaId
		AND T.UserId = E.UserId
		AND T.IncomeFrom = 'Event'
	LEFT JOIN
		#Tmp_AgentCommissionOrgMember OM
		ON T.IncomeFromId = OM.OrgMemberShipBillId
		AND T.UserId = OM.UserId
		AND T.IncomeFrom = 'OrgMembership' 
	LEFT JOIN
		#Tmp_AgentCommissionReservation R
		ON T.IncomeFromId = R.ReservationId
		AND T.UserId = R.UserId
		AND T.IncomeFrom = 'Reservation'
	LEFT JOIN
		#Tmp_AgentCommissionLicense L
		ON T.IncomeFromId = L.OrgLicenseBillId
		AND T.UserId = L.UserId
		AND T.IncomeFrom = 'License'	
	ORDER BY 
		T.IncomeFrom,T.PaymentMethod, T.PaymentStatus,T.Description;
		
	DROP TABLE #Tmp_Income;
	DROP TABLE #Tmp_AgentCommissionEvent;
	DROP TABLE #Tmp_AgentCommissionOrgMember;
	DROP TABLE #Tmp_AgentCommissionReservation;
	DROP TABLE #Tmp_AgentCommissionLicense;
	
END;