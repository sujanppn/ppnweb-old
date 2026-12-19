-- =============================================
-- Author:		krishna prasad belbase
-- Create date: 2017-12-25
-- Description:	Getting List of Chat Histry
-- =============================================
/* Test 
	   EXEC [dbo].[RecentChat.Get]
	   @RequestingUserId=1063

*/

ALTER PROCEDURE [dbo].[RecentChat.Get]
(
	@RequestingUserId INT
)
AS
	    BEGIN

		   SET NOCOUNT ON;
-----------------------------getting involved list of Chat with max reply id -----------------
		   SELECT [CR].[ChatId],
				    C.GroupName,
				MAX([CR].[ChatReplyId]) AS [LastChatReply]
				,CM.LastSeenId
				,CM.LastSeenDate
		   INTO [#TmpData]
		   FROM [ChatMember] AS [CM]
		   INNER JOIN [ChatReply] AS [CR] ON [CM].[ChatId] = [CR].[ChatId]
		   INNER JOIN Chat C ON(C.ChatId=cr.ChatId)
		   LEFT JOIN [ChatDelete] AS [CD] ON([CD].[ChatReplyId] = [CR].[ChatReplyId]
									  AND [CD].[DeletedByUserId] = @RequestingUserId)
		   WHERE [CM].[USERID] = @RequestingUserId
			    AND [CR].[DeletedDate] IS NULL
			    AND [CD].[ChatReplyId] IS NULL
			    AND ISNULL([CM].[AccessAfter], ' ') < GETUTCDATE()
			 ---     AND  ISNULL([CM].LastSeenId, 0)<CR.ChatReplyId
		   GROUP BY [CR].[ChatId],CM.LastSeenId
				,CM.LastSeenDate,C.GroupName

-----------------filtering list of chat one to one----------------------------
		   SELECT [CM].[ChatId],
				[C].[GroupName],
				[UP].[FullName],
				[UserProfileImage]
		   INTO [#data]
		   FROM [ChatMember] AS [CM]
		   JOIN [Chat] AS [C] ON([C].[ChatId] = [CM].[ChatId])
		   JOIN [VW_UserProfile] AS [UP] ON([CM].[UserId] = [UP].[UserId])
		   WHERE [CM].[UserId] = @RequestingUserId
			    AND [C].[GroupName] IS NULL
		   GROUP BY [CM].[ChatId],
				  [C].[GroupName],
				  [UP].[FullName],
				  [UP].[UserProfileImage]
----------------------getting oppenet userId and Name with chat id----------------------------
		   SELECT [CM].[UserId],
				
				[D].[ChatId],
				UP.UserId AS ChatToUserId,
				[UP].[FullName] AS         [ChatToUser],
				[UP].[UserProfileImage] AS [ChatToUserImage]
		   INTO [#DataTmp]
		   FROM [ChatMember] AS [CM]
		   JOIN [#data] AS [D] ON([D].[ChatId] = [CM].[ChatId])
		   JOIN [VW_UserProfile] AS [UP] ON([CM].[UserId] = [UP].[UserId])
		   WHERE [CM].[UserId] != @RequestingUserId

		   -------------------------------------------------------------------
	

		   SELECT COUNT(*) AS [UnReadCount],
				[CR].[ChatId]  into #UnReadTbl
		   FROM [#TmpData] AS [T]
		   LEFT JOIN [ChatReply] AS [CR] ON([CR].[ChatId] = [T].[ChatId])
		   WHERE [CR].[ChatReplyId] > Isnull([T].[LastSeenId], 0) AND CR.UserId <> @RequestingUserId
		   GROUP BY [CR].[ChatId]

------------------------------------------getting final data----------------
		   SELECT [CR].[ChatId],
				T.GroupName,
				[CR].[UserId] AS    [LastReplyUser],
				[CR].[Message],
				[CR].[ReplyDate] AS [LastReplyDate],
				[T].[LastChatReply],
				T.LastSeenDate,
				T.LastSeenId,
				[UP].[FullName] AS  [LastReplyUserName],
				[UP].  UserProfileImage as [LastUserProfileImage],
				[DT].[ChatToUserImage],
				DT.ChatToUserId,
				[DT].[ChatToUser] [ChatToUserName],
				UR.UnReadCount
		   FROM [ChatReply] AS [CR]
		   JOIN [#TmpData] AS [T] ON([T].[LastChatReply] = [CR].[ChatReplyId])
		   JOIN [VW_UserProfile] AS [UP] ON([CR].[UserId] = [UP].[UserId])
		   LEFT JOIN [#DataTmp] AS [DT] ON([DT].[ChatId] = [CR].[ChatId])
             LEFT  JOIN #UnReadTbl UR  ON(UR.ChatId=T.ChatId)
		   WHERE [CR].[DeletedDate] IS NULL


		   --------------------droping temp table---------------------------------
		   DROP TABLE [#TmpData]
		   DROP TABLE [#DataTmp]
		   DROP TABLE [#data]
		   DROP TABLE #UnReadTbl
	    END


