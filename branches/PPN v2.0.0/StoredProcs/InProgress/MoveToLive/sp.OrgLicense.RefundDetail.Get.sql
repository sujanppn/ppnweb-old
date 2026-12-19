
-- =============================================

/* Get detail of refunded amount of a OrgLicense for notification.
Created by:      Manoj Kumar Shrestha
Created Date:    17-Apr-2019
Desc:            To Get Data From [dbo].[OrgLicensePayment] , OrgLicensePaymentRefund
Test: 

EXEC [dbo].[sp.OrgLicense.RefundDetail.Get]
	@OrgLicensePaymentId  = 42656
	,@PaymentGuid = ''
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.OrgLicense.RefundDetail.Get]
(
	@OrgLicensePaymentId BIGINT = NULL
	, @PaymentGuid varchar(80)=''
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (@OrgLicensePaymentId IS NULL OR @OrgLicensePaymentId =0) AND @PaymentGuid = ''
		RETURN

   SELECT LPR.OrgLicensePaymentId,
		[LPR].[RefundedAmount] AS     [RefundAmount],
		[LPR].[RefundedDate],
		LPR.Remarks AS RefundRemarks,
		LP.PaidDate,
		LP.OrganizationId AS OrgId,
		LP.BillTotal AS PaidAmount,
		OI.OrganizationName,
		OI.EmailAddress AS OrgEmail,
		LP.PaidBy AS RefundedToUserId,
		[RUI].[FullName1] AS          [RefundedToUserName],
		[RUI].[UserEmail] AS          [RefundedToUserEmail],
		LT.LicenseTypeName,
		LT.LookUpName AS LicenseTypeLookUpName
		,'[' + ISNULL(STUFF((SELECT ', ' +  '{"BillFromDate":"' + CAST(CAST(OLB.BillFromDate AS DATE) AS VARCHAR(20)) + '",'
					+ '"BillToDate":"' + CAST(CAST(OLB.BillToDate AS DATE) AS VARCHAR(20)) + '"}'			
			FROM 
				OrgLicensePaymentDtl LPD
			INNER JOIN
				OrgLicenseBill OLB
				ON OLB.OrgLicenseBillId = LPD.OrgLicenseBillId
			WHERE 
				LPD.OrgLicensePaymentId = LP.OrgLicensePaymentId
			ORDER BY OLB.BillFromDate
			FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'
			), 1, 2,''),'') + ']' AS BillsOf
	FROM 
		[OrgLicensePaymentRefund] AS LPR
	INNER JOIN 
		[OrgLicensePayment] AS LP 
		ON LP.[OrgLicensePaymentId] = LPR.[OrgLicensePaymentId]
	INNER JOIN
		OrgLicense OL
		ON OL.OrganizationId = LP.OrganizationId
	INNER JOIN
		LicenseType LT
		ON LT.LicenseTypeId = OL.LicenseTypeId
	
	INNER JOIN 
		[OrganizationInfo] AS [OI] 
		ON LP.OrganizationId = [OI].[OrganizationId]
	LEFT JOIN 
		[VW_UserProfile] AS [RUI] 
		ON LP.[PaidBy] = [RUI].[UserId]
	WHERE 
		LP.[OrgLicensePaymentId] = @OrgLicensePaymentId 
		OR cast(LP.PaymentGUID as varchar(80)) = @PaymentGuid
END;
