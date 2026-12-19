/* List of Notification with User blocked Flag
Created by:      Manoj Kumar Shrestha
Created Date:    16-Oct-2017
Desc:            To Get List of Notification [dbo].[NotificationTemplate] , MessageTemplate
Test: 
EXEC [dbo].[sp.UserNotificationSettingList.Get]
	@OrganizationId  = 2
	,@UserId  = 3
	,@RequestingUserId  = 3
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserNotificationSettingList.Get]
(
	@OrganizationId INT = 0
	,@UserId INT = 0 
	,@RequestingUserId INT = 0
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @UserType VARCHAR(10);
	
	IF ISNULL(@UserId,0) = 0
	BEGIN
		RETURN;
	END;
	
	--CHECK USER IS PLAYER OR COACH
	SELECT @UserType = EC.ShortName
	FROM
		UserInfo UI
	INNER JOIN
		EditionCategory EC
		ON EC.EditionCategoryId = UI.EditionCategoryId
	WHERE
		UI.UserId = @UserId;
	
	--coach with no organization
	IF ISNULL(@OrganizationId,0) = 0 AND @UserType = 'CO' 
	BEGIN
		RETURN;
	END;
	
	IF OBJECT_ID('tempdb..#Tmp_Package') IS NOT NULL
	BEGIN
		DROP TABLE [#Tmp_Package]
	END;
	
	CREATE TABLE #Tmp_Package
	(PackageName VARCHAR(100));
	
	-- for coach
	IF ISNULL(@OrganizationId,0) <> 0 AND @UserType = 'CO' 
	BEGIN
		INSERT INTO #Tmp_Package (PackageName)
		SELECT PP.LookUpName  FROM OrgLicense OL
		INNER JOIN
			OrgLicensePackage OP
			ON OL.OrgLicenseId = OP.OrgLicenseId
		INNER JOIN
			 PPNPackage PP
			ON PP.PPNPackageId = OP.PPNPackageId
		WHERE
			OL.OrganizationId = @OrganizationId
			AND OP.IsActive = 1
	END;
	
	

	SELECT COALESCE(N.Code, M.Code) AS ModuleCode, COALESCE(N.TriggerCondition, M.Name) AS TriggerCondition
	  ,COALESCE(N.Title,M.Subject) AS Title
	  ,COALESCE(N.Module,M.Module) AS ModuleName
	  ,COALESCE(N.Package,M.Package) AS PackageName
	  ,COALESCE(N.NotificationFor,M.NotificationFor) AS NotificationApplicableFor
	  , (CASE WHEN N.Code IS NULL THEN 0 ELSE 1 END) AS ForNotification
	  ,(CASE WHEN M.Name IS NULL THEN 0 ELSE 1 END) AS ForMessage
	  ,COALESCE(N.DisplayText,M.DisplayText) AS DisplayText
	INTO
		#Tmp_UserNotification
	FROM 
		(SELECT * FROM NotificationTemplate
			WHERE 
				(ISNULL([Package], '') = ''
					OR COALESCE([Package],'') = (CASE WHEN COALESCE(@OrganizationId,0) = 0 THEN  COALESCE([Package],'') END)
					OR [Package] IN (SELECT PackageName FROM #Tmp_Package))
				AND (NotificationFor LIKE '%'+@UserType+ '%')
				AND Code IS NOT NULL 
				AND Code <> ''
		)N
	FULL JOIN 
		(SELECT * FROM MessageTemplate WHERE 
			(ISNULL([Package], '') = ''
				OR COALESCE([Package],'') = (CASE WHEN COALESCE(@OrganizationId,0) = 0 THEN  COALESCE([Package],'') END)
					OR [Package] IN (SELECT PackageName FROM #Tmp_Package))
			AND (NotificationFor LIKE '%'+@UserType+ '%')
			AND Code IS NOT NULL 
			AND Code <> ''
		)M
		ON N.Code = M.Code
		
		
	---ORDER BY ISNULL(N.TriggerCondition, M.Name)
	
	SELECT
		U.[UserNotificationUnsubscribeId] AS UserNotificationUnsubscribeId
		--,U.[OrganizationId] AS OrganizationId
		--,U.[UserId] AS UserId
		,COALESCE(U.[ModuleCode],'') AS ModuleCode
		,COALESCE(U.[BlockPushNotification],0) AS BlockPushNotification
		,COALESCE(U.[BlockEmail],0) AS BlockEmail
	INTO
		#Tmp_UnsubscribedNotification
	FROM
		[dbo].[UserNotificationUnsubscribe] U WITH(NOLOCK)
	WHERE 
		(COALESCE(@OrganizationId,0) = 0 OR U.OrganizationId = @OrganizationId)
		AND (COALESCE(@UserId,0) = 0 OR U.UserId = @UserId)
		
	SELECT 
		U.UserNotificationUnsubscribeId AS UserNotificationUnsubscribeId
		,COALESCE(@OrganizationId,0) AS OrganizationId
		,@UserId AS UserId
		,N.ModuleCode AS ModuleCode
		,N.TriggerCondition AS TriggerCondition
		,N.Title AS Title
		,N.DisplayText AS DisplayText
		,N.ModuleName
		,N.PackageName
		,N.NotificationApplicableFor
		,CAST(N.ForNotification AS BIT) AS UseForNotification
		,CAST(N.ForMessage AS BIT) AS UseForMessage
		,CAST(COALESCE(U.BlockPushNotification,0) AS BIT) AS BlockPushNotification
		,CAST(COALESCE(U.BlockEmail,0) AS BIT) AS BlockEmail
	FROM
		#Tmp_UserNotification N
	LEFT JOIN
		#Tmp_UnsubscribedNotification U
		ON N.ModuleCode = U.ModuleCode
	
	
	
END;