

/* This Procedure is used for Mark Activity as completed and cancel the completed flag
Created by:      Manoj Kumar Shrestha
Created Date:    06-Mar-2017
Desc:            Update Data to [dbo].[PlayerActivityMeasurement] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.PlayerActivity.Complete.Update]
@TryoutId = 4022
,@PbTemplateActivityId = 1237
,@IsComplete = 1
,@UserId	  = 335
,@RequestingUserId = 0
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
have to check the requesting User's permission 
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerActivity.Complete.Update]
(
	@TryoutId INT = 0
	,@PBTemplateActivityId INT = 0
	,@UserId		INT = 0
	,@RequestingUserId INT = 0
	,@IsComplete BIT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE(), @MeasuredValue NUMERIC(12,2),@MeasuredValue2 NUMERIC(12,2)
		,@MeasuredValue3 NUMERIC(12,2),@IsSetUsed  BIT;
	
	
	
	IF @IsComplete = 1
	BEGIN
		print 'manoj1'
		-- check Activity used set or not
		SELECT @IsSetUsed = UseSet FROM [dbo].[PBTemplateActivity] WITH (NOLOCK)
		WHERE  PBTemplateActivityId = @PBTemplateActivityId;
		
	
		-- ONLY IF Measurement of activity is logged then allow to Complete
		IF EXISTS (SELECT 1 FROM [dbo].[PlayerActivityMeasurement] WITH (NOLOCK)
						WHERE TryoutId = @TryoutId
						AND PBTemplateActivityId = @PBTemplateActivityId
						AND DeletedDate IS NULL)
		BEGIN 
			UPDATE 
				[dbo].[PlayerActivityMeasurement]
			SET 
				IsComplete = 1
			WHERE 
				TryoutId = @TryoutId
				AND PBTemplateActivityId = @PBTemplateActivityId
				AND DeletedDate IS NULL;
			SET @MsgType='OK'
			SET @MsgText='Activity Completed.'	
			RETURN;
			/*-- check the measurement value
			SELECT @MeasuredValue = MeasuredValue, @MeasuredValue2 = MeasuredValue2, @MeasuredValue3 = MeasuredValue3
			FROM 
				[dbo].[PlayerActivityMeasurement] WITH (NOLOCK)
			WHERE TryoutId = @TryoutId
			AND PBTemplateActivityId = @PBTemplateActivityId
			AND DeletedDate IS NULL
			
			--Activity measurement is not logged case
			IF @MeasuredValue = 0 AND ISNULL(@MeasuredValue2,0) = 0 AND ISNULL(@MeasuredValue,0) = 0
			BEGIN
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Activity measurement is not logged';
				RETURN;
			END;
			ELSE
			BEGIN
				UPDATE 
					[dbo].[PlayerActivityMeasurement]
				SET 
					IsComplete = 1
				WHERE 
					TryoutId = @TryoutId
					AND PBTemplateActivityId = @PBTemplateActivityId
					AND DeletedDate IS NULL;
				SET @MsgType='OK'
				SET @MsgText='Activity Completed.'	
				RETURN;
			END;*/
			
			
		END;
		-- DATA IS NOT LOGGED
		ELSE
		BEGIN print 'manoj7'
			INSERT INTO PlayerActivityMeasurement
			(TryoutId, PBTemplateActivityId, MeasuredValue, MeasuredValue2, MeasuredValue3, CreatedDate, CreatedBy,IsComplete)
			VALUES
			(@TryoutId, @PBTemplateActivityId, NULL, NULL, NULL, @CurDate, @RequestingUserId,1);
			
			SET @MsgType = 'OK'
			SET @MsgText = 'Activity Completed.';
			RETURN;
		END;
	END
	-- USER WANT TO UNDO THE IsComplete Flag
	ELSE
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[PlayerActivityMeasurement] WITH (NOLOCK)
						WHERE TryoutId = @TryoutId
						AND PBTemplateActivityId = @PBTemplateActivityId
						AND IsComplete = 1
						AND DeletedDate IS NULL)
		BEGIN
			UPDATE 
				[dbo].[PlayerActivityMeasurement]
			SET 
				IsComplete = 0
			WHERE 
				TryoutId = @TryoutId
				AND PBTemplateActivityId = @PBTemplateActivityId
				AND DeletedDate IS NULL;
			
			SET @MsgType='OK'
			SET @MsgText='Activity Complete is cancelled.'	
			RETURN;
		END;
		ELSE
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Activity is not completed';
			RETURN;
		END;
	
	END;
			
END
