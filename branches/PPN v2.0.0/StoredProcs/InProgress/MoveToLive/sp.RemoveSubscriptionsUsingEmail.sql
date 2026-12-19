

/*
-- Author:		Amrit Nepal
-- Create date: January 4, 2020
-- Description:	Remove all subscriptions of any user using his/her email


Test:
			[dbo].[sp.RemoveSubscriptionsUsingEmail]
			@UserEmail = 'fcdallas1457@ppnsports.com'
*/


ALTER PROCEDURE [dbo].[sp.RemoveSubscriptionsUsingEmail]
(
	@UserEmail VARCHAR(200) = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
	
AS
BEGIN
	
	SET NOCOUNT ON;

	IF EXISTS(SELECT 1 FROM UserInfo WHERE UserEmail = @UserEmail)
	BEGIN
		
			DECLARE @UserId int;
			SET @UserId = (SELECT UserId from Userinfo where UserEmail = @UserEmail)

			DECLARE @UserEditionCategory VARCHAR(30) = ''
			SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
				JOIN
			EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
			WHERE 
				UI.UserId = @UserId 
				AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL

			IF (@UserEditionCategory = 'Player')
			BEGIN
				INSERT INTO EmailUnsubscribed (UserId, OrganizationId, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy, DeletedDate, DeletedBy, Email)
						SELECT OP.UserId, OP.OrganizationId, GETUTCDATE(),OP.UserId,NULL, NULL, NULL, NULL, UI.UserEmail
						from OrgPlayer OP
						INNER JOIN
						UserInfo UI ON UI.UserId = OP.UserId
						LEFT JOIN
						EmailUnsubscribed EU ON (EU.UserId = UI.UserId OR EU.Email = UI.UserEmail ) AND EU.OrganizationId = OP.OrganizationId AND EU.DeletedDate IS NULL
						LEFT JOIN
						OrganizationInfo OI ON OP.OrganizationId = OI.OrganizationId AND OI.DeletedDate IS NULL
						Where OP.UserId = @UserId
						AND UI.DeletedDate IS NULL
						AND OP.DeletedDate IS NULL

				INSERT INTO EmailUnsubscribed (UserId, OrganizationId, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy, DeletedDate, DeletedBy, Email) VALUES
				(@UserId, NULL, GETUTCDATE(), @UserId,NULL, NULL, NULL, NULL, @UserEmail)
				Set @MsgType = 'OK'
				Set @MsgText = 'Successfully unsubscribed'
				RETURN
			END
			ELSE IF (@UserEditionCategory = 'Coach')
			BEGIN
					INSERT INTO EmailUnsubscribed (UserId, OrganizationId, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy, DeletedDate, DeletedBy, Email)
					SELECT OC.UserId, OC.OrganizationId, GETUTCDATE(),OC.UserId,NULL, NULL, NULL, NULL, UI.UserEmail
						from OrganizationCoach OC
						INNER JOIN
						UserInfo UI ON UI.UserId = OC.UserId
						LEFT JOIN
						EmailUnsubscribed EU ON (EU.UserId = UI.UserId OR EU.Email = UI.UserEmail ) AND EU.OrganizationId = OC.OrganizationId AND EU.DeletedDate IS NULL
						LEFT JOIN
						OrganizationInfo OI ON OC.OrganizationId = OI.OrganizationId AND OI.DeletedDate IS NULL
						Where OC.UserId = @UserId
						AND UI.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL

					INSERT INTO EmailUnsubscribed (UserId, OrganizationId, CreatedDate, CreatedBy, UpdatedDate, UpdatedBy, DeletedDate, DeletedBy, Email) VALUES
					(@UserId, NULL, GETUTCDATE(), @UserId,NULL, NULL, NULL, NULL, @UserEmail)
					Set @MsgType = 'OK'
					Set @MsgText = 'Successfully unsubscribed'
					RETURN
			END
	END
	ELSE
	BEGIN
		Set @MsgType = 'ERROR'
		Set @MsgText = 'No records found with this email'
		RETURN
	END
 
END

