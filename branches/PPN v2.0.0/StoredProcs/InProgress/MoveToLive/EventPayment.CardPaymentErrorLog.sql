/* This procedure is used to Update the card transaction error remarks while paying on Event.
Created by:      Manoj Kumar Shrestha
Created Date:    01-Oct-2018
Desc:           
Test: 

EXEC [dbo].[EventPayment.CardPaymentErrorLog] 
	@OrgMembershipPaymentId		= 
	,@ErrorRemarks 	= ''
	,@RequestingUserId = 


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
CREATE PROCEDURE [dbo].[EventPayment.CardPaymentErrorLog] 
(
	@EventPaymentId		INT
	,@ErrorRemarks 		VARCHAR(MAX)
	,@RequestingUserId INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;
	
	UPDATE 
		EventPayment
	SET
		ErrorRemarks = @ErrorRemarks
		,PaymentTries = ISNULL(PaymentTries,0) + 1
	WHERE
		EventPaymentId = @EventPaymentId;
		
END;