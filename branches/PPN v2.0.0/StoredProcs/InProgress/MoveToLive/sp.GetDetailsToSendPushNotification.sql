
/* To get details of users to whom push notifications is to be sent based on code
Created by:      Amrit Nepal
Created Date:    September 16, 2020
Desc:            To get details of users to whom push notifications is to be sent based on code

Test: 

EXEC [dbo].[sp.GetDetailsToSendPushNotification]
	@Code = 'AMRIT'
	
*/


ALTER PROCEDURE [dbo].[sp.GetDetailsToSendPushNotification]
(
	@Code VARCHAR(50)

) AS 

BEGIN
	SELECT * FROM SendSystemPushNotification SSP
	WHERE SSP.Code = @Code
	AND ISNULL(SSP.IsSent,0) <>1
END;

