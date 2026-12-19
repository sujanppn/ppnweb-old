/*
Created by:      Manoj Kumar Shrestha
Created Date:    21-Jun-2017
Desc:            To Get Data From [dbo].[OrgLicense] 
Test: 
EXEC [dbo].[sp.OrgLicense.Get]
@OrgLicenseId = 306
,@OrganizationId = 0
,@LicenseTypeId = 0
,@RequestingUserId = 2
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicense.Get]
(
	@OrgLicenseId INT = 0
	,@OrganizationId INT = 0
	,@LicenseTypeId INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	


	SELECT
		ISNULL(O.[OrgLicenseId],0) AS OrgLicenseId
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		, OI.OrganizationName
		,ISNULL(O.[LicenseTypeId],0) AS LicenseTypeId
		, LT.LicenseTypeName
		,ISNULL(O.[IsEnterPrise],1) AS IsEnterPrise
		,O.[CreatedDate] AS CreatedDate
		,O.[UpdatedDate] AS UpdatedDate
		,ISNULL(O.[NumberOfPlayers],0) AS NumberOfPlayers
		,ISNULL(O.[IsPaymentUsingPPN],1) AS IsPaymentUsingPPN
		,ISNULL(O.[IsDirectDeposit],1) AS IsDirectDeposit
		,ISNULL(O.[PaymentFrequency],'') AS PaymentFrequency
		,ISNULL(O.[IsActive],1) AS IsActive
		,O.[InactivatedDate] AS InactivatedDate
		,ISNULL(O.[HasIntroductoryPlan],1) AS HasIntroductoryPlan
		,ISNULL(O.[HasLifeTimeIntroductoryPlan],1) AS HasLifeTimeIntroductoryPlan
		,O.[IntroductoryPlanCancelDate] AS IntroductoryPlanCancelDate
		,ISNULL(O.[IsTrialUsed],1) AS IsTrialUsed
		,ISNULL(O.[NumberOfPlayerLicense],0) AS NumberOfPlayerLicense
		,O.EnterpriseLicensePrice AS EnterpriseLicensePrice
	
	--INTO #TBL_OrgLicense
	FROM 
		[dbo].[OrgLicense] O WITH(NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = O.OrganizationId
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = O.LicenseTypeId
	WHERE
		O.OrganizationId =  CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN O.OrganizationId ELSE @OrganizationId END
		AND O.LicenseTypeId = CASE WHEN ISNULL(@LicenseTypeId,0) = 0 THEN O.LicenseTypeId ELSE @LicenseTypeId END
		AND O.OrgLicenseId = CASE WHEN ISNULL(@OrgLicenseId,0) = 0 THEN O.OrgLicenseId ELSE @OrgLicenseId END
		AND O.IsActive = 1
		
		
	SELECT LP.OrgLicensePackageId, LP.OrgLicenseId, LP.PPNPackageId, P.PackageName, P.LookupName AS PackageLookupName
	FROM
		OrgLicensePackage LP WITH(NOLOCK)
	INNER JOIN
		[dbo].[OrgLicense] O WITH(NOLOCK)
		ON O.OrgLicenseId = LP.OrgLicenseId	
	INNER JOIN
		PPNPackage P WITH(NOLOCK)
		ON P.PPNPackageId = LP.PPNPackageId
	WHERE
		O.OrganizationId =  CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN O.OrganizationId ELSE @OrganizationId END
		AND O.LicenseTypeId = CASE WHEN ISNULL(@LicenseTypeId,0) = 0 THEN O.LicenseTypeId ELSE @LicenseTypeId END
		AND O.OrgLicenseId = CASE WHEN ISNULL(@OrgLicenseId,0) = 0 THEN O.OrgLicenseId ELSE @OrgLicenseId END
		AND O.IsActive = 1
	ORDER BY LP.OrgLicenseId 

	--SELECT * FROM #TBL_OrgLicense
	 
	--DROP TABLE #TBL_OrgLicense;
END
