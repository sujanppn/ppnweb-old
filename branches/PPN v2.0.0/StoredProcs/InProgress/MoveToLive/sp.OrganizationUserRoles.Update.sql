
/*
Created by:      Prashant
Created Date:    3/6/2015
Desc:            Update Data to [dbo].[OrganizationUserRoles] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrganizationUserRoles.Update]
@ActionType  = 'ADD'
,@OrganizationRoleId = 0
,@OrganizationId = 2096
,@UserId = 2136
,@RoleName = 'Org_Admin'
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrganizationUserRoles.Update]
(
	@ActionType VARCHAR(10)
	,@OrganizationRoleId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@RoleName VARCHAR(60) = ''
	,@DeletedDate DATETIME = NULL
	,@DeletedBy INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SET @ReturnPrimaryID = ''
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WHERE [OrganizationRoleId] = @OrganizationRoleId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END

	DECLARE @UserRoleId INT = 0
	DECLARE @PreviousUserRoleName VARCHAR(60) = ''
	DECLARE @PrevOrganizationId  INT = 0

	SELECT @UserRoleId = UserRoleId FROM [dbo].[UserRole] WHERE [RoleName] = @RoleName

	IF (@OrganizationRoleId <> 0) AND (@ActionType <> 'ADD')
	BEGIN
		SELECT 
			@PreviousUserRoleName= UR.RoleName
			,@OrganizationId = OUR.OrganizationId
		FROM 
		[dbo].[UserRole] UR WITH (NOLOCK) 
		INNER JOIN [dbo].[OrganizationUserRoles] OUR WITH(NOLOCK) ON OUR.UserRoleId = UR.UserRoleId
		 WHERE [OrganizationRoleId] = @OrganizationRoleId

		 SET @PreviousUserRoleName = ISNULL(@PreviousUserRoleName,'')
		 SET @OrganizationId = ISNULL(@OrganizationId,0)
	END

	IF (ISNULL(@UserRoleId,0) = 0)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Role does not exist.'
		RETURN;
	END


	IF ( NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationInfo] WHERE [OrganizationId] = @OrganizationId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Organization does not exist.'
		RETURN;
	END

	-- Add VAlidation: There must be one admin role for a given organization. 

	IF (@ActionType <> 'ADD' AND @PreviousUserRoleName = 'Org_Admin')
	BEGIN
		DECLARE @TotalUserWithAdminRoles INT
		
		-- donot allow to change the role of organization owner from admin to any other
		IF EXISTS (SELECT 1 FROM OrganizationInfo 
					WHERE 
						OrganizationId = @OrganizationId
						AND UserId = @UserId
						AND DeletedDate IS NULL)
			AND @RoleName <> 'Org_Admin'
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Coach is owner of the organization. Please change the owner first.'
			RETURN;
		END;
		
		SELECT 
			@TotalUserWithAdminRoles = COUNT([OrganizationRoleId]) 
			FROM 
				[dbo].[OrganizationUserRoles]  OUR WiTH(NOLOCK)
			INNER JOIN 
				[dbo].[UserRole] UR WITH(NOLOCK) ON UR.UserRoleId = OUR.UserRoleId
			WHERE 
			UR.RoleName = 'Org_Admin'
			AND OrganizationId = @OrganizationId

			IF (@ActionType = 'UPDATE' AND (@TotalUserWithAdminRoles = 1) AND @RoleName <> 'Org_Admin')
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='There must be atleast one user with admin role for a given organization.'
				RETURN;
			END

			IF (@TotalUserWithAdminRoles = 1 AND @ActionType = 'DELETE')
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='There must be atleast one user with admin role for a given organization.'
				RETURN;
			END
	END


	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			
			BEGIN TRY
				IF NOT EXISTS(SELECT 1 FROM [dbo].[OrganizationUserRoles] WHERE OrganizationId = @OrganizationId AND UserId  = @UserId AND DeletedDate IS NULL)
				BEGIN
					
					INSERT INTO [dbo].[OrganizationUserRoles]
					(
						[OrganizationId]
						,[UserId]
						,[UserRoleId]
					)
					VALUES
					(
						@OrganizationId
						,@UserId
						,@UserRoleId
					)
				END
				ELSE
				BEGIN
					UPDATE [dbo].[OrganizationUserRoles]
					SET
						[UserRoleId] = CASE WHEN ISNULL(@UserRoleId,0) = 0 THEN [UserRoleId] ELSE @UserRoleId END				
					WHERE OrganizationId = @OrganizationId
					AND UserId = @UserId
					AND DeletedDate IS NULL
				END;		

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in inserting OrganizationUserRoles.'
			END CATCH
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			BEGIN TRY
				UPDATE [dbo].[OrganizationUserRoles]
				SET
					[UserRoleId] = CASE WHEN ISNULL(@UserRoleId,0) = 0 THEN [UserRoleId] ELSE @UserRoleId END					
				WHERE OrganizationRoleId = @OrganizationRoleId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrganizationRoleId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating OrganizationUserRoles.'
			END CATCH
		END
	END
	ELSE
	BEGIN
		UPDATE [dbo].[OrganizationUserRoles]
		SET 
			[DeletedDate] = @DeletedDate
		WHERE OrganizationRoleId = @OrganizationRoleId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrganizationRoleId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END






