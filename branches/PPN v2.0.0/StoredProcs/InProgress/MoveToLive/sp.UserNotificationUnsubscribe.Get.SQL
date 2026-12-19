/*
Created by:      Manoj Kumar Shrestha
Created Date:    11-Oct-2017
Desc:            To Get Data From [dbo].[UserNotificationUnsubscribe] 
Test: 
EXEC [dbo].[sp.UserNotificationUnsubscribe.Get]
@UserNotificationUnsubscribeId = 0
,@OrganizationId = 0
,@UserId = 0
,@ModuleCode = ''
,@BlockPushNotification = 1
,@BlockEmail = 1
,@PageNumber = 1
,@PageSize = 2
,@ShowAll = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserNotificationUnsubscribe.Get]
(
	@UserNotificationUnsubscribeId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@ModuleCode VARCHAR(20) = ''
	,@BlockPushNotification BIT = 1
	,@BlockEmail BIT = 1
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	IF @ShowAll = 0 
	BEGIN
		SELECT
			U.[UserNotificationUnsubscribeId] AS UserNotificationUnsubscribeId
			,U.[OrganizationId] AS OrganizationId
			,U.[UserId] AS UserId
			,ISNULL(U.[ModuleCode],'') AS ModuleCode
			,ISNULL(U.[BlockPushNotification],0) AS BlockPushNotification
			,ISNULL(U.[BlockEmail],0) AS BlockEmail
		FROM
			[dbo].[UserNotificationUnsubscribe] U WITH(NOLOCK)
		WHERE 
			(ISNULL(@UserNotificationUnsubscribeId,0) = 0 OR U.UserNotificationUnsubscribeId = @UserNotificationUnsubscribeId)
			AND (ISNULL(@OrganizationId,0) = 0 OR U.OrganizationId = @OrganizationId)
			AND (ISNULL(@UserId,0) = 0 OR U.UserId = @UserId)
			AND (ISNULL(@ModuleCode,'') = '' OR U.ModuleCode = @ModuleCode)
			AND (ISNULL(@BlockPushNotification,1) = 1 OR U.BlockPushNotification = @BlockPushNotification)
			AND (ISNULL(@BlockEmail,1) = 1 OR U.BlockEmail = @BlockEmail)
		ORDER BY UserNotificationUnsubscribeId DESC
			OFFSET @PageSize * (@PageNumber - 1) ROWS
			FETCH NEXT @PageSize ROWS ONLY OPTION (RECOMPILE);
			
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM 
		  [dbo].[UserNotificationUnsubscribe] U WITH(NOLOCK)
		WHERE 
			(ISNULL(@UserNotificationUnsubscribeId,0) = 0 OR U.UserNotificationUnsubscribeId = @UserNotificationUnsubscribeId)
			AND (ISNULL(@OrganizationId,0) = 0 OR U.OrganizationId = @OrganizationId)
			AND (ISNULL(@UserId,0) = 0 OR U.UserId = @UserId)
			AND (ISNULL(@ModuleCode,'') = '' OR U.ModuleCode = @ModuleCode)
			AND (ISNULL(@BlockPushNotification,1) = 1 OR U.BlockPushNotification = @BlockPushNotification)
			AND (ISNULL(@BlockEmail,1) = 1 OR U.BlockEmail = @BlockEmail)
		
		SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages		
		
	END;
	ELSE
	BEGIN
		SELECT
			U.[UserNotificationUnsubscribeId] AS UserNotificationUnsubscribeId
			,U.[OrganizationId] AS OrganizationId
			,U.[UserId] AS UserId
			,ISNULL(U.[ModuleCode],'') AS ModuleCode
			,ISNULL(U.[BlockPushNotification],0) AS BlockPushNotification
			,ISNULL(U.[BlockEmail],0) AS BlockEmail
		FROM
			[dbo].[UserNotificationUnsubscribe] U WITH(NOLOCK)
		WHERE 
			(ISNULL(@UserNotificationUnsubscribeId,0) = 0 OR U.UserNotificationUnsubscribeId = @UserNotificationUnsubscribeId)
			AND (ISNULL(@OrganizationId,0) = 0 OR U.OrganizationId = @OrganizationId)
			AND (ISNULL(@UserId,0) = 0 OR U.UserId = @UserId)
			AND (ISNULL(@ModuleCode,'') = '' OR U.ModuleCode = @ModuleCode)
			AND (ISNULL(@BlockPushNotification,1) = 1 OR U.BlockPushNotification = @BlockPushNotification)
			AND (ISNULL(@BlockEmail,1) = 1 OR U.BlockEmail = @BlockEmail)
		ORDER BY UserNotificationUnsubscribeId DESC
	END;
	
	
	
END
