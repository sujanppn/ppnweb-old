-- =============================================
-- Author:		KRISHNA PRASAD BELBASE
-- Create date: 2017-12-28
-- Description:	CREATING CHAT GROUP

/*

EXEC [dbo].[ChatGroup.Create] 
@RequestingUserId = 3,
@InvitiesUserIds = '',
@ChatId = 0,
@GroupId = 62372,
@GroupName = 'Professional Team Training'

*/	
-- =============================================
ALTER PROCEDURE [dbo].[ChatGroup.Create] 
(
	@RequestingUserId   INT,
	@InvitiesUserIds	VARCHAR(MAX),
	@ChatId             BIGINT,
	@GroupName			NVARCHAR(100),
	@GroupId			BIGINT = NULL,
	@GroupType			CHAR(1) = NULL
)
AS
BEGIN

	SET NOCOUNT ON;
	DECLARE @TblChatId TABLE([ChatId] BIGINT)
	DECLARE @CurDate DATETIME=GETUTCDATE();

	-- Multiple Invited user into temporary table
	SELECT *
	INTO [#UserTbl]
	FROM [dbo].[fnSplitString](@InvitiesUserIds, ',')

	print 'ma1'
	
	--First time chat
	IF ISNULL(@ChatId,0)=0
	BEGIN
	   print 'ma2'
	   print @GroupName;
		 print @GroupId
		print @GroupType
		print @CurDate
		INSERT INTO [dbo].[Chat]
		([MessageType],
		[GroupName],
		[GroupId],
		[GroupType],
		[DateStarted])
		OUTPUT [INSERTED].[ChatId]	INTO @TblChatId
		VALUES
		('G',
		@GroupName ,
		@GroupId,
		@GroupType,
		@CurDate
		)
		print 'ma3'
		print error_message()
		SELECT @ChatId=[ChatId]	FROM @TblChatId  print 'man4'
-------------------------------------INSERTING REQUESTING USER INTO CHATMEMEBR--------------------------------
		IF NOT EXISTS 
			(SELECT 1 FROM [dbo].[ChatMember] 
				WHERE 
				ChatId = @ChatId 
				AND UserId = @RequestingUserId 
				AND DeletedDate IS NULL)
		BEGIN
			INSERT INTO [dbo].[ChatMember]
			([ChatId],	[UserId],[CreateDate]) 
			VALUES 
			(@ChatId,@RequestingUserId,@CurDate)
		END;
----------------------------------INSERTING INVITIES USER INTO CHATMEMEBR--------------------------------------
		INSERT INTO [dbo].[ChatMember]
		([ChatId],	[UserId],	[CreateDate])
		SELECT @ChatId,	U.[splitdata], @CurDate
		FROM [#UserTbl] U
		LEFT JOIN
			[dbo].[ChatMember] CM
			ON U.splitdata = CM.UserId
			AND CM.ChatId = @ChatId
		WHERE
			CM.ChatMemberId IS NULL;

		INSERT INTO [dbo].[ChatAdmin]
		([ChatId],
		[UserId],
		[CreatedDate])
		VALUES
		(@ChatId,
		@RequestingUserId,
		@CurDate
		)

	END
	ELSE -- add additional Member in the group
	BEGIN
		print 'ma6'
		INSERT INTO [dbo].[ChatMember]
		([ChatId], [UserId], [CreateDate],[AccessAfter])
		SELECT @ChatId,	[splitdata], @CurDate,	@CurDate
		FROM [#UserTbl] U
		LEFT JOIN
			[dbo].[ChatMember] CM
			ON U.splitdata = CM.UserId
			AND CM.ChatId = @ChatId
		WHERE
			CM.ChatMemberId IS NULL;

		-- update group name
		DECLARE @CurrentGroupName NVARCHAR(100) = (SELECT GroupName FROM Chat where ChatId = @ChatId);
		IF(@GroupName <> @CurrentGroupName)
		BEGIN
			UPDATE Chat SET GroupName = @GroupName WHERE ChatId = @ChatId
		END
	END

	SELECT 
		@ChatId AS ChatId,
		@GroupName AS GroupName


END
