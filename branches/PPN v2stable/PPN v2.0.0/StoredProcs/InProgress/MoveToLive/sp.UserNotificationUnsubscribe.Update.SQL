/*
Created by:      Manoj Kumar Shrestha
Created Date:    11-Oct-2017
Desc:            Update Data to [dbo].[UserNotificationUnsubscribe] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.UserNotificationUnsubscribe.Update]
@ActionType  = 'UPDATE'
,@UserNotificationUnsubscribeId = 0
,@OrganizationId = 0
,@UserId = 0
,@ModuleCode = ''
,@BlockPushNotification = 1
,@BlockEmail = 1
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.UserNotificationUnsubscribe.Update]
(
	@ActionType VARCHAR(10)
	,@UserNotificationUnsubscribeId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@ModuleCode VARCHAR(20) = ''
	,@BlockPushNotification BIT = 1
	,@BlockEmail BIT = 1
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[UserNotificationUnsubscribe] WHERE [UserNotificationUnsubscribeId] = @UserNotificationUnsubscribeId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END

	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[UserNotificationUnsubscribe]
			(
				[OrganizationId]
				,[UserId]
				,[ModuleCode]
				,[BlockPushNotification]
				,[BlockEmail]
			)
			VALUES
			(
				@OrganizationId
				,@UserId
				,@ModuleCode
				,@BlockPushNotification
				,@BlockEmail
			)

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[UserNotificationUnsubscribe]
			SET
				[BlockPushNotification] = CASE WHEN ISNULL(@BlockPushNotification,1) = 1 THEN [BlockPushNotification] ELSE @BlockPushNotification END
				,[BlockEmail] = CASE WHEN ISNULL(@BlockEmail,1) = 1 THEN [BlockEmail] ELSE @BlockEmail END
			WHERE UserNotificationUnsubscribeId = @UserNotificationUnsubscribeId;


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@UserNotificationUnsubscribeId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		DELETE FROM [dbo].[UserNotificationUnsubscribe]
		WHERE UserNotificationUnsubscribeId = @UserNotificationUnsubscribeId;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@UserNotificationUnsubscribeId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
