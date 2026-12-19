/*
Created by: Manoj Kumar Shrestha
Created on: 30-Jul-2018
DESC: get the Parent Organization Of given Organization
Check requesting User is ADMIN of Given Organization OR NOT
ONLY List Parent Organization On which Requesting User is ADMIN
TEST: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.Organization.GetParentOrgs]
	@OrganizationId	= 44
	,@RequestingUserId = 550
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT  @MsgType AS MsgType,@MsgText AS MsgText


DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.Organization.GetParentOrgs]
	@OrganizationId	= 44
	,@RequestingUserId = 3
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT	

SELECT  @MsgType AS MsgType,@MsgText AS MsgText

*/

ALTER PROCEDURE [dbo].[sp.Organization.GetParentOrgs]
(
	@OrganizationId	INT
	,@RequestingUSerId INT = NULL
	,@MsgType		VARCHAR(10) =	NULL OUTPUT
	,@MsgText		VARCHAR(200) =	NULL OUTPUT
)
AS 
BEGIN
	SET NOCOUNT ON;
	
	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'

	IF ([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
		OR ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 
	BEGIN 
		;WITH Hierarchy(ParentId,  ChildId)
		AS
		(
			SELECT ParentId, OrganizationId
				FROM OrganizationInfo AS Child
				WHERE
					OrganizationId = @OrganizationId
			UNION ALL
			SELECT Parent.ParentId,Parent.OrganizationId
				FROM OrganizationInfo AS Parent
				INNER JOIN Hierarchy AS NextGeneration ON NextGeneration.ParentId = Parent.OrganizationId 
		)
		SELECT H.ParentId AS OrganizationId, OI.OrganizationName AS OrganizationName 
			FROM Hierarchy H
			INNER JOIN
				OrganizationInfo OI
				ON H.ParentId = OI.OrganizationId
			Where H.ParentId <> @OrganizationId
			AND (([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,H.ParentId,'NAME')) = 'Org_Admin' 
				OR ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 )
			OPTION(MAXRECURSION 100);
			
		SET @MsgType = 'OK';
		SET @MsgText = 'OK';
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Requesting user is not an ''ADMIN'' of the given organization.';
	END;
		
		
END;
