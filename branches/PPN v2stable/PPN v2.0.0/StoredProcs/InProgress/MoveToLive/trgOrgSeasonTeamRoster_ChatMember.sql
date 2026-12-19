
CREATE TRIGGER [dbo].[trgOrgSeasonTeamRoster_ChatMember]
ON [dbo].[OrgSeasonTeamRoster]
AFTER INSERT, UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @ChatId BIGINT;

	-- FOR BULK DELETE AND INSERT/UPDATE CASES
	CREATE TABLE #TmpPlayers
	(
		UserId INT,
		SeasonTeamId BIGINT,
		DeletedDate DATETIME NULL
	)

	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		INSERT INTO #TmpPlayers(UserId, SeasonTeamId, DeletedDate)
		SELECT OP.UserId, TBL.SeasonTeamId, TBL.DeletedDate
		FROM inserted TBL
		INNER JOIN OrgPlayer OP ON OP.PlayerId = TBL.PlayerId AND OP.DeletedDate IS NULL;

		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = (SELECT TOP 1 SeasonTeamId FROM #TmpPlayers) AND GroupType = 'T';

		IF(ISNULL(@ChatId, 0) <> 0)
		BEGIN
			-- CASE OF UPDATE
			IF EXISTS(SELECT 1 FROM deleted)
			BEGIN
				-- DELETE CASE
				UPDATE CM  SET CM.DeletedDate = @CurDate 
				FROM [PPNChat].[dbo].ChatMember CM
				INNER JOIN #TmpPlayers TP ON TP.UserId = CM.UserId AND TP.DeletedDate IS NOT NULL
				WHERE CM.ChatId = @ChatId AND CM.DeletedDate IS NULL;

				-- UNDO DELETE CASE
				UPDATE CM SET CM.DeletedDate = NULL
				FROM [PPNChat].[dbo].ChatMember CM
				INNER JOIN #TmpPlayers TP ON TP.UserId = CM.UserId AND TP.DeletedDate IS NULL
				WHERE CM.ChatId = @ChatId AND CM.DeletedDate IS NOT NULL;

				-- INSERT CASE
				INSERT INTO [PPNChat].[dbo].ChatMember (ChatId, UserId, CreateDate)
				SELECT @ChatId, TP.UserId, @CurDate FROM #TmpPlayers TP
				LEFT JOIN [PPNChat].[dbo].ChatMember CM ON CM.UserId = TP.UserId AND CM.ChatId = @ChatId
				WHERE CM.ChatMemberId IS NULL;
			END;
			ELSE -- CASE OF INSERT
			BEGIN 
				INSERT INTO [PPNChat].[dbo].ChatMember (ChatId, UserId, CreateDate)
				SELECT @ChatId, TP.UserId, @CurDate FROM #TmpPlayers TP
				LEFT JOIN [PPNChat].[dbo].ChatMember CM ON CM.UserId = TP.UserId AND CM.ChatId = @ChatId
				WHERE CM.ChatMemberId IS NULL;

				UPDATE CM SET CM.DeletedDate = NULL
				FROM [PPNChat].[dbo].ChatMember CM
				INNER JOIN #TmpPlayers TP ON TP.UserId = CM.UserId AND TP.DeletedDate IS NULL
				WHERE CM.ChatId = @ChatId AND CM.DeletedDate IS NOT NULL;
			END;
		END;
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO #TmpPlayers(UserId, SeasonTeamId, DeletedDate)
		SELECT OP.UserId, TBL.SeasonTeamId, TBL.DeletedDate
		FROM deleted TBL
		INNER JOIN OrgPlayer OP ON OP.PlayerId = TBL.PlayerId AND OP.DeletedDate IS NULL;

		SELECT @ChatId = ChatId FROM [PPNChat].[dbo].Chat WHERE GroupId = (SELECT TOP 1 SeasonTeamId FROM #TmpPlayers) AND GroupType = 'T';

		IF(ISNULL(@ChatId, 0) <> 0)
		BEGIN
			UPDATE CM  SET CM.DeletedDate = @CurDate 
			FROM [PPNChat].[dbo].ChatMember CM
			INNER JOIN #TmpPlayers TP ON TP.UserId = CM.UserId
			WHERE CM.ChatId = @ChatId AND CM.DeletedDate IS NULL;
		END;
	END;

	DROP TABLE #TmpPlayers;

END;