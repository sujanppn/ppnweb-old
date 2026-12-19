
CREATE TRIGGER [dbo].[trgSeasonTeamCoach_ChatMember]
ON [dbo].[SeasonTeamCoach]
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @SeasonTeamId BIGINT, @ChatId BIGINT, @UserId INT;

	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		SELECT @SeasonTeamId = TBL.SeasonTeamId, @UserId = OC.UserId 
		FROM inserted TBL
		INNER JOIN OrganizationCoach OC ON OC.CoachId = TBL.CoachId;

		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = @SeasonTeamId AND GroupType = 'T';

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
						SELECT @ChatId, @UserId, @CurDate FROM inserted;
					END;
				END;
			END;
			ELSE -- CASE OF INSERT
			BEGIN 
				IF NOT EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
				BEGIN
					INSERT INTO [PPNChat].[dbo].ChatMember (ChatId, UserId, CreateDate)
					SELECT @ChatId, @UserId, @CurDate FROM inserted;
				END;
			END;
		END;
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		SELECT @SeasonTeamId = TBL.SeasonTeamId, @UserId = OC.UserId 
		FROM deleted TBL
		INNER JOIN OrganizationCoach OC ON OC.CoachId = TBL.CoachId;

		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = @SeasonTeamId AND GroupType = 'T';

		IF(ISNULL(@ChatId, 0) <> 0)
		BEGIN
			IF EXISTS(SELECT 1 FROM [PPNChat].[dbo].ChatMember WHERE ChatId = @ChatId AND UserId = @UserId AND DeletedDate IS NULL)
			UPDATE [PPNChat].[dbo].ChatMember SET DeletedDate = @CurDate WHERE ChatId = @ChatId AND UserId = @UserId;
		END;
	END;

END;