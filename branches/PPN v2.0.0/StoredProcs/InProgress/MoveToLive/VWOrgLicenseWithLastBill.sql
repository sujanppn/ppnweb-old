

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
SELECT OL.OrgLicenseId, OL.LicenseTypeId, OL.OrganizationId, OL.IsEnterPrise, OL.NumberOfPlayers,OL.NumberOfPlayerLicense
	, OL.IsPaymentUsingPPN,OL.EnterpriseLicensePrice,OL.LicenseCreatedDate
	,OL.IsDirectDeposit,OL.PaymentFrequency,OL.IsActive,OL.InactivatedDate,OL.CancelledDate
	,OL.OrgLicenseBillId, OL.BillFromDate, OL.BillToDate, OL.TotalAmount, OL.Istrial
	,OL.IsNextBillGenerated,OL.IsNotified, OL.LicenseRefNo,OL.IsRegularBill
	,(SELECT Istrial FROM OL AS OL1 WHERE OL1.RowNUmber = 2 AND OL1.OrgLicenseId = OL.OrgLicenseId) AS PrevBillTrial
	,PS.LookupName AS PaymentStatusLookupName
	,PS.PaymentStatusName as PaymentStatusName
FROM OL
LEFT JOIN
	OrgLicensePaymentDtl OPD
	ON OPD.OrgLicenseBillId = OL.OrgLicenseBillId
LEFT JOIN
	OrgLicensePayment OLP
	ON OLP.OrgLicensePaymentId = OPD.OrgLicensePaymentId
LEFT JOIN
	PaymentStatus PS
	ON OLP.PaymentStatusId = PS.PaymentStatusId
WHERE	
	OL.RowNUmber = 1

GO


