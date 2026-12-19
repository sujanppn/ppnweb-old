/*
Created by:      Manoj Kumar Shrestha
Created Date:   15-May-2017
Desc:            Update Data to [dbo].[ActivityTracker] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.ActivityTracker.Update]
@ActionType  = 'UPDATE'
,@ActivityTrackerId = 0
,@UserId = 0
,@ActivityAssignId = 0
,@MeasuredValue = ''
,@MeasuredValue2 = ''
,@MeasuredValue3 = ''
,@IsComplete = 1
,@IsSkipped = 1
,@EvaluationPoint = 0
,@CreatedBy = 0
,@CreatedDate = ''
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

CREATE PROCEDURE [dbo].[sp.ActivityTracker.Update]
(
	@ActionType VARCHAR(10)
	,@ActivityTrackerId INT = 0
	,@UserId INT = 0
	,@ActivityAssignId INT = 0
	,@MeasuredValue NUMERIC = ''
	,@MeasuredValue2 NUMERIC = ''
	,@MeasuredValue3 NUMERIC = ''
	,@IsComplete BIT = 1
	,@IsSkipped BIT = 1
	,@EvaluationPoint INT = 0
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @ActivityTrackerOutput TABLE (Id INT);
	DECLARE @CurDate DATETIME = GETUTCDATE();

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[ActivityTracker] WHERE [ActivityTrackerId] = @ActivityTrackerId)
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
			INSERT INTO [dbo].[ActivityTracker]
			(
				[UserId]
				,[ActivityAssignId]
				,[MeasuredValue]
				,[MeasuredValue2]
				,[MeasuredValue3]
				,[IsComplete]
				,[EvaluationPoint]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.ActivityTrackerId INTO @ActivityTrackerOutput
			VALUES
			(
				@UserId
				,@ActivityAssignId
				,@MeasuredValue
				,@MeasuredValue2
				,@MeasuredValue3
				,@IsComplete
				,@EvaluationPoint
				,@RequestingUserId
				,@CurDate
			)

			SET @ReturnPrimaryID = (SELECT Id FROM @ActivityTrackerOutput);
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[ActivityTracker]
			SET
				[UserId] = CASE WHEN ISNULL(@UserId,0) = 0 THEN [UserId] ELSE @UserId END
				,[ActivityAssignId] = CASE WHEN ISNULL(@ActivityAssignId,0) = 0 THEN [ActivityAssignId] ELSE @ActivityAssignId END
				,[MeasuredValue] = CASE WHEN ISNULL(@MeasuredValue,'') = '' THEN [MeasuredValue] ELSE @MeasuredValue END
				,[MeasuredValue2] = CASE WHEN ISNULL(@MeasuredValue2,'') = '' THEN [MeasuredValue2] ELSE @MeasuredValue2 END
				,[MeasuredValue3] = CASE WHEN ISNULL(@MeasuredValue3,'') = '' THEN [MeasuredValue3] ELSE @MeasuredValue3 END
				,[IsComplete] = CASE WHEN ISNULL(@IsComplete,1) = 1 THEN [IsComplete] ELSE @IsComplete END
				,[EvaluationPoint] = CASE WHEN ISNULL(@EvaluationPoint,0) = 0 THEN [EvaluationPoint] ELSE @EvaluationPoint END
				,[CreatedBy] = @RequestingUserId
				,[CreatedDate] = @CurDate
			WHERE ActivityTrackerId = @ActivityTrackerId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ActivityTrackerId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		BEGIN TRY
			DELETE FROM ActivityTracker
			WHERE ActivityTrackerId = @ActivityTrackerId;
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ActivityTrackerId)
			SET @MsgType='ERROR'
			SET @MsgText='Error in deleting activity tracker.'
			RETURN;
		END CATCH
	
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ActivityTrackerId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
