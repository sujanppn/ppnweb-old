/*THIS PROCEDURE IS USED TO ADD/UPDATE THE TRYOUT PLAYERS THAT HAVE ACCEPTED THE INVITATION
@Created By: Vivek Shrestha
Created Date: 3-JUL-20015

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)


SELECT @MsgType, @MsgText

@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.TryoutPlayer.AcceptOrJoinTryout]
(
	@InvitationGuid			UNIQUEIDENTIFIER = NULL
	--,@InviteeEmail			VARCHAR(300) = NULL
	--,@MsgType				VARCHAR(10) =	NULL OUTPUT
	--,@MsgText				VARCHAR(100) =	NULL OUTPUT
	--,@InviteeStatus			VARCHAR(5) = NULL OUTPUT
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
			DECLARE @inviteeEmail VARCHAR(300), @eventMetaGuid VARCHAR(80), @eventMetaId INT, @userId INT, @msgType VARCHAR(20), @msgText VARCHAR(200)
			
			UPDATE EventEmailInvitation SET InviteeStatus = 'A',AcceptedDate = GETUTCDATE(), UpdatedDate = GETUTCDATE() WHERE EventEmailInvitationGuid = @InvitationGuid AND DeletedDate IS NULL
			
			SELECT @inviteeEmail = InviteeEmail,@eventMetaId = EM.EventMetaId, @eventMetaGuid = EM.EventMetaGuid FROM EventEmailInvitation EEI
			JOIN
				EventMeta EM ON EEI.EventMetaId = EM.EventMetaId
			WHERE 
				EEI.EventEmailInvitationGuid = @InvitationGuid 
				AND EEI.DeletedDate IS NULL 
				AND EM.DeletedDate IS NULL

			SET @userId = (SELECT UserId FROM UserInfo WHERE UserEmail = @inviteeEmail)
			IF (@userId IS NOT NULL) AND NOT EXISTS (SELECT 1 FROM EventSubscribe WHERE EventMetaId = @eventMetaId AND UserId = @userId AND DeletedDate IS NULL)
			BEGIN
				EXEC [dbo].[sp.EventSubscribe.update]
				@ActionType =	'ADD'
				,@EventSubscribeId = NULL
				,@EventGUID = @eventMetaGuid
				,@UserId = @userId
				,@MsgType = @msgType OUTPUT
				,@MsgText = @msgText OUTPUT
			END
		--	SET @MsgText='OK'
		--	SET @MsgText = 'Your response is recorded. Please signup and you will be registered.'
		--	SET @InviteeStatus='A'
END

