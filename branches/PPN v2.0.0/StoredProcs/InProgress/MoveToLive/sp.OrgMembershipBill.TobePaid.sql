/*THIS PROCEDURE IS USED TO List OrgMembershipBill which is not paid 
@Created By: Manoj Kumar Shrestha
Created Date:  13-Jul-2017
Test: 
EXEC  [dbo].[sp.OrgMembershipBill.TobePaid] 
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 25-Feb-2019
Desc: only auto payment enabled bill will be displayed for to be paid List
*/


ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.TobePaid]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	 
	-- GET ALL THE BILL WHICH IS NOT PAID YET
	SELECT OMB.OrgMembershipBillId AS Id, CAST((CASE WHEN C.Id IS NOT NULL THEN 1 ELSE 0 END) AS BIT) HasCreditCard
		, CAST(ISNULL(OMS.EnableAutoPayment,0) AS BIT) AS EnableAutoPayment
	FROM
		[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
		ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
	INNER JOIN
		OrgLicense OL
		ON OMR.OrganizationId = OL.OrganizationId
	INNER JOIN	
		VW_OrgMembershipBillDueAmt MDA
		ON  MDA.OrgMembershipBillId = OMB.OrgMembershipBillId
	LEFT JOIN
		OrgMembershipPaymentSetting OMS
		ON OMS.OrganizationId = OMR.OrganizationId
	/*LEFT JOIN
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
		ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
	LEFT JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON PS.PaymentStatusId = OMP.PaymentStatusId*/
	LEFT JOIN
		[dbo].[CardNumber] C WITH (NOLOCK)
		ON C.UserId = OMR.UserId
	WHERE
		--ISNULL(OMB.AutoPaymentTries,0) = 0
		--AND ISNULL(OMB.IsNotified,0) = 0
		@CurDateTime BETWEEN  OMB.FromDate AND DATEADD(DD,5,OMB.FromDate) -- DATEADD(DD,-5,OMB.FromDate)  AND OMB.FromDate
		AND OMS.EnableAutoPayment = 1
		AND OMB.TotalAmt > 0 
		AND MDA.BillDueAmount > 0
		AND OL.CancelledDate IS NULL 
		/*AND (OMP.OrgMembershipPaymentId IS NULL OR (OMP.PaymentMethodSystemName= 'creditcard' and PS.LookUpName IN ('pending','cancel'))
				OR (OMP.PaymentMethodSystemName= 'cashcheck' and PS.LookUpName IN ('cancel')))*/
	ORDER BY
		OMB.FromDate;
	
		

END;