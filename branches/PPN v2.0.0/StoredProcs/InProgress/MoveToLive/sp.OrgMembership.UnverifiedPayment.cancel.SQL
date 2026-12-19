/* THIS PROCEDURE IS USED TO cancel the payment which are paid in cash and in pending state
Created by:      Manoj Kumar Shrestha
Created Date:    27-Mar-2019
Desc:            To Get Data From [dbo].[OrgMembershipBillPayment] 
Test: 
	DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
	EXEC [dbo].[sp.OrgMembership.UnverifiedPayment.cancel]
	@OrgMembershipPaymentId = 10
	,@RequestingUserId  = 1517
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

	SELECT  @MsgType AS MsgType,@MsgText AS MsgText
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.OrgMembership.UnverifiedPayment.cancel]
(
	@OrgMembershipPaymentId 	INT 
	,@RequestingUserId 		INT = 0
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @RequestingName VARCHAR(MAX), @OrganizationId INT
		,@UserId INT;
	
	SELECT @RequestingName = FullName 
	FROM VW_UserProfile
	WHERE 
		UserId = @RequestingUserId;
		
	SELECT @OrganizationId = O.OrganizationId, @UserId = O.UserId
	FROM
		OrgMembershipPayment OP
	INNER JOIN
		OrgMebershipBill OB
		ON OB.OrgMembershipBillId = OP.OrgMembershipBillId
	INNER JOIN
		OrgMembershipRegistration O
		ON O.OrgMembershipRegistrationId = OB.OrgMembershipRegistrationId
	WHERE
		OP.OrgMembershipPaymentId = @OrgMembershipPaymentId;
	
	IF (([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
			([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
			OR @UserId = @RequestingUserId)	
	BEGIN
		IF EXISTS (SELECT 1 FROM OrgMembershipPayment P
					INNER JOIN
						PaymentStatus PS
						ON PS.PaymentStatusId = P.PaymentStatusId
					WHERE P.OrgMembershipPaymentId = @OrgMembershipPaymentId
					AND P.PaymentMethodSystemName = 'cashcheck'
					AND PS.LookUpName = 'pending')
		BEGIN
			-- CANCEL THE UNVERIFIED PAYMENT
			UPDATE
				OrgMembershipPayment
			SET
				PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'cancel')
				,Remarks = 'Canceled by '''+ ISNULL(@RequestingName, '') + ''' on dated '''+@CurDate + ''''
			WHERE
				OrgMembershipPaymentId = @OrgMembershipPaymentId;
		END;
		ELSE
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Only Unverified payment is allowed to cancel'
			RETURN;
		END;
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You don''t have permission to cancel payment.'
		RETURN;
	END;
		
	SET @MsgType =  'OK';
	SET @MsgText =  'OK'
	
END;