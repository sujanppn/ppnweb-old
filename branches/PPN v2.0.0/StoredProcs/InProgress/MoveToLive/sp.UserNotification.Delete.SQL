/*
Created by:      Manoj Kumar Shrestha
Created Date:    15-Jun-2017
Desc:            To Get Data From [dbo].[NoticeReceiver] 
Test: 
EXEC [dbo].[sp.UserNotification.Delete]
	@UserId	INT = 0
	,@NotificationIds = ''
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserNotification.Delete]
(
	@UserId	INT = 0
	,@NotificationIds	VARCHAR(MAX) = ''
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- Notification Ids store in tabular form
	SELECT 
		items AS NotificationId
	INTO #Tmp_Notification
	FROM [dbo].[SplitBy](@NotificationIds,',');
	
	
	
	DELETE NR
	FROM
		[dbo].[NoticeReceiver] NR
	INNER JOIN
		#Tmp_Notification T
		ON T.NotificationId = NR.NotificationId
	WHERE
		NR.UserId = CASE WHEN ISNULL(@UserId,0) = 0 THEN NR.UserId ELSE @UserId END
	
	
	
	
END;

