/* THIS PROCEDURE IS USED TO ADD/EDIT/DELETE THE Player goal
Created by:      Manoj Kumar Shrestha
Created Date:    10-Dec-2015
Desc:            Update Data to [dbo].[GOPlayerGoal] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[GO.GOPlayerGoal.Update]
@ActionType  = 'UPDATE'
,@PlayerGoalId = 0
,@UserId = 0
,@GoalName = ''
,@PBTemplateCategoryId = 0
,@PBActivityId = 0
,@InitialMeasurement = 0
,@TargetMeasurement = 0
,@MeasurementTypeId = 0
,@MeasurementUnitId = 0
,@StartDate = NULL
,@TargetDate = NULL
,@IsComplete = 0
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

ALTER PROCEDURE [dbo].[GO.GOPlayerGoal.Update]
(
	@ActionType VARCHAR(10)
	,@PlayerGoalId INT = 0
	,@UserId INT = 0
	,@GoalName VARCHAR(300) = ''
	,@PBTemplateCategoryId INT = 0
	,@PBActivityId INT = 0
	,@InitialMeasurement NUMERIC = 0
	,@TargetMeasurement NUMERIC = 0
	,@MeasurementTypeId INT = 0
	,@MeasurementUnitId INT = 0
	,@StartDate DATETIME = NULL
	,@TargetDate DATETIME = NULL
	,@IsComplete BIT = 0
	,@RequestingUserId INT
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[GOPlayerGoal] WHERE [PlayerGoalId] = @PlayerGoalId)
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
			INSERT INTO [dbo].[GOPlayerGoal]
			(
				[UserId]
				,[GoalName]
				,[PBTemplateCategoryId]
				,[PBActivityId]
				,[InitialMeasurement]
				,[TargetMeasurement]
				,[MeasurementTypeId]
				,[MeasurementUnitId]
				,[StartDate]
				,[TargetDate]
				,IsComplete
				,[CreatedBy]
				,[CreatedDate]
			)
			VALUES
			(
				@UserId
				,@GoalName
				,@PBTemplateCategoryId
				,@PBActivityId
				,@InitialMeasurement
				,@TargetMeasurement
				,@MeasurementTypeId
				,@MeasurementUnitId
				,@StartDate
				,@TargetDate
				,@IsComplete
				,@RequestingUserId
				,@CurDate
			)

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[GOPlayerGoal]
			SET
				[UserId] = CASE WHEN ISNULL(@UserId,0) = 0 THEN [UserId] ELSE @UserId END
				,[GoalName] = CASE WHEN ISNULL(@GoalName,'') = '' THEN [GoalName] ELSE @GoalName END
				,[PBTemplateCategoryId] = CASE WHEN ISNULL(@PBTemplateCategoryId,0) = 0 THEN [PBTemplateCategoryId] ELSE @PBTemplateCategoryId END
				,[PBActivityId] = CASE WHEN ISNULL(@PBActivityId,0) = 0 THEN [PBActivityId] ELSE @PBActivityId END
				,[InitialMeasurement] = CASE WHEN ISNULL(@InitialMeasurement,0) = 0 THEN [InitialMeasurement] ELSE @InitialMeasurement END
				,[TargetMeasurement] = CASE WHEN ISNULL(@TargetMeasurement,0) = 0 THEN [TargetMeasurement] ELSE @TargetMeasurement END
				,[MeasurementTypeId] = CASE WHEN ISNULL(@MeasurementTypeId,0) = 0 THEN [MeasurementTypeId] ELSE @MeasurementTypeId END
				,[MeasurementUnitId] = CASE WHEN ISNULL(@MeasurementUnitId,0) = 0 THEN [MeasurementUnitId] ELSE @MeasurementUnitId END
				,[StartDate] = CASE WHEN ISNULL(@StartDate,'') = '' THEN [StartDate] ELSE @StartDate END
				,[TargetDate] = CASE WHEN ISNULL(@TargetDate,'') = '' THEN [TargetDate] ELSE @TargetDate END
				,IsComplete = @IsComplete
				,[UpdatedBy] = @RequestingUserId
				,[UPdatedDate] = @CurDate
			WHERE PlayerGoalId = @PlayerGoalId

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PlayerGoalId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		UPDATE [dbo].[GOPlayerGoal]
		SET 
			[DeletedBy] = @RequestingUserId
			,[DeletedDate] = @Curdate
		WHERE PlayerGoalId = @PlayerGoalId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PlayerGoalId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
