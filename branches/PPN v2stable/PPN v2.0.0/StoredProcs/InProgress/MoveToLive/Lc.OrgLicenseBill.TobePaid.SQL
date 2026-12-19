

/*THIS PROCEDURE IS USED TO List orgLicensebill which is not paid 
@Created By: Manoj Kumar Shrestha
Created Date:  13-Jul-2017
Test: 
EXEC  [dbo].[Lc.OrgLicenseBill.TobePaid] 
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.OrgLicenseBill.TobePaid]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	 
	-- GET ALL THE BILL WHICH IS NOT PAID YET
	SELECT OLB.OrgLicenseBillId AS Id, CAST((CASE WHEN C.Id IS NOT NULL THEN 1 ELSE 0 END) AS BIT) HasCreditCard
	FROM
		[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgLicense] OL WITH (NOLOCK)
		ON OL.OrgLicenseId = OLB.OrgLicenseId
	INNER JOIN 
		OrganizationInfo AS OI 
		ON OL.OrganizationId = OI.OrganizationId
	LEFT JOIN
		[dbo].[OrgLicensePaymentDtl] OLPD WITH (NOLOCK)
		ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
	LEFT JOIN
		[dbo].[OrgLicensePayment] OLP WITH (NOLOCK)
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
	LEFT JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON PS.PaymentStatusId = OLP.PaymentStatusId
	LEFT JOIN
		[dbo].[CardNumber] C WITH (NOLOCK)
		--ON C.OrganizationId = OL.OrganizationId AND C.UserId = OI.UserId
		ON C.OrganizationId = OL.OrganizationId AND C.IsPrimary = 1
	WHERE
		--ISNULL(OLB.AutoPaymentTries,0) = 0
		OLB.TotalAmount > 0
		AND @CurDateTime BETWEEN OLB.BillFromDate AND DATEADD(DD,5,OLB.BillFromDate)
		AND OL.CancelledDate IS NULL
		AND (OLPD.OrgLicensePaymentDtlId IS NULL OR PS.LookUpName IN ('pending','cancel'))
	ORDER BY
		OLB.BillFromDate;
	
		

END;