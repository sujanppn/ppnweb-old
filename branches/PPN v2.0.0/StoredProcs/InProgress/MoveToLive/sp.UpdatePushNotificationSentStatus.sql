
/* 
Created by:      Amrit Nepal
Created Date:    September 16, 2020
Desc:            To update status that push notification was sent
Test: 

EXEC [dbo].[sp.UpdatePushNotificationSentStatus]
	@NotificationId = 1
	
*/


ALTER PROCEDURE [dbo].[sp.UpdatePushNotificationSentStatus]
(
	@NotificationId INT

) AS 

BEGIN
	
	IF ISNULL(@NotificationId,0) <> 0
	BEGIN
		UPDATE SendSystemPushNotification SET IsSent = 1
		WHERE NotificationId = @NotificationId
	END
END;
