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
CREATE PROCEDURE [dbo].[Lc.OrgLicense.ExportToExcel]
(@UserId                      INT=0,
 @OrganizationIdCsv VARCHAR(1000)=''
)
AS
	    BEGIN
		   SET NOCOUNT ON;

		   IF(@UserId = 0
			 AND @OrganizationIdCsv = '')
			  BEGIN
				 RETURN
			  END

		   SELECT [OI].[OrganizationName],
				[LT].[LicenseTypeName],
				[OL].[PaymentFrequency],
				[OLB].[BillFromDate],
				[OLB].[BillToDate],
				[OLB].[TotalAmount],
				[OLB].[IsTrial],
				[PS].[PaymentStatusName],
				[OLP].[PaidDate] AS  [PaidDate],
				STUFF(
					(
					    SELECT CASE
								WHEN [LT].[LicenseTypeName] <> 'Basic'
								THEN ', '+[PP].[PackageName]
								END
					    FROM [OrgLicensePackage] AS [OLP]
					    INNER JOIN [PPNPackage] AS [PP] ON [OLP].[PPNPackageId] = [PP].[PPNPackageId]
					    WHERE [OLP].[OrgLicenseId] = [OL].[OrgLicenseId] FOR XML PATH('')
					), 1, 1, '') AS [Packages]
		   FROM [OrganizationCoach] AS [OC]
		   INNER JOIN [OrganizationInfo] AS [OI] ON [OC].[OrganizationId] = [OI].[OrganizationId]
		   INNER JOIN [OrgLicense] AS [OL] ON [OC].[OrganizationId] = [OL].[OrganizationId]
		   INNER JOIN [LicenseType] AS [LT] ON [OL].[LicenseTypeId] = [LT].[LicenseTypeId]
		   LEFT JOIN [VWOrgLicenseWithLastBill] AS [OLB] ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
		   LEFT JOIN [OrgLicensePaymentDtl] AS [OLPD] ON [OLB].[OrgLicenseBillId] = [OLPD].[OrgLicenseBillId]
		   LEFT JOIN [OrgLicensePayment] AS [OLP] ON [OLPD].[OrgLicensePaymentId] = [OLP].[OrgLicensePaymentId]
		   LEFT JOIN [PaymentStatus] AS [PS] ON [OLP].[PaymentStatusId] = [PS].[PaymentStatusId]
		   WHERE [OC].[UserId] = @UserId
			    OR [OC].[OrganizationId] IN
		   (
			  SELECT [items]
			  FROM [SplitBy](@OrganizationIdCsv, ',')
		   )
		   ORDER BY [OI].[OrganizationName]

	    END
GO
