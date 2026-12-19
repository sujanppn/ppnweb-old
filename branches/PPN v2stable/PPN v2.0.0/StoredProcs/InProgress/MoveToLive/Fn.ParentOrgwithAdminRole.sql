
/*THIS FUNCTION IS USED TO get main Parent Organizations with user admin role
@Created By: Manoj Kumar Shrestha
Created Date: 20-OCT-2016
Test: 
	SELECT * FROM [dbo].[Fn.ParentOrgwithAdminRole] (550) AS OrganizationId
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.ParentOrgwithAdminRole]
(
	@UserId	INT
) RETURNS @ParentTable TABLE (OrgId INT)
AS
BEGIN
	
	DECLARE @TmpTable TABLE (orgId INT);
	DECLARE @ChildTable TABLE (OrgId INT);
	DECLARE @OrgId INT;
	
	INSERT INTO @TmpTable (OrgId)
	SELECT DISTINCT OI.OrganizationId
	FROM [dbo].[OrganizationUserRoles] AS OUR WITH(NOLOCK)
	INNER JOIN 
		[dbo].[UserRole] AS UR WITH(NOLOCK)
		ON OUR.UserRoleId = UR.UserRoleId
	INNER JOIN 
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OUR.OrganizationId = OI.OrganizationId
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
	WHERE OUR.UserId = @UserId 
		AND CS.LookupName = 'activeUserstatus'
		--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
		AND UR.RoleName = 'Org_Admin'
		AND OI.DeletedDate IS NULL
		AND OUR.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL;
	
	DECLARE CurOrg CURSOR FOR
	SELECT OrgId FROM @TmpTable
	
	OPEN CurOrg
	
	FETCH NEXT FROM CurOrg
	INTO @OrgId
	
	WHILE @@FETCH_STATUS = 0
	BEGIN
		INSERT INTO @ChildTable
		SELECT * FROM [dbo].[Fn.GetChildOrg] (@OrgId)
		
		FETCH NEXT FROM CurOrg
		INTO @OrgId
	END;
	
	CLOSE CurOrg;
	DEALLOCATE CurOrg;
	
	
	INSERT INTO @ParentTable
	SELECT OrgId FROM @TmpTable
	EXCEPT
	SELECT OrgId FROM @ChildTable;
	
	RETURN;
END;
		