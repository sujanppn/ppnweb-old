
/* 
Created by:      Manoj Kumar Shrestha
Created Date:    18-Jul-2017
Desc:            To Get Data From [dbo].[SalesAgent]
Test: 
    EXEC [dbo].[sp.OrgSalesAgent.ConsolidatedRep]
	@SalesAgentId = 3
	,@FromDate = '01/01/2016'
	,@ToDate = '07/11/2017'
	,@RequestingUserId = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 15-Mar-2018
Desc: Agent Commission calculated by Paid date not by Bill date
*/

ALTER PROCEDURE [dbo].[sp.OrgSalesAgent.ConsolidatedRep]
(
	@SalesAgentId INT = 0
	,@FromDate DATETIME = ''
	,@ToDate DATETIME = ''
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATETIME = GETUTCDATE();
	
	
	
	
	SELECT SA.OrganizationId, OI.OrganizationName ,
	(CASE WHEN CT.LookUpName = 'TransactionFee' THEN([dbo].[Fn.TransactionFee.PeriodicSummary.Get]
		(OI.OrganizationId
		, (CASE WHEN SA.EffectiveDate > @FromDate THEN SA.EffectiveDate ELSE @FromDate END)
		, (CASE WHEN SA.EffectiveToDate > @ToDate THEN @ToDate WHEN SA.EffectiveToDate IS NULL THEN @ToDate ELSE SA.EffectiveToDate END)
		,'all') * SAD.CommissionPercent/100 )
			WHEN CT.LookUpName = 'PPNLicense' THEN
			(SELECT 
				ISNULL(SUM(OLPD.BillAmount),0) AS PPNLicense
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
				PaymentStatus PS
				ON PS.PaymentStatusId = OLP.PaymentStatusId
			WHERE
				OLP.OrganizationId = OI.OrganizationId
				AND OLP.PaidDate BETWEEN (CASE WHEN SA.EffectiveDate > @FromDate THEN SA.EffectiveDate ELSE @FromDate END)
												AND (CASE WHEN SA.EffectiveToDate > @ToDate THEN @ToDate WHEN SA.EffectiveToDate IS NULL THEN @ToDate ELSE SA.EffectiveToDate END)
				AND PS.LookupName = 'paid') * SAD.CommissionPercent/100 END) AS AgentCommission
	
	
	
	/*, ([dbo].[Fn.OrgCommission.PeriodicSummary.Get]
		(OI.OrganizationId, (CASE WHEN SA.EffectiveDate > @FromDate THEN SA.EffectiveDate ELSE @FromDate END)
		, (CASE WHEN SA.EffectiveToDate > @ToDate THEN @ToDate ELSE SA.EffectiveToDate END)
		,PP.LookUpName) * SA.CommissionPercent/100) AS AgentCommission*/
	INTO 
		#Tmp_SalesAgent
	FROM
		[dbo].[OrgSalesAgent] SA WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)	 
		ON OI.OrganizationId = SA.OrganizationId
	INNER JOIN
		OrgSalesAgentDtl SAD WITH (NOLOCK)
		ON SAD.OrgSalesAgentId = SA.OrgSalesAgentId
	INNER JOIN
		CommissionType CT WITH (NOLOCK)
		ON CT.Id = SAD.CommissionTypeId
	WHERE
		SA.SalesAgentId = @SalesAgentId
		AND (SA.EffectiveDate BETWEEN @FromDate AND @ToDate
			OR ISNULL(SA.EffectiveToDate,@Curdate) BETWEEN @FromDate AND @ToDate
			OR @FromDate BETWEEN SA.EffectiveDate AND ISNULL(SA.EffectiveToDate,@Curdate)
			OR @ToDate BETWEEN SA.EffectiveDate AND ISNULL(SA.EffectiveToDate,@Curdate));
			
			
	SELECT OrganizationId, OrganizationName, SUM(AgentCommission) AS TotalCommission
	FROM 
		#Tmp_SalesAgent
	GROUP BY 
		OrganizationId, OrganizationName
	ORDER BY OrganizationName
	
	
	
END;