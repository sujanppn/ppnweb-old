/* save the hitter handicap score of users (single data at a time)
@Created By: Manoj Kumar Shrestha
Created Date: 21-Jan-2019
Test: 

--DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@NextHitterRound SMALLINT,@NextSerialNo SMALLINT;
EXEC [dbo].[sp.HitterHandicap.SingleData.Save]
	@EventMetaId		 = 1009
	, @UserId  = 439
	,@HitterRound = 1
	,@SerialNo	=1
	,@Score	= 52
	,@RetakeId	 = NULL
	,@RequestingUserId		 = NULL
	
	
	--,@NextHitterRound  = @NextHitterRound OUTPUT
	--,@NextSerialNo = @NextSerialNo OUTPUT
	--,@MsgType =	@MsgType OUTPUT
	--,@MsgText =	@MsgText OUTPUT

--SELECT @MsgType, @MsgText,@NextHitterRound,@NextSerialNo

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.HitterHandicap.SingleData.Save]
(
	@EventMetaId			BIGINT
	,@UserId				INT
	,@HitterRound			SMALLINT
	,@SerialNo				SMALLINT
	,@Score					INT
	,@RetakeId				INT = NULL
	,@RequestingUserId		INT = NULL
	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @Curdate DATETIME = GETUTCDATE(),@NextHitterRound SMALLINT,@NextSerialNo SMALLINT 
	,@MsgType VARCHAR(10),@MsgText VARCHAR(200),@PlayerCanExecute BIT,@UserEditionCategory VARCHAR(10);
	
	IF @EventMetaId IS NULL OR NOT EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please enter the valid EventMetaId'
		SELECT @NextHitterRound AS NextHitterRound, @NextSerialNo AS NextSerialNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
		
	IF @HitterRound IS NULL 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Hitter handicap round should not be null'
		SELECT @NextHitterRound AS NextHitterRound, @NextSerialNo AS NextSerialNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
	
	IF @SerialNo IS NULL 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Hitter handicap serial no should not be null'
		SELECT @NextHitterRound AS NextHitterRound, @NextSerialNo AS NextSerialNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
	
	IF @Score IS NULL 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Score should not be null'
		SELECT @NextHitterRound AS NextHitterRound, @NextSerialNo AS NextSerialNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
	
	/*SELECT @PlayerCanExecute = PlayerCanExecute FROM EventMeta WHERE EventMetaId = @EventMetaId;
	
	SELECT @UserEditionCategory = EditionCategoryShortName
	FROM
		VW_UserProfile UI
	WHERE 
		UI.UserId = @RequestingUserId;
		
	IF @UserEditionCategory IN ('PL','PR') AND ISNULL(@PlayerCanExecute,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player is not allowed to enter the data.'
		SELECT @NextHitterRound AS NextHitterRound, @NextSerialNo AS NextSerialNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;
	END;
	
	IF @UserEditionCategory = 'CO'
	*/
	/*DECLARE @RetakeNo SMALLINT = 0;
	
	IF ISNULL(RetakeId,0) =0
	BEGIN
		SET @RetakeNo = 0;
	END
	ELSE
	BEGIN
		SET @RetakeNo = (SELECT  RetakeNo FROM HitterHandiCapRetake
							WHERE 
	END;*/
	
	/*
		Handicap event: there are 3 Round with 10 scores in each round
	*/
	IF @SerialNo < 10
	BEGIN
		SET @NextSerialNo = @SerialNo + 1;
		SET @NextHitterRound = @HitterRound;
	END;
	ELSE
	BEGIN
		SET @NextSerialNo = 1;
		SET @NextHitterRound = @HitterRound + 1;
		IF @NextHitterRound > 3
		BEGIN
			SET @NextHitterRound = 1;
			--SET @NextRetakeNo = @RetakeNo + 1;
		END;
	END;
	
	IF @ReTakeId = 0
		SET @ReTakeId = NULL;
		
	-- checking if any overlapping of scores happening
	IF EXISTS (SELECT 1 FROM HitterHandicap 
				WHERE	
					EventMetaId = @EventMetaId
					AND UserId = @UserId
					AND HitterRound = @HitterRound
					AND SerialNo = @SerialNo
					AND ISNULL(ReTakeId,0) = ISNULL(@ReTakeId,0))
	BEGIN
		UPDATE
			HitterHandicap
		SET 
			Score = @Score
		WHERE	
			EventMetaId = @EventMetaId
			AND UserId = @UserId
			AND HitterRound = @HitterRound
			AND SerialNo = @SerialNo
			AND ISNULL(ReTakeId,0) = ISNULL(@ReTakeId,0)
		/*SET @MsgType = 'ERROR'
		SET @MsgText = 'Score already entered for the position.'
		SELECT @NextHitterRound AS NextHitterRound, @NextSerialNo AS NextSerialNo, @MsgType AS MsgType,@MsgText AS MsgText
		RETURN;*/
	END;
	ELSE
	BEGIN
		
		
		INSERT INTO HitterHandicap
		(EventMetaId,UserId,HitterRound,SerialNo,Score,ReTakeId,CreatedDate, CreatedBy)
		VALUES
		(@EventMetaId,@UserId,@HitterRound,@SerialNo,@Score,@ReTakeId,@CurDate, @RequestingUserId);
		
		
	END;
	
	
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
	
	-- Selecting the position for the next score
	SELECT @NextHitterRound AS NextHitterRound, @NextSerialNo AS NextSerialNo, @MsgType AS MsgType,@MsgText AS MsgText
	
	 
END;