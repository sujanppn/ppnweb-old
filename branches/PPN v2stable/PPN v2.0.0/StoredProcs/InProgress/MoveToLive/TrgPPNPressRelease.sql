
ALTER TRIGGER [dbo].[TrgPPNPressRelease]
ON [dbo].[PPNPressRelease]
AFTER UPDATE, DELETE
AS 
BEGIN
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF EXISTS (SELECT 1 FROM inserted)
	BEGIN
		-- CASE OF UPDATE
		IF EXISTS(SELECT 1 FROM deleted)
		BEGIN			
			INSERT INTO PPNPressReleaseAudit
				(ActionType,PPNPressReleaseId,PressReleaseDate,PressReleaseTitle,PressReleaseBody, CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, ChangedBy, ChangedDate)
				SELECT 'UPDATE',PPNPressReleaseId,PressReleaseDate,PressReleaseTitle,PressReleaseBody, CreatedBy, CreatedDate, UpdatedBy, UpdatedDate,NULL,@CurDate
			FROM
				deleted;		
		END;
		
	END;
	ELSE -- CASE OF DELETE
	BEGIN
		INSERT INTO PPNPressReleaseAudit
			(ActionType,PPNPressReleaseId,PressReleaseDate,PressReleaseTitle,PressReleaseBody, CreatedBy, CreatedDate, UpdatedBy, UpdatedDate,ChangedBy,ChangedDate)
			SELECT 'DELETE',PPNPressReleaseId,PressReleaseDate,PressReleaseTitle,PressReleaseBody, CreatedBy, CreatedDate, UpdatedBy, UpdatedDate,NULL,@CurDate
		FROM deleted;
	END;

END;