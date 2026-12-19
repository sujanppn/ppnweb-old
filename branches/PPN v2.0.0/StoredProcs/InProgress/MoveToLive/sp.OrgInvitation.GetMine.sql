
/* THIS PROCEDURE IS USED TO GET PENDING INVITATIONS SENT BY ORGANIZATION TO USER
@Created By: Vivek Shrestha
Created Date: 17-MAY-2015 

Test: 

Exec   [dbo].[sp.OrgInvitation.GetMine]
	@UserId = 18
	,@RootUrl = 'http://localhost:4017'


*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.OrgInvitation.GetMine]
(
	@UserId	INT
	,@RootUrl VARCHAR(200)
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	Declare @currentDate DATETIME = (Select GETUTCDATE())
	Declare @UserEmail VARCHAR(300),  @UserType VARCHAR(6);

	Select @UserEmail = UserEmail,  @UserType = E.ShortName
	FROM 
		UserInfo UI WITH (NOLOCK)
	INNER JOIN
		[dbo].[EditionCategory] E WITH (NOLOCK)
		ON UI.EditionCategoryId = E.EditionCategoryId
	WHERE UI.UserId = @UserId AND UI.DeletedDate IS NULL

	Select INV.InvitationGuid, INV.InviteDate, INV.InviteStatus,
		(SELECT CASE WHEN INV.JoinType ='PL' THEN 'Player' WHEN INV.JoinType ='CO' THEN 'Coach' END) AS JoinType, 
		OI.OrganizationName, 
		(SELECT CASE WHEN (OI.ProfilePhoto != '' AND OI.ProfilePhoto IS NOT NULL) THEN (@RootUrl + OI.ProfilePhoto) ELSE OI.ProfilePhoto END) AS ProfilePhoto
		
		from OrgInvitation INV 
			JOIN 
		OrganizationInfo OI ON OI.OrganizationId = INV.OrganizationId
	
	 where INV.InviteeEmail = @userEmail 
		AND INV.JoinType = @UserType
		 AND (INV.InviteStatus = 'P' OR INV.InviteStatus = 'A') 
		 AND INV.ValidTill > @currentDate 
		 AND INV.IsActive = 1 
		 AND INV.DeletedDate IS NULL

END




