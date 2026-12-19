
/*THIS PROCEDURE IS USED TO GET Users who does not submitted the survey
@Created By: Manoj Kumar Shrestha
Created Date: 11-Apr-2016
Test: 
EXEC [dbo].[sp.SurveyReminderLog.Update]
	@EventMetaId   = 2660
	,@ReminderType  = 'Today'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
CREATE PROCEDURE [dbo].[sp.SurveyReminderLog.Update]
(
	@EventMetaId	BIGINT
	,@ReminderType	VARCHAR(15)	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurDate DATE = GETUTCDATE() ;
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[SurveyReminderLog]
					WHERE EventMetaId = @EventMetaId
					AND ReminderType = @ReminderType)
	BEGIN
		INSERT INTO
			[dbo].[SurveyReminderLog]
		(EventMetaId, ReminderType, ReminderDate)
		VALUES
		(@EventMetaId, @ReminderType, @Curdate)
	END;

END;