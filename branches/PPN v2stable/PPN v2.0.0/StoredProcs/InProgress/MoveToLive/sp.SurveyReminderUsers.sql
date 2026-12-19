

/*THIS PROCEDURE IS USED TO GET Users who does not submitted the survey
@Created By: Manoj Kumar Shrestha
Created Date: 11-Apr-2016
Test: 
EXEC [dbo].[sp.SurveyReminderUsers]
	@EventMetaId   = 2660
	,@RequestingUserId  = NULL
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.SurveyReminderUsers]
(
	@EventMetaId 	BIGINT
	,@RequestingUserId INT = 0
	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT E.EventMetaId
	, EI.UserId
	FROM 
		EventMeta E
	INNER JOIN
		VW_EventInviteesUsers EI
		ON E.EventMetaId = EI.EventMetaId
	LEFT JOIN
		UserSurvey US
		ON EI.EventMetaId = US.EventMetaId
		AND EI.UserId = US.UserId
	WHERE
		E.EventMetaId = @EventMetaId
		AND ISNULL(E.SurveyId,0) <> 0
		AND ISNULL(US.IsSubmitted,0) =0
END;