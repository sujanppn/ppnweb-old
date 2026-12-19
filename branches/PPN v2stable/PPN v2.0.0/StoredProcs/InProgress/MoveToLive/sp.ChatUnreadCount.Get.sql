/* This Procedure is used to get unread chat count
Created by: Manoj Kumar Shrestha
Created Date: 31-May-2018


Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.ChatUnreadCount.Get]
	@RequestingUserId = 1336
	,@MsgType	 =	@MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT
	
	SELECT @MsgType, @MsgText

	
*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ChatUnreadCount.Get]
(
	@RequestingUserId INT
	,@MsgType	VARCHAR(30) = NULL	 OUTPUT
	,@MsgText	VARCHAR(200) = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
		
	SELECT CM.UserId, COUNT(*) AS UnreadCnt
	FROM
		dbo.ChatReply CR
	INNER JOIN
		dbo.ChatMember CM
		ON CR.ChatId = CM.ChatId
		and CR.ChatReplyId > ISNULL(CM.LastSeenId,0)
	WHERE
		CM.UserId = @RequestingUserId
		AND CR.UserId <> @RequestingUserId
		AND CR.ChatReplyId > ISNULL(CM.LastSeenId, 0) 
		AND (CM.AccessAfter IS NULL OR CM.AccessAfter < CR.ReplyDate)
		AND (CM.AccessAfter IS NULL OR CM.AccessAfter < GETUTCDATE() )		
		AND CM.DeletedDate IS NULL
		AND CR.DeletedDate IS NULL
	GROUP BY CM.UserId;
		
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
END;


