
/*THIS PROCEDURE IS USED TO Denote Notification is sent for the bill generated
@Created By: Manoj Kumar Shrestha
Created Date: 16-Mar-2017
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)  
EXEC  [dbo].[sp.OrgMembershipBill.Notify] 
	@OrgMembershipBillId	= 1
	,@RequestingUserId	= 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.Notify]
(
	@OrgMembershipBillId	INT
	,@RequestingUserId	INT = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	UPDATE 
		[dbo].[OrgMembershipBill]
	SET
		IsNotified = 1
	WHERE
		OrgMembershipBillId = @OrgMembershipBillId;
		
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
END;