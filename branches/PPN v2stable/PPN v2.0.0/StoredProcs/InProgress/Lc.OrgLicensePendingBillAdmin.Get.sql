-- ================================================
-- Template generated from Template Explorer using:
-- Create Procedure (New Menu).SQL
--
-- Use the Specify Values for Template Parameters 
-- command (Ctrl-Shift-M) to fill in the parameter 
-- values below.
--
-- This block of comments will not be included in
-- the definition of the procedure.
-- ================================================
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[Lc.OrgLicensePendingBillAdmin.Get]
AS
	    BEGIN
		   SET NOCOUNT ON;

		   SELECT [OI].[OrganizationName],
				[OLB].[BillFromDate],
				[OLB].[BilltoDate],
				[OLB].[TotalAmount]
		   FROM [OrgLicenseBill] AS [OLB]
		   INNER JOIN [OrgLicense] AS [OL] ON [OLB].[OrgLicenseId] = [OL].[OrgLicenseId]
									   AND [OLB].[LicenseRefNo] = [OL].[LicenseRefNo]
		   INNER JOIN [OrganizationInfo] AS [OI] ON [OL].[OrganizationId] = [OI].[OrganizationId]
		   LEFT JOIN [OrgLicensePaymentDtl] AS [OLPD] ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
		   LEFT JOIN [OrgLicensePayment] AS [OLP] ON [OLPD].[OrgLicensePaymentId] = [OLP].[OrgLicensePaymentId]
		   LEFT JOIN [PaymentStatus] AS [PS] ON [PS].[PaymentStatusId] = [OLP].[PaymentStatusId]
		   WHERE [OLB].[Istrial] = 0
			    AND ([PS].[PaymentStatusName] <> 'Paid'
				    OR [PS].[PaymentStatusName] IS NULL)
			    AND ([BillFromDate] IS NOT NULL
				    OR [BilltoDate] IS NOT NULL)
		   ORDER BY [OI].[OrganizationName] ASC
	    END
GO
