

/* Active Device of Chat Member
Created by:      Manoj Kumar Shrestha
Created Date:    04-Jan-2018
Desc:            To Get Data From [dbo].[MobileDevice] 
Test: 
EXEC [dbo].[sp.ChatActive.Devices.get]
	@ChatId	 = 2
	,@RequestingUserId = 1061
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ChatActive.Devices.get]
(
	@ChatId		BIGINT = NULL
	,@RequestingUserId	INT  = NULL
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	SELECT
		ISNULL(M.[UserId],0) AS UserId
		,ISNULL(M.[SmartphonePlatform],'') AS SmartphonePlatform
		,ISNULL(M.[PushNotificationsRegistrationId],'') AS PushNotificationsRegistrationId
		,ISNULL(M.[DeviceId],'') AS DeviceId	
	FROM 
		[DEV_June42015].[dbo].[MobileDevice] M  WITH(NOLOCK) 
		INNER JOIN
			(SELECT UserId
		FROM
			ChatMember
		WHERE
			ChatId = @ChatId
			AND UserId <> @RequestingUserId) T
		ON M.UserId = T.UserId
	WHERE
		M.Active = 1
END
