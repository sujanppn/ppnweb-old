
/* This procedure is used to check permission of User on Activity
Created by:      Manoj Kumar Shrestha
Created Date:    14-Oct-2015
Desc:            To Get Data From [dbo].[PBActivity] 


Test: 
DECLARE @ReadOnlyPermission BIT, @WritePermission BIT, @IsActivityUsed BIT
EXEC [dbo].[sp.AcitivityPermission]
@PBActivityId = 1225
	,@RequestingUserId	= 550
	,@ReadOnlyPermission =  @ReadOnlyPermission OUTPUT
	,@WritePermission = @WritePermission OUTPUT
	,@IsActivityUsed = @IsActivityUsed  OUTPUT
	
select @ReadOnlyPermission AS ReadOnlyPermission , @WritePermission AS  WritePermission, @IsActivityUsed  AS IsActivityUsed

*/
/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.AcitivityPermission]
(
	@PBActivityId	INT
	,@RequestingUserId	INT
	,@ReadOnlyPermission	BIT = 0 OUTPUT
	,@WritePermission	BIT = 0 OUTPUT
	,@IsActivityUsed 	BIT = 0 OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @SecurityType VARCHAR(2), @IsPublished BIT, @OrganizationId INT;
	
	--======= check if activity used in any PBTemplate
	IF EXISTS (SELECT 1 FROM [dbo].[PBTemplateActivity] WITH (NOLOCK)
				WHERE PBActivityId = @PBActivityId
				AND DeletedDate IS NULL)
	BEGIN
		SET @IsActivityUsed = 1;
	END;
	ELSE
		SET @IsActivityUsed = 0;
	
	-- Check if user is Activity owner
	IF Exists (Select 1 FROM PBActivity WITH (NOLOCK) 
				WHERE PBActivityId = @PBActivityId 
				AND CreatedBy = @RequestingUserId
				AND DeletedDate IS NULL)
	BEGIN
		IF ISNULL(@IsActivityUsed,0) = 0
		BEGIN
			Set @WritePermission = 1
		END;
			
		Set @ReadOnlyPermission = 1
		--Set @WritePermission = 1
		
		RETURN;
	END;
	
		
	-- check if Activity is 'Private' or 'Organization' or 'Public'
	SELECT @SecurityType= SecurityType , @OrganizationId = OrganizationId, @IsPublished = IsPublished
	FROM
		[dbo].[PBActivity] WITH (NOLOCK)
	WHERE
		PBActivityId = @PBActivityId
		AND DeletedDate IS NULL;
		
		
	IF ISNULL(@IsPublished,0) = 0
	BEGIN 
		IF NOT Exists (Select 1 FROM PBActivity WITH (NOLOCK) 
				WHERE PBActivityId = @PBActivityId 
				AND CreatedBy = @RequestingUserId
				AND DeletedDate IS NULL)
		BEGIN
			SET @ReadOnlyPermission = 0;
			SET @WritePermission = 0;
			SET @IsActivityUsed = 0; 
		END;
	END;
	ELSE -- EVENT IS PUBLISHED
	BEGIN
		--FOR ORGANIZATION LEVEL ACTIVITIES
		IF @SecurityType = 'OR'
		BEGIN
			/*IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
					WHERE OrganizationId = @OrganizationId
					AND UserId = @RequestingUserId
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA','RC')
										AND DeletedDate IS NULL)
					AND DeletedDate IS NULL)*/
			-- Executive of same organization or admin of parent or same organization
			IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
				([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin'
			BEGIN
				IF ISNULL(@IsActivityUsed,0) = 0
				BEGIN
					Set @WritePermission = 1
				END;
					
				Set @ReadOnlyPermission = 1
						
				RETURN;
			END;
			
			IF EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
						WHERE OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId
						AND DeletedDate IS NULL)
				OR EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
						WHERE OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId
						AND DeletedDate IS NULL)
			BEGIN
				Set @ReadOnlyPermission = 1
				
				RETURN;
			END;		
		END;
		-- END OF ORGANIZATION SECURITY 
		
	END;
	
END;