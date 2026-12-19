/* THIS PROCEDURE IS USED TO FETCH THE PLAYER BY INVITATION GUID
@Created By: RAJ SILWAL
Created Date: 09-08-2016 

Test: 
EXEC [dbo].[sp.OrgPlayer.GetByInviteId]
	@InvitationGuid = ''
	
@Updated By :
Updated Date :
Changed Remarks :
*/
ALTER PROCEDURE [dbo].[sp.OrgPlayer.GetByInviteId]
(
	@InvitationGuid VARCHAR(50)
)
AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	Select OP.PlayerId as OrgUserId, UI.UserId, UI.FullName AS FullName, OP.OrganizationId, ORG.OrganizationName from OrgPlayer OP
		JOIN
	VW_UserProfile UI ON UI.UserId = OP.UserId
		JOIN
	OrgInvitation OI ON OI.InviteeEmail = UI.UserEmail
		JOIN
	OrganizationInfo ORG ON ORG.OrganizationId=OP.OrganizationId
	WHERE
		OI.InvitationGuid = @InvitationGuid
		AND OI.OrganizationId = OP.OrganizationId
		AND OP.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL
END


