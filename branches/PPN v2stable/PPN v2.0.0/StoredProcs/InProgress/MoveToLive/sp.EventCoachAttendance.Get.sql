/* THIS PROCEDURE IS USED FOR EVENT COACH ATTENDANCE
@Created By: Vivek Shrestha
Created Date: 04-APR-2016 

Test: 
Select * from EventCoach 

Exec  [dbo].[sp.EventCoachAttendance.Get]
	@EventMetaId = 2663
	,@RequestingUserId = NULL
*/


/*	
@Updated By :
Updated Date :
Changed Remarks :
*/

ALTER PROCEDURE [dbo].[sp.EventCoachAttendance.Get]
(
	@EventMetaId INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN

	SELECT EC.CoachId, UI.FirstName, LastName, (SELECT CASE WHEN ECA.EventCoachAttendanceId IS NULL THEN CAST (0 AS BIT) ELSE CAST(1 AS BIT) END) AS HasAttended FROM EventCoach EC
	INNER JOIN
		OrganizationCoach OC ON OC.CoachId = EC.CoachId
	INNER JOIN
		UserInfo UI ON UI.UserId = OC.UserId
	LEFT JOIN
		EventCoachAttendance ECA ON ECA.EventCoachId = EC.EventCoachId AND EC.DeletedDate IS NULL
	WHERE
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
END



