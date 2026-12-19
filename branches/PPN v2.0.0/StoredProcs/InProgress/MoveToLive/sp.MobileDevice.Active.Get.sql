
/*
Created by:      Manoj Kumar Shrestha
Created Date:    15-Jun-2017
Desc:            To Get Data From [dbo].[MobileDevice] 
Test: 

EXEC [dbo].[sp.MobileDevice.Active.Get]
	@UserIds = '1185'

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.MobileDevice.Active.Get]
(
	@UserIds VARCHAR(MAX) = ''
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- UserIds store in tabular form
	SELECT 
		items AS UserId
	INTO #Tmp_Users
	FROM [dbo].[SplitBy](@UserIds,',');
	
	SELECT
		ISNULL(M.[MobileDeviceId],0) AS MobileDeviceId
		,ISNULL(M.[UserId],0) AS UserId
		,ISNULL(M.[SmartphonePlatform],'') AS SmartphonePlatform
		,ISNULL(M.[PushNotificationsRegistrationId],'') AS PushNotificationsRegistrationId
		,ISNULL(M.[Active],0) AS Active
		,M.[CreatedDate] AS CreatedDate
		,ISNULL(M.[DeviceId],'') AS DeviceId
		,M.[AppVersion] AS AppVersion
	FROM 
		[dbo].[MobileDevice] M  WITH(NOLOCK) 
	INNER JOIN
		#Tmp_Users T
		ON M.UserId = T.UserId
	WHERE
		M.Active = 1

	
END
