
/*THIS PROCEDURE IS USED TO LOG HOW MANY TIMES Unsuccessful payment is processed for same bill
@Created By: Manoj Kumar Shrestha
Created Date:  14-Jul-2017
Test: 
EXEC  [dbo].[sp.OrgMembershipPaymentTry_Notify.Update] 
	@OrgMembershipBillId  = 2 
	,@IsAutoPayment  = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.OrgMembershipPaymentTry_Notify.Update]
(
	@OrgMembershipBillId INT 
	,@IsAutoPayment BIT = 1
)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	
	IF ISNULL(@OrgMembershipBillId,0) = 0
		RETURN;
	
	IF @IsAutoPayment = 1
	BEGIN
		UPDATE
			[dbo].[OrgMembershipBill]
		SET
			AutoPaymentTries = ISNULL(AutoPaymentTries,0) + 1
			,PaymentTriesOn = @CurDateTime
		WHERE
			OrgMembershipBillId = @OrgMembershipBillId;
	END;
	ELSE
	BEGIN
		UPDATE
			[dbo].[OrgMembershipBill]
		SET
			IsNotified =  1
		WHERE
			OrgMembershipBillId = @OrgMembershipBillId;
	END;
		
END;