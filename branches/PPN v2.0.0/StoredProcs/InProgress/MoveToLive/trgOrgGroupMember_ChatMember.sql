
CREATE TRIGGER [dbo].[trgOrgGroupMember_ChatMember]
ON [dbo].[OrgGroupMember]
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @OrgGroupId BIGINT, @ChatId BIGINT, @UserId INT;

	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		SELECT @OrgGroupId = OrgGroupId, @UserId = UserId FROM inserted;
		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = @OrgGroupId AND GroupType = 'G';

		IF(ISNULL(@ChatId, 0) <> 0)
		BEGIN
			-- CASE OF UPDATE
			IF EXISTS(SELECT 1 FROM deleted)
			BEGIN
				--IF UPDATE(DeletedDate)

				IF EXISTS(SELECT 1 FROM inserted WHERE DeletedDate IS NOT NULL)
				BEGIN
					-- DELETED CASE
					IF EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
					UPDATE [PPNChat].[dbo].ChatMember SET DeletedDate = @CurDate WHERE ChatId = @ChatId AND UserId = @UserId;
				END
				ELSE
				BEGIN
					-- MEMBER UPDATED CASE
					IF NOT EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
					BEGIN
						INSERT INTO [PPNChat].[dbo].ChatMember (ChatId, UserId, CreateDate)
						SELECT @ChatId, UserId, @CurDate FROM inserted;
					END;
				END;
			END;
			ELSE -- CASE OF INSERT
			BEGIN 
				IF NOT EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
				BEGIN
					INSERT INTO [PPNChat].[dbo].ChatMember (ChatId, UserId, CreateDate)
					SELECT @ChatId, UserId, @CurDate FROM inserted;
				END;
			END;
		END;
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		SELECT @OrgGroupId = OrgGroupId, @UserId = UserID FROM deleted;
		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = @OrgGroupId AND GroupType = 'G';

		IF(ISNULL(@ChatId, 0) <> 0)
		BEGIN
			IF EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
			UPDATE [PPNChat].[dbo].ChatMember SET DeletedDate = @CurDate WHERE ChatId = @ChatId AND UserId = @UserId;
		END;
	END;

END;