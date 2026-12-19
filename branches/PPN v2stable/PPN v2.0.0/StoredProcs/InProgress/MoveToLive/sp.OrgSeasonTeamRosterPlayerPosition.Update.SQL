

/*
Created by:      Prashant
Created Date:    3/10/2015
Desc:            Update Data to [dbo].[OrgSeasonTeamRosterPlayerPosition] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Update]
@ActionType  = 'UPDATE'
,@TeamPlayerPositionId = 0
,@TeamRosterId = 0
,@PlayerId = 0
,@PositionId = 0
,@PositionPriority = 0
,@PositionColor = ''
,@PositionScore = ''
,@IsActive = 1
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

ALTER PROCEDURE [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Update]
(
	@ActionType VARCHAR(10)
	,@TeamPlayerPositionId INT = 0
	,@TeamRosterId INT = NULL
	,@PlayerId INT = NULL
	,@PositionId INT = NULL
	,@PositionPriority INT = NULL
	,@PositionColor VARCHAR(10) = NULL
	,@PositionScore VARCHAR(20) = NULL
	,@IsActive BIT = NULL
	,@CreatedBy INT = NULL
	,@CreatedDate DATETIME = NULL
	,@UpdatedBy INT = NULL
	,@UpdatedDate DATETIME = NULL
	,@DeletedBy INT = NULL
	,@DeletedDate DATETIME = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE()	
	--====== Insert Into Parameter Log Table === USE IN DEV AND LOCAL ONLY
	/*INSERT INTO SPParameterLog
	(SPName, ParameterName, ParameterValue,CreatedDate)
	values
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'ActionType',CAST(@ActionType AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'TeamPlayerPositionId',CAST(@TeamPlayerPositionId AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'TeamRosterId',CAST(@TeamRosterId AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'PlayerId',CAST(@PlayerId AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'PositionId',CAST(@PositionId AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'PositionPriority',CAST(@PositionPriority AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'PositionColor',CAST(@PositionColor AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'PositionScore',CAST(@PositionScore AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'IsActive',CAST(@IsActive AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'CreatedBy',CAST(@CreatedBy AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'CreatedDate',CAST(@CreatedDate AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'UpdatedBy',CAST(@UpdatedBy AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRosterPlayerPosition.Update', 'UpdatedDate',CAST(@UpdatedDate AS VARCHAR(MAX)),@CurrentDate); */

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgSeasonTeamRosterPlayerPosition] WHERE [TeamPlayerPositionId] = @TeamPlayerPositionId)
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
				INSERT INTO [dbo].[OrgSeasonTeamRosterPlayerPosition]
				(
					[TeamRosterId]
					,[PlayerId]
					,[PositionId]
					,[PositionPriority]
					,[PositionColor]
					,[PositionScore]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				VALUES
				(
					@TeamRosterId
					,@PlayerId
					,@PositionId
					,@PositionPriority
					,@PositionColor
					,@PositionScore
					,@IsActive
					,@CreatedBy
					,@CreatedDate
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END
		ELSE IF (@ActionType = 'UPDATE')
			BEGIN
				UPDATE [dbo].[OrgSeasonTeamRosterPlayerPosition]
				SET
					[PlayerId] = CASE WHEN ISNULL(@PlayerId,0) = 0 THEN [PlayerId] ELSE @PlayerId END
					,[PositionId] = CASE WHEN ISNULL(@PositionId,0) = 0 THEN [PositionId] ELSE @PositionId END
					,[PositionPriority] = CASE WHEN ISNULL(@PositionPriority,0) = 0 THEN [PositionPriority] ELSE @PositionPriority END
					,[PositionColor] = CASE WHEN ISNULL(@PositionColor,'') = '' THEN [PositionColor] ELSE @PositionColor END
					,[PositionScore] = CASE WHEN ISNULL(@PositionScore,'') = '' THEN [PositionScore] ELSE @PositionScore END
					,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
					,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
					,[UpdatedDate] = CASE WHEN ISNULL(@UpdatedDate,'') = '' THEN [UpdatedDate] ELSE @UpdatedDate END
					
				WHERE TeamPlayerPositionId = @TeamPlayerPositionId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@TeamPlayerPositionId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END
	END
ELSE
	BEGIN
		DELETE FROM  [dbo].[OrgSeasonTeamRosterPlayerPosition]
		WHERE TeamPlayerPositionId = @TeamPlayerPositionId;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@TeamPlayerPositionId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END




