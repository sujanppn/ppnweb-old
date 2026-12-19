-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*  test   
EXEC dbo.[ChatMemberWithDevice]
	@ChatId =2,
	@RequestingUserId =1061
	*/

-- =============================================
ALTER PROCEDURE [dbo].[ChatMemberWithDevice] 
(
	@ChatId BIGINT,
	@RequestingUserId INT
)
AS
BEGIN

	SET NOCOUNT ON;

	
	SELECT [CM].[UserId],
			[UP].[UserName],
			[UP].[FullName] AS UserFullName,
			[UP].[UserProfileImage]
	INTO #Tmp_ChatMembers	
	FROM 
		[ChatMember] AS [CM]
	INNER JOIN 
		[VW_UserProfile] AS [UP] 
		ON([CM].[UserId] = [UP].[UserId])
	WHERE [ChatId] = @ChatId
			AND [cm].[UserId] <> @RequestingUserId
			AND CM.DeletedDate IS NULL;

	SELECT 
		[UserId],
		[UserName],
		[UserFullName],
		[UserProfileImage],
		'['+ 
			ISNULL((STUFF(
			(
				SELECT ',{"SmartphonePlatform":"'+ ISNULL(MD.[SmartphonePlatform],'')
				+'","PushNotificationsRegistrationId":"'+ ISNULL(MD.[PushNotificationsRegistrationId],'')
				+'","DeviceId":"'+ ISNULL(MD.[DeviceId],'')  +'"}'
				FROM [DEV_June42015].[dbo].[MobileDevice] AS [MD]
				WHERE (MD.UserId = T.UserId AND MD.Active=1) 
				FOR XML PATH(''), TYPE).value('.', 'varchar(max)'), 1, 1, '')),'')
		+']' AS Devices
	FROM #Tmp_ChatMembers T;
 
 drop table #Tmp_ChatMembers	

END
