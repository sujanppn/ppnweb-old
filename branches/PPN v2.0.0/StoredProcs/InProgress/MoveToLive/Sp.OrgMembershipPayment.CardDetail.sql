

/* To get Detail of payment card Detail (OrgMembership Payment)
Created by:      Manoj Kumar Shrestha
Created Date:    30-Mar-2017
Desc:            To Get Data From [dbo].[OrgMembershipPayment] , Address, country
Test: 
EXEC [dbo].[Sp.OrgMembershipPayment.CardDetail]
	@OrgMembershipPaymentId = 28
	,@PaymentGUID = null
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Sp.OrgMembershipPayment.CardDetail]
(
	@OrgMembershipPaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@OrgMembershipPaymentId,0) = 0
	BEGIN
		SELECT @OrgMembershipPaymentId = OrgMembershipPaymentId 
		FROM
			[dbo].[OrgMembershipPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@OrgMembershipPaymentId,0) = 0
		RETURN;
		
	--=========payment billing address, card Detail
	SELECT OMP.CardNumber AS CreditCardNumber, OMP.CardExpirationYear AS CreditCardExpireYear
		, OMP.CardExpirationMonth AS CreditCardExpireMonth, OMP.CardCvv2 AS CreditCardCvv2 
		,A.FirstName AS FirstName , A.LastName AS LastName, A.Email AS Email, A.City AS City
		,A.ZipCode AS ZipPostalCode,OI.OrganizationName AS Company,  C.CountryName As Country
		,S.StateName AS StateProvince
		,S.Abbreviation AS StateProvinceAbbreviation
		, CAST(OMP.PaymentGUID AS VARCHAR(50)) AS OrderGuid
		,A.Address1, C.TwoLetterIsoCode AS CountryTwoLetterIsoCode
		,OMP.PaidAmount AS TotalAmount
		,OMP.PaymentStatusId AS PaymentStatusId
		, OMP.CaptureTransactionId AS CaptureTransactionId
		,OMP.AuthorizationTransactionCode AS  AuthorizationTransactionCode
		, OMP.MaskedCreditCardNumber AS MaskedCreditCardNumber
		,OMC.FeeCategory AS Title
		,OMR.OrganizationId AS OrganizationId
	FROM
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	INNER JOIN
		OrgMembershipBill OMB
		ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
	INNER JOIN
		OrgMembershipRegistration OMR
		ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
	INNER JOIN
		OrgMembershipFeeCategory OMC
		ON OMC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
	LEFT JOIN
		[dbo].[Address] A WITH (NOLOCK)
		ON OMP.BillingAddressId = A.AddressId
		AND	A.AddressType IS NOT NULL
		AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON A.OrganizationId = OI.OrganizationId
		AND OI.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Country] C WITH (NOLOCK)
		ON A.CountryId = C.CountryId
		AND C.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] S WITH (NOLOCK)
		ON A.StateId = S.StateId
		AND S.DeletedDate IS NULL
	WHERE
		OMP.OrgMembershipPaymentId = @OrgMembershipPaymentId;
		
END;