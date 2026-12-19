/*
Created by:      Prashant
Created Date:    4/23/2015
Desc:            Get User By roles 
Test: 

EXEC [dbo].[sp.RolesByUser.Get]
@RequestingUserId = 4348
--,@OrganizationId= 1060
,@SeasonTeamId = 10
,@SeasonId = 6071
,@Organizationid = 3143
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.RolesByUser.Get]
(
	@RequestingUserId INT
	,@SeasonTeamId INT = NULL
	,@SeasonId INT = NULL
	,@OrganizationId INT = NULL
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	--Populate User roles from OraganizationUserRoles
	CREATE TABLE #REQUEST_ROLES(Season_Org_Id INT,RoleId INT, RoleName VARCHAR(60), CategoryType VARCHAR(25))

	INSERT INTO #REQUEST_ROLES(Season_Org_Id,RoleId, RoleName, CategoryType)
		SELECT
			OUR.[OrganizationId] AS Season_Org_Id 
			,OUR.[UserRoleId] AS RoleId
			,UR.[RoleName] AS RoleName
			,UR.[CategoryType]
		FROM 
			[dbo].[OrganizationUserRoles] OUR WITH(NOLOCK)
		INNER JOIN 
			[dbo].[UserRole] UR ON UR.UserRoleId = OUR.UserRoleId
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH(NOLOCK) ON OI.OrganizationId = OUR.OrganizationId
		INNER JOIN 
			[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.OrganizationId = OI.OrganizationId
		/*INNER JOIN 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) ON OST.SeasonId = OS.SeasonId*/
		WHERE 
			OUR.DeletedDate IS NULL
			AND UR.DeletedDate IS NULL
			AND OS.DeletedDate Is NULL
		--	AND OST.DeletedDate IS NULL
			AND OUR.UserId = @RequestingUserId
			AND (OI.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
			AND (OS.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0)
			--AND (OST.SeasonTeamId = @SeasonTeamId OR ISNULL(@SeasonTeamId,0) = 0)
		GROUP BY OUR.[OrganizationId],OUR.UserRoleId, UR.RoleName, UR.CategoryType
		
	--Populate User roles from [dbo].[SeasonTeamUserRoles] 
	INSERT INTO #REQUEST_ROLES(Season_Org_Id,RoleId, RoleName, CategoryType)
		SELECT
			STUR.SeasonTeamId AS Season_Org_Id 
			,STUR.[UserRoleId] AS RoleId
			,UR.[RoleName] AS RoleName
			,UR.[CategoryType]
		FROM 
			[dbo].[SeasonTeamUserRoles] STUR WITH(NOLOCK)
		INNER JOIN 
			[dbo].[UserRole] UR ON UR.UserRoleId = STUR.UserRoleId
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) ON OST.SeasonTeamId = STUR.seasonTeamId
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH(NOLOCK) ON OI.OrganizationId = OST.OrganizationId
		INNER JOIN 
			[dbo].[OrgSeason] OS WITH(NOLOCK) ON OS.SeasonId = OST.SeasonId
		
		WHERE 
			STUR.DeletedDate IS NULL
			AND UR.DeletedDate IS NULL
			AND OS.DeletedDate Is NULL
			AND OST.DeletedDate IS NULL
			AND STUR.UserId = @RequestingUserId
			AND (OI.OrganizationId = @OrganizationId OR ISNULL(@OrganizationId,0) = 0)
			AND (OS.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0)
			AND (OST.SeasonTeamId = @SeasonTeamId OR ISNULL(@SeasonTeamId,0) = 0)
		GROUP BY STUR.SeasonTeamId ,STUR.UserRoleId, UR.RoleName, UR.CategoryType
	SELECT * FROM #REQUEST_ROLES

END



