
-- =============================================

/* Get detail of refunded amount of a OrgMembership for notification.
Created by:      Manoj Kumar Shrestha
Created Date:    17-Apr-2019
Desc:            To Get Data From [dbo].[OrgMembershipPayment] , OrgMembershipRefund
Test: 

EXEC [dbo].[sp.OrgMembership.RefundDetail.Get]
	@OrgMembershipPaymentId  = 2017
	,@PaymentGuid = ''
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.OrgMembership.RefundDetail.Get]
(
	@OrgMembershipPaymentId BIGINT = NULL
	, @PaymentGuid varchar(80)=''
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (@OrgMembershipPaymentId IS NULL OR @OrgMembershipPaymentId =0) AND @PaymentGuid = ''
		RETURN

   SELECT MPR.[OrgMembershipPaymentId],
		[MPR].[RefundedAmount] AS     [RefundAmount],
		[MPR].[RefundedDate],
		OMR.UserId AS         [RefundedByUserId], -- player who has taken the membership
		[UI].[FullName1] AS           [RefundedByUsername],
		[UI].[UserEmail] AS           [RefundedByUserEmail],
		OMR.OrganizationId AS [OrgId],
		[OI].[OrganizationName],
		MB.FromDate AS BillFromDate
		,MB.ToDate AS BillToDate 	
		,MB.TotalAmt AS BillAmount
		,(MP.BillAmount + MP.TransactionFee + MP.CreditCardFee) AS TotalAmountPaidByPlayer
		,MP.PaidDate
		,MFC.FeeCategory
		,[OI].[EmailAddress] AS        [OrgEmail],
		[MP].[PaidBy] AS              [RefundedToUserId],  -- user who paid the memberhsip fee for the player
		[RUI].[FullName1] AS          [RefundedToUserName],
		[RUI].[UserEmail] AS          [RefundedToUserEmail]
	FROM 
		[OrgMembershipPaymentRefund] AS [MPR]
	INNER JOIN 
		[OrgMembershipPayment] AS [MP] 
		ON [MPR].[OrgMembershipPaymentId] = [MP].[OrgMembershipPaymentId]
	INNER JOIN 
		[OrgMembershipBill] AS [MB] 
		ON MB.OrgmembershipBillId = MP.OrgMembershipBillId
	INNER JOIN
		OrgMembershipRegistration OMR
		ON OMR.OrgMembershipRegistrationId = MB.OrgMembershipRegistrationId
	INNER JOIN
		OrgMembershipFeeCategory MFC
		ON MFC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
	INNER JOIN 
		[VW_UserProfile] AS [UI] 
		ON OMR.UserId = [UI].[UserId]
	INNER JOIN 
		[OrganizationInfo] AS [OI] 
		ON OMR.OrganizationId = [OI].[OrganizationId]
	LEFT JOIN 
		[VW_UserProfile] AS [RUI] 
		ON [MP].[PaidBy] = [RUI].[UserId]
	WHERE 
		[MPR].[OrgMembershipPaymentId] = @OrgMembershipPaymentId 
		OR cast(MP.PaymentGUID as varchar(80)) = @PaymentGuid
END;
