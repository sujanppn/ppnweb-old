

/* List the Organization whose License to be downgraded (if user does not pays Last bill with in 7 days from bill generated date)
Created by:      Manoj Kumar Shrestha
Created Date:    1-Aug-2017
Desc:            To Get Data From [dbo].[OrgLicense], VWOrgLicenseWithLastBill
Test: 
EXEC [dbo].[Lc.OrgLicense.TobeDowngraded]
	@RequestingUserId = 0
	,@IsSystemRequest = 1
*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 25-Jan-2018
Desc: IF First Bill of Orglicense License (with matched LicenseRefNo) is Paid then License will not be downgrade
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicense.TobeDowngraded]
(
	@RequestingUserId INT=0,
	@IsSystemRequest  BIT=0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurDate DATE=GETUTCDATE();

	-- Organization whose Last bill is not paid  OR In case of License is inactivated
	SELECT [LB].[OrganizationId],
		[LB].[OrgLicenseId],
		[OI].[OrganizationName],
		[OI].[EmailAddress] AS                            [OrganizationEmail],
		[OI].[UserId] AS                                  [OrgOwnerUserId],
		Concat([UI].[FirstName], ' ', [UI].[LastName]) AS [OrgOwnerFullName],
		[UI].[UserEmail] AS                               [OrgOwnerEmailAddress],
		[LB].[OrgLicenseBillId],
		[LB].[IsNotified] AS                              [IsBillNotified],
		[LB].[BillFromDate],
		[LB].[BillToDate],
		[LB].[TotalAmount],
		[LB].[InActivatedDate]
	FROM [VWOrgLicenseWithLastBill] AS [LB]
	INNER JOIN [dbo].[OrganizationInfo] AS [OI] ON [OI].[OrganizationId] = [LB].[OrganizationId]
	INNER JOIN [dbo].[UserInfo] AS [UI] ON [UI].[UserId] = [OI].[UserId]
	INNER JOIN
		VWCurOrgLicenseFirstBill FB
		ON LB.OrgLicenseId = FB.OrgLicenseId
		AND LB.LicenseRefNo = FB.LicenseRefNo
	LEFT JOIN
		OrgLicensePaymentDtl LPD
		ON lpd.OrgLicenseBillId = FB.OrgLicenseBillId
	LEFT JOIN 
		OrgLicensePayment LP
		ON LP.OrgLicensePaymentId = LPD.OrgLicensePaymentId
	LEFT JOIN
		PaymentStatus PS
		ON ps.PaymentStatusId = LP.PaymentStatusId	
	LEFT JOIN 
		[dbo].[OrgLicensePaymentDtl] AS [OLPD] 
		ON [OLPD].[OrgLicenseBillId] = [LB].[OrgLicenseBillId]
	LEFT JOIN
		VWCurOrgLicenseFirstBill FB1
		ON LB.OrgLicenseBillId = FB1.OrgLicenseBillId
	WHERE ISNULL([LB].[IsTrial], 0) <> 1
		AND @CurDate > (CASE WHEN FB1.OrgLicenseBillId IS NOT NULL THEN CAST(DATEADD([DD], 7, [LB].[BillFromDate]) AS DATE) 
						ELSE CAST(DATEADD([DD], 1, [LB].[BillFromDate]) AS DATE) END)
		--AND LB.InActivatedDate IS NULL		
		AND ISNULL(IsEnterPrise,0) <> 1 
		AND (PS.PaymentStatusId IS NULL
			OR  PS.LookupName <> 'paid')
		AND ([OLPD].[OrgLicensePaymentDtlId] IS NULL
			OR [LB].[InActivatedDate] IS NOT NULL)
		--AND 1 = (CASE WHEN IsEnterPrise = 1  AND EnterpriseLicensePrice = 0 THEN 0 ELSE 1 END)
		--AND 1 = (CASE WHEN IsEnterPrise = 1  AND EnterpriseLicensePrice > 0 THEN 0 ELSE 1 END)
			    
	

END;