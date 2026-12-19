/*
Created by:      Manoj Kumar Shrestha
Created Date:    11-Oct-2017
Desc:            To Get List of Notification [dbo].[NotificationTemplate] , MessageTemplate
Test: 
EXEC [dbo].[sp.NotificationList.Get]
	@UserType	 = 'PL'
	,@RequestingUserId  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

create PROCEDURE [dbo].[sp.NotificationList.Get]
(
	@UserType	VARCHAR(20) 
	,@RequestingUserId INT = 0
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ISNULL(N.Code, M.Code) AS Code, ISNULL(N.TriggerCondition, M.Name) AS TriggerCondition
	  ,ISNULL(N.Title,M.Subject) AS Title, (CASE WHEN N.Code IS NULL THEN 0 ELSE 1 END) AS ForNotification
	  ,(CASE WHEN M.Name IS NULL THEN 0 ELSE 1 END) AS ForMessage
	FROM 
		(SELECT * FROM NotificationTemplate
			WHERE NotificationFor IS NULL
			OR NotificationFor LIKE '%'+@UserType+ '%'
		)N
	FULL JOIN 
		(SELECT * FROM MessageTemplate WHERE NotificationFor IS NULL
			OR NotificationFor LIKE '%'+@UserType+ '%'
		)M
		ON N.Code = M.Code
	ORDER BY ISNULL(N.TriggerCondition, M.Name)
	
	
END;