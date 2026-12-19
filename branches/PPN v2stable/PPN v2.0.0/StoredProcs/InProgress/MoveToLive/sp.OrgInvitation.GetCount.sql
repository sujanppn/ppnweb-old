
/* THIS PROCEDURE IS USED TO GET PENDING INVITATION COUNT SENT BY ORGANIZATION TO USER
@Created By: Vivek Shrestha
Created Date: 18-MAY-2015 

Test: 

Exec   [dbo].[sp.OrgInvitation.GetCount]
	@UserId = 43

Exec   [dbo].[sp.OrgInvitation.GetCount]
	@UserName = 'sundar1'

*/
/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.OrgInvitation.GetCount]
(
	@UserName VARCHAR(300) = NULL
	,@UserId INT = 0
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	IF (@UserId = 0 AND (@UserName IS NULL OR @UserName =''))
	BEGIN
		Select '' as UserName, 0 as CountValue
		RETURN
	END
	IF (ISNULL(@UserId,0) = 0 AND ISNULL(@UserName,'' ) <> '')
	BEGIN
		SELECT @UserId = UserId 
		FROM
			[dbo].[UserInfo] WITH (NOLOCK)
		WHERE
			UserName = @UserName;
	END
	
	Declare @currentDate DATETIME = (Select GETUTCDATE())
	
	SELECT UI.UserName AS UserName, COUNT(INV.InviteeEmail) AS CountValue 
	FROM UserInfo UI WITH (NOLOCK)
	LEFT JOIN
		[dbo].[OrgInvitation] INV WITH (NOLOCK)
		ON UI.UserEmail = INV.InviteeEmail 
		AND (INV.InviteStatus = 'P' OR INV.InviteStatus = 'A') 
		AND INV.ValidTill > @currentDate AND INV.IsActive = 1 
		AND INV.DeletedDate IS NULL
	WHERE 
		UI.UserId = @UserId 
		AND UI.DeletedDate IS NULL
	GROUP BY UI.UserName
END




