/*
-- Author:		Amrit Nepal
-- Create date: August 16, 2019
-- Description:	Checking if coach has permission to edit player profile

Test:
	EXEC [dbo].[sp.CheckPlayerProfileEditPermission]
	@UserId = 1336
	,@OrganizationId = 2
	,@RequestingUserId = 371
	,@FinalPermission=0

*/

ALTER PROCEDURE [dbo].[sp.CheckPlayerProfileEditPermission]
(
	@UserId 	INT
	,@OrganizationId INT=0
	,@RequestingUserId INT = NULL
	,@FinalPermission BIT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;

	DECLARE @IsOwner BIT = 0, @EnabledInOrganization BIT = 0, @CoachIsChecked BIT = 0, @IsAdmin BIT = 0;

	-- CHECK requesting User is Owner or not
	IF(@RequestingUserId = (SELECT UserId FROM OrganizationInfo WHERE OrganizationId=@OrganizationId))
		BEGIN
			SET @IsOwner = CAST(1 AS BIT) 
			SET @FinalPermission = CAST(1 AS BIT)
			SELECT @FinalPermission AS FinalPermission
			RETURN
		END;

	-- Check if User id Admin or Executive Coach
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
		BEGIN
			SET @IsAdmin = CAST(1 AS BIT);
		END;

	
	SET @EnabledInOrganization = (SELECT AllowEditPlayerProfile FROM OrgPlayer WHERE UserId=@UserId  AND OrganizationId = @OrganizationId)

	IF(@EnabledInOrganization = 0 OR @IsAdmin=0)
		BEGIN
			SET @FinalPermission = CAST(0 AS BIT)
			SELECT @FinalPermission AS FinalPermission
			RETURN
		END
	ELSE
		BEGIN
			SET @CoachIsChecked = (SELECT CoachIsChecked From PermissionCheckPlayerProfileEdit 
				WHERE CoachUserId = @RequestingUserId 
				AND	OrganizationId = @OrganizationId
				AND PlayerUserId = @UserId)

			IF(@CoachIsChecked = 0 )
				BEGIN
					SET @FinalPermission = CAST(0 AS BIT)
					SELECT @FinalPermission AS FinalPermission
					RETURN
				END
			ELSE
				BEGIN
					SET @FinalPermission = CAST(1 AS BIT)
					SELECT @FinalPermission AS FinalPermission
				END
		END
END
