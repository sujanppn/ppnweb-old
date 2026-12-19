/* THIS PROCEDURE IS USED TO ADD/EDIT/DELETE PLAYER DAY BY DAY MEASUREMENT
Created by:      Manoj Kumar Shrestha
Created Date:    10-Dec-2015
Desc:            Update Data to [dbo].[GOPlayerGoalMeasurement] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[GO.GOPlayerGoalMeasurement.Update]
@ActionType  = 'UPDATE'
,@PlayerGoalMeasurementId = 0
,@PlayerGoalId = 0
,@MeasuredDate = NULL
,@MeasuredValue = 0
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

ALTER PROCEDURE [dbo].[GO.GOPlayerGoalMeasurement.Update]
(
	@ActionType VARCHAR(10)
	,@PlayerGoalMeasurementId INT = 0
	,@PlayerGoalId INT = 0
	,@MeasuredDate DATETIME = NULL
	,@MeasuredValue NUMERIC = 0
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
		AND NOT EXISTS (SELECT 1 FROM [dbo].[GOPlayerGoalMeasurement] WHERE [PlayerGoalMeasurementId] = @PlayerGoalMeasurementId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	/* For ADD and UPDATE */
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			INSERT INTO [dbo].[GOPlayerGoalMeasurement]
			(
				[PlayerGoalId]
				,[MeasuredDate]
				,[MeasuredValue]
				,[CreatedBy]
				,[CreatedDate]
			)
			VALUES
			(
				@PlayerGoalId
				,@MeasuredDate
				,@MeasuredValue
				,@RequestingUserId
				,@CurDate
			)

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[GOPlayerGoalMeasurement]
			SET
				[PlayerGoalId] = CASE WHEN ISNULL(@PlayerGoalId,0) = 0 THEN [PlayerGoalId] ELSE @PlayerGoalId END
				,[MeasuredDate] = CASE WHEN ISNULL(@MeasuredDate,'') = '' THEN [MeasuredDate] ELSE @MeasuredDate END
				,[MeasuredValue] =  @MeasuredValue 
				,[UpdatedBy] = @RequestingUserId
				,[UPdatedDate] = @CurDate
			WHERE PlayerGoalMeasurementId = @PlayerGoalMeasurementId;


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PlayerGoalMeasurementId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		UPDATE [dbo].[GOPlayerGoalMeasurement]
		SET 
			DeletedBy = @RequestingUserId
			,[DeletedDate] = @CurDate
		WHERE PlayerGoalMeasurementId = @PlayerGoalMeasurementId;
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PlayerGoalMeasurementId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
