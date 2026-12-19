/* This procedure is used to Update the card transaction error remarks while paying on OrgMembership.
Created by:      Manoj Kumar Shrestha
Created Date:    01-Oct-2018
Desc:           
Test: 


EXEC [dbo].[OrgMembershipPayment.CardPaymentErrorLog] 
	@OrgMembershipPaymentId		= 
	,@ErrorRemarks 	= ''
	,@RequestingUserId = 


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
CREATE PROCEDURE [dbo].[OrgMembershipPayment.CardPaymentErrorLog] 
(
	@OrgMembershipPaymentId		INT
	,@ErrorRemarks 		VARCHAR(MAX)
	,@RequestingUserId INT
)
AS
BEGIN

	SET NOCOUNT ON;
	
	UPDATE 
		OrgMembershipPayment
	SET
		ErrorRemarks = @ErrorRemarks
		,PaymentTries = ISNULL(PaymentTries,0) + 1
	WHERE
		OrgMembershipPaymentId = @OrgMembershipPaymentId;
		
END;