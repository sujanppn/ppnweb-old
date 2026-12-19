
-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 14th Sept, 2017
-- Description:	Get the summay of Organization Payment Total provided UserId.
/*
Test:
  EXEC [dbo].[sp.AgentCommission.TransactionSummary.Get] 
    @UserId =  918
    ,@StartDate = '01/01/2017'
    ,@EndDate = '10/05/2017'
 EXEC [dbo].[sp.AgentCommission.TransactionSummary.Get] 
  @UserId =  3
    ,@StartDate = '01/01/2017'
    ,@EndDate = '10/05/2017'


 [dbo].[sp.AgentCommission.TransactionDetail.Get] 918
*/
/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 
Desc: 

*/

-- =============================================

ALTER PROCEDURE [dbo].[sp.AgentCommission.TransactionSummary.Get]
(@UserId       [INT],
 @StartDate DATETIME=NULL,
 @EndDate   DATETIME=NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT 
		SA.[SalesAgentId]
		,SA.[UserId]
		,SA.[OrganizationId]
		,OI.OrganizationName
		,(SAD.[CommissionPercent]/100) AS CommissionPercent
		,(SA.[EffectiveDate]) AS EffectiveDate
		,(SA.[EffectiveToDate]) AS EffectiveToDate
		,(CASE WHEN SA.EffectiveDate > @StartDate THEN SA.EffectiveDate ELSE @StartDate END) AS CalcStartDate
		,(CASE WHEN SA.EffectiveToDate < @EndDate THEN SA.EffectiveToDate ELSE @EndDate END) AS CalcEndDate
		,CT.Id AS CommissionTypeId
		,CT.LookUpName AS CommissionTypeLookUP
	INTO
		#Tmp_SalesAgent		
	FROM 
		[SalesAgent] AS [SA]
	INNER JOIN 
		[SalesAgentDtl] AS [SAD] 
			ON [SA].[SalesAgentId] = [SAD].[AgentId]
	INNER JOIN 
		[CommissionType] AS [CT] 
			ON [SAD].[CommissionTypeId] = [CT].[Id]
	INNER JOIN 
			OrganizationInfo OI
			ON OI.OrganizationId = SA.OrganizationId
	WHERE
		SA.UserId = @UserId
		AND (SA.EffectiveDate BETWEEN @StartDate AND @EndDate
			OR SA.EffectiveToDAte BETWEEN @StartDate AND @EndDate
			OR @StartDate BETWEEN SA.EffectiveDate AND SA.EffectiveToDAte
			OR @EndDate BETWEEN SA.EffectiveDate AND SA.EffectiveToDAte);
	
	--SELECT * FROM #Tmp_SalesAgent
	
	-- EventMeta agent Commission
	SELECT EM.[OwnerOrganizationId] AS [OrganizationId]
				,SUM(EP.EventFee) AS EventFee
				,SUM([EP].[TransactionFee]) AS [TxnFee]
				, SUM(EP.CreditCardFee) AS CreditCardFee
				,SUM(EP.DiscountAmount) AS DiscountAmount
				,SUM(EP.TransactionFee * T.CommissionPercent) AS Commission
				--,SUM(EPR.RefundedAmount) AS RefundAmount
	INTO 
		#Tmp_EventComm
	FROM 
		[EventMeta] AS [EM]
	INNER JOIN
		#Tmp_SalesAgent	T
		ON EM.OwnerOrganizationId = T.OrganizationId
	INNER JOIN [EventPayment] AS [EP] 
		ON [EM].[EventMetaId] = [EP].[EventMetaId]
	INNER JOIN
		PaymentStatus PS
		ON PS.PaymentStatusId = EP.PaymentStatusId
	/*LEFT JOIN
		EventPaymentRefund EPR
		ON EP.EventPaymentId = EPR.EventPaymentId*/
	WHERE
		EM.StartDate BETWEEN T.CalcStartDate AND T.CalcEndDate
		AND EP.IsSettled = 1
		AND T.CommissionTypeLookUP = 'TransactionFee'
		AND PS.LookUpName NOT IN ('cancel','refund')
		AND[EM].[DeletedDate] IS NULL
	GROUP BY EM.[OwnerOrganizationId], T.CommissionPercent
	
	--======= OrgMember agent Commission
	SELECT [OMR].[OrganizationId]
		,SUM(OMP.BillAmount) AS EventFee
		,SUM([OMP].[TransactionFee]) AS [TxnFee]
		, SUM(OMP.CreditCardFee) AS CreditCardFee
		,NULL AS DiscountAmount
		, SUM([OMP].[TransactionFee]) * T.CommissionPercent AS Commission
		--,SUM(OMP.RefundedAmount) AS RefundAmount
	INTO 
		#Tmp_OrgMemberComm
	FROM 
		[OrgMembershipRegistration] AS [OMR]
	INNER JOIN
		#Tmp_SalesAgent T
		ON OMR.OrganizationId = T.OrganizationId
	INNER JOIN 
		[OrgMembershipBill] AS [OMB] 
		ON [OMR].[OrgMembershipRegistrationId] = [OMB].[OrgMembershipRegistrationId]
	INNER JOIN 
		[OrgMembershipPaymentDtl] AS [OMPD] 
		ON [OMB].[OrgMembershipBillId] = [OMPD].[OrgMembershipBillId]
	INNER JOIN 
		[OrgMembershipPayment] AS [OMP] 
		ON [OMPD].[OrgMembershipPaymentId] = [OMP].[OrgMembershipPaymentId]
	INNER JOIN
		PaymentStatus PS
		ON PS.PaymentStatusId = OMP.PaymentStatusId
	/*LEFT JOIN
		OrgMembershipPaymentRefund OMPR
		ON OMP.OrgMembershipPaymentId = OMPR.OrgMembershipPaymentId*/
	WHERE 
		OMB.FromDate BETWEEN T.CalcStartDate AND T.CalcEndDate
		AND OMP.IsSettled = 1
		AND T.CommissionTypeLookUP = 'TransactionFee'
		AND PS.LookUpName NOT IN ('cancel','refund')
		AND [OMR].[CancelledDate] IS NULL
	GROUP BY 
		[OMR].[OrganizationId], T.CommissionPercent
		
	--====== Reservation agent commission
	SELECT [R].[OrganizationId]
		,SUM(R.Amount) AS EventFee
		,SUM([RP].[TransactionFee]) AS [TxnFee]
		, SUM(RP.CreditCardFee) AS CreditCardFee
		,SUM(RP.DiscountAmount) AS DiscountAmount
		,SUM([RP].[TransactionFee]) * T.CommissionPercent AS Commission
		--,SUM(RPR.MaxRepayment) AS RefundAmount
	INTO 
		#Tmp_ReservationComm 
	FROM 
		[Reservation] AS [R]
	INNER JOIN
		#Tmp_SalesAgent T
		ON R.OrganizationId = T.OrganizationId
	INNER JOIN 
		[ReservationPayment] AS [RP]
		ON [R].[ReservationId] = [RP].[ReservationId]
	INNER JOIN
		PaymentStatus PS
		ON PS.PaymentStatusId = RP.PaymentStatusId
	/*LEFT JOIN
		ReservationPaymentRefund RPR
		ON RP.ReservationPaymentId = RPR.ReservationPaymentId
		AND RPR.DeletedDate IS NULL*/
	WHERE 
		R.StartDate BETWEEN T.CalcStartDate AND T.CalcEndDate
		AND RP.IsSettled = 1
		AND T.CommissionTypeLookUP = 'TransactionFee'
		AND PS.LookUpName NOT IN ('cancel','refund')
		AND[R].[DeletedDate] IS NULL
	GROUP BY [R].[OrganizationId], T.CommissionPercent									
	
	--SELECT 'EVENT' ,* FROM #Tmp_EventComm	
	--SELECT 'Member' ,* FROM #Tmp_OrgMemberComm	
	--SELECT 'reserv' ,* FROM #Tmp_ReservationComm	
	--========== License agent Commission ===========
	SELECT 
		OL.OrganizationId
		, ISNULL(SUM(OLPD.BillAmount),0) AS PPNLicense
		, SUM(OLPD.BillAmount) * T.CommissionPercent AS Commission
	INTO #Tmp_LicenseComm
	FROM
		OrgLicense OL
	INNER JOIN
		OrgLicenseBill OLB
		ON OL.OrgLicenseId = OLB.OrgLicenseId
	INNER JOIN
		OrgLicensePaymentDtl OLPD
		ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
	INNER JOIN
		OrgLicensePayment OLP
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId	
	INNER JOIN
		#Tmp_SalesAgent T
		ON OL.OrganizationId = T.OrganizationId
	INNER JOIN
		PaymentStatus PS
		ON PS.PaymentStatusId = OLP.PaymentStatusId
	WHERE
		T.CommissionTypeLookUP = 'PPNLicense'
		AND OLB.BillFromDate BETWEEN T.CalcStartDate AND T.CalcEndDate
		AND PS.LookupName = 'paid'
	GROUP BY
		OL.OrganizationId, T.CommissionPercent
		
	
	--============
	SELECT
		SA.SalesAgentId
		,SA.UserId
		,SA.OrganizationId
		,SA.OrganizationName
		,SA.EffectiveDate
		,SA.EffectiveToDate
		,(SELECT CommissionPercent FROM SalesAgentDtl SD 
			INNER JOIN CommissionType CT 
				ON SD.CommissionTypeId = CT.Id  
			WHERE SD.AgentId = SA.SalesAgentId AND CT.LookUpName = 'TransactionFee') AS TxnCommissionPercent
		,(SELECT CommissionPercent FROM SalesAgentDtl SD 
			INNER JOIN CommissionType CT 
				ON SD.CommissionTypeId = CT.Id  
			WHERE SD.AgentId = SA.SalesAgentId AND CT.LookUpName = 'PPNLicense') AS LicenseCommissionPercent
		, (ISNULL(SUM(E.EventFee),0) + ISNULL(SUM(OM.EventFee),0) + ISNULL(SUM(R.EventFee),0)) AS EventFee
		,(ISNULL(SUM(E.TxnFee),0) + ISNULL(SUM(OM.TxnFee),0) + ISNULL(SUM(R.TxnFee),0)) AS TransactionFee
		,(ISNULL(SUM(E.CreditCardFee),0) + ISNULL(SUM(OM.CreditCardFee),0) + ISNULL(SUM(R.CreditCardFee),0)) AS CreditCardFee
		,(ISNULL(SUM(E.DiscountAmount),0) + ISNULL(SUM(OM.DiscountAmount),0) + ISNULL(SUM(R.DiscountAmount),0)) AS DiscountAmount
		,ISNULL(SUM(L.PPNLicense),0) AS  PPNLicense
		, (ISNULL(SUM(E.Commission),0) + ISNULL(SUM(OM.Commission),0) + ISNULL(SUM(R.Commission),0) + ISNULL(SUM(L.Commission),0)) AS Commission
	FROM
		#Tmp_SalesAgent SA
	LEFT JOIN
		#Tmp_EventComm E
		ON SA.OrganizationId = E.OrganizationId
		AND SA.CommissionTypeLookUP = 'TransactionFee'
	LEFT JOIN
		#Tmp_OrgMemberComm OM
		ON SA.OrganizationId = OM.OrganizationId
		AND SA.CommissionTypeLookUP = 'TransactionFee'
	LEFT JOIN
		#Tmp_ReservationComm R
		ON SA.OrganizationId = R.OrganizationId
		AND SA.CommissionTypeLookUP = 'TransactionFee'
	LEFT JOIN
		#Tmp_LicenseComm L
		ON SA.OrganizationId = L.OrganizationId
		AND SA.CommissionTypeLookUP = 'PPNLicense'
	GROUP BY 
		SA.SalesAgentId, SA.UserId, SA.OrganizationId, SA.OrganizationName, SA.EffectiveDate ,SA.EffectiveToDate
	
END;