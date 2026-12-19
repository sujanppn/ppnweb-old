/*
Created by:      Manoj Kumar Shrestha
Created Date:    07-Dec-2016
Desc:            Update Data to [dbo].[OrganizationUserRoles] and change the owner of organization
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.OrgOwner.Change]
@OrganizationId = 2096
,@AssignedOwnerUserId = 2136
,@RequestingUserId = 0
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgOwner.Change]
(
	@OrganizationId INT = 0
	,@AssignedOwnerUserId INT = 0
	,@RequestingUserId	INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- Assigned owner should be organization coach
	IF NOT EXISTS (SELECT 1 FROM OrganizationCoach
					WHERE
						OrganizationId = @OrganizationId
						AND UserId = @AssignedOwnerUserId
						AND DeletedDate IS NULL)
		OR  NOT EXISTS (SELECT 1 FROM VWOrgUserLatestStatus VUL
						INNER JOIN	
							ContractStatus CS
							ON VUL.UserStatusId = CS.StatusId
						WHERE
							VUL.OrganizationId = @OrganizationId
						AND VUL.UserId = @AssignedOwnerUserId
						AND CS.UseFor ='userstatus' 
						AND CS.LookupName <> 'releasedUserstatus')
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Terminated coach cannot be made owner'
		RETURN;	
	END;
	-- check requesting user is owner of organization or not
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
				WHERE
					OrganizationId = @OrganizationId
					AND UserId = @RequestingUserId
					AND DeletedDate IS NULL)
	BEGIN
		
		
		--IF Assigned user have already role update only
		IF EXISTS(SELECT 1 FROM [dbo].[OrganizationUserRoles]
					WHERE OrganizationId = @OrganizationId
						AND UserId = @AssignedOwnerUserId
						AND DeletedDate IS NULL)
		BEGIN
			EXEC [dbo].[sp.OrganizationUserRoles.Update]
				@ActionType = 'UPDATE',
				@OrganizationRoleId = 0,
				@OrganizationId = @OrganizationId,
				@UserId = @AssignedOwnerUserId,
				@RoleName = 'Org_Admin',
				@ReturnPrimaryID = '',
				@MsgType = @MsgType,
				@MsgText = @MsgText
		END;
		ELSE
		BEGIN			
			EXEC [dbo].[sp.OrganizationUserRoles.Update]
				@ActionType = 'ADD',
				@OrganizationRoleId = 0,
				@OrganizationId = @OrganizationId,
				@UserId = @AssignedOwnerUserId,
				@RoleName = 'Org_Admin',
				@ReturnPrimaryID = '',
				@MsgType = @MsgType,
				@MsgText = @MsgText
		END;
		
		IF @MsgType = 'ERROR'
		BEGIN
			RETURN;
		END;

		UPDATE
			[dbo].[OrganizationInfo]
		SET
			UserId = @AssignedOwnerUserId
		WHERE
			OrganizationId = @OrganizationId;
		
		SET @MsgType='OK'
		SET @MsgText='Organization owner changed.'
	END;
	ELSE
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Permission denied'
	END;
	
	
	

END






