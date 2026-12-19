/*THIS PROCEDURE IS USED TO GET Event of which Survey is not submitted by all invitees and not send reminder 
@Created By: Manoj Kumar Shrestha
Created Date: 11-Apr-2016
Test: 
EXEC [dbo].[sp.SurveyReminderEvents]
	@ReminderType  = Yesterday
	,@RequestingUserId  = 3
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SurveyReminderEvents]
(
	@RequestingUserId	INT = 0
	,@ReminderType		VARCHAR(10)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	--List of event which ends today but not submitted by invitees
	IF @ReminderType = 'Today'
	BEGIN
		SELECT SUE.*, EM.EventTitle FROM VW_SurveyUnsubmittedEvent SUE
		INNER JOIN
			EventMeta EM WITH (NOLOCK) 
			ON SUE.EventMetaId = EM.EventMetaId
		LEFT JOIN
			SurveyReminderLog SRL
			ON SUE.EventMetaId = SRL.EventMetaId
			AND SRL.ReminderType = @ReminderType
		WHERE
			SUE.SurveyEndDate > CAST(@CurDate AS DATE)
			AND SUE.SurveyEndDate <= DATEADD(HOUR, -5, @CurDate)
			AND SRL.SurveyReminderLogId IS NULL;
	END;
	
	-- Event ends yesterday but yet not submitted by all invitees
	ELSE IF @ReminderType = 'Yesterday'
	BEGIN
		SELECT *, EM.EventTitle FROM VW_SurveyUnsubmittedEvent SUE
		INNER JOIN
			EventMeta EM WITH (NOLOCK) 
			ON SUE.EventMetaId = EM.EventMetaId
		LEFT JOIN
			SurveyReminderLog SRL
			ON SUE.EventMetaId = SRL.EventMetaId
			AND SRL.ReminderType = @ReminderType
		WHERE
			SUE.SurveyEndDate > CAST(@CurDate - 1 AS DATE)
			AND SUE.SurveyEndDate <= DATEADD(day,-1,@CurDate)
			AND SRL.SurveyReminderLogId IS NULL;
	END;
	
END;