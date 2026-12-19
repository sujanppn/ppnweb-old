

ALTER TRIGGER [dbo].[trgInviteesAttendance_ChatMember]
ON [dbo].[InviteesAttendance]
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @EventMetaId BIGINT, @ChatId BIGINT, @UserId INT;

	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		SELECT @EventMetaId = EventMetaId, @UserId = UserID FROM inserted;
		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = @EventMetaId AND GroupType = 'E';

		IF(ISNULL(@ChatId, 0) <> 0)
		BEGIN
			-- CASE OF UPDATE
			IF EXISTS(SELECT 1 FROM deleted)
			BEGIN
				IF EXISTS(SELECT 1 FROM inserted WHERE DeletedDate IS NOT NULL OR (IsSignUped = 0 AND AcceptEvent = 0))
				BEGIN
					-- CANCEL SIGNUP CASE
					IF EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId)
					UPDATE [PPNChat].[dbo].ChatMember SET DeletedDate = @CurDate WHERE ChatId = @ChatId AND UserId = @UserId;
				END
				ELSE
				BEGIN
					-- SIGNUP CASE
					IF NOT EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
					BEGIN
						INSERT INTO [PPNChat].[dbo].ChatMember (ChatId, UserId, CreateDate)
						SELECT @ChatId, I.UserId,@CurDate FROM inserted I
						LEFT JOIN 
							[PPNChat].[dbo].ChatMember CM
							ON I.UserId = CM.UserId
							AND CM.ChatId = @ChatId
						WHERE CM.ChatMemberId IS NULL;
					END;
				END;
			END;
			ELSE -- CASE OF INSERT
			BEGIN 
				IF NOT EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
				BEGIN
					INSERT INTO [PPNChat].[dbo].ChatMember (ChatId, UserId, CreateDate)
					SELECT @ChatId, I.UserId,@CurDate FROM inserted I
						LEFT JOIN 
							[PPNChat].[dbo].ChatMember CM
							ON I.UserId = CM.UserId
							AND CM.ChatId = @ChatId
						WHERE CM.ChatMemberId IS NULL;;
				END;
			END;
		END;
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		SELECT @EventMetaId = EventMetaId, @UserId = UserID FROM deleted;
		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = @EventMetaId AND GroupType = 'E';
	
		IF(ISNULL(@ChatId, 0) <> 0)
		BEGIN
			IF EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
			UPDATE [PPNChat].[dbo].ChatMember SET DeletedDate = @CurDate WHERE ChatId = @ChatId AND UserId = @UserId;
		END;
	END;

END;