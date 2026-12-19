
-- =============================================
-- Author:		KRISHNA PRASD BELBASE
-- Create date: 2017-12-28
-- Description:	Count Unread Messeage

/* TEST
	  EXEC [dbo].[LastSeenUpdate]
	@ChatId =3,
	@RequestingUserId =1055

	
*/
-- =============================================
ALTER PROCEDURE [dbo].[LastSeenUpdate]
	@ChatId BIGINT,
	@RequestingUserId int
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @LastReplyId BIGINT;
	 SELECT @LastReplyId=MAX(ChatReplyId) from ChatReply where  ChatId=@ChatId 
	UPDATE [dbo].[ChatMember] SET LastSeenId=@LastReplyId,   LastSeenDate=GETUTCDATE() where ChatId=@ChatId and	              UserId=@RequestingUserId
   
END
