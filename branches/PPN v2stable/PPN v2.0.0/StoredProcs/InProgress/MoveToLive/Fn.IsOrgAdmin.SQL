

/*THIS FUNCTION IS USED TO CHECK IF USER IS ADMIN OF GIVEN ORGANIZATION
@Created By: Manoj Kumar Shrestha
Created Date: 19-OCT-2016
Test: 
	SELECT [dbo].[Fn.IsOrgAdmin] (550,28) AS IsAdmin
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.IsOrgAdmin]
(
	@UserId		INT
	,@OrganizationId	INT
) RETURNS BIT
AS
BEGIN
	DECLARE @IsAdmin BIT
	-- IF USER IS ORGANIZATION ADMIN
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
				WHERE OrganizationId = ISNULL(@OrganizationId,0)
				AND UserId = @UserId
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OA')
									AND DeletedDate IS NULL)
				AND DeletedDate IS NULL)
	BEGIN
		SET @IsAdmin = 1
	END;
	ELSE
		SET @IsAdmin = 0
		
	RETURN(@IsAdmin)
END;