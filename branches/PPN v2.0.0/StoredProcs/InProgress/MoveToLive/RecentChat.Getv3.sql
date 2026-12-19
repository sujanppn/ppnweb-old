
-- =============================================
-- Author:		krishna prasad belbase
-- Create date: 2017-12-25
-- Description:	Getting List of Chat Histry
-- =============================================
/* Test 
	   EXEC [dbo].[RecentChat.GetV3]
	   @RequestingUserId = 3244
	   ,@ShowAll  = 0
		,@PageNumber = 1
		,@PageSize = 40

*/

ALTER PROCEDURE [dbo].[RecentChat.Getv3]
(
	@RequestingUserId 	INT
	,@RootUrl 			VARCHAR(100) = ''
	,@MessageType		CHAR(10) = ''
	,@PageNumber        INT=1
	,@PageSize          INT=1
	,@ShowAll           INT=1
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
		AND [CR].[DeletedDate] IS NULL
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

	
	IF EXISTS (SELECT 1 FROM  
			--[DEV_June42015].[dbo].[MobileDevice]
			[PPN_Live].[dbo].[MobileDevice]
			WHERE UserId = @RequestingUserId 
	--		AND SmartphonePlatform = 'ios' 
			AND Active = 1)
	BEGIN
		INSERT INTO  #TmpRecentChatList (ChatId, LastReplyUserId, Message, LastReplyDate, LastChatReplyId, LastSeenDate, LastReplyUserName, ChatWithUserFullName) VALUES
		(1, 1, 'Important Notice - New app available', GETUTCDATE(), 1, GETUTCDATE(), 'PPN System','PPN System' )
	END
	
	
	INSERT INTO  #TmpRecentChatList
	(ChatId, GroupName, LastReplyUserId, Message, LastReplyDate,LastChatReplyId
		, LastSeenDate, LastSeenId, LastReplyUserName
		,LastUserProfileImage,ChatWithUserImage, ChatWithUserId,ChatWithUserFullName,  UnReadCount )
	SELECT 
		
		[CR].[ChatId],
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
		AND CR.ReplyDate >= DATEADD(month, -6, GETUTCDATE())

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
	
	--***********
	IF (ISNULL(@ShowAll,0) = 1)
	BEGIN
		SELECT 
			RC.*
			,STUFF((SELECT  ',' + CAST(CA.UserId AS VARCHAR(10)) FROM ChatAdmin CA WHERE CA.ChatId = RC.ChatId FOR XML PATH('')), 1, 1, '') AdminUserIds
		FROM
			#TmpRecentChatList RC
		ORDER BY 
			ISNULL(LastReplyDate,AccessAfter) DESC
	END
	

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		DECLARE @TotalRecords INT = 0;
		SELECT @TotalRecords = COUNT(1) FROM #TmpRecentChatList
		;
		
		WITH CTE AS  ( Select 
			(ROW_NUMBER() OVER(ORDER BY ISNULL(LastReplyDate,AccessAfter) DESC)) AS RowNumber, *,
			STUFF((SELECT  ',' + CAST(CA.UserId AS VARCHAR(10)) FROM ChatAdmin CA WHERE CA.ChatId = RC.ChatId FOR XML PATH('')), 1, 1, '') AdminUserIds
			 from #TmpRecentChatList RC
			
		)
		SELECT * 
			FROM CTE
			WHERE 
				(@ShowAll = 1 OR (RowNumber > ((@PageNumber-1) * @PageSize))) AND 
				((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) + @PageSize))
			ORDER BY RowNumber

		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	--**********
	

	

		   --------------------droping temp table---------------------------------
	DROP TABLE [#TmpUserChat]
	DROP TABLE [#TmpRecentChatList]
	DROP TABLE [#TmpChatWithUser]
	DROP TABLE #UnReadTbl
END


