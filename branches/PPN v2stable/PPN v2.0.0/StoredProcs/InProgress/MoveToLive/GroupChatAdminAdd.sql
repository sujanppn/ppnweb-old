
-- =============================================
-- Author:		KRISHNA PRASAD BELBASE
-- Create date: 2017-12-28
-- Description:	SP FOR ADDING GROUP MEMBER 
/* TEST 
EXEC GroupChatAdminAdd
	@ChatId =3,
	@RequestingUserId =1052,
	@AdminUserId =1050

	 SELECT * FROM CHATADMIN

	 SELECT * FROM ChatMember where chatId=3
	 */

-- =============================================
ALTER PROCEDURE [dbo].[GroupChatAdminAdd] 
(
	@ChatId                    BIGINT,
	@RequestingUserId          INT,
	@AdminUserId               INT,
	@MsgType           VARCHAR(20)=NULL OUTPUT,
	@MsgText          VARCHAR(200)=NULL OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;
	
	--check already chat admin or not
	IF  EXISTS	(SELECT 1
					FROM [ChatAdmin]
					WHERE [userId] = @AdminUserId
						AND [ChatId] = @ChatId	)

	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='User is Already Admin ';
		RETURN;
	END
	ELSE
	BEGIN
		-- to be admin, First should be member of chat
		IF NOT EXISTS(SELECT  1
						FROM  [ChatMember] 
						WHERE [UserId] = @AdminUserId
							 AND [ChatId] = @ChatId )
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Admin user is not a member';
			RETURN;
		END
		ELSE
		BEGIN
			INSERT INTO [dbo].[ChatAdmin]
			(
				[ChatId],
				[UserId],
				[CreatedDate]
			)
			VALUES
			(
				@ChatId,
				@AdminUserId,
				GETUTCDATE()
			)
		END
		SET @MsgType='OK'
		SET @MsgText='OK';
	END
END



