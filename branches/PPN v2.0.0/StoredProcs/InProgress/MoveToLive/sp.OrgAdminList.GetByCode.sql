

/*
EXEC sp.OrgAdminList.GetByCode
@OrganizationId = 2,
@NotificationCode = ''
*/

ALTER PROCEDURE [dbo].[sp.OrgAdminList.GetByCode]
(
	@OrganizationId INT,
	@NotificationCode VARCHAR(20) = '',
	@IncludeExecutive	BIT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	


	SELECT  OC.UserId AS UserId,
			CONCAT(UI.FirstName, ' ', UI.LastName) AS FullName,
			UI.UserEmail  AS UserEmail
	INTO #Tmp_UserList
	FROM   
		OrganizationCoach OC
	INNER JOIN 
		UserInfo AS UI ON UI.UserId = OC.UserId			
	WHERE  
		OC.OrganizationId = @OrganizationId
		AND ((@IncludeExecutive = 1 AND ([dbo].[Fn.IsOrgExecutive] (OC.UserId, @OrganizationId) ) = 1 ) 
			OR ( [dbo].[Fn.AdminUserRole.check] (OC.UserId, @OrganizationId, 'NAME') ) = 'Org_Admin')


	SELECT 
		T.UserId AS UserId,
		T.FullName AS FullName,
		T.UserEmail AS UserEmail,
		ISNULL(U.BlockPushNotification, 0) AS BlockPushNotification, 
		ISNULL(U.BlockEmail, 0) AS BlockEmail
	FROM 
		#Tmp_UserList T
	LEFT JOIN
		UserNotificationUnsubscribe U
		ON T.UserId = U.UserId
		AND U.OrganizationId = @OrganizationId
		AND U.ModuleCode = @NotificationCode
	WHERE
		ISNULL(U.BlockPushNotification, 0) <> 1 OR ISNULL(U.BlockEmail, 0) <> 1
	ORDER BY T.FullName;


	DROP TABLE #Tmp_UserList;

END