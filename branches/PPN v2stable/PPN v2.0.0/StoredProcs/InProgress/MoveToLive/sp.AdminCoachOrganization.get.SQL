
/* This procedure is used to get associated Organization of given Admin user
Created by:     Manoj Kumar Shrestha
Created Date:   31-Jan-2017
Desc:           To Get Data From [dbo].[OrganizationInfo]
Test: 
EXEC [dbo].[sp.AdminCoachOrganization.get]
	@OrganizationId	 = 2
	,@RequestingUserId  = 323
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER Procedure [dbo].[sp.AdminCoachOrganization.get]
(
	@OrganizationId	INT = 0
	,@RequestingUserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	SELECT OI.OrganizationId AS Id, OI.OrganizationName AS [Value]
	FROM
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
		ON OI.OrganizationId = OUR.OrganizationId
	INNER JOIN
		[dbo].[UserRole] UR WITH (NOLOCK)
		ON UR.UserRoleId = OUR.UserRoleId
	WHERE
		OUR.UserId = @RequestingUserId
		AND OI.OrganizationId <> @OrganizationId
		AND UR.CategoryType = 'ORGANIZATION'
		AND UR.ShortName IN ('OA','RC')
		AND OI.DeletedDate IS NULL
		AND OUR.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL
	ORDER BY OI.OrganizationName
		
	
END;