/* THIS PROCEDURE IS USED TO ADD/EDIT THE Game Stat of Game Event
Created by:      Manoj Kumar Shrestha
Created Date:    24-Nov-2015
Desc:            Update Data to [dbo].[GMGameStat] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[GM.GMGameStat.Update]
@ActionType  = 'UPDATE'
,@GameRosterId = 2085
,@GameTypeId = 1
,@SeasonTeamId = 10
,@OpponentTeamName = 'team test opponent'
,@IsHomeGame = 1
,@TeamScore = 20
,@OpponentScore = 11
,@ShortNotes = ''
,@Notes = ''
,@ArrivalTime = 0
,@RequestingUserId = 3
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

ALTER PROCEDURE [dbo].[GM.GMGameStat.Update]
(
	@ActionType VARCHAR(10)
	,@GameRosterId BIGINT = ''
	,@GameTypeId INT = 0
	,@SeasonTeamId INT = 0
	,@OpponentTeamId INT = NULL
	,@OpponentTeamName VARCHAR(100) = ''
	,@IsHomeGame BIT = 1
	,@TeamScore INT = 0
	,@OpponentScore INT = 0
	,@ShortNotes VARCHAR(25) = ''
	,@Notes VARCHAR(250) = ''
	,@ArrivalTime	Numeric(10,2) = 0
	,@RequestingUserId INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();

/*IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[GMGameStat] WHERE [GameRosterId] = @GameRosterId)
)
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='Record does not exist.'
	RETURN;
END*/

IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[GMGameStat]
			(
				[GameRosterId]
				,[GameTypeId]
				,[SeasonTeamId]
				,OpponentTeamId
				,[OpponentTeamName]
				,[IsHomeGame]
				,[TeamScore]
				,[OpponentScore]
				,[ShortNotes]
				,[Notes]
				,[CreatedBy]
				,[CreatedDate]
			)
			VALUES
			(
				@GameRosterId
				,@GameTypeId
				,@SeasonTeamId
				,@OpponentTeamId
				,@OpponentTeamName
				,@IsHomeGame
				,@TeamScore
				,@OpponentScore
				,@ShortNotes
				,@Notes
				,@RequestingUserId
				,@CurrentDate
			)

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GameRosterId)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			-- IF DATA DOES NOT EXIST INSERT THE DATA
			IF NOT EXISTS (SELECT 1 FROM [dbo].[GMGameStat] WHERE [GameRosterId] = @GameRosterId)
			BEGIN
				INSERT INTO [dbo].[GMGameStat]
				(
					[GameRosterId]
					,[GameTypeId]
					,[SeasonTeamId]
					,OpponentTeamId
					,[OpponentTeamName]
					,[IsHomeGame]
					,[TeamScore]
					,[OpponentScore]
					,[ShortNotes]
					,[Notes]
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					@GameRosterId
					,@GameTypeId
					,@SeasonTeamId
					,@OpponentTeamId
					,@OpponentTeamName
					,@IsHomeGame
					,@TeamScore
					,@OpponentScore
					,@ShortNotes
					,@Notes
					,@RequestingUserId
					,@CurrentDate
				)
			END;
			ELSE
			BEGIN
				UPDATE [dbo].[GMGameStat]
				SET
					[GameTypeId] = CASE WHEN ISNULL(@GameTypeId,0) = 0 THEN [GameTypeId] ELSE @GameTypeId END
					,OpponentTeamId =  CASE WHEN @OpponentTeamId IS NULL THEN OpponentTeamId ELSE @OpponentTeamId END
					,[OpponentTeamName] = CASE WHEN ISNULL(@OpponentTeamName,'') = '' THEN [OpponentTeamName] ELSE @OpponentTeamName END
					,[IsHomeGame] =  @IsHomeGame 
					,[TeamScore] =  @TeamScore
					,[OpponentScore] = @OpponentScore 
					,[ShortNotes] = CASE WHEN ISNULL(@ShortNotes,'') = '' THEN [ShortNotes] ELSE @ShortNotes END
					,[Notes] = CASE WHEN ISNULL(@Notes,'') = '' THEN [Notes] ELSE @Notes END
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE GameRosterId = @GameRosterId
			END;
			-- update Arrivaltime and opponent from EventMeta
			UPDATE [dbo].[EventMeta]
			SET 
				ArrivalTime = @ArrivalTime
				,OpponentTeamId = @OpponentTeamId
				,Opponent = @OpponentTeamName
			WHERE 
				EventMetaId = @GameRosterId;


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GameRosterId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		UPDATE [dbo].[GMGameStat]
		SET 
			[DeletedDate] = @CurrentDate
			,[DeletedBy] = @RequestingUserId
		WHERE GameRosterId = @GameRosterId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GameRosterId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END



