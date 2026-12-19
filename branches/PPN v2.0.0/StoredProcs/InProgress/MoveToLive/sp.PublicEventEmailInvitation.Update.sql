
/*THIS Procedure is used to insert user into Email Invitation from Public Link
@Created By: Manoj Kumar Shrestha
Created Date: 09-JUL-2015
Test:
	DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
	
	EXEC [dbo].[sp.PublicEventEmailInvitation.Update]
	@UserEmail =	'jack@ppnsports.com'
	,@EventGUID = '117EB7E5-E4AA-421A-8431-86D3416E5482'
	,@EventId = null
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
	
	SELECT @MsgType, @MsgText ;

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PublicEventEmailInvitation.Update]
(
	@UserEmail		VARCHAR(300)
	,@RequestinguserId INT = null
	,@EventGUID		VARCHAR(50) = NULL
	,@EventId		BIGINT = NULL
	,@MsgType		VARCHAR(10) = NULL OUTPUT
	,@MsgText		VARCHAR(100) = NULL	OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @EventMetaId BIGINT, @OrganizationId INT
	DECLARE @UserId INT;
	
	
	
	IF @EventGUID IS NOT NULL
	BEGIN
		SELECT @EventMetaId = EventMetaId, @OrganizationId=OwnerOrganizationId
		FROM
			[dbo].[EventMeta] WITH (NOLOCK)
		WHERE 
			EventMetaGUID = @EventGUID
			AND DeletedDate IS NULL
	END;
	
	IF @EventMetaId IS NULL OR @OrganizationId IS NULL
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Invalid Event';
		RETURN;
	END;
	
	SELECT @UserId = UserId 
	FROM
		[dbo].[UserInfo] WITH (NOLOCK)
	WHERE 
		UserEmail = @UserEmail
		AND DeletedDate IS NULL
		
	IF @UserId IS NULL 
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Please Register first';
		RETURN;
	END;
	
	
	/*IF EXISTS (SELECT 1 FROM [dbo].[EventEmailInvitation] 
				WHERE OrganizationId = @OrganizationId
				AND EventMetaId = @EventMetaId
				AND InviteeEmail = @UserEmail
				AND DeletedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Record already exists';
		RETURN;
	END;
	ELSE*/
	IF NOT EXISTS (SELECT 1 FROM [dbo].[EventEmailInvitation] 
				WHERE OrganizationId = @OrganizationId
				AND EventMetaId = @EventMetaId
				AND InviteeEmail = @UserEmail
				AND DeletedDate IS NULL)
	BEGIN
	
		BEGIN TRANSACTION PublicJoin
		
		BEGIN TRY
			INSERT INTO [dbo].[EventEmailInvitation]
			(OrganizationId, EventMetaId, InviteeEmail, InviteeStatus, IsSystemGenerated, UserId)
			VALUES
			(@OrganizationId, @EventMetaId, @UserEmail, 'A', 0, @UserId);  -- 'A' means approved
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Inserting Data';
			ROLLBACK TRANSACTION PublicJoin
			INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
			values(Error_Number(),Error_Message(),'sp.PublicEventEmailInvitation.Update',Error_Line(),'Error in Inserting Data.',GetutcDate(),@RequestinguserId)
			RETURN
		END CATCH
		
		BEGIN TRY
			EXEC [dbo].[sp.EventSubscribe.update]
				@ActionType =	'ADD'
				,@EventSubscribeId = NULL
				,@EventGUID = @EventGUID
				,@UserId = @UserId
				,@MsgType = @MsgType OUTPUT
				,@MsgText = @MsgText OUTPUT
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Inserting Data in event subscribe';
			ROLLBACK TRANSACTION PublicJoin
			INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
			values(Error_Number(),Error_Message(),'sp.PublicEventEmailInvitation.Update',Error_Line(),
			'Error in Adding Data in event subscribe. ',GetutcDate(),@RequestinguserId)
			RETURN
		END CATCH
		
		IF @MsgType = 'ERROR'
		BEGIN
			ROLLBACK TRANSACTION PublicJoin
			INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
			values(Error_Number(),Error_Message(),'sp.PublicEventEmailInvitation.Update',Error_Line()
			,'Error in Inserting Data in event subscribe. After calling ''sp.EventSubscribe.update''',GetutcDate(),@RequestinguserId)
			RETURN
		END;
	--=== COMMIT IF ALL IS OKAY ===
		COMMIT TRANSACTION 	PublicJoin
		SET @MsgType = 'OK';
		SET @MsgText = 'Record Saved successfully';
		
	END;
	
	ELSE
	BEGIN
		BEGIN TRANSACTION PublicJoin
		BEGIN TRY
			UPDATE [dbo].[EventEmailInvitation]
			SET
				InviteeStatus = 'A',
				UserId = @UserId,
				UpdatedBy = @RequestinguserId,
				UpdatedDate = GETUTCDATE()
			WHERE OrganizationId = @OrganizationId
				AND EventMetaId = @EventMetaId
				AND InviteeEmail = @UserEmail
				AND DeletedDate IS NULL

			EXEC [dbo].[sp.EventSubscribe.update]
				@ActionType =	'ADD'
				,@EventSubscribeId = NULL
				,@EventGUID = @EventGUID
				,@UserId = @UserId
				,@MsgType = @MsgType OUTPUT
				,@MsgText = @MsgText OUTPUT
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in Updating Data in event subscribe';
			ROLLBACK TRANSACTION PublicJoin
			INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
			values(Error_Number(),Error_Message(),'sp.PublicEventEmailInvitation.Update',Error_Line(),
			'Error in adding Data in event subscribe. ActionType: UPDATE, After calling sp.EventSubscribe.update',GetutcDate(),@RequestinguserId)
			RETURN
		END CATCH
		
		IF @MsgType = 'ERROR'
		BEGIN
			ROLLBACK TRANSACTION PublicJoin
			INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
			values(Error_Number(),Error_Message(),'sp.PublicEventEmailInvitation.Update',Error_Line()
			,'Error in Inserting Data in event subscribe. ActionType: UPDATE, After calling sp.EventSubscribe.update',GetutcDate(),@RequestinguserId)
			RETURN
		END;
		
		--=== COMMIT IF ALL IS OKAY ===
		COMMIT TRANSACTION 	PublicJoin
		SET @MsgType = 'OK';
		SET @MsgText = 'Record Saved successfully';
		
		
	END;
END;
