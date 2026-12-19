


/* updates the GameRosterPlayerPosition table
Created by:      Manoj Shrestha
Created Date:    17-Aug-2015
Desc:            Update Data to [dbo].[GameRosterPlayerPosition] same as [dbo].[OrgSeasonTeamRosterPlayerPosition] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.GameRosterPlayerPosition.Update]
@ActionType  = 'UPDATE'
,@GamePlayerPositionId = 0
,@GameRosterPlayerId = 0
,@PositionId = 0
,@PositionPriority = 0
,@PositionColor = ''
,@PositionScore = ''
,@CreatedBy = 0
,@CreatedDate = ''
,@UpdatedBy = 0
,@UpdatedDate = ''
,@DeletedBy = 0
,@DeletedDate = ''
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

ALTER PROCEDURE [dbo].[sp.GameRosterPlayerPosition.Update]
(
	@ActionType VARCHAR(10)
	,@GamePlayerPositionId INT = 0
	,@GameRosterPlayerId INT = NULL
	,@PositionId INT = NULL
	,@PositionPriority INT = NULL
	,@PositionColor VARCHAR(10) = NULL
	,@PositionScore VARCHAR(20) = NULL
	,@PositionSerialNo INT = 0
	,@RequestingUserId INT 
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[GameRosterPlayerPosition] WHERE [GamePlayerPositionId] = @GamePlayerPositionId)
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
				INSERT INTO [dbo].[GameRosterPlayerPosition]
				(
					[GameRosterPlayerId]
					,[PositionId]
					,[PositionPriority]
					,[PositionColor]
					,[PositionScore]
					,[PositionSerialNo]
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					@GameRosterPlayerId
					,@PositionId
					,@PositionPriority
					,@PositionColor
					,@PositionScore
					,ISNULL(@PositionSerialNo,0)
					,@RequestingUserId
					,@CurrentDate
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[GameRosterPlayerPosition]
				SET
					[GameRosterPlayerId] = CASE WHEN ISNULL(@GameRosterPlayerId,0) = 0 THEN [GameRosterPlayerId] ELSE @GameRosterPlayerId END
					,[PositionId] = CASE WHEN ISNULL(@PositionId,0) = 0 THEN [PositionId] ELSE @PositionId END
					,[PositionPriority] = CASE WHEN ISNULL(@PositionPriority,0) = 0 THEN [PositionPriority] ELSE @PositionPriority END
					,[PositionColor] = CASE WHEN ISNULL(@PositionColor,'') = '' THEN [PositionColor] ELSE @PositionColor END
					,[PositionScore] = CASE WHEN ISNULL(@PositionScore,'') = '' THEN [PositionScore] ELSE @PositionScore END
					,[PositionSerialNo] = ISNULL(@PositionSerialNo,0)
					,[UpdatedBy] =  @RequestingUserId
					,[UpdatedDate] =  @CurrentDate 
					
				WHERE GamePlayerPositionId = @GamePlayerPositionId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GamePlayerPositionId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		DELETE FROM [dbo].[GameRosterPlayerPosition]
		WHERE GamePlayerPositionId = @GamePlayerPositionId
		/*UPDATE [dbo].[GameRosterPlayerPosition]
		SET 
			[DeletedDate] = @CurrentDate
		WHERE GamePlayerPositionId = @GamePlayerPositionId*/
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GamePlayerPositionId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END




