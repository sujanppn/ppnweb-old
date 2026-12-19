
/*THIS PROCEDURE IS USED TO CHECK THE PERMISSION FOR THE ACTIVITY
Created by:      Vivek Shrestha
Created Date:    24-Nov-2015

Test:
	DECLARE @ReadPermission BIT = 0, @WritePermission BIT = 0, @DeletePermission BIT = 0, @IsActivityUsed BIT
	EXEC [dbo].[sp.ActivityBuilder.CheckPermission]
	@PBActivityId = 1201
	,@RequestingUserId = 335
	,@ReadPermission = @ReadPermission OUTPUT
	,@WritePermission = @WritePermission OUTPUT
	,@DeletePermission = @DeletePermission OUTPUT
	,@IsActivityUsed = @IsActivityUsed OUTPUT

	SELECT @ReadPermission, @WritePermission, @DeletePermission
*/
/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilder.CheckPermission]
(
	@PBActivityId INT
	,@RequestingUserId	INT
	,@ReadPermission BIT = 0 OUTPUT
	,@WritePermission BIT = 0 OUTPUT
	,@DeletePermission BIT = 0 OUTPUT
	,@IsActivityUsed BIT OUTPUT
)
AS
BEGIN
	Set @ReadPermission = 0
	Set @WritePermission = 0
	Set @DeletePermission = 0
	Set @IsActivityUsed = 0
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	-- check if activity used in any PBTemplate
	IF EXISTS (SELECT 1 FROM [dbo].[PBTemplateActivity] WITH (NOLOCK)
				WHERE PBActivityId = @PBActivityId
				AND DeletedDate IS NULL)
	BEGIN
		SET @IsActivityUsed = 1;
	END
	ELSE
	BEGIN
		SET @IsActivityUsed = 0;
	END

	Declare @IsPublished BIT
	Select @IsPublished = ISNULL(IsPublished,0) From PBActivity Where PBActivityId = @PBActivityId AND DeletedDate IS NULL
	
	IF  EXISTS (SELECT 1
					FROM
						[dbo].[SystemUser] WITH (NOLOCK)
					WHERE
						UserId = @RequestingUserId
						AND @CurDate BETWEEN EffectiveDate AND ISNULL(EffectiveToDate, @CurDate))
	BEGIN
		Set @ReadPermission = 1
		Set @WritePermission = 1
		Set @DeletePermission = 1
		RETURN
	END
	
	
	-- SYSTEM TYPE ACTIVITY -- READ PERMISSION TO ALL
	IF EXISTS (SELECT 1 FROM [dbo].[PBActivity] P WITH (NOLOCK)
				WHERE 
					P.PBActivityId = @PBActivityId
					AND P.SecurityType = 'SY'
					AND P.IsPublished = 1
					AND P.IsActive = 1
					AND P.DeletedDate IS NULL)
	BEGIN
		Set @ReadPermission = 1
	END;
			

	-- SELF CREATED Activity
	IF EXISTS( SELECT 1 FROM [dbo].[PBActivity] P WITH (NOLOCK)
				WHERE 
					P.PBActivityId = @PBActivityId
					AND P.CreatedBy = @RequestingUserId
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
			--IF (@IsActivityUsed = 0)
				Set @DeletePermission = 1
		--END
		RETURN;
	END

	DECLARE @UserEditionCategory VARCHAR(30) = ''
	SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
		JOIN
	EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId 
		AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
	
	IF (@UserEditionCategory = 'Player')
	BEGIN
		---- CHECK IF ACTIVITY SECURITY TYPE IS ORGANIZATION AND PLAYER IS ACTIVE IN THE ORGANIZATION
		--IF EXISTS(SELECT 1 FROM PBActivity P WITH (NOLOCK)
		--				JOIN
		--			OrgPlayer OP ON P.OrganizationId = OP.OrganizationId
		--				JOIN 
		--			ContractStatus CS ON CS.StatusId = OP.ContractStatusId
		--			WHERE 
		--				P.PBActivityId = @PBActivityId
		--				AND OP.UserId = @RequestingUserId
		--				AND CS.StatusName NOT IN ('Expired','Rejected','Released')
		--				AND P.DeletedDate IS NULL
		--				AND OP.DeletedDate IS NULL
		--				AND CS.DeletedDate IS NULL)
		--BEGIN
		--	Set @ReadPermission = 1
		--END
		IF EXISTS (SELECT 1 FROM 
					TRYOUTS T
					JOIN
					EventMeta EM ON T.EventMetaId = EM.EventMetaId
					JOIN
					PBTemplate PBT ON PBT.PBTemplateId = EM.ProgramTemplateId
					JOIN
					PBTemplateActivityGroup PBTAG ON PBTAG.PBTemplateId = PBT.PBTemplateId
					INNER JOIN	
						PBTemplateActivitySection PAS
						ON PAS.PBTemplateActivityGroupId = PBTAG.PBTemplateActivityGroupId
					JOIN
					PBTemplateActivity PBTA ON PBTA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
					JOIN
					PBActivity PBA ON PBA.PBActivityId = PBTA.PBActivityId
					WHERE
					T.UserId = @RequestingUserId
					AND T.DeletedDate IS NULL
					AND EM.DeletedDate IS NULL
					AND PBT.DeletedDate IS NULL
					AND PBTAG.DeletedDate IS NULL
					AND PBTA.DeletedDate IS NULL
					AND PBA.DeletedDate IS NULL
					AND PBA.PBActivityId = @PBActivityId )
		BEGIN
			Set @ReadPermission = 1
		END
	END

	IF (@UserEditionCategory = 'Coach')
	BEGIN
		-- CHECK IF ACTIVITY SECURITY TYPE IS ORGANIZATION AND COACH IS ACTIVE IN THE ORGANIZATION
		SELECT P.PBActivityId, P.OrganizationId, UR.CategoryType, UR.ShortName AS ShortRoleName into #Tmp_ActivityDetail FROM PBActivity P WITH (NOLOCK)
						JOIN
					OrganizationCoach OC ON P.OrganizationId = OC.OrganizationId
					LEFT  JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
						JOIN
					OrganizationUserRoles OUR ON OUR.OrganizationId = OC.OrganizationId AND OUR.UserId = OC.UserId
						JOIN
					UserRole UR ON UR.UserRoleId = OUR.UserRoleId
					WHERE 
						P.PBActivityId = @PBActivityId
						AND P.SecurityType = 'OR'
						AND OC.UserId = @RequestingUserId
						AND VTU.OrgUserStatusId IS NULL 
						AND P.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND OUR.DeletedDate IS NULL
						AND UR.DeletedDate IS NULL
		--IF USER IS SYSTEM ADMIN OR ADMIN OF ORGANIZATION, THEN GIVE ALL PERMISSION
		IF EXISTS( SELECT 1 FROM #Tmp_ActivityDetail WHERE CategoryType = 'ORGANIZATION' and ShortRoleName IN ('OA', 'RC'))
		BEGIN
			Set @ReadPermission = 1
			--IF (@IsPublished = 0)
			--BEGIN
				Set @WritePermission = 1
				--Set @DeletePermission = 1
			--END
			--ELSE IF (@IsPublished = 1)
			--BEGIN
				--IF (@IsActivityUsed = 0)
					Set @DeletePermission = 1
			--END
			RETURN
		END
		--IF USER IS REGULAR COACH OF ORGANIZATION, THEN GIVE READ PERMISSION
		ELSE IF EXISTS( SELECT 1 FROM #Tmp_ActivityDetail WHERE CategoryType IN ('ORGANIZATION','SEASON'))
		BEGIN
			Set @ReadPermission = 1
			RETURN
		END
	END
END