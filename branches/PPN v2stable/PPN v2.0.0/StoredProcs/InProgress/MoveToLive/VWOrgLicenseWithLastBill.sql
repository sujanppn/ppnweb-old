ALTER VIEW [dbo].[VWOrgLicenseWithLastBill]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OLB.BillFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.IsEnterPrise,O.NumberOfPlayers,O.NumberOfPlayerLicense
	, O.IsPaymentUsingPPN, O.EnterpriseLicensePrice, O.CreatedDate AS LicenseCreatedDate
	,O.IsDirectDeposit, O.PaymentFrequency, O.IsActive, O.InactivatedDate, O.CancelledDate
	,OLB.OrgLicenseBillId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount, OLB.Istrial
	,OLB.IsNextBillGenerated, OLB.IsNotified, O.LicenseRefNo,OLB.IsRegularBill	
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON O.OrgLicenseId = OLB.OrgLicenseId
	AND O.LicenseRefNo = OLB.LicenseRefNo	
WHERE
	ISNULL(InActivatedDate, GETUTCDATE()) >= GETUTCDATE()
	AND OLB.IsRegularBill = 1
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise, NumberOfPlayers,NumberOfPlayerLicense
	, IsPaymentUsingPPN,EnterpriseLicensePrice,LicenseCreatedDate
	,IsDirectDeposit,PaymentFrequency,IsActive,InactivatedDate,CancelledDate
	,OrgLicenseBillId, BillFromDate, BillToDate, TotalAmount, Istrial
	,IsNextBillGenerated,IsNotified, LicenseRefNo,IsRegularBill
FROM OL
WHERE	
	OL.RowNUmber = 1
GO


