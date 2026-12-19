
/*THIS FUNCTION IS USED TO CHECK IF USER IS Organization Executive  OF GIVEN ORGANIZATION
@Created By: Manoj Kumar Shrestha
Created Date: 24-OCT-2016
Test: 
	SELECT [dbo].[Fn.IsOrgExecutive] (550,28) AS IsAdmin
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.IsOrgExecutive]
(
	@UserId		INT
	,@OrganizationId	INT
) RETURNS BIT
AS
BEGIN
	DECLARE @IsExecutive BIT
	-- IF USER IS ORGANIZATION ADMIN
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
				WHERE OrganizationId = ISNULL(@OrganizationId,0)
				AND UserId = @UserId
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OE')
									AND DeletedDate IS NULL)
				AND DeletedDate IS NULL)
	BEGIN
		SET @IsExecutive = 1
	END;
	ELSE
		SET @IsExecutive = 0
		
	RETURN(@IsExecutive)
END;