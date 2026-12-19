
-- =============================================
-- Author:		krishna prasad belbase
-- Create date: 2017-12-25
-- Description:	Getting List of Chat Histry
-- =============================================
/* Test 
	   EXEC [dbo].[RecentChat.GetV3]
	   @RequestingUserId = 625

*/

ALTER PROCEDURE [dbo].[RecentChat.Getv3]
(
	@RequestingUserId INT
	,@RootUrl VARCHAR(100) = ''
	,@MessageType	CHAR(10) = ''
)
AS
BEGIN

	SET NOCOUNT ON;
	
	
-----------------------------getting involved list of Chat with max reply id -----------------
	SELECT [C].[ChatId],
		C.GroupName,
		MAX([CR].[ChatReplyId]) AS [LastChatReplyId]
		,CM.LastSeenId
		,CM.LastSeenDate
		,ISNULL(CM.AccessAfter, C.DateStarted) AS AccessAfter
	INTO  #TmpUserChat -- [#TmpData]
	FROM 
		[ChatMember] AS [CM]
	INNER JOIN 
		Chat C 
		ON(C.ChatId=CM.ChatId)
	LEFT JOIN 
		[ChatReply] AS [CR] 
		ON [CM].[ChatId] = [CR].[ChatId] 
		AND (CM.AccessAfter IS NULL OR CM.AccessAfter < CR.ReplyDate)
	LEFT JOIN 
		[ChatDelete] AS [CD] 
		ON([CD].[ChatReplyId] = [CR].[ChatReplyId]
		AND [CD].[DeletedByUserId] = @RequestingUserId)
	WHERE 
		CM.DeletedDate IS NULL
		AND [CM].[USERID] = @RequestingUserId
		AND C.MessageType = (CASE WHEN @MessageType IS NULL OR @MessageType = '' THEN C.MessageType ELSE @MessageType END)
		AND [CR].[DeletedDate] IS NULL
		AND [CD].[ChatReplyId] IS NULL
		AND (CM.AccessAfter IS NULL OR CM.AccessAfter < CR.ReplyDate)
		AND (CM.AccessAfter IS NULL OR CM.AccessAfter < GETUTCDATE() )
	 ---     AND  ISNULL([CM].LastSeenId, 0)<CR.ChatReplyId
	GROUP BY [C].[ChatId],CM.LastSeenId
		,CM.LastSeenDate,C.GroupName,CM.AccessAfter,C.DateStarted
				
	-- get Chat With UserName of One to One Chat ==============		

	

	SELECT C.ChatId
		,UP.UserId AS ChatWithUserId
		,UP.FullName AS ChatWithUserFullName
		,[UP].UserProfileImage AS ChatWithUserImage
	INTO #TmpChatWithUser
	FROM
		dbo.Chat C
	INNER JOIN
		#TmpUserChat TC
		ON C.ChatId = TC.ChatId
	INNER JOIN
		dbo.ChatMember CM
		ON C.ChatId = CM.ChatId AND CM.DeletedDate IS NULL
	INNER JOIN
		VW_UserProfile UP
		ON CM.UserId = UP.UserId
	WHERE
		C.MessageType = 'I'
		AND CM.UserId <> @RequestingUserId


	DECLARE @SelfChatId INT = (SELECT top 1 TC.ChatId FROM ChatMember CM INNER JOIN #TmpUserChat TC ON TC.ChatId = CM.ChatId GROUP BY TC.ChatId HAVING COUNT(*) = 1 order by chatId desc);

	IF (ISNULL(@SelfChatId, 0) <> 0)
	BEGIN
		INSERT INTO #TmpChatWithUser
			SELECT 
			@SelfChatId AS ChatId
			,UP.UserId AS ChatWithUserId
			,UP.FullName AS ChatWithUserFullName
			,[UP].UserProfileImage AS ChatWithUserImage
		FROM
			VW_UserProfile UP
		WHERE
			UP.UserId = @RequestingUserId
	END;


	-- get the Unread Chat count of the user =================
	SELECT COUNT(*) AS [UnReadCount],
		[CR].[ChatId]  into #UnReadTbl
	FROM 
		[#TmpUserChat] AS [T]
	LEFT JOIN 
		[ChatReply] AS [CR] 
		ON([CR].[ChatId] = [T].[ChatId])
	WHERE 
		[CR].[ChatReplyId] > Isnull([T].[LastSeenId], 0) 
		AND CR.UserId <> @RequestingUserId
		AND CR.DeletedDate IS NULL
	GROUP BY [CR].[ChatId]

	------------------------------------------getting final data----------------
	CREATE TABLE #TmpRecentChatList
	(
		ChatId 	BIGINT
		,GroupName	VARCHAR(500)
		,LastReplyUserId 	INT
		,Message		NVARCHAR(500)
		,LastReplyDate	DATETIME
		,LastChatReplyId 	INT
		,LastSeenDate 	DATETIME
		,LastSeenId		BIGINT
		,LastReplyUserName VARCHAR(200) 
		,LastUserProfileImage VARCHAR(1020)
		,ChatWithUserImage  VARCHAR(1020)
		,ChatWithUserId		INT
		,ChatWithUserFullName	VARCHAR(200)
		,UnReadCount		INT
		,AccessAfter 		DATETIME
	);
	
	
	INSERT INTO  #TmpRecentChatList
	(ChatId, GroupName, LastReplyUserId, Message, LastReplyDate,LastChatReplyId, LastSeenDate, LastSeenId, LastReplyUserName
		,LastUserProfileImage,ChatWithUserImage, ChatWithUserId,ChatWithUserFullName,  UnReadCount )
	SELECT [CR].[ChatId],
		T.GroupName,
		[CR].[UserId] AS    [LastReplyUser],
		SUBSTRING([CR].[Message], 1, 85) AS [Message] ,
		[CR].[ReplyDate] AS [LastReplyDate],
		[T].[LastChatReplyId],
		T.LastSeenDate,
		T.LastSeenId,
		[UP].[FullName] AS  [LastReplyUserName],
		[UP].UserProfileImage AS [LastUserProfileImage],
		[CW].[ChatWithUserImage],
		CW.ChatWithUserId,
		[CW].[ChatWithUserFullName] AS [ChatWithUserFullName],
		UR.UnReadCount
	FROM 
		[ChatReply] AS [CR]
	INNER JOIN 
		[#TmpUserChat] AS [T] 
		ON([T].[LastChatReplyId] = [CR].[ChatReplyId])
	INNER JOIN 
		[VW_UserProfile] AS [UP] 
		ON([CR].[UserId] = [UP].[UserId])
	LEFT JOIN 
		[#TmpChatWithUser] AS [CW] 
		ON([CW].[ChatId] = [CR].[ChatId])
	LEFT  JOIN 
		#UnReadTbl UR  
		ON(UR.ChatId=T.ChatId)
	WHERE 
		[CR].[DeletedDate] IS NULL

	INSERT INTO  #TmpRecentChatList
	(ChatId, GroupName,UnReadCount, AccessAfter)
	SELECT T.ChatId, T.GroupName, UR.UnReadCount, T.AccessAfter
	FROM
		#TmpUserChat T
	LEFT JOIN
		#UnReadTbl UR  
		ON T.ChatId = UR.ChatId
	WHERE
		T.LastChatReplyId IS NULL;
		
	--SELECT * FROM #TmpRecentChatList
	--ORDER BY ISNULL(LastReplyDate,AccessAfter) DESC

	SELECT 
		RC.*
		,STUFF((SELECT  ',' + CAST(CA.UserId AS VARCHAR(10)) FROM ChatAdmin CA WHERE CA.ChatId = RC.ChatId FOR XML PATH('')), 1, 1, '') AdminUserIds
	FROM
		#TmpRecentChatList RC
	ORDER BY 
		ISNULL(LastReplyDate,AccessAfter) DESC

		   --------------------droping temp table---------------------------------
	DROP TABLE [#TmpUserChat]
	DROP TABLE [#TmpRecentChatList]
	DROP TABLE [#TmpChatWithUser]
	DROP TABLE #UnReadTbl
END


