/*
Created by:      Manoj Kumar Shrestha
Created Date:    18-Dec-2015
Desc:            Update Data to [dbo].[GMBaseballPlayerStat] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[GM.GMBaseballPlayerStat.Update]
@ActionType  = 'UPDATE'
,@BaseballPlayerStatId = 0
,@GameRosterId = 0
,@PlayerId = 0
,@AtBat = NULL
,@BatHits = NULL
,@QABs = NULL
--,@Average = NULL
,@PitchCount = NULL
,@PitchHits = NULL
,@BB = NULL
,@K = NULL
,@Runs = NULL
,@Innings = NULL
,@Errors = NULL
,@Assists = NULL
,@TotalChances = NULL
,@Comments = 'ABCD'
,@RequestingUserId = 0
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

ALTER PROCEDURE [dbo].[GM.GMBaseballPlayerStat.Update]
(
	@ActionType VARCHAR(10)
	,@BaseballPlayerStatId INT = 0
	,@GameRosterId BIGINT = 0
	,@PlayerId INT = 0
	,@AtBat INT = NULL
	,@BatHits INT = NULL
	,@QABs INT = NULL
	--,@Average NUMERIC = NULL
	,@PitchCount INT = NULL
	,@PitchHits INT = NULL
	,@BB INT = NULL
	,@K INT = NULL
	,@Runs INT = NULL
	,@Innings NUMERIC = NULL
	,@Errors INT = NULL
	,@Assists INT = NULL
	,@TotalChances INT = NULL
	,@Comments VARCHAR(5000) = NULL
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE()

		
	-- Add/Update Case
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType IN ('ADD','UPDATE'))
		BEGIN
			IF EXISTS (SELECT 1 FROM [dbo].[GMBaseballPlayerStat]
						WHERE GameRosterId = @GameRosterId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL)
			BEGIN
				UPDATE [dbo].[GMBaseballPlayerStat]
				SET
					[AtBat] =  @AtBat 
					,[BatHits] = @BatHits 
					,[QABs] =  @QABs 
					--,[Average] = @Average 
					,[PitchCount] = @PitchCount 
					,[PitchHits] = @PitchHits 
					,[BB] = @BB 
					,[K] = @K 
					,[Runs] = @Runs 
					,[Innings] = @Innings 
					,[Errors] = @Errors
					,[Assists] = @Assists 
					,[TotalChances] = @TotalChances 
					,Comments = @Comments
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE GameRosterId = @GameRosterId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL;
				
				SELECT @ReturnPrimaryID = BaseballPlayerStatId FROM [dbo].[GMBaseballPlayerStat]
					WHERE GameRosterId = @GameRosterId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL;
				
			END;
			ELSE
			BEGIN				
				INSERT INTO [dbo].[GMBaseballPlayerStat]
				(
					[GameRosterId]
					,[PlayerId]
					,[AtBat]
					,[BatHits]
					,[QABs]
					--,[Average]
					,[PitchCount]
					,[PitchHits]
					,[BB]
					,[K]
					,[Runs]
					,[Innings]
					,[Errors]
					,[Assists]
					,[TotalChances]
					,[Comments]
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					@GameRosterId
					,@PlayerId
					,@AtBat
					,@BatHits
					,@QABs
					--,@Average
					,@PitchCount
					,@PitchHits
					,@BB
					,@K
					,@Runs
					,@Innings
					,@Errors
					,@Assists
					,@TotalChances
					,@Comments
					,@RequestingUserId
					,@CurrentDate
				)
			
				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				
			END
			
			SET @MsgType='OK'
			SET @MsgText='Data saved successfully.'
		
		END
	END;
	ELSE
	BEGIN
		UPDATE [dbo].[GMBaseballPlayerStat]
		SET 
			[DeletedBy] = @RequestingUserId
			,[DeletedDate] = @CurrentDate
		WHERE BaseballPlayerStatId = @BaseballPlayerStatId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@BaseballPlayerStatId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
