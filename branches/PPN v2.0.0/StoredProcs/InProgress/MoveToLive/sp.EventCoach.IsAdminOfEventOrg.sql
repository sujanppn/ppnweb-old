
/*
Author		:  Amrit Nepal
Create date	: January 20, 2020
Test: Using EventMetaId and UserId, check if that user is Admin coach (Administrator only, not Executive) of organization in which that event belongs

EXEC [dbo].[sp.EventCoach.IsAdminOfEventOrg] 
	@EventMetaId  = 817487
   ,@RequestingUserId = 512

*/

ALTER PROCEDURE [dbo].[sp.EventCoach.IsAdminOfEventOrg] 
	@EventMetaId		INT = 0
	,@RequestingUserId	INT = 0
	,@IsAdminOfEventOrg BIT = 0 OUTPUT
AS
BEGIN
	DECLARE @OrgId INT;

	SET @OrgId = (SELECT OwnerOrganizationId FROM EventMeta WHERE EventMetaId = @EventMetaId)
	IF(@OrgId > 0)
	BEGIN
		IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrgId,'NAME')) = 'Org_Admin'		--	Check if Administrator, not for Executive
			BEGIN
				SET @IsAdminOfEventOrg = 1;
				SELECT @IsAdminOfEventOrg
				RETURN;
			END;
		ELSE
		BEGIN
				SET @IsAdminOfEventOrg = 0;
				SELECT @IsAdminOfEventOrg
				RETURN;
		END
	END
END



