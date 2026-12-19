
/*
Created by:      Manoj Kumar Shrestha
Created Date:    15-Jun-2017
Desc:            To Get Data From [dbo].[MobileDevice] 
Test: 
EXEC [dbo].[sp.MobileDevice.Deactive]
	@UserId = 318
	,@RegistrationId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.MobileDevice.Deactive]
(
	@UserId	INT = 0
	,@RegistrationId	 VARCHAR(MAX) = 0
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	IF ISNULL(@UserId,0) = 0  AND ISNULL(@RegistrationId,'') =''
	BEGIN
		RETURN;
	END;
	
	UPDATE
		[dbo].[MobileDevice]
	SET
		Active = 0
	WHERE
		UserId = CASE WHEN ISNULL(@UserId,0) = 0 THEN  UserId ELSE @UserId END
		AND PushNotificationsRegistrationId = CASE WHEN ISNULL(@RegistrationId,'') = '' THEN  PushNotificationsRegistrationId ELSE @RegistrationId END
		AND Active = 1
END;

