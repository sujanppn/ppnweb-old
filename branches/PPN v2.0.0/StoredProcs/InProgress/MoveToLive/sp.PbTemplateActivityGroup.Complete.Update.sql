
/* This Procedure is used for Mark complete and cancel for all the activities of the group
Created by:      Manoj Kumar Shrestha
Created Date:    19-Sep-2018
Desc:            Update Data to [dbo].[PlayerActivityMeasurement] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.PbTemplateActivityGroup.Complete.Update]
@TryoutId = 4022
,@PbTemplateActivityGroupId = 1237
,@IsComplete = 1
,@UserId	  = 335
,@RequestingUserId = 0
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PbTemplateActivityGroup.Complete.Update]
(
	@TryoutId INT = 0
	,@PBTemplateActivityGroupId INT = 0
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
		
		--=== IF Measruement is already exists then mark it as complete (First Update Existing records)
		UPDATE 
			PM
		SET
			IsComplete = 1
		FROM
			PlayerActivityMeasurement PM
		INNER JOIN
			PBTemplateActivity PA
			ON PM.PBTemplateActivityId = PA.PBTemplateActivityId
		INNER JOIN
			PBTemplateActivitySection PS
			ON PS.PBTemplateActivitySectionId = PA.PBTemplateActivitySectionId
		INNER JOIN
			PBTemplateActivityGroup PG
			ON PG.PBTemplateActivityGroupId = PS.PBTemplateActivityGroupId
		WHERE
			PG.PBTemplateActivityGroupId = @PBTemplateActivityGroupId
			AND PM.TryoutId = @TryoutId
			AND PG.DeletedDate IS NULL
			AND PS.DeletedDate IS NULL
			AND PA.DeletedDate IS NULL
			AND PM.DeletedDate IS NULL;
			
		--=== mark complete for rest of the PbTeamplateActivity for the tryout whose measurement is not taken (then insert the remaining Records)
		INSERT INTO PlayerActivityMeasurement
			(TryoutId, PBTemplateActivityId, MeasuredValue, MeasuredValue2, MeasuredValue3, CreatedDate, CreatedBy,IsComplete)
		SELECT @TryoutId, PA.PBTemplateActivityId, NULL, NULL, NULL, @CurDate, @RequestingUserId,1
		FROM
			PBTemplateActivityGroup PG
		INNER JOIN
			PBTemplateActivitySection PS
			ON PG.PBTemplateActivityGroupId = PS.PBTemplateActivityGroupId
		INNER JOIN
			PBTemplateActivity PA
			ON PS.PBTemplateActivitySectionId = PA.PBTemplateActivitySectionId
		LEFT JOIN
			PlayerActivityMeasurement PM
			ON PM.PBTemplateActivityId = PA.PBTemplateActivityId
			AND PM.TryoutId = @TryoutId
		WHERE
			PG.PBTemplateActivityGroupId = @PBTemplateActivityGroupId
			AND PM.PlayerActivityMeasurementId IS NULL
			AND PG.DeletedDate IS NULL
			AND PS.DeletedDate IS NULL
			AND PA.DeletedDate IS NULL
			AND PM.DeletedDate IS NULL;
		
		SET @MsgType='OK'
		SET @MsgText='Activity group is set as completed.'	
		RETURN;
		
	END
	-- USER WANT TO UNDO THE IsComplete Flag
	ELSE
	BEGIN
		-- uncomplete all the PBtemplateActivity of that group
		UPDATE 
			PM
		SET
			IsComplete = 0
		FROM
			PlayerActivityMeasurement PM
		INNER JOIN
			PBTemplateActivity PA
			ON PM.PBTemplateActivityId = PA.PBTemplateActivityId
		INNER JOIN
			PBTemplateActivitySection PS
			ON PS.PBTemplateActivitySectionId = PA.PBTemplateActivitySectionId
		INNER JOIN
			PBTemplateActivityGroup PG
			ON PG.PBTemplateActivityGroupId = PS.PBTemplateActivityGroupId
		WHERE
			PG.PBTemplateActivityGroupId = @PBTemplateActivityGroupId
			AND PM.TryoutId = @TryoutId
			AND PG.DeletedDate IS NULL
			AND PS.DeletedDate IS NULL
			AND PA.DeletedDate IS NULL
			AND PM.DeletedDate IS NULL;
			
		SET @MsgType='OK'
		SET @MsgText='Activity group Complete flag is cancelled.'	
		RETURN;
		
	END;			
END
