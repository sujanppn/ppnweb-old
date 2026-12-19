USE [PPNChat]
GO
/****** Object:  StoredProcedure [dbo].[MessageUnreadCount]    Script Date: 12/29/2017 5:48:49 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		KRISHNA PRASAD BELBASE
-- Create date: 2017-12-28
-- Description:	Unread Messgae count

/*   TEST 

 EXEC [dbo].[MessageUnreadCount]
	@RequestingUserId=1055
*/
-- =============================================
ALTER PROCEDURE [dbo].[MessageUnreadCount]
	@RequestingUserId int
AS
BEGIN
	
	SET NOCOUNT ON;
	SELECT 
      [ChatId]
      ,[LastSeenId]
     ,[LastSeenDate] INTO #DataChatList
  FROM [ChatMember] where userid=@RequestingUserId

  
  SELECT COUNT(*) UnReadCount,CR.ChatId FROM #DataChatList T LEFT JOIN ChatReply CR on(CR.ChatId=T.ChatId) WHERE CR.ChatReplyId>Isnull (T.LastSeenId,0) group BY CR.ChatId 
   
   DROP TABLE #DataChatList

END
