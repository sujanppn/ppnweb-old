
CREATE TRIGGER [dbo].[trgHitterHandicapStatus]
ON [dbo].[HitterHandicap]
AFTER INSERT, DELETE
AS 
BEGIN
	DECLARE @Iscompleted BIT ;
	
	-- CASE OF INSERT
	IF EXISTS (SELECT 1 FROM inserted) AND NOT EXISTS(SELECT 1 FROM deleted)
	BEGIN
		IF (SELECT COUNT(*) FROM inserted) = 1
		BEGIN
			IF (SELECT COUNT(*) FROM 
					HitterHandicap HH
				INNER JOIN
					Inserted I
					ON I.EventMetaId = HH.EventMetaId
					AND I.UserId = HH.UserId
					AND ISNULL(I.ReTakeId,0) = ISNULL(HH.ReTakeId,0)) = 30
			BEGIN
				SET @Iscompleted = 1;
			END;
			ELSE
			BEGIN
				SET @Iscompleted = 0;
			END;
			
			IF EXISTS (SELECT 1 FROM
							HitterHandicapStatus HS
						INNER JOIN
							Inserted I
							ON I.EventMetaId = HS.EventMetaId
							AND I.UserId = HS.UserId
							AND ISNULL(I.ReTakeId,0) = ISNULL(HS.ReTakeId,0)
						WHERE	
							HS.Iscompleted <> @Iscompleted)
			BEGIN
				UPDATE HS SET HS.Iscompleted = @Iscompleted
				FROM 
					HitterHandicapStatus HS
				INNER JOIN
					Inserted I
					ON I.EventMetaId = HS.EventMetaId
					AND I.UserId = HS.UserId
					AND ISNULL(I.ReTakeId,0) = ISNULL(HS.ReTakeId,0)
			END;
			ELSE IF NOT EXISTS (SELECT 1 FROM
							HitterHandicapStatus HS
						INNER JOIN
							Inserted I
							ON I.EventMetaId = HS.EventMetaId
							AND I.UserId = HS.UserId
							AND ISNULL(I.ReTakeId,0) = ISNULL(HS.ReTakeId,0))
			BEGIN
				INSERT INTO HitterHandicapStatus
				(EventMetaId, UserId, ReTakeId, Iscompleted)
				SELECT EventMetaId, UserId, ReTakeId, @Iscompleted FROM Inserted;
			END;
		END;		
	END;
	--CASE OF DELETE 	
	ELSE IF EXISTS(SELECT 1 FROM deleted)
	BEGIN
		IF EXISTS (SELECT 1 FROM
						HitterHandicap HH
					INNER JOIN
						Deleted D
						ON D.EventMetaId = HH.EventMetaId
						AND D.UserId = HH.UserId
						AND ISNULL(D.ReTakeId,0) = ISNULL(HH.ReTakeId,0))
		BEGIN
			UPDATE HS SET HS.Iscompleted = 0
			FROM 
				HitterHandicapStatus HS
			INNER JOIN
				Deleted D
				ON D.EventMetaId = HS.EventMetaId
				AND D.UserId = HS.UserId
				AND ISNULL(D.ReTakeId,0) = ISNULL(HS.ReTakeId,0)
		END;
		ELSE
		BEGIN
			DELETE HS FROM 
				HitterHandicapStatus HS
			INNER JOIN
				Deleted D
				ON D.EventMetaId = HS.EventMetaId
				AND D.UserId = HS.UserId
				AND ISNULL(D.ReTakeId,0) = ISNULL(HS.ReTakeId,0)
		END;
	END;
	
END;