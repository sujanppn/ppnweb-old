/*
Created by:      Manoj Kumar Shrestha
Created Date:    04-Aug-2016
Desc:            To Get Data From [dbo].[LicensePayement] 
Test: 
EXEC [dbo].[sp.LicensePayement.GetDetail]
@LicensePaymentId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.LicensePayement.GetDetail]
(
	@LicensePaymentId INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	
	SELECT
		L.LicensePaymentId
		,ISNULL(L.[OrgLicenseBillId],0) AS OrgLicenseBillId
		,ISNULL(L.[OrgLicenseExceedBillId],0) AS OrgLicenseExceedBillId
		,ISNULL(L.[PlayerLicenseBillId],0) AS PlayerLicenseBillId
		,ISNULL(L.[PaidAmt],0.0) AS PaidAmt
		,ISNULL(CONVERT(VARCHAR(10),L.[PaidDate],1),'') AS PaidDate
		, L.PaidBy
		,ISNULL(L.[Remarks],'') AS Remarks
		,ISNULL(L.[PaymentStatus],'') AS PaymentStatus
		,ISNULL(L.[PaymentMethodSystemName],'') AS PaymentMethodSystemName
		,ISNULL(L.[BillingAddressId],0) AS BillingAddressId
		,ISNULL(L.[VatNumber],'') AS VatNumber
		,ISNULL(L.[VatBillNumber],'') AS VatBillNumber
		,ISNULL(L.[VatAmount],0.0) AS VatAmount
		,ISNULL(L.[DiscountAmt],0.0) AS DiscountAmt
		,ISNULL(L.[CardType],'') AS CardType
		,ISNULL(L.[CardName],'') AS CardName
		,ISNULL(L.[CardNumber],'') AS CardNumber
		,ISNULL(L.[MaskedCreditCardNumber],'') AS MaskedCreditCardNumber
		,ISNULL(L.[CardCvv2],'') AS CardCvv2
		,ISNULL(L.[CardExpirationMonth],'') AS CardExpirationMonth
		,ISNULL(L.[CardExpirationYear],'') AS CardExpirationYear
		,ISNULL(L.[AuthorizationTransactionId],'') AS AuthorizationTransactionId
		,ISNULL(L.[AuthorizationTransactionCode],'') AS AuthorizationTransactionCode
		,ISNULL(L.[AuthorizationTransactionResult],'') AS AuthorizationTransactionResult
		,ISNULL(L.[CaptureTransactionId],'') AS CaptureTransactionId
		,ISNULL(L.[CaptureTransactionResult],'') AS CaptureTransactionResult
	FROM
	[dbo].[LicensePayement] L WITH(NOLOCK)
	WHERE 
		L.LicensePaymentId = @LicensePaymentId
		

END
