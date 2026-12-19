

/*
@Created By:Anjana Tripathee
Created Date:8/21/2015
*/

/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.GameRoster.Update]
@ActionType  = 'UPDATE'
,@GameRosterId = 0
,@EventMetaId = ''
,@SeasonTeamId = 0
,@RosterName = ''
,@GameRosterStatus = ''
,@CreatedBy = 0
,@UpdatedBy = 0
,@DeletedBy = 0
,@CreatedDate = ''
,@Updateddate = ''
,@DeletedDate = ''
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/


ALTER PROCEDURE [dbo].[sp.GameRoster.Update]
(
	@ActionType VARCHAR(10)
	,@GameRosterId BIGINT = 0		-- reference of EventMetaId
	,@SeasonTeamId INT = 0
	,@RosterName VARCHAR(100) = ''
	,@GameRosterStatus CHAR(1) = 'N'
	,@RosterFormation VARCHAR(30) = NULL
	,@CreatedBy INT = NULL
	,@UpdatedBy INT = NULL
	,@DeletedBy INT = NULL
	,@CreatedDate DATETIME = NULL
	,@Updateddate DATETIME = NULL
	,@DeletedDate DATETIME = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[GameRoster] WHERE [GameRosterId] = @GameRosterId)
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
					INSERT INTO [dbo].[GameRoster]
					(
						[GameRosterId]
						,[SeasonTeamId]
						,[RosterName]
						,[GameRosterStatus]
						,[RosterFormation]
						,[CreatedBy]
						,[UpdatedBy]
						,[DeletedBy]
						,[CreatedDate]
						,[Updateddate]
						,[DeletedDate]
					)
					VALUES
					(
						@GameRosterId
						,@SeasonTeamId
						,@RosterName
						,@GameRosterStatus
						,@RosterFormation
						,@CreatedBy
						,@UpdatedBy
						,@DeletedBy
						,@CreatedDate
						,@Updateddate
						,@DeletedDate
					)

				--SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @ReturnPrimaryID =  CONVERT(VARCHAR(25),@GameRosterId)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[GameRoster]
				SET
					--[GameRosterId] = CASE WHEN ISNULL(@GameRosterId,0) = 0 THEN [GameRosterId] ELSE @GameRosterId END
					[SeasonTeamId] = CASE WHEN ISNULL(@SeasonTeamId,0) = 0 THEN [SeasonTeamId] ELSE @SeasonTeamId END
					,[RosterName] = CASE WHEN ISNULL(@RosterName,'') = '' THEN [RosterName] ELSE @RosterName END
					,[GameRosterStatus] = CASE WHEN ISNULL(@GameRosterStatus,'') = '' THEN [GameRosterStatus] ELSE @GameRosterStatus END
					,[RosterFormation] = @RosterFormation
					,[CreatedBy] = CASE WHEN ISNULL(@CreatedBy,0) = 0 THEN [CreatedBy] ELSE @CreatedBy END
					,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
					,[DeletedBy] = CASE WHEN ISNULL(@DeletedBy,0) = 0 THEN [DeletedBy] ELSE @DeletedBy END
					,[CreatedDate] = CASE WHEN ISNULL(@CreatedDate,'') = '' THEN [CreatedDate] ELSE @CreatedDate END
					,[Updateddate] = CASE WHEN ISNULL(@Updateddate,'') = '' THEN [Updateddate] ELSE @Updateddate END
					,[DeletedDate] = CASE WHEN ISNULL(@DeletedDate,'') = '' THEN [DeletedDate] ELSE @DeletedDate END
				WHERE GameRosterId = @GameRosterId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GameRosterId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		UPDATE [dbo].[GameRoster]
		SET 
			[DeletedDate] = @DeletedDate
		WHERE GameRosterId = @GameRosterId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@GameRosterId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END

