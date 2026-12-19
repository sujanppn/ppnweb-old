
/*to save the retake date of handicap event
@Created By: Manoj Kumar Shrestha
Created Date: 22-Jan-2019
Test: 


EXEC [dbo].[sp.HitterHandicapRetake.Save]
	@EventMetaId		 = 1009
	, @RetakeDate  = '28-jan-2019'
	,@RequestingUserId = null

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.HitterHandicapRetake.Save]
(
	@EventMetaId			BIGINT = NULL
	,@RetakeDate			DATETIME = NULL
	,@RequestingUserId		INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PrevRetakeNo SMALLINT, @Curdate DATETIME = GETUTCDATE(),@RetakeId INT,@RetakeNo SMALLINT
	,@PrevRetakeDate DATETIME,@MsgType VARCHAR(10),@MsgText VARCHAR(200); ;
	DECLARE @TblRetakeId TABLE (RetakeId INT);
	
	SET @RetakeId = NULL
	SET @RetakeNo = 0;
	
	IF @EventMetaId IS NULL OR NOT EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please enter the valid EventMetaId'
		SELECT @RetakeId AS RetakeId, @RetakeNo AS RetakeNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
	
	IF @RetakeDate IS NULL
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please enter the valid Retake date'
		SELECT @RetakeId AS RetakeId, @RetakeNo AS RetakeNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM HitterHandicapRetake
				WHERE	
					EventMetaId = @EventMetaId)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'The retake date for this event already exists.'
		SELECT @RetakeId AS RetakeId, @RetakeNo AS RetakeNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN; 
	END;
	
	-- CHECKING retake date already exists or not
	/*IF EXISTS (SELECT 1 FROM HitterHandicapRetake
				WHERE	
					EventMetaId = @EventMetaId
					AND CAST(RetakeDate AS DATE) = CAST(@RetakeDate AS DATE))
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'This retake date already exists for the Event.'
		SELECT @RetakeId AS RetakeId, @RetakeNo AS RetakeNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN; 
	END;*/
	
	SELECT @PrevRetakeNo = MAX(RetakeNo), @PrevRetakeDate = MAX(RetakeDate) 
	FROM 
		HitterHandicapRetake
	WHERE	
		EventMetaId = @EventMetaId;
		
	IF @PrevRetakeDate IS NULL
		SELECT @PrevRetakeDate = StartDate
		FROM	
			EventMeta
		WHERE
			EventMetaId = @EventMetaId;
	
	IF @RetakeDate < @PrevRetakeDate
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Retake date should be greater than previous one'
		SELECT @RetakeId AS RetakeId, @RetakeNo AS RetakeNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN; 
	END;
		
	SET @RetakeNo = ISNULL(@PrevRetakeNo,0) + 1;
	--=======
	INSERT INTO HitterHandiCapRetake
	(EventMetaId,RetakeNo,RetakeDate,CreatedDate,CreatedBy)
	OUTPUT inserted.RetakeId INTO @TblRetakeId
	VALUES 
	(@EventMetaId,@RetakeNo,@RetakeDate,@Curdate,@RequestingUserId)
		
	SELECT @RetakeId = RetakeId FROM @TblRetakeId;
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	SELECT @RetakeId AS RetakeId, @RetakeNo AS RetakeNo, @MsgType AS MsgType,@MsgText AS MsgText
	
END;