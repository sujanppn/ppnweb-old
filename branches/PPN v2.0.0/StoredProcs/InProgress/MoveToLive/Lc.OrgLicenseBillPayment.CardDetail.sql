

/* To get Detail of payment card Detail
Created by:      Manoj Kumar Shrestha
Created Date:    31-Aug-2016
Desc:            To Get Data From [dbo].[OrgLicenseBillPayment] , Address, country
Test: 
EXEC [dbo].[Lc.OrgLicenseBillPayment.CardDetail]
	@BillPaymentId = 101
	,@PaymentGUID = null
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[Lc.OrgLicenseBillPayment.CardDetail]
(
	@BillPaymentId	INT = NULL
	,@PaymentGUID	VARCHAR(50) = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @OrgLicensePaymentId INT
	
	SET @OrgLicensePaymentId = @BillPaymentId;

	IF ISNULL(@PaymentGUID,'') <> '' AND ISNULL(@OrgLicensePaymentId,0) = 0
	BEGIN
		SELECT @OrgLicensePaymentId = OrgLicensePaymentId 
		FROM
			[dbo].[OrgLicensePayment]
		WHERE
			PaymentGUID = @PaymentGUID;
	END;

	IF ISNULL(@PaymentGUID,'') = '' AND ISNULL(@OrgLicensePaymentId,0) = 0
		RETURN;
		
	--=========payment billing address, card Detail
	SELECT BP.CardNumber AS CreditCardNumber, BP.CardExpirationYear AS CreditCardExpireYear
		, BP.CardExpirationMonth AS CreditCardExpireMonth, BP.CardCvv2 AS CreditCardCvv2 
		,A.FirstName AS FirstName , A.LastName AS LastName, A.Email AS Email, A.City AS City
		,A.ZipCode AS ZipPostalCode,OI.OrganizationName AS Company,OI.OrganizationName AS OrganizationName, C.CountryName As Country
		,S.StateName AS StateProvince, CAST(BP.PaymentGUID AS VARCHAR(50)) AS OrderGuid
		,A.Address1, C.TwoLetterIsoCode AS CountryTwoLetterIsoCode, BP.BillTotal AS TotalAmount
		,BP.PaymentStatusId AS PaymentStatusId
		,ISNULL(RefundedAmount,0) as refundedAmount
		,BP.MaskedCreditCardNumber
		,BP.CaptureTransactionId
		,BP.AuthorizationTransactionCode
	FROM
		[dbo].[OrgLicensePayment] BP WITH (NOLOCK)
	LEFT JOIN
		[dbo].[Address] A WITH (NOLOCK)
		ON BP.BillingAddressId = A.AddressId
		AND	A.AddressType IS NOT NULL
		AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON BP.OrganizationId = OI.OrganizationId
	--	ON A.OrganizationId = OI.OrganizationId
		AND OI.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Country] C WITH (NOLOCK)
		ON A.CountryId = C.CountryId
		AND C.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] S WITH (NOLOCK)
		ON A.StateId = S.StateId
		AND S.DeletedDate IS NULL
	LEFT JOIN
		(SELECT LP1.OrgLicensePaymentId, SUM(LPR.RefundedAmount) AS RefundedAmount
		FROM
			OrgLicensePaymentRefund LPR
		INNER JOIN
			OrgLicensePayment LP1	
			ON LP1.OrgLicensePaymentId = LPR.OrgLicensePaymentId
		GROUP BY LP1.OrgLicensePaymentId) R
		ON R.OrgLicensePaymentId = BP.OrgLicensePaymentId
	WHERE
		BP.OrgLicensePaymentId = @OrgLicensePaymentId;
		
END;