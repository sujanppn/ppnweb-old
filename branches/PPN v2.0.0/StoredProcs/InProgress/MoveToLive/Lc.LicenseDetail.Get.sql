-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
Test: 
[dbo].[Lc.LicenseDetail.Get] @OrgId = 20617
*/
/*
Updated By : Manoj Kumar Shrestha
Updated Date : 29-May-2019
Desc : if Any License in advance is bought by organization then list that AdvanceLicense description
*/
-- =============================================
ALTER PROCEDURE [dbo].[Lc.LicenseDetail.Get]
(
	@OrgId INT
)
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
		@IsTeamLicense					   BIT,
		@OrgLicenseBillId                  INT, @CurDate DATE = GETUTCDATE(), @OrgLicenseAdvanceId INT
		,@HasIntroductoryPlan BIT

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
		@IsTrialUsed=[IsTrialUsed],
		@IsTeamLicense = [OL].[IsTeamLicense],
		@HasIntroductoryPlan = OL.HasIntroductoryPlan
	FROM [OrgLicense] AS [OL]
	LEFT JOIN 
		[OrgLicenseBill] AS [OLB] 
		ON [OL].[OrgLicenseId] = [OLB].[OrgLicenseId]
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
		@IsTrialUsed AS            [IsATrial],
		@IsTeamLicense AS		   [IsTeamLicense],
		@HasIntroductoryPlan AS HasIntroductoryPlan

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
	FROM 
		[OrgLicensePackage] AS [OLP]
	INNER JOIN 
		[PPNPackage] AS [PP] 
		ON [OLP].[PPNPackageId] = [PP].[PPNPackageId]
	WHERE 
		[OLP].[OrgLicenseId] = @OrgLicenseId
		AND OLP.IsActive = 1
		AND PP.IsActive = 1
		
	--======= check if any License in advance is purchased by ORGANIZATION
	IF EXISTS (SELECT 1 FROM OrgLicenseAdvance
				WHERE OrgLicenseId = @OrgLicenseId 
				AND EffectiveDate > @CurDate)
	BEGIN
		SELECT @OrgLicenseAdvanceId = A.OrgLicenseAdvanceId
		FROM
			OrgLicenseAdvance A
		WHERE 
			A.OrgLicenseId = @OrgLicenseId 
			AND A.EffectiveDate > @CurDate
		
		SELECT
			A.OrgLicenseAdvanceId
			,A.OrgLicenseId
			,A.LicenseTypeId
			,A.NumberOfPlayers
			,A.NumberOfPlayerLicense
			,A.EnterpriseLicensePrice
			,A.PaymentFrequency
			,(CASE WHEN A.IsEnterPrise = 1 THEN A.EnterpriseLicensePrice
			   ELSE (SELECT OLB.TotalAmount FROM OrgLicenseBill OLB 
						WHERE OLB.OrgLicenseId = A.OrgLicenseId AND BillFromDate > @CurDate
						AND OLB.IsAdvanceBill = 1)
					   END) AS LicensePrice
			,A.IsPaymentUsingPPN AS PaymentThroughPPN
			,A.EffectiveDate
			,A.ChargePerPlayer
			,A.WithUnlimitedStorage
			,A.HasIntroductoryPlan
		FROM
			OrgLicenseAdvance A
		WHERE 
			A.OrgLicenseAdvanceId = @OrgLicenseAdvanceId	
			
		SELECT [OLP].[PPNPackageId],
			[PP].[PackageName],
			[PP].[LookUpName],
			[PP].[MonthlyFee],
			[PP].[YearlyFee]
		FROM 
			[OrgLicenseAdvancePackage] AS [OLP]
		INNER JOIN 
			[PPNPackage] AS [PP] 
			ON [OLP].[PPNPackageId] = [PP].[PPNPackageId]
		WHERE 
			[OLP].[OrgLicenseAdvanceId] = @OrgLicenseAdvanceId
			AND PP.IsActive = 1
	
	END;
	ELSE
	BEGIN
		SELECT
			NULL AS OrgLicenseAdvanceId
			,NULL AS OrgLicenseId
			,NULL AS LicenseTypeId
			,NULL AS NumberOfPlayers
			,NULL AS NumberOfPlayerLicense
			,NULL AS EnterpriseLicensePrice
			,NULL AS PaymentFrequency
			,NULL AS LicensePrice
			,NULL AS PaymentThroughPPN
			,NULL AS EffectiveDate
			,NULL AS ChargePerPlayer
			,NULL AS WithUnlimitedStorage
			,NULL AS HasIntroductoryPlan
			
		SELECT NULL AS [PPNPackageId],
			NULL AS [PackageName],
			NULL AS [LookUpName],
			NULL AS [MonthlyFee],
			NULL AS [YearlyFee]
			
	END;
				

END
