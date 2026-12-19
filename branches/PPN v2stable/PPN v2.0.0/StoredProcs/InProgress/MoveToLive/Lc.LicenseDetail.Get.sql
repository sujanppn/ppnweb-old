
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
Test: 
[dbo].[Lc.LicenseDetail.Get] @OrgId = 113
*/

-- =============================================
ALTER PROCEDURE [dbo].[Lc.LicenseDetail.Get](@OrgId INT)
AS
	    BEGIN
		   SET NOCOUNT ON;

		   DECLARE @OrgLicenseId                      INT,
				 @LicenseTypeId                     INT,
				 @NumberOfPlayers                   INT,
				 @NumberOfPlayerLicense             INT,
				 @EnterpriseLicensePrice DECIMAL(17, 2),
				 @PaymentFrequency          VARCHAR(30),
				 @LicensePrice           DECIMAL(17, 2),
				 @PaymentThroughPPN                 BIT,
				 @IsTrialUsed                       BIT,
				 @OrgLicenseBillId                  INT

		   SELECT @OrgLicenseId=[OL].[OrgLicenseId],
				@LicenseTypeId=[OL].[LicenseTypeId],
				@NumberOfPlayers=[NumberOfPlayers],
				@NumberOfPlayerLicense=[NumberOfPlayerLicense],
				@EnterpriseLicensePrice=[EnterpriseLicensePrice],
				@PaymentFrequency=[PaymentFrequency],
				@LicensePrice=CASE
							   WHEN [OL].[IsEnterPrise] = 1
							   THEN [OL].[EnterpriseLicensePrice]
							   ELSE [OLB].[TotalAmount]
							   END,
				@PaymentThroughPPN=[IsPaymentUsingPPN],
				@IsTrialUsed=[IsTrialUsed]
		   FROM [OrgLicense] AS [OL]
		   LEFT JOIN [OrgLicenseBill] AS [OLB] ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
		   WHERE [OrganizationId] = @OrgId

		   SELECT @OrgLicenseId AS           [OrgLicenseId],
				@OrgId AS                  [OrganizationId],
				@LicenseTypeId AS          [LicenseTypeId],
				@NumberOfPlayers AS        [NumberOfPlayers],
				@NumberOfPlayerLicense AS  [NumberOfPlayerLicense],
				@EnterpriseLicensePrice AS [EnterpriseLicensePrice],
				@PaymentFrequency AS       [PaymentFrequency],
				@LicensePrice AS           [LicensePrice],
				@PaymentThroughPPN AS      [PaymentThroughPPN],
				@IsTrialUsed AS            [IsATrial]

		   SELECT TOP 1 @OrgLicenseBillId=[OrgLicenseBillId]
		   FROM [OrgLicenseBill]
		   WHERE [OrgLicenseId] = @OrgLicenseId

-- Get all the packages related to OrgLicense
		   SELECT [OLP].[PPNPackageId],
				[PP].[PackageName],
				[PP].[LookUpName],
				[PP].[MonthlyFee],
				[PP].[YearlyFee],
				[PP].[IsActive]
		   FROM [OrgLicensePackage] AS [OLP]
		   INNER JOIN [PPNPackage] AS [PP] ON [OLP].[PPNPackageId] = [PP].[PPNPackageId]
		   WHERE [OLP].[OrgLicenseId] = @OrgLicenseId
		   AND OLP.IsActive = 1
		   AND PP.IsActive = 1

	    END
