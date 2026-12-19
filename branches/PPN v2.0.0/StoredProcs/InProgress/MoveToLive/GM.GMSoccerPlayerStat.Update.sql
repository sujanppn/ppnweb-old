/*
Created by:      Vivek Shrestha
Created Date:    17-May-2016
Desc:            Update Data to [dbo].[GMSoccerPlayerStat] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[GM.GMSoccerPlayerStat.Update]
@ActionType  = 'UPDATE'
,@SoccerPlayerStatId = 0
,@GameRosterId = 0
,@PlayerId = 0
,@GameStarted = NULL
,@MinutesPlayed = NULL
,@Goals = NULL
--,@Average = NULL
,@Assists = NULL
,@PenaltyMissed = NULL
,@YellowCards = NULL
,@RedCards = NULL
,@ShotsOnGoal = NULL
,@FoulsCommitted = NULL
,@OwnGoal = NULL
,@Assists = NULL
,@GoalSaves = NULL
,@PenaltySaves = NULL
,@SavePercentage = NULL
,@Shots = NULL
,@FoulsSuffered = NULL
,@OpponentShotsOnGoal = NULL
,@Tackles = NULL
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

ALTER PROCEDURE [dbo].[GM.GMSoccerPlayerStat.Update]
(
	@ActionType VARCHAR(10)
	,@SoccerPlayerStatId INT = 0
	,@GameRosterId BIGINT = 0
	,@PlayerId INT = 0
	,@GameStarted INT = NULL
	,@MinutesPlayed INT = NULL
	,@Goals INT = NULL
	--,@Average NUMERIC = NULL
	,@Assists INT = NULL
	,@PenaltyMissed INT = NULL
	,@YellowCards INT = NULL
	,@RedCards INT = NULL
	,@ShotsOnGoal INT = NULL
	,@FoulsCommitted INT = NULL
	,@OwnGoal INT = NULL
	,@GamePlayed INT = NULL
	,@GoalSaves INT = NULL
	,@PenaltySaves INT = NULL
	,@SavePercentage INT = NULL
	,@Shots INT = NULL
	,@FoulsSuffered INT = NULL
	,@OpponentShotsOnGoal INT = NULL
	,@Tackles INT = NULL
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
			IF EXISTS (SELECT 1 FROM [dbo].[GMSoccerPlayerStat]
						WHERE GameRosterId = @GameRosterId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL)
			BEGIN
				UPDATE [dbo].[GMSoccerPlayerStat]
				SET
					[GameStarted] =  @GameStarted 
					,[MinutesPlayed] = @MinutesPlayed 
					,[Goals] =  @Goals 
					,[Assists] = @Assists 
					,[PenaltyMissed] = @PenaltyMissed 
					,[YellowCards] = @YellowCards 
					,[RedCards] = @RedCards 
					,[ShotsOnGoal] = @ShotsOnGoal 
					,[FoulsCommitted] = @FoulsCommitted 
					,[OwnGoal] = @OwnGoal
					,[GoalSaves] = @GoalSaves
					,[PenaltySaves] = @PenaltySaves
					,[SavePercentage] = @SavePercentage
					,[Shots] = @Shots 
					,[FoulsSuffered] = @FoulsSuffered
					,[OpponentShotsOnGoal] = @OpponentShotsOnGoal
					,[Tackles] = @Tackles
					,Comments = @Comments
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE GameRosterId = @GameRosterId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL;
				
				SELECT @ReturnPrimaryID = SoccerPlayerStatId FROM [dbo].[GMSoccerPlayerStat]
					WHERE GameRosterId = @GameRosterId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL;
				
			END;
			ELSE
			BEGIN				
				INSERT INTO [dbo].[GMSoccerPlayerStat]
				(
					[GameRosterId]
					,[PlayerId]
					,[GameStarted]
					,[MinutesPlayed]
					,[Goals]
					,[Assists]
					,[PenaltyMissed]
					,[YellowCards]
					,[RedCards]
					,[ShotsOnGoal]
					,[FoulsCommitted]
					,[OwnGoal]
					,[GoalSaves]
					,[PenaltySaves]
					,[SavePercentage]
					,[Shots]
					,[FoulsSuffered]
					,[OpponentShotsOnGoal]
					,[Tackles]
					,[Comments]
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					@GameRosterId
					,@PlayerId
					,@GameStarted
					,@MinutesPlayed
					,@Goals
					--,@Average
					,@Assists
					,@PenaltyMissed
					,@YellowCards
					,@RedCards
					,@ShotsOnGoal
					,@FoulsCommitted
					,@OwnGoal
					,@GoalSaves
					,@PenaltySaves
					,@SavePercentage
					,@Shots 
					,@FoulsSuffered
					,@OpponentShotsOnGoal
					,@Tackles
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
		UPDATE [dbo].[GMSoccerPlayerStat]
		SET 
			[DeletedBy] = @RequestingUserId
			,[DeletedDate] = @CurrentDate
		WHERE SoccerPlayerStatId = @SoccerPlayerStatId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@SoccerPlayerStatId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
