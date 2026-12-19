
/*THIS PROCEDURE IS USED TO CHECK PlayerProfile edit is allowed or not
@Created By: Manoj Kumar Shrestha
Created Date: 17-MAY-2017
Test: 
	DECLARE @AllowEditPlayerProfile BIT
	EXEC [dbo].[sp.CheckAllowEditPlayerProfile] 
		@UserId = 335
		,@OrganizationId=2
		,@RequestingUserId = 3
		,@AllowEditPlayerProfile = @AllowEditPlayerProfile OUTPUT
	SELECT @AllowEditPlayerProfile AllowEditPlayerProfile
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.CheckAllowEditPlayerProfile]
(
	@UserId 	INT
	,@OrganizationId INT=0
	,@RequestingUserId INT = NULL
	,@AllowEditPlayerProfile BIT = 0 OUTPUT
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @IsParent BIT = 0
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	
	--- User has role Organization Admin or Orgnazation regional coach
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
	BEGIN
		SET @AllowEditPlayerProfile = (SELECT ISNULL(AllowEditPlayerProfile,1)
										FROM
											OrgPlayer WITH (NOLOCK)
										WHERE
											OrganizationId = @OrganizationId
											AND UserId = @UserId);
		
	END;
	ELSE IF @UserId = @RequestingUserId
		OR @IsParent = 1
	BEGIN
		SET @AllowEditPlayerProfile = 1;
	END;
		
	
	IF  @AllowEditPlayerProfile IS NULL
		SET @AllowEditPlayerProfile = 0;
	
END;