

/*
Created by:      Manoj Kumar Shrestha
Created Date:    19-Aug-2015
Desc:            Update Data to [dbo].[GameLineUpCard] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.GameLineUpCard.Update]
@ActionType  = 'UPDATE'
,@GameLineUpCardId = 0
,@LineUpNumber = 0
,@PlayerId = 0
,@GameRosterPlayerId = 0
,@GameRosterId = 0
,@DesignatedHitterId = 0
,@IsDesignatedHitter = 1
,@IsSubstitute = 1
,@CreatedDate = ''
,@CreatedBy = 0
,@DeletedDate = ''
,@DeletedBy = 0
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GameLineUpCard.Update]
(
	@ActionType VARCHAR(10)
	,@GameLineUpCardId INT = 0
	,@PositionId	INT = 0
	,@PositionSerialNo	INT = 0
	,@LineUpNumber INT = NULL
	,@GameRosterPlayerId INT = NULL
	,@GameRosterId BIGINT = NULL
	,@DesignatedHitterId INT = NULL
	,@IsDesignatedHitter BIT = NULL
	,@IsSubstitute BIT = NULL
	,@CreatedDate DATETIME = NULL
	,@CreatedBy INT = NULL
	,@DeletedDate DATETIME = NULL
	,@DeletedBy INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

IF (
	(@ActionType = 'UPDATE')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[GameLineUpCard] WHERE [GameLineUpCardId] = @GameLineUpCardId)
)

BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END
IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
			BEGIN
				INSERT INTO [dbo].[GameLineUpCard]
				(
					[LineUpNumber]
					,[GameRosterPlayerId]
					,[GameRosterId]
					,[DesignatedHitterId]
					,[IsDesignatedHitter]
					,[PositionId]
					,[PositionSerialNo]
					,[IsSubstitute]
					,[CreatedDate]
					,[CreatedBy]
					
				)
				VALUES
				(
					@LineUpNumber
					,@GameRosterPlayerId
					,@GameRosterId
					,@DesignatedHitterId
					,@IsDesignatedHitter
					,@PositionId
					,@PositionSerialNo
					,@IsSubstitute
					,@CreatedDate
					,@CreatedBy
					
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[GameLineUpCard]
				SET
					[LineUpNumber] = CASE WHEN ISNULL(@LineUpNumber,0) = 0 THEN [LineUpNumber] ELSE @LineUpNumber END
					,[GameRosterPlayerId] = CASE WHEN ISNULL(@GameRosterPlayerId,0) = 0 THEN [GameRosterPlayerId] ELSE @GameRosterPlayerId END
					,[GameRosterId] = CASE WHEN ISNULL(@GameRosterId,0) = 0 THEN [GameRosterId] ELSE @GameRosterId END
					,[DesignatedHitterId] = CASE WHEN ISNULL(@DesignatedHitterId,0) = 0 THEN [DesignatedHitterId] ELSE @DesignatedHitterId END
					,[IsDesignatedHitter] = CASE WHEN @IsDesignatedHitter IS NULL THEN [IsDesignatedHitter] ELSE @IsDesignatedHitter END
					,[PositionId] =  CASE WHEN ISNULL(@PositionId,0) = 0 THEN [PositionId] ELSE @PositionId END
					,PositionSerialNo = @PositionSerialNo
					,[IsSubstitute] = CASE WHEN @IsSubstitute IS NULL THEN [IsSubstitute] ELSE @IsSubstitute END
										
				WHERE GameLineUpCardId = @GameLineUpCardId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GameLineUpCardId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		IF ISNULL(@GameLineUpCardId,0) <> 0
			UPDATE [dbo].[GameLineUpCard]
			SET 
				[DeletedBy] = @DeletedBy
				,[DeletedDate] = @DeletedDate
			WHERE GameLineUpCardId = @GameLineUpCardId
		ELSE
		BEGIN
			
			
			DELETE FROM [dbo].[GameLineUpCard]
			WHERE GameRosterId = @GameRosterId
			
		END;
			
		/*UPDATE [dbo].[GameLineUpCard]
		SET 
			[DeletedBy] = @DeletedBy
			,[DeletedDate] = @DeletedDate
		WHERE GameLineUpCardId = @GameLineUpCardId
		OR (GameRosterId = @GameRosterId)*/
			

		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GameLineUpCardId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END




