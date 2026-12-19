

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
declare @MsgType varchar(20), @MsgText varchar(200)
	exec [dbo].[ChatDelete.Update]
	@ChatReplyId = 242947,
	@RequestingUserId = 1517,
	@DeleteForAll = 1 ,
	@MsgType  = @MsgType OUTPUT,
	@MsgText  = @MsgText OUTPUT

select @MsgType, @MsgText
*/
-- =============================================
ALTER PROCEDURE [dbo].[ChatDelete.Update]
(
	@ChatReplyId BIGINT,
	@RequestingUserId int,
	@DeleteForAll bit,
	@MsgType VARCHAR(20) = NULL OUTPUT,
	@MsgText VARCHAR(200) = NULL OUTPUT
)
AS
	
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	SET   @MsgType = ''
	SET @MsgText = '';
	
	IF EXISTS (SELECT DeleteId from ChatDelete where ChatReplyId=@ChatReplyId and DeletedByUserId=@RequestingUserId)
		OR EXISTS (SELECT 1 FROM dbo.ChatReply WHERE ChatReplyId=@ChatReplyId AND DeletedDate IS NOT NULL)
	BEGIN
		SET   @MsgType = 'ERROR'
		SET @MsgText = 'Already deleted Chat';
		RETURN;
	END;
	ELSE  
	BEGIN 
		IF @DeleteForAll =1
		BEGIN 
			-- ONLY SELF CREATED REPLY AND ADMIN CAN DELETE CHAT FOR ALL
			IF EXISTS(SELECT 1 FROM dbo.ChatReply WHERE ChatReplyId=@ChatReplyId AND UserId = @RequestingUserId)
			OR EXISTS (SELECT 1 FROM dbo.ChatAdmin CA 
								INNER JOIN 
									dbo.ChatReply CR
									ON CA.ChatId = CR.ChatId
								WHERE
									CR.ChatReplyId=@ChatReplyId
									AND CA.UserId = @RequestingUserId)
			BEGIN
				----------------UPDATING DeletedDate in ChatReply table----------------
				UPDATE [dbo].[ChatReply]  SET  DeletedDate= @CurDate  WHERE ChatReplyId=@ChatReplyId
			END;
			ELSE
			BEGIN
				SET   @MsgType = 'ERROR'
				SET @MsgText = 'You are not authorized person to delete this chat reply';
				RETURN;
			END;
		END
		ELSE 
		BEGIN
			--------------INSERTING RECORD INTO ChatDelete----------------------
			INSERT INTO [dbo].[ChatDelete]
			([ChatReplyId]
			,[DeletedByUserId]
			,[DeletedDate])
			VALUES (@ChatReplyId,@RequestingUserId,@CurDate)

		END
	END
	
	SET   @MsgType = 'OK'
	SET @MsgText = 'OK';
END

