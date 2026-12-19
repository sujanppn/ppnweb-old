/*to mark bill is notified to user
@Created By: Manoj Kumar Shrestha
Created Date: 03-Aug-2017
Test: 

EXEC  [dbo].[sp.OrgMembershipBill.NotifyUpdate] 
	@OrgMembershipBillId	= 1
	,@Notify = 1
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.NotifyUpdate]
(
	@OrgMembershipBillId	INT
	,@Notify 		BIT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	UPDATE OrgMembershipBill
	SET
		IsNotified = @Notify
	WHERE
		OrgMembershipBillId = @OrgMembershipBillId;
	
END;