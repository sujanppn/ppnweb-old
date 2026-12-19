-- =============================================
-- Author:		Krishna Prasad Belbase
-- Create date: 2017-12-26
-- Description:	Store proc for chreating chat individual and update
-- =============================================
/*  TEST
--DECLARE @MsgType VARCHAR(20), @MsgText VARCHAR(100), @ChatReplyId INT , @ChatId INT = 3
EXEC  [dbo].[ChatReply.Update] 
						  @RequestingUserId          =1061,
						  @MessageType=I,
						  @ChatMemberUserId       =   1062,
						  @ChatId     =  3 ,
						  @Message    =      'ARE YOU THERE CHECK1'
						 
--SELECT @MsgType AS MsgType, @MsgText AS MsgText, @ChatReplyId AS ChatReplyId, @ChatId AS ChatId
*/

ALTER PROCEDURE [dbo].[ChatReply.Update] 
(
	@RequestingUserId	INT,
	@MessageType		Char(2),
	@ChatMemberUserId	BIGINT,
	@Message			NVARCHAR(250),
	@ChatId				BIGINT = NULL 
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @ChatRepliedByName VARCHAR(100), @ChatReplyId BIGINT, @RepliedUserProfileImage VARCHAR(500)
	
	--=======
	SELECT @ChatRepliedByName = FullName, @RepliedUserProfileImage = UserProfileImage 
	FROM VW_UserProfile 
	WHERE
		UserId = @RequestingUserId;
	
	CREATE TABLE #Tmp_Chat
	(
		ChatId 		BIGINT
		,ChatRepliedByName VARCHAR(100)
		,ChatReplyId BIGINT
		,MsgType VARCHAR(10)
		,MsgText VARCHAR(200)
	);

	
	IF NOT  EXISTS (SELECT ChatId from ChatMember where ChatId=@ChatId and UserId=@RequestingUserId AND DeletedDate IS NULL)
	AND ISNULL(@ChatId,0) <> 0
	BEGIN
		INSERT INTO #Tmp_Chat
		(ChatId, ChatRepliedByName, ChatReplyId, MsgType,MsgText)
		VALUES
		(@ChatId, @ChatRepliedByName, NULL, 'ERROR' , 'You are no longer a member of this group');
		
		SELECT *, @RepliedUserProfileImage AS RepliedUserProfileImage FROM #Tmp_Chat
		
		RETURN;
	END;

	DECLARE @TblChatId table(ChatId BIGINT )  
	DECLARE @TblChatReplyId table(ChatReplyId BIGINT )  
	DECLARE @CurDate DATETIME = GETUTCDATE();



	-- CASE FOR Individual chat
	IF ISNULL(@ChatId,0)=0		   
	BEGIN
--------------------------checking ChatId is already in database------for individual-------------For Group (chatId null means new one)
		SELECT @chatid=[C].[ChatId]
		FROM 
			[PPNChat].[dbo].[ChatMember] AS [CM]
		INNER JOIN 
			[Chat] AS [C] 
			ON [c].[ChatId] = [CM].[ChatId]
		WHERE 
			[CM].[UserId] IN(@RequestingUserId, @ChatMemberUserId)  
			AND C.MessageType = 'I'
			AND CM.DeletedDate IS NULL
		GROUP BY [C].[ChatId]
		HAVING COUNT(1) = 2
	END
		  
-------------------------inserting chat table
	IF ISNULL(@ChatId,0)=0
	-- indicates chat id not created for these two people
	BEGIN
		INSERT INTO [dbo].[Chat]
		([MessageType],
		[DateStarted]
		)
		OUTPUT INSERTED.ChatId INTO @TblChatId
		VALUES
		(@MessageType,
		@CurDate
		)

		-- GET THE chatId
		SELECT @ChatId=ChatId
		FROM @TblChatId;

---------------------insterting ChatMember table
		INSERT INTO [dbo].[ChatMember] ([ChatId], [UserId], [CreateDate])
		VALUES (@ChatId, @RequestingUserId,@CurDate)
		
		IF (ISNULL(@RequestingUserId, 0) <> ISNULL(@ChatMemberUserId, 0))
		BEGIN
			INSERT INTO [dbo].[ChatMember] ([ChatId], [UserId], [CreateDate])
			VALUES(@ChatId, @ChatMemberUserId, @CurDate)
		END;
	END
	
	-- FOR ALL CASE -- insert into chat reply table
	INSERT INTO [dbo].[ChatReply]
	(
		[UserId],
		[ChatId],
		[Message],
		[ReplyDate]
	)
	OUTPUT inserted.ChatReplyId INTO @TblChatReplyId
	VALUES
	(
		@RequestingUserId,
		@ChatId,
		@Message,
		@CurDate
	)

	SELECT @ChatReplyId = ChatReplyId FROM @TblChatReplyId;
	
	--=== update last seend reply
	UPDATE dbo.ChatMember
	SET 
		LastSeenId = @ChatReplyId
		,LastSeenDate = @CurDate
	WHERE
		ChatId = @ChatId
		AND UserId = @RequestingUserId
		AND DeletedDate IS NULL;
		
		
	INSERT INTO #Tmp_Chat
	(ChatId, ChatRepliedByName, ChatReplyId, MsgType,MsgText)
	VALUES
	(@ChatId, @ChatRepliedByName, @ChatReplyId, 'OK' , 'OK');
	
	SELECT *, @RepliedUserProfileImage AS RepliedUserProfileImage FROM #Tmp_Chat;
	
	DROP TABLE #Tmp_Chat;
	
	EXEC [dbo].[ChatMemberWithDevice] 
	@ChatId=@ChatId,
	@RequestingUserId=@RequestingUserId
			
	
END; 
