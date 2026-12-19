/* This Procedure is used to Skip/Unskip Activity by Player
Created by:      Manoj Kumar Shrestha
Created Date:    03-Mar-2017
Desc:            Update Data to PlayerActivityMeasurement, 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.PlayerActivity.Skip]
@ActionType  = 'UPDATE'
,@TryoutId = 3970
,@PBTemplateActivityId = 948
,@UserId	= 335
,@RequestingUserId = 0
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 15-May-2017
Desc: [dbo].[PlayerSkippedActivity]  table dropped and isskipped added on playeractivitymeasurement
*/

ALTER PROCEDURE [dbo].[sp.PlayerActivity.Skip]
(
	@ActionType VARCHAR(10)
	,@TryoutId INT = 0
	,@PBTemplateActivityId INT = 0
	,@UserId		INT = 0
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE(), @IsSetUsed BIT = 0,@IsParent BIT = 0;
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	IF @UserId <> @RequestingUserId AND @IsParent <> 1 
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You don''t have permission to skip and undo skip the activity'	
		RETURN;
	END;
	
	IF (@ActionType IN ('ADD','UPDATE'))
	BEGIN
		--
		IF NOT EXISTS (SELECT 1 FROM PlayerActivityMeasurement WITH (NOLOCK)
						WHERE TryoutId = @TryoutId
						AND PBTemplateActivityId = @PBTemplateActivityId)
		BEGIN
			INSERT INTO PlayerActivityMeasurement
			(TryoutId, PBTemplateActivityId, MeasuredValue,CreatedBy, CreatedDate, IsSkipped)
			VALUES
			(@TryoutId, @PBTemplateActivityId, 0,@RequestingUserId, @CurDate, 1);
		END;
		ELSE
		BEGIN
			UPDATE PlayerActivityMeasurement
			SET
				IsSkipped = 1
			WHERE 
				TryoutId = @TryoutId
				AND PBTemplateActivityId = @PBTemplateActivityId
		END;

		SET @MsgType='OK'
		SET @MsgText='Activity is skipped.'	
	END
		
	ELSE IF (@ActionType = 'DELETE')
	BEGIN
		UPDATE PlayerActivityMeasurement
		SET 
			IsSkipped = 0 
		WHERE
			TryoutId = @TryoutId
			AND PBTemplateActivityId = @PBTemplateActivityId;
	
		
		
		SET @MsgType='OK'
		SET @MsgText='Activity skip undo.'
	END
END
