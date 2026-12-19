
/* 
Created by:      Abin
Created Date:    29-Nov-2017
Desc:            To Get org admins & group detail from OrgGroupId
Test: 

EXEC [dbo].[sp.OrgGroupEmailNotifModel.Get] @OrgGroupId = 34, @UserIdString = '418', @Code = 'GRP001'

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgGroupEmailNotifModel.Get]
(
	@OrgGroupId INT,
	@UserIdString VARCHAR(MAX) = '',
	@Code VARCHAR(20) = ''
) 
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @OrgId INT;
	
	SELECT @OrgId = OrganizationId FROM OrgGroup
	WHERE
		OrgGroupId = @OrgGroupId
	
	-- Org Admins
	EXEC [dbo].[sp.OrgAdminList.GetByCode] @OrganizationId = @OrgId, @NotificationCode = @Code, @IncludeExecutive = 0

	--Group details
	SELECT 
		OG.Name AS GroupName,
		OG.OrganizationId AS OrganizationId,
		OI.OrganizationName AS OrganizationName
	FROM 
		OrgGroup OG
	INNER JOIN OrganizationInfo OI 
		ON OI.OrganizationId = OG.OrganizationId
	WHERE 
		OG.OrgGroupId = @OrgGroupId


	-- User details
	SELECT
		UserId AS UserId, 
		FirstName + ' ' + LastName AS FullName,
		UI.UserEmail AS UserEmail
	FROM 
		UserInfo UI
	WHERE 
		UserId IN (SELECT items AS UserId FROM [dbo].[SplitBy](@UserIdString, ','))


END


