

/*THIS PROCEDURE IS USED TO GET User wise Roles list for the organization
@Created By: Manoj Kumar Shrestha
Created Date: 22-Mar-2015
Test: 
	
	SELECT [dbo].[Fn.AdminUserRole.check] 
	(3,29, 'CHECK')
		@UserId = 3
		,@OrganizationId = 29
		,@ReturnType = 'CHECK'

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.AdminUserRole.check]
(
	@UserId		INT
	,@OrganizationId	INT
	,@ReturnType VARCHAR(20) = 'CHECK'  		-- 'CHECK' IsAdmin, 'ID' UseroleId, 'NAME'  RoleName, 'DISPLAY' DisplayName
) RETURNS VARCHAR(100)
AS
BEGIN
	
	DECLARE @IsAdmin CHAR(1)= 0, @UserRoleId VARCHAR(10) = 0, @RoleName VARCHAR(50) = '', @RoleDisplayName VARCHAR(100)= '';
	
	DECLARE @ReturnValue VARCHAR(100);
	
	
	WHILE ISNULL(@OrganizationId,0) > 0
	BEGIN
		
		-- IF USER IS ADMIN COACH OF GIVEN ORGANIZATION
		IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON OUR.OrganizationId = OC.OrganizationId
						AND OUR.UserId = OC.UserId
					INNER  JOIN
						VWOrgUserLatestStatus VUL
						ON OC.OrganizationId = VUL.OrganizationId
						AND OC.UserId = VUL.UserId
					INNER JOIN 
						ContractStatus CS 
						ON VUL.UserStatusId = CS.StatusId 
						AND CS.DeletedDate IS NULL
					WHERE OUR.OrganizationId = ISNULL(@OrganizationId,0)
					AND OUR.UserId = @UserId
					AND CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND OC.DeletedDate IS NULL
					AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
										WHERE CategoryType = 'ORGANIZATION'
										AND ShortName IN ('OA')
										AND DeletedDate IS NULL)
					AND OUR.DeletedDate IS NULL)
		BEGIN
			SET @IsAdmin = 1;
			SELECT @UserRoleId = CAST(OUR.UserRoleId AS VARCHAR(10)), @RoleName = UR.RoleName, @RoleDisplayName = UR.Displayname
			FROM 
				[dbo].[OrganizationUserRoles] AS OUR WITH(NOLOCK)
			INNER JOIN 
				[dbo].[UserRole] AS UR WITH(NOLOCK)
				ON OUR.UserRoleId = UR.UserRoleId
			WHERE
				OUR.OrganizationId = @OrganizationId
				AND OUR.UserId = @UserId;
				
			BREAK;
		END;
		ELSE
		BEGIN
			
			-- check for parent orgaization and repeat the loop
			SET @OrganizationId = (SELECT ParentId
			FROM
				[dbo].[OrganizationInfo] WITH (NOLOCK)
			WHERE
				OrganizationId = @OrganizationId);
				
			CONTINUE;
		END;		
	END;
	
	IF @ReturnType = 'CHECK'
		SET @ReturnValue = @IsAdmin
	ELSE IF @ReturnType = 'ID'
		SET @ReturnValue = @UserRoleId
	ELSE IF @ReturnType = 'NAME'
		SET @ReturnValue = @RoleName
	ELSE IF @ReturnType = 'DISPLAY'
		SET @ReturnValue = @RoleDisplayName
		
		
	RETURN (@ReturnValue);
	
END;