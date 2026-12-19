
-- =============================================
-- Author:		krishna prasad belbase
-- Create date: 2017-12-25
-- Description:	Getting List of Chat Histry
-- =============================================
/* Test 
	   EXEC [dbo].[RecentChat.GetV2]
	   @RequestingUserId=1063

*/

ALTER PROCEDURE [dbo].[RecentChat.GetV2]
( 
	@RequestingUserId INT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	-- Requesting User Involved Chat
	SELECT CM.ChatId
	INTO #Tmp_Chat
	FROM
		dbo.ChatMember AS CM
	WHERE
		 CM.UserId = @RequestingUserId;
	
	-- Listing chat Members From each chat in which requesting user is involved
	SELECT 
		CM.ChatId,
		'[' + STUFF((SELECT ', '
			+ '{"IsRequestingUser":"' + CAST((CASE WHEN CM1.UserId = @RequestingUserId THEN 1 ELSE 0 END) AS VARCHAR(1)) + '",'
			+ '"FullName":"' + UP.FullName + '",'
			+ '"UserProfileImage":"' + ISNULL(UP.UserProfileImage,'') + '"}'
		FROM
			dbo.ChatMember AS CM1
		INNER JOIN
			VW_UserProfile AS UP 
			ON(CM1.UserId = UP.UserId)
		WHERE CM1.ChatId = CM.ChatId
		FOR XML PATH ('') , root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'') + ']' AS MemberList
	INTO #Tmp_Members
	FROM 
		dbo.ChatMember AS CM
	WHERE
		 CM.UserId = @RequestingUserId;
	

	-- Last Replied user and his/her message
	SELECT CR.ChatId, CR.UserId LastRepliedBy, A.LastChatReplyId,
		CR.Message AS LastMessage,
		[UP].[FullName] LastRepliedByName,
		UP.[UserProfileImage] LastRepliedProfileImage
	INTO #Tmp_LastReply
		
	FROM
		dbo.ChatReply CR
	INNER JOIN
		(SELECT
			MAX([CR1].[ChatReplyId]) AS [LastChatReplyId]		
		FROM
			dbo.ChatReply CR1
		INNER JOIN
			#Tmp_Chat T
			ON T.ChatId = CR1.ChatId
		GROUP BY CR1.ChatId) A
		ON CR.ChatReplyId = A.LastChatReplyId
	INNER JOIN
		VW_UserProfile AS UP 
		ON CR.UserId = UP.UserId
		
	-- Chat Unread Count
	SELECT CR.ChatId ,CM.LastSeenId, CM.LastSeenDate, COUNT(1) AS UnReadCount
	INTO
		#Tmp_Unread
	FROM 
		ChatMember CM
	LEFT JOIN 
		[ChatReply] AS [CR] 
		ON([CR].[ChatId] = CM.[ChatId])
		AND CR.ChatReplyId > ISNULL(CM.LastSeenId, 0)
	WHERE 
		CM.UserId = @RequestingUserId
		AND CR.ChatReplyId IS NOT NULL
	GROUP BY [CR].[ChatId],CM.LastSeenId, CM.LastSeenDate
	
	SELECT 
		C.ChatId
		,C.GroupName
		,TM.MemberList
		,TU.LastSeenId
		,TU.LastSeenDate
		,TU.UnReadCount
		,TL.LastChatReplyId
		,TL.LastMessage
		,TL.LastRepliedBy
		,TL.LastRepliedByName
		,TL.LastRepliedProfileImage
	FROM 
		dbo.Chat C
	INNER JOIN
		#Tmp_Members TM
		ON C.ChatId = TM.ChatId
	INNER JOIN
		#Tmp_Unread TU
		ON C.ChatId = TU.ChatId
	LEFT JOIN
		#Tmp_LastReply TL
		ON C.ChatId = TL.ChatId
	
	
	DROP TABLE #Tmp_Members;
	DROP TABLE #Tmp_Unread;
	DROP TABLE #Tmp_LastReply;
	DROP TABLE #Tmp_Chat;

END


