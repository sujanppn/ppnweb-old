
/*
Created by: Manoj Kumar Shrestha
Created on: 30-Jul-2018
DESC: Get all Oganization List in which requesting user has admin permission
TEST: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.Organization.GetAllWithAdminPermission]
	@OrganizationId	= 44
	,@RequestingUserId = 550
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT  @MsgType AS MsgType,@MsgText AS MsgText


DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.Organization.GetAllWithAdminPermission]
	@OrganizationId	= 44
	,@RequestingUserId = 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT  @MsgType AS MsgType,@MsgText AS MsgText

*/

ALTER PROCEDURE [dbo].[sp.Organization.GetAllWithAdminPermission]
(
	@OrganizationId	INT
	,@RequestingUSerId INT = NULL
	,@SameSportsOnly	BIT = 0
	,@MsgType		VARCHAR(10) =	NULL OUTPUT
	,@MsgText		VARCHAR(200) =	NULL OUTPUT
)
AS 
BEGIN
	SET NOCOUNT ON;
	DECLARE @DefaultSportsId INT;
	
	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'

	IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
		OR ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 
	BEGIN 
		IF @SameSportsOnly = 1
		BEGIN
			SELECT @DefaultSportsId = DefaultSportsId 
			FROM 
				OrganizationInfo OI
			WHERE
				OI.OrganizationId = @OrganizationId;
				
			SELECT OI.OrganizationId, OI.OrganizationName
			FROM
				OrganizationInfo OI
			WHERE
				OI.OrganizationId <> @OrganizationId
				AND OI.DefaultSportsId = @DefaultSportsId
				AND (([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,OI.OrganizationId,'NAME')) = 'Org_Admin'
					OR ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 )	
			
		END;
		ELSE
		BEGIN	
			SELECT OI.OrganizationId, OI.OrganizationName
			FROM
				OrganizationInfo OI
			WHERE
				OI.OrganizationId <> @OrganizationId
				AND (([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,OI.OrganizationId,'NAME')) = 'Org_Admin'
					OR ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 );	
		END;
			
		SET @MsgType = 'OK';
		SET @MsgText = 'OK';
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Requesting user is not an ''ADMIN'' of the given organization.';
	END;
		
		
END;
