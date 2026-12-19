-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 
-- Description:	Get all paid bill details.
-- =============================================
ALTER PROCEDURE [dbo].[LC.OrgLicense.PaidBills]
AS
	    BEGIN
		   SET NOCOUNT ON;
		   SELECT [OI].[OrganizationName],
				OLP.OrgLicensePaymentId,
				OLP.PaymentGUID,
				OI.OrganizationId,
				OLB.OrgLicenseBillId,
				[OLB].[BillFromDate],
				[OLB].[BillToDate],
				[OLB].[TotalAmount] AS [BillAmount],
				[OLP].[BillTotal] AS   [PaidAmount],
				[OLP].[PaidDate] AS    [PaidDate],
				CASE
				    WHEN [OLP].[PaymentMethodSystemName] = 'CreditCard'
				    THEN 'Credit Card'
				    ELSE [OLP].[PaymentMethodSystemName]
				    END AS             [PaymentBy],
				[PS].[PaymentStatusName],
				OLPD.RefundedAmount AS RefundedAmount,
				OLPD.RefundedDate AS RefundedDate,
				OLPD.RefundedBy AS RefundedBy,
				OLPD.RefundRemarks AS RefundRemarks
		   FROM [OrganizationInfo] AS [OI]
		   INNER JOIN [OrgLicense] AS [OL] ON [OL].[OrganizationId] = [OI].[OrganizationId]
		   INNER JOIN [OrgLicenseBill] AS [OLB] ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
										   AND [OL].[LicenseRefNo] = [OLB].[LicenseRefNo]
		   INNER JOIN [OrgLicensePaymentDtl] AS [OLPD] ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
		   INNER JOIN [OrgLicensePayment] AS [OLP] ON [OLPD].[OrgLicensePaymentId] = [OLP].[OrgLicensePaymentId]
		   INNER JOIN [PaymentStatus] AS [PS] ON [OLP].[PaymentStatusId] = [PS].[PaymentStatusId]
		   WHERE [PS].[LookupName] IN ('Paid','Refunded')
		   ORDER BY [OrganizationName]
	    END
