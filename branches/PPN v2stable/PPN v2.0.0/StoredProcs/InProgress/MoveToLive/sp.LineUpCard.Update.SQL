

/*
Created by:      Prashant
Created Date:    3/31/2015
Desc:            Update Data to [dbo].[LineUpCard] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.LineUpCard.Update]
@ActionType  = 'UPDATE'
,@LineUpCardId = 0
,@LineUpNumber = 0
,@PlayerId = 0
,@TeamRosterId = 0
,@SeasonTeamId = 0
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

ALTER PROCEDURE [dbo].[sp.LineUpCard.Update]
(
	@ActionType VARCHAR(10)
	,@LineUpCardId INT = 0
	,@PositionId	INT = 0
	,@LineUpNumber INT = NULL
	,@PlayerId INT = NULL
	,@TeamRosterId INT = NULL
	,@SeasonTeamId INT = NULL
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
	AND NOT EXISTS (SELECT 1 FROM [dbo].[LineUpCard] WHERE [LineUpCardId] = @LineUpCardId)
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
				INSERT INTO [dbo].[LineUpCard]
				(
					[LineUpNumber]
					,[PlayerId]
					,[TeamRosterId]
					,[SeasonTeamId]
					,[DesignatedHitterId]
					,[IsDesignatedHitter]
					,[PositionId]
					,[IsSubstitute]
					,[CreatedDate]
					,[CreatedBy]
					
				)
				VALUES
				(
					@LineUpNumber
					,@PlayerId
					,@TeamRosterId
					,@SeasonTeamId
					,@DesignatedHitterId
					,@IsDesignatedHitter
					,@PositionId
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
				UPDATE [dbo].[LineUpCard]
				SET
					[LineUpNumber] = CASE WHEN ISNULL(@LineUpNumber,0) = 0 THEN [LineUpNumber] ELSE @LineUpNumber END
					,[PlayerId] = CASE WHEN ISNULL(@PlayerId,0) = 0 THEN [PlayerId] ELSE @PlayerId END
					,[TeamRosterId] = CASE WHEN ISNULL(@TeamRosterId,0) = 0 THEN [TeamRosterId] ELSE @TeamRosterId END
					,[SeasonTeamId] = CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN [SeasonTeamId] ELSE @SeasonTeamId END
					,[DesignatedHitterId] = CASE WHEN ISNULL(@DesignatedHitterId,0) = 0 THEN [DesignatedHitterId] ELSE @DesignatedHitterId END
					,[IsDesignatedHitter] = CASE WHEN @IsDesignatedHitter IS NULL THEN [IsDesignatedHitter] ELSE @IsDesignatedHitter END
					,[PositionId] =  CASE WHEN ISNULL(@PositionId,0) = 0 THEN [PositionId] ELSE @PositionId END
					,[IsSubstitute] = CASE WHEN @IsSubstitute IS NULL THEN [IsSubstitute] ELSE @IsSubstitute END
										
				WHERE LineUpCardId = @LineUpCardId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@LineUpCardId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		IF ISNULL(@LineUpCardId,0) <> 0
			UPDATE [dbo].[LineUpCard]
			SET 
				[DeletedBy] = @DeletedBy
				,[DeletedDate] = @DeletedDate
			WHERE LineUpCardId = @LineUpCardId
		ELSE 
			DELETE FROM [dbo].[LineUpCard]
			WHERE SeasonTeamId = @SeasonTeamId

		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@LineUpCardId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END




