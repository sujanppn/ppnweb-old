/*
Created by:      Manoj Kumar Shrestha
Created Date:    12-May-2017 
Desc:            Update Data to [dbo].[ActivityAssign] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.ActivityAssign.Update]
@ActionType  = 'UPDATE'
,@ActivityAssignId = 0
,@ActivityAssignTitle = ''
,@ShortName = ''
,@PBActivityId = 0
,@AssignedType = ''
,@AssignedTo = 0
,@FromDate = ''
,@ToDate = ''
,@Duration = 0
,@MeasurementUnitId = 0
,@MeasurementTypeId = 0
,@MeasurementUnitId2 = 0
,@MeasurementTypeId2 = 0
,@MeasurementUnitId3 = 0
,@MeasurementTypeId3 = 0
,@TotalReps = 0
,@TotalSets = 0
,@Tempo = ''
,@IsAccuracyRequired = 1
,@IsEvaluationRequired = 1
,@UseSet = 1
,@AccuracyMeasureTypeId = 0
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

CREATE PROCEDURE [dbo].[sp.ActivityAssign.Update]
(
	@ActionType VARCHAR(10)
	,@ActivityAssignId INT = 0
	,@ActivityAssignTitle VARCHAR(120) = ''
	,@ShortName VARCHAR(50) = ''
	,@PBActivityId INT = 0
	,@AssignedType VARCHAR(2) = ''
	,@AssignedTo INT = 0
	,@FromDate DATETIME = ''
	,@ToDate DATETIME = ''
	,@Duration INT = 0
	,@MeasurementUnitId INT = 0
	,@MeasurementTypeId INT = 0
	,@MeasurementUnitId2 INT = 0
	,@MeasurementTypeId2 INT = 0
	,@MeasurementUnitId3 INT = 0
	,@MeasurementTypeId3 INT = 0
	,@TotalReps INT = 0
	,@TotalSets INT = 0
	,@Tempo VARCHAR(10) = ''
	,@IsAccuracyRequired BIT = 1
	,@IsEvaluationRequired BIT = 1
	,@UseSet BIT = 1
	,@AccuracyMeasureTypeId INT = 0
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @ActivityAssignOutput TABLE(Id INT);
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[ActivityAssign] WHERE [ActivityAssignId] = @ActivityAssignId)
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
			INSERT INTO [dbo].[ActivityAssign]
			(
				[ActivityAssignTitle]
				,[ShortName]
				,[PBActivityId]
				,[AssignedType]
				,[AssignedTo]
				,[FromDate]
				,[ToDate]
				,[Duration]
				,[MeasurementUnitId]
				,[MeasurementTypeId]
				,[MeasurementUnitId2]
				,[MeasurementTypeId2]
				,[MeasurementUnitId3]
				,[MeasurementTypeId3]
				,[TotalReps]
				,[TotalSets]
				,[Tempo]
				,[IsAccuracyRequired]
				,[IsEvaluationRequired]
				,[UseSet]
				,[AccuracyMeasureTypeId]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.ActivityAssignId INTO @ActivityAssignOutput
			VALUES
			(
				@ActivityAssignTitle
				,@ShortName
				,@PBActivityId
				,@AssignedType
				,@AssignedTo
				,@FromDate
				,@ToDate
				,@Duration
				,@MeasurementUnitId
				,@MeasurementTypeId
				,@MeasurementUnitId2
				,@MeasurementTypeId2
				,@MeasurementUnitId3
				,@MeasurementTypeId3
				,@TotalReps
				,@TotalSets
				,@Tempo
				,@IsAccuracyRequired
				,@IsEvaluationRequired
				,@UseSet
				,@AccuracyMeasureTypeId
				,@RequestingUserId
				,@CurDate
			)

			SET @ReturnPrimaryID = (SELECT Id FROM  @ActivityAssignOutput);
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[ActivityAssign]
			SET
				[ActivityAssignTitle] = CASE WHEN ISNULL(@ActivityAssignTitle,'') = '' THEN [ActivityAssignTitle] ELSE @ActivityAssignTitle END
				,[ShortName] = CASE WHEN ISNULL(@ShortName,'') = '' THEN [ShortName] ELSE @ShortName END
				,[PBActivityId] = CASE WHEN ISNULL(@PBActivityId,0) = 0 THEN [PBActivityId] ELSE @PBActivityId END
				,[AssignedType] = CASE WHEN ISNULL(@AssignedType,'') = '' THEN [AssignedType] ELSE @AssignedType END
				,[AssignedTo] = CASE WHEN ISNULL(@AssignedTo,0) = 0 THEN [AssignedTo] ELSE @AssignedTo END
				,[FromDate] = CASE WHEN ISNULL(@FromDate,'') = '' THEN [FromDate] ELSE @FromDate END
				,[ToDate] = CASE WHEN ISNULL(@ToDate,'') = '' THEN [ToDate] ELSE @ToDate END
				,[Duration] = CASE WHEN ISNULL(@Duration,0) = 0 THEN [Duration] ELSE @Duration END
				,[MeasurementUnitId] = CASE WHEN ISNULL(@MeasurementUnitId,0) = 0 THEN [MeasurementUnitId] ELSE @MeasurementUnitId END
				,[MeasurementTypeId] = CASE WHEN ISNULL(@MeasurementTypeId,0) = 0 THEN [MeasurementTypeId] ELSE @MeasurementTypeId END
				,[MeasurementUnitId2] = CASE WHEN ISNULL(@MeasurementUnitId2,0) = 0 THEN [MeasurementUnitId2] ELSE @MeasurementUnitId2 END
				,[MeasurementTypeId2] = CASE WHEN ISNULL(@MeasurementTypeId2,0) = 0 THEN [MeasurementTypeId2] ELSE @MeasurementTypeId2 END
				,[MeasurementUnitId3] = CASE WHEN ISNULL(@MeasurementUnitId3,0) = 0 THEN [MeasurementUnitId3] ELSE @MeasurementUnitId3 END
				,[MeasurementTypeId3] = CASE WHEN ISNULL(@MeasurementTypeId3,0) = 0 THEN [MeasurementTypeId3] ELSE @MeasurementTypeId3 END
				,[TotalReps] = CASE WHEN ISNULL(@TotalReps,0) = 0 THEN [TotalReps] ELSE @TotalReps END
				,[TotalSets] = CASE WHEN ISNULL(@TotalSets,0) = 0 THEN [TotalSets] ELSE @TotalSets END
				,[Tempo] = CASE WHEN ISNULL(@Tempo,'') = '' THEN [Tempo] ELSE @Tempo END
				,[IsAccuracyRequired] = @IsAccuracyRequired 
				,[IsEvaluationRequired] = @IsEvaluationRequired 
				,[UseSet] = @UseSet 
				,[AccuracyMeasureTypeId] = @AccuracyMeasureTypeId 
				,[CreatedBy] = @RequestingUserId
				,[CreatedDate] = @CurDate
			WHERE ActivityAssignId = @ActivityAssignId;

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ActivityAssignId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		
		BEGIN TRY
			DELETE FROM [dbo].[ActivityAssign]
			WHERE ActivityAssignId = @ActivityAssignId
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ActivityAssignId)
			SET @MsgType='ERROR'
			SET @MsgText='This activity may be used.'
			RETURN;
		END CATCH
		
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@ActivityAssignId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
