
/* get the Membership Bill Detail
Created by:      Manoj Kumar Shrestha
Created Date:    3-Aug-2017
Desc:            To Get Data From [dbo].[OrgMembershipRegistration], OrgMembershipBill
Test: 
EXEC [dbo].[sp.OrgMembershipBill.Getdetail]
	@OrgMembershipBillId = 580
	,@OrgMembershipPaymentId = 0
	,@RequestingUserId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.GetDetail]
(
	@OrgMembershipBillId INT = 0
	,@OrgMembershipPaymentId INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	

	SELECT OMB.OrgMembershipBillId AS OrgMembershipBillId
		,OI.OrganizationId AS OrganizationId
		,OI.OrganizationName As OrganizationName
		,UI.UserId AS UserId
		, (UI.Fullname) AS PlayerName
		,UI.UserEmail AS PlayerEmail
		,OMC.ShortName AS MembershipFeeCategory 
		,MT.MembershipTypeName AS MembershipTypeName
		,OMR.EffectiveDate AS MembershipFromDate
		,OMR.EffectiveToDate AS MembershipToDate
		,OMR.TCandCCPaidByPlayer AS TCandCCPaidByPlayer
		,OMB.FromDate AS BillFromDate
		,OMB.ToDate AS BillToDate
		,OMB.MembershipFee AS MembershipFee
		,OMB.DiscountAmt AS DiscountAmt
		,OMB.TaxAmt AS TaxAmt
		,OMB.TransactionFee AS TransactionFee
		,OMB.CreditCardFee AS CreditCardFee
		,OMB.TotalAmt AS BillTotalAmt
		, ISNULL(OMB.BillDueDate, OMB.FromDate) AS BillDueDate
		,OMB.Remarks AS Remarks
		,OMP.PaidAmount AS PaidAmount
		,OMP.PaidDate AS PaidDate
		,OMP.PaymentMethodSystemName AS PaymentMethodSystemName
		,OMP.CardType AS CardType
		,OMP.CardName AS CardName
		,OMP.MaskedCreditCardNumber AS MaskedCreditCardNumber
		,ISNULL(OMP.CaptureTransactionId, OMP.AuthorizationTransactionId) AS CaptureTransactionId		
	FROM
		[dbo].[OrgMembershipFeeCategory] OMC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
		ON OMR.OrgMembershipFeeCategoryId = OMC.OrgMembershipFeeCategoryId
	INNER JOIN
		[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
		ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
	INNER JOIN
		[dbo].[MembershipType] MT WITH (NOLOCK)
		ON MT.MembershipTypeId = OMR.MembershipTypeId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OMR.OrganizationId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON UI.UserId = OMR.UserId
	LEFT JOIN
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
		ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
		AND OMP.OrgMembershipPaymentId = (CASE WHEN ISNULL(@OrgMembershipPaymentId,0) = 0 THEN OMP.OrgMembershipPaymentId ELSE @OrgMembershipPaymentId END)
	WHERE
		OMB.OrgMembershipBillId =  @OrgMembershipBillId ;		

	
END
