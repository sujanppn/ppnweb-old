
/* save the hitter handicap score of users (BULK data at a time)
@Created By: Manoj Kumar Shrestha
Created Date: 25-Jan-2019
Test: 


EXEC [dbo].[sp.HitterHandicap.BulkInsert]
	@EventMetaId		 = 1009
	, @UserId  = 439
	,@RetakeId	 = NULL
	,@HHScores = -- table input
	,@RequestingUserId		 = NULL
	
*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.HitterHandicap.BulkInsert]
(
	@EventMetaId			BIGINT
	,@UserId				INT
	,@RetakeId				INT = NULL
	,@HHScores			UT_HitterHandicap READONLY
	,@RequestingUserId		INT = NULL
	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @Curdate DATETIME = GETUTCDATE(),@MsgType VARCHAR(10),@MsgText VARCHAR(200);
	
	IF @RetakeId = 0
		SET @RetakeId = NULL;
	
	IF @EventMetaId IS NULL OR NOT EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please enter the valid EventMetaId'
		SELECT  @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
	
	
	BEGIN TRANSACTION HHUpdate;
	
	BEGIN TRY
		--=== UPDATE FIRST IF DATA EXISTS
		UPDATE
			HH
		SET
			HH.Score = S.Score
		FROM
			HitterHandicap HH
		INNER JOIN
			@HHScores S
			ON S.HitterRound = HH.HitterRound
			AND S.SerialNo = HH.SerialNo
		WHERE
			 HH.EventMetaId = @EventMetaId
			AND HH.UserId = @UserId
			AND ISNULL(HH.RetakeId,0) = ISNULL(@RetakeId,0)
		
		-- INSERT NEW DATA ONLY
		INSERT INTO HitterHandicap
		(EventMetaId, UserId, HitterRound, SerialNo, Score, RetakeId,CreatedDate, CreatedBy)
		SELECT @EventMetaId, @UserId, S.HitterRound, S.SerialNo, S.Score, @RetakeId,@CurDate, @RequestingUserId
		FROM
			@HHScores S
		LEFT JOIN
			HitterHandicap H
			ON S.HitterRound = H.HitterRound
			AND S.SerialNo = H.SerialNo
			AND H.EventMetaId = @EventMetaId
			AND H.UserId = @UserId
			AND ISNULL(H.RetakeId,0) = ISNULL(@RetakeId,0)
		WHERE 
			H.HitterHandicapId IS NULL;
			
		
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION;
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Issue occured while saving data on HitterHandicap.'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'SP.HitterHandicap.Bulkinsert',
		'Data Insert error in HitterHandicap', Error_Line(), GetUtcDate(),@RequestingUserId);
		SELECT @MsgType AS MsgType, @MsgText AS MsgText
		RETURN;
	END CATCH;
	
	
	--========== to update HitterHandicapStatus as completed =========
	DECLARE @Iscompleted BIT ;
	IF (SELECT COUNT(*) FROM 
			HitterHandicap HH
		WHERE
			HH.EventMetaId = @EventMetaId
			AND HH.UserId = @UserId
			AND ISNULL(HH.ReTakeId,0) = ISNULL(@ReTakeId,0)) = 30
	BEGIN
		SET @Iscompleted = 1;
	END;
	ELSE
	BEGIN
		SET @Iscompleted = 0;
	END;
	
	BEGIN TRY
		IF EXISTS (SELECT 1 FROM
						HitterHandicapStatus HS
					WHERE
						HS.EventMetaId = @EventMetaId
						AND HS.UserId = @UserId
						AND ISNULL(HS.ReTakeId,0) = ISNULL(@ReTakeId,0))
		BEGIN
			UPDATE HS SET HS.Iscompleted = @Iscompleted
			FROM 
				HitterHandicapStatus HS
			WHERE
				HS.EventMetaId = @EventMetaId
				AND HS.UserId = @UserId
				AND ISNULL(HS.ReTakeId,0) = ISNULL(@ReTakeId,0)
				
		END;
		ELSE 
		BEGIN
			INSERT INTO HitterHandicapStatus
			(EventMetaId, UserId, ReTakeId, Iscompleted)
			VALUES
			(@EventMetaId, @UserId, @ReTakeId, @Iscompleted);
		END;
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION;
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Issue occured while saving data on HitterHandicap status.'
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_number(),Error_Message(),'SP.HitterHandicap.Bulkinsert',
		'Data Insert error in HitterHandicap status', Error_Line(), GetUtcDate(),@RequestingUserId);
		SELECT @MsgType AS MsgType, @MsgText AS MsgText
		RETURN;
	END CATCH;
	
		
	COMMIT TRANSACTION;
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
	SELECT @MsgType AS MsgType, @MsgText AS MsgText
END;