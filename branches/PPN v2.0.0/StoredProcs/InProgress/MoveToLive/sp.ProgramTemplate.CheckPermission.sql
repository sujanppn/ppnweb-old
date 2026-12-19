
/*THIS PROCEDURE IS USED TO CHECK THE PERMISSION FOR THE PROGRAM TEMPLATE
Created by:      Vivek Shrestha
Created Date:    26-Nov-2015

Test:
	DECLARE @ReadPermission BIT = 0, @WritePermission BIT = 0, @DeletePermission BIT = 0, @IsProgramTemplateUsed BIT
	EXEC [dbo].[sp.ProgramTemplate.CheckPermission]
	@PBTemplateId = 261
	,@RequestingUserId = 3
	,@RequestingUserId = 3
	,@ReadPermission = @ReadPermission OUTPUT
	,@WritePermission = @WritePermission OUTPUT
	,@DeletePermission = @DeletePermission OUTPUT
	,@IsProgramTemplateUsed = @IsProgramTemplateUsed OUTPUT

	SELECT @ReadPermission, @WritePermission, @DeletePermission, @IsProgramTemplateUsed
*/
/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ProgramTemplate.CheckPermission]
(
	@PBTemplateId INT
	,@UserId	INT = NULL
	,@RequestingUserId	INT = NULL
	,@ReadPermission BIT = 0 OUTPUT
	,@WritePermission BIT = 0 OUTPUT
	,@DeletePermission BIT = 0 OUTPUT
	,@IsProgramTemplateUsed BIT OUTPUT
)
AS
BEGIN
	Set @ReadPermission = 0
	Set @WritePermission = 0
	Set @DeletePermission = 0
	Set @IsProgramTemplateUsed = 0
	
	DECLARE @OrganizationId INT, @IsParent BIT = 0 ;
	
	SELECT @OrganizationId = OrganizationId 
	FROM 
		[dbo].[PBTemplate] WITH (NOLOCK)
	WHERE
		PBTemplateId = @PBTemplateId;
		
	---
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @Userid
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT

	-- check if activity used in any PBTemplate
	-- check if data for the template has already been saved.
	IF EXISTS (SELECT TOP 1 1 FROM [dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
				JOIN PBTemplateActivity PTA ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
				JOIN PBTemplateActivitySection PBTAS ON PBTAS.PBTemplateActivitySectionId = PTA.PBTemplateActivitySectionId
				JOIN PBTemplateActivityGroup PTAG ON PBTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
				WHERE PTAG.PBTemplateId = @PBTemplateId
				AND PAM.DeletedDate IS NULL
				AND PTA.DeletedDate IS NULL
				AND PBTAS.DeletedDate IS NULL
				AND PTAG.DeletedDate IS NULL)
	BEGIN
		SET @IsProgramTemplateUsed = 1;
	END
	ELSE
	BEGIN
		SET @IsProgramTemplateUsed = 0;
	END

	Declare @IsPublished BIT
	Select @IsPublished = ISNULL(IsPublished, CAST (0 AS BIT)) From PBTemplate Where PBTemplateId = @PBTemplateId AND DeletedDate IS NULL

	IF EXISTS( SELECT 1 FROM [dbo].[PBTemplate] P WITH (NOLOCK)
				WHERE 
					P.PBTemplateId = @PBTemplateId
					AND (P.CreatedBy = @RequestingUserId
						OR(P.CreatedBy <> @RequestingUserId
							AND @IsParent = 1 AND P.CreatedBy = @UserId ))
					AND P.DeletedDate IS NULL)
	BEGIN
		Set @ReadPermission = 1
		--IF (@IsPublished = 0)
		--BEGIN
			Set @WritePermission = 1
			--Set @DeletePermission = 1
		--END
		--ELSE IF (@IsPublished = 1)
		--BEGIN
			IF (@IsProgramTemplateUsed = 0)
				Set @DeletePermission = 1
		--END
		RETURN;
	END

	DECLARE @UserEditionCategory VARCHAR(30) = ''
	SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
		JOIN
	EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @UserId 
		AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL

	IF (@UserEditionCategory = 'Coach')
	BEGIN
		-- CHECK IF ACTIVITY SECURITY TYPE IS ORGANIZATION AND COACH IS ACTIVE IN THE ORGANIZATION
		SELECT P.PBTemplateId, P.OrganizationId, UR.CategoryType, UR.ShortName AS ShortRoleName into #Tmp_PBTemplateDetail FROM PBTemplate P WITH (NOLOCK)
						JOIN
					OrganizationCoach OC ON P.OrganizationId = OC.OrganizationId
					INNER  JOIN
						VWOrgUserLatestStatus VUL
						ON OC.OrganizationId = VUL.OrganizationId
						AND OC.UserId = VUL.UserId
					INNER JOIN 
						ContractStatus CS WITH (NOLOCK) 
						ON VUL.UserStatusId = CS.StatusId 
						AND CS.DeletedDate IS NULL
					INNER JOIN
						OrganizationUserRoles OUR ON OUR.OrganizationId = OC.OrganizationId AND OUR.UserId = OC.UserId
					INNER JOIN
						UserRole UR ON UR.UserRoleId = OUR.UserRoleId
					WHERE 
						P.PBTemplateId = @PBTemplateId
						AND P.SecurityType = 'OR'
						AND OC.UserId = @RequestingUserId
						AND CS.LookupName = 'activeUserstatus'
						--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
						AND P.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND OUR.DeletedDate IS NULL
						AND UR.DeletedDate IS NULL
		--IF USER IS SYSTEM ADMIN OR ADMIN OF ORGANIZATION, THEN GIVE ALL PERMISSION
		-- Checked Organization admin in parent organization also
		IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
			([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin'
		BEGIN
			Set @ReadPermission = 1
			--IF (@IsPublished = 0)
			--BEGIN
				Set @WritePermission = 1
				--Set @DeletePermission = 1
			--END
			--ELSE IF (@IsPublished = 1)
			--BEGIN
				IF (@IsProgramTemplateUsed = 0)
					Set @DeletePermission = 1
			--END
			RETURN;
		END
		--IF USER IS REGULAR COACH OF ORGANIZATION, THEN GIVE READ PERMISSION
		ELSE IF EXISTS( SELECT 1 FROM #Tmp_PBTemplateDetail WHERE CategoryType IN ('ORGANIZATION','SEASON'))
		BEGIN
			Set @ReadPermission = 1
			RETURN
		END
	END
END