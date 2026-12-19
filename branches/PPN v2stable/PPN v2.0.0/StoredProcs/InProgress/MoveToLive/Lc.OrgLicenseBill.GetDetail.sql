

/* THIS PROCEDURE IS USED TO get all the bill list of organization
Created by:      Manoj Kumar Shrestha
Created Date:    19-Jul-2017
Desc:            get data from [dbo].[OrgLicense] , OrgLicenseBill, OrgLicenseBillDtl
Test: 
EXEC [dbo].[Lc.OrgLicenseBill.GetDetail]
	@OrgLicenseBillId	 = 383
	,@RequestingUserId	 = 0
	,@IsSystemRequest	 = 0



*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicenseBill.GetDetail]
(
	@OrgLicenseBillId	INT = 0
	,@RequestingUserId	INT = 0
	,@IsSystemRequest	BIT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- selecting master table (orgLicenseBill)
	SELECT OLB.OrgLicenseBillId AS BillId, OLB.OrgLicenseId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount
		,OLB.CreatedDate AS BillCreatedDate, cast(OLB.IsTrial as bit) as IsTrial
		,(CASE WHEN OLPD.OrgLicensePaymentDtlId IS NULL THEN 'Not Paid' ELSE PS.PaymentStatusName END) AS BillState
		, PS.PaymentStatusId AS PaymentStatusId
		,cast((CASE WHEN PS.LookUpName = 'pending' OR OLP.OrgLicensePaymentId IS NULL  THEN 1 ELSE 0 END) AS BIT ) IsDueBill
		, OL.PaymentFrequency
		, OI.OrganizationId
		,OI.OrganizationName
		,LT.LicenseTypeId
		,LT.LicenseTypeName	
		,UP.UserId AS OrgOwnerId
		,UP.FullName
		,UP.UserEmail
		,OI.EmailAddress AS OrgEmail	
		,OI.ProfilePhoto AS OrgLogo
		,OI.PhoneNumber AS OrganizationPhoneNumber
		,A.Address1 AS BillingAddress1
		,A.Address2 AS BillingAddress2
		,A.PhoneNumber AS BillingPhoneNumber
		, A.CountryName As BillingCountry
		,A.TwoLetterIsoCode AS BillingCountryTwoLetterIsoCode
		,A.StateName AS BillingStateProvince		
		,A.Email AS BillingEmailAddress
		, A.City AS BillingCity
		,A.ZipCode AS BillingZipPostalCode
		
		,A1.Address1 AS OrganizationAddress1
		,A1.Address2 AS OrganizationAddress2
		,A1.PhoneNumber AS OrganizationPhoneNumber
		, A1.CountryName As OrganizationCountry
		,A1.TwoLetterIsoCode AS OrganizationCountryTwoLetterIsoCode
		,A1.StateName AS OrganizationStateProvince		
		,A1.Email AS OrganizationEmailAddress
		, A1.City AS OrganizationCity
		,A1.ZipCode AS OrganizationZipPostalCode
	FROM
		[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgLicense] OL WITH (NOLOCK)
		ON OLB.OrgLicenseId = OL.OrgLicenseId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OL.OrganizationId
		AND OI.DeletedDate IS NULL
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = OL.LicenseTypeId
	LEFT JOIN
		[dbo].[VWOrgAddress] A WITH (NOLOCK)
		ON OI.OrganizationId = A.OrganizationId
		AND	A.AddressType = 2 -- billing type
	LEFT JOIN
		[dbo].[VWOrgAddress] A1 WITH (NOLOCK)
		ON OI.OrganizationId = A1.OrganizationId
		AND	A1.AddressType IS NULL -- Organization address
    LEFT JOIN
	   VW_UserProfile UP
	   ON OI.UserId = UP.UserId
	LEFT JOIN
		OrgLicensePaymentDtl OLPD
		ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
	LEFT JOIN
		OrgLicensePayment OLP
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
	LEFT JOIN
		PaymentStatus PS WITH (NOLOCK)
		ON PS.PaymentStatusId = OLP.PaymentStatusId
	WHERE 
		OLB.OrgLicenseBillId = @OrgLicenseBillId ;
	
	-- SELECTING DETAIL TABLE (OrgLicenseBillDtl)
	SELECT OLBD.OrgLicenseBillDtlId, OLBD.BillFor, ISNULL(OLBD.Quantity,1) AS Quantity, OLBD.TotalAmount
	, (CASE WHEN P.PPNPackageId IS NOT NULL THEN P.PackageName  
	WHEN OLBD.BillFor = 'Number Of Player License' THEN 'Player License' + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')'
	ELSE OLBD.BillFor + ' (' +CAST(OLBD.Quantity AS VARCHAR(10))+')' END) AS BillDescription
	FROM 
		OrgLicenseBillDtl OLBD WITH (NOLOCK)
	LEFT JOIN
		PPNPackage P
		ON P.LookupName = OLBD.BillFor 
	WHERE
		OLBD.OrgLicenseBillId = @OrgLicenseBillId
		AND OLBD.BillFor NOT IN('NumberOfPlayers','Number Of Players');

END;
		