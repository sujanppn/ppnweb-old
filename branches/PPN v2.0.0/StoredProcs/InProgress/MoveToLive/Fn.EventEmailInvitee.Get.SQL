
/*THIS PROCEDURE IS USED TO GET EMAIL INVITEES OF THE EVENT (WITH OPTIONAL INVITEESTATUS FILTER)
@Created By: Vivek Shrestha
Created Date: 11-JUL-20015
Test: 
SELECT  [dbo].[Fn.EventInvitee.Get]	(2150)
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.EventEmailInvitee.Get]
(
	@EventMetaId	INT
	,@InviteeStatus  VARCHAR(1) = NULL
) 
RETURNS VARCHAR(MAX)
AS 
BEGIN
	DECLARE @List VARCHAR(MAX);

	SELECT
		 @List = COALESCE(@List + ',', '') + EEI.InviteeEmail
	FROM [dbo].[EventEmailInvitation] EEI WITH (NOLOCK)
		WHERE 
			(EEI.EventMetaId = @EventMetaId)
			AND (ISNULL(@InviteeStatus,'') = '' OR EEI.InviteeStatus = @InviteeStatus)
			AND EEI.DeletedDate IS NULL
			AND EEI.IsSystemGenerated = 1;
	RETURN(ISNULL(@List,''));
END;





