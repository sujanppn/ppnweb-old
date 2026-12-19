
/*
Created by:      Mahesh Thakur
Created Date:    17-Sep-2018
Desc:            Update Data to [dbo].[OrgMemberShipRegistration] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.OrgMemberShipRegistration.Resume]
@OrgMembershipRegistrationId = 282
,@RequestingUserId = 3
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMemberShipRegistration.Resume]
(
	@OrgMembershipRegistrationId INT = 0
    ,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	   Update OrgMembershipRegistration set CancelBy=Null,CancelFrom=Null,CancelledDate=Null where OrgMembershipRegistrationId=@OrgMembershipRegistrationId;
	
	   SET @MsgType = 'OK'
		SET @MsgText = 'Membership resume successfully.'
		RETURN;
		
	END;
	
