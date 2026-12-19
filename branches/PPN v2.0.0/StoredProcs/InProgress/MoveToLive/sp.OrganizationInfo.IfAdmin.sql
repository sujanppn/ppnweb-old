
/*
Created by: Vivek Shrestha
Created on: 3/8/2016
DESC: CHECK IF THE USER IS ORG ADMIN OR NOT
TEST: 

DECLARE @IsAdmin BIT
EXEC [dbo].[sp.OrganizationInfo.IfAdmin]
@OrganizationId	= 2
,@RequestingUserId	= 3
,@IsAdmin = @IsAdmin OUTPUT

SELECT @IsAdmin as IsAdmin

*/

ALTER PROCEDURE [dbo].[sp.OrganizationInfo.IfAdmin]
(
	@OrganizationId		INT
	,@RequestingUserId	INT
	,@IsAdmin			BIT = NULL OUTPUT
)
AS 
BEGIN
	IF EXISTS(SELECT 1 FROM VWUserRolesOrganizationWise Where OrganizationId = @OrganizationId AND UserId = @RequestingUserId AND CategoryType = 'ORGANIZATION' AND ShortName IN ('OA','OE'))
	BEGIN
		SET @IsAdmin = CAST (1 AS BIT)
	END
	ELSE
	BEGIN
		CREATE TABLE #Tmp_ParentOrganizations
		(
			OrganizationId INT
		)

		Insert Into #Tmp_ParentOrganizations
		Exec [sp.OrganizationInfo.GetParentOrgs] @OrganizationId = @OrganizationId

		/*IF EXISTS(SELECT 1 FROM VWUserRolesOrganizationWise VW 
						JOIN 
							#Tmp_ParentOrganizations T ON VW.OrganizationId = T.OrganizationId  
						Where UserId = @RequestingUserId 
							AND CategoryType = 'ORGANIZATION' 
							AND ShortName IN ('OA','OE')
					)*/
		IF EXISTS(SELECT 1 FROM
					#Tmp_ParentOrganizations T
					WHERE 
						([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,T.OrganizationId)) = 1 OR 
						([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,T.OrganizationId,'NAME')) = 'Org_Admin' )
		BEGIN
			SET @IsAdmin = CAST (1 AS BIT)
		END
		ELSE
		BEGIN
			SET @IsAdmin = CAST (0 AS BIT)
		END
		DROP TABLE #Tmp_ParentOrganizations
	END
END