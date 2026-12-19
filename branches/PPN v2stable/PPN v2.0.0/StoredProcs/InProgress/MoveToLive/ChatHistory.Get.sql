-- =============================================
-- Author:		KRISHNA PRASAD BELBASE
-- Create date: 2017-12-27
-- Description:	Getting chat List of particular chating user.
-- =============================================
/* 

EXEC [dbo].[ChatHistory.Get]
@RequestingUserId=3,
@ChatWithUserId = 0,
@ChatId =10,
@PageNumber = 1,
@PageSize = 10,
@IsShowAll  = 0
	
*/

ALTER PROCEDURE [dbo].[ChatHistory.Get] 
(
	@RequestingUserId      	INT,
	@ChatWithUserId			INT = NULL,
	@ChatId                	BIGINT = NULL,
	@PageNumber            	INT=1,
	@PageSize              	INT=5,
	@IsShowAll             	BIT = 0,
	@RootUrl				VARCHAR(100) = ''
)								
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @Url  NVARCHAR(100)
	
	IF ISNULL(@ChatId,0) = 0 AND ISNULL(@ChatWithUserId,0) <> 0
	BEGIN
		SELECT @ChatId = CM.ChatId FROM dbo.ChatMember AS CM
		INNER JOIN
			Chat C
			ON C.ChatId = CM.ChatId
		WHERE
			CM.UserId IN (@RequestingUserId, @ChatWithUserId)
			AND C.MessageType = 'I'
		GROUP BY
			CM.ChatId
		HAVING COUNT(1) = 2
	END;
	
	IF ISNULL(@ChatId,0)<> 0
	BEGIN

		-- UPDATE Unread Message
		UPDATE 
			ChatMember 
		SET 
			LastSeenId = (SELECT MAX(ChatReplyId) FROM ChatReply WHERE ChatId = @ChatId)
		WHERE 
			ChatId = @ChatId
			AND UserId = @RequestingUserId

		SELECT (ROW_NUMBER() OVER(ORDER BY [CR].[ChatReplyId] DESC)) AS [RowNumber],
			[CR].[UserId],
			[CR].[ChatReplyId],
			CR.[Message],
			CR.[ReplyDate],
			[UP].UserProfileImage AS UserProfileImage,
			[UP].[FullName]
		INTO [#TmpTbl]
		FROM 
			[ChatReply] AS [CR]
		INNER JOIN 
			[ChatMember] AS [CM] 
			ON([CM].[ChatId] = [CR].[ChatId]
			AND [CM].[UserId] = @RequestingUserId AND CM.DeletedDate IS NULL)
		INNER JOIN 
			[VW_UserProfile] AS [UP] 
			ON([UP].[UserId] = [CR].[UserId])
		LEFT JOIN 
			[ChatDelete] AS [CD] 
			ON([CR].[ChatReplyId] = [CD].[ChatReplyId]
			AND [CD].[DeletedByUserId] = @RequestingUserId)
		WHERE [CR].[ChatId] = @ChatId
			AND [CR].[DeletedDate] IS NULL
			AND [CD].[ChatReplyId] IS NULL
			AND ([CM].[AccessAfter] IS NULL OR [CM].[AccessAfter] < GETUTCDATE())
			AND ([CM].[AccessAfter] IS NULL OR [CM].[AccessAfter] < CR.ReplyDate)
		ORDER BY [CR].[ChatReplyId] DESC
		
		--===========
		SELECT
			[UserId] 	AS RepliedBy,
			[FullName]   AS RepliedByFullName,
			[ChatReplyId],
			[Message],
			[ReplyDate],
			[UserProfileImage] AS RepliedUserProfileImage
		FROM [#TmpTbl]
		WHERE(@IsShowAll = 1
			OR ([RowNumber] > ((@PageNumber - 1) * @PageSize)))
			AND ((@IsShowAll = 1
			OR [RowNumber] <= ((@PageNumber - 1) * @PageSize) + @PageSize))
		ORDER BY [RowNumber] desc
	END;
	ELSE 
	BEGIN
		SELECT  
			0 AS RepliedBy,
			'' AS RepliedByFullName,
			0 AS ChatReplyId,
			'' AS [Message],
			GETUTCDATE() AS ReplyDate,
			'' AS RepliedUserProfileImage 
		FROM 
			ChatReply
		WHERE 1 = 0

	END;
	
END



