/* Edit the Membership bill only by Organization Admin Coach
Created by:      Manoj Kumar Shrestha
Created Date:    20-Nov-2018
Desc:            To Get Data From [dbo].[OrgMembershipRegistration], OrgMembershipBill
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgMembershipBill.UPDATE]
	@OrganizationId = 10
	,@OrgMembershipBillId  = 0
	,@DiscountAmt  = 0
	,@Remarks = ''
	,@RequestingUserId = 0
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 25-Feb-2019
Desc: allowed to edit pending bill also
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.UPDATE]
(
	@OrganizationId INT = 0
	,@OrgMembershipBillId INT = 0
	,@DiscountAmt NUMERIC(12,2) = 0
	,@Remarks VARCHAR(MAX) = ''
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CreditCardPercent NUMERIC(5,2) = 3.5;
	
	IF ISNULL(@OrgMembershipBillId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Membership bill not found.'
		RETURN;
	END;
	
	IF ISNULL(@Remarks,'') = ''
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Remarks field is required.'
		RETURN;
	END;
	
	IF ISNULL(@OrganizationId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Organization should not be null.'
		RETURN;
	END;
	
	-- only admin coach is allowed to edit the membeship bill
	IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) <> 'Org_Admin'	
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You are not authorized person.'
		RETURN;
	END;
	
	-- only bills that is not paid is allowed to edit
	IF EXISTS (SELECT 1 FROM OrgMembershipPayment OP
					INNER JOIN
						PaymentStatus PS
						ON OP.PaymentStatusId = PS.PaymentStatusId
					WHERE OP.OrgMembershipBillId = @OrgMembershipBillId
					AND PS.LookupName NOT IN('cancel','pending')
					/*AND ((OP.PaymentMethodSystemName = 'CreditCard'
						AND PS.LookupName NOT IN('cancel','pending'))
						OR
							(OP.PaymentMethodSystemName = 'cashcheck'
							AND PS.LookupName <> 'cancel'))*/
					)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Bill is not allowed to edit.'
		RETURN;
	END;
	
	UPDATE
		OrgMembershipBill
	SET
		DiscountAmt = @DiscountAmt
		,Remarks = @Remarks
		,TotalAmt = MembershipFee - (CASE WHEN @DiscountAmt > MembershipFee THEN MembershipFee ELSE @DiscountAmt END)
		,TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (MembershipFee - (CASE WHEN @DiscountAmt > MembershipFee THEN MembershipFee ELSE @DiscountAmt END))
		,CreditCardFee = (CASE WHEN @DiscountAmt >= MembershipFee THEN 0 ELSE ((((MembershipFee - (CASE WHEN @DiscountAmt > MembershipFee THEN MembershipFee ELSE @DiscountAmt END)) + 
		[dbo].[fn.EventfeeForPPN.Get] (MembershipFee - (CASE WHEN @DiscountAmt > MembershipFee THEN MembershipFee ELSE @DiscountAmt END))) * @CreditCardPercent/100) + 0.30) END)
	WHERE 
		OrgMembershipBillId = @OrgMembershipBillId;
	
	
	SET @MsgType	= 'OK';
	SET @MsgText	= 'OK';
END;