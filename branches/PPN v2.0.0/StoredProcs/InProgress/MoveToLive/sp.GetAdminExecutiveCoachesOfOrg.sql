
/*
-- Author:		Amrit Nepal
-- Create date: August 16, 2019
-- Description:	Get the list of Admin and Executive Coaches of an organization of particular player

Test:
	EXEC [dbo].[sp.GetAdminExecutiveCoachesOfOrg]
		@OrganizationId = 10
		,@RequestingUserId = 1336
		
*/

ALTER PROCEDURE  [dbo].[sp.GetAdminExecutiveCoachesOfOrg]
(
	@OrganizationId INT = 0
	,@RequestingUserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	
	SET NOCOUNT ON;
	
	SELECT OC.CoachId, OUR.UserId, CONCAT(UI.FirstName,' ', UI.LastName) AS CoachFullName, CAST(ISNULL(PC.CoachIsChecked,1) AS  BIT) AS IsCoachChecked FROM OrganizationUserRoles OUR WITH (NOLOCK)
				INNER JOIN UserInfo UI
				ON OUR.UserId = UI.UserId
				INNER JOIN OrganizationCoach OC
				ON (OC.OrganizationId = OUR.OrganizationId AND OC.UserId = OUR.UserId)
				LEFT JOIN PermissionCheckPlayerProfileEdit PC
				ON (PC.CoachUserId = OC.UserId AND PC.PlayerUserId = @RequestingUserId)
				WHERE OUR.OrganizationId = ISNULL(@OrganizationId,0)
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OE', 'RC','OA')
									AND DeletedDate IS NULL)
				AND OUR.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND UI.UserId <> (SELECT UserId from OrganizationInfo where OrganizationId=@OrganizationId)
				ORDER BY 3
END
