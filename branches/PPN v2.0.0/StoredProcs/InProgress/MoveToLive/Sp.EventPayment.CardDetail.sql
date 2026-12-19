/* To get Detail of payment card Detail
Created by:      Manoj Kumar Shrestha
Created Date:    20-Sep-2016
Desc:            To Get Data From [dbo].[EventPayment] , Address, country
Test: 
EXEC [dbo].[sp.EventPayment.CardDetail]
	@EventPaymentId = 28
	,@PaymentGUID = null
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Sp.EventPayment.CardDetail]
(
	@EventPaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@EventPaymentId,0) = 0
	BEGIN
		SELECT @EventPaymentId = EventPaymentId 
		FROM
			[dbo].[EventPayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@EventPaymentId,0) = 0
		RETURN;
		
	--=========payment billing address, card Detail
	SELECT EP.CardNumber AS CreditCardNumber, EP.CardExpirationYear AS CreditCardExpireYear
		, EP.CardExpirationMonth AS CreditCardExpireMonth, EP.CardCvv2 AS CreditCardCvv2 
		,A.FirstName AS FirstName , A.LastName AS LastName, A.Email AS Email, A.City AS City
		,A.ZipCode AS ZipPostalCode,OI.OrganizationName AS Company,  C.CountryName As Country
		,S.StateName AS StateProvince
		,S.Abbreviation AS StateProvinceAbbreviation
		, CAST(EP.PaymentGUID AS VARCHAR(50)) AS OrderGuid
		,A.Address1, C.TwoLetterIsoCode AS CountryTwoLetterIsoCode
		,EP.CheckOutPrice AS TotalAmount
		,EP.PaymentStatusId AS PaymentStatusId
		, EP.CaptureTransactionId AS CaptureTransactionId
		,EP.AuthorizationTransactionCode AS  AuthorizationTransactionCode
		, EP.MaskedCreditCardNumber AS MaskedCreditCardNumber
		, ISNULL(EP.RefundedAmount,0) AS RefundedAmount
		,EP.IsSettled AS IsSettled
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	LEFT JOIN
		[dbo].[Address] A WITH (NOLOCK)
		ON EP.BillingAddressId = A.AddressId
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
		EP.EventPaymentId = @EventPaymentId;
		
END;