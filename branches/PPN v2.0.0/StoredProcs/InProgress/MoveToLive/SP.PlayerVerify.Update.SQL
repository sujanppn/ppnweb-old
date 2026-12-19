/* Insert user into Organization Player 
Created by:      Manoj Kumar Shrestha
Created Date:    24-APR-2019
Desc:            To Get Data From UnverifiedPlayer, UserInfo
Test: 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[SP.PlayerVerify.Update]
	@UserName = 496
	,@RequestingUserId = 625
	,@MsgType	= @MsgType	 OUTPUT
	,@MsgText	= @MsgText	 OUTPUT

SELECT  @MsgType AS MsgType,@MsgText AS MsgText
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[SP.PlayerVerify.Update]
(
	@UserName VARCHAR(300)
	,@RequestingUserId INT = 0
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @UserId INT, @OrganizationId INT, @SeasonId INT 
		, @SportsId INT, @StatusId INT, @MemberTypeId INT, @PlayerId INT;
	DECLARE @PlayerIdOutput TABLE (ID INT)
	
	-- UserInfo must be filled out before to be a organization player
	IF EXISTS (SELECT 1 FROM UserInfo UI
					INNER JOIN
						EditionCategory EC
						ON EC.EditionCategoryId = UI.EditionCategoryId
					WHERE 
						UI.UserName = @UserName
						AND EC.ShortName = 'PL'
						AND UI.DeletedDate IS NULL)
	BEGIN
		-- GET THE UserId from UserInfo table
		BEGIN TRY
			SELECT @UserId = UserId FROM UserInfo 
			WHERE 
				UserName = @UserName
				AND DeletedDate IS NULL;
		END TRY
		BEGIN CATCH
			-- if multiple same userName found 
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Record mismatch in userinfo table.'
			RETURN;
		END CATCH
		
		-- CHECK USER EXISTS ARE UNVERIFIED PALYER OR NOT
		IF EXISTS (SELECT 1 FROM UnverifiedPlayer
					WHERE UserName = @UserName
					AND IsVerified = 0)
		BEGIN
			SELECT @OrganizationId = OrganizationId, @SeasonId = SeasonId 
			FROM	
				UnverifiedPlayer
			WHERE UserName = @UserName
				AND IsVerified = 0;
		END;
		ELSE
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'User not found in unverified player list.'
			RETURN;
		END;
		
				
		--=== IF USER IS ALREADY  JOINED TO THE GIVEN ORGANIZATION THEN THROW ERROR MESSAGE
		IF EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
					WHERE UserId = @UserId
					AND OrganizationId = @OrganizationId
					AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='User already joined to the organization'
			RETURN;
		END;
		
		--=======*****
		SELECT @StatusId = StatusId FROM ContractStatus 
		WHERE 
			Usefor = 'contract' 
			AND StatusName = 'Active' 
			AND DeletedDate IS NULL;
			
		SELECT @SportsId = DefaultSportsId FROM [dbo].[OrganizationInfo] WITH (NOLOCK)
			WHERE OrganizationId = @OrganizationId;
			
		--====
		SELECT @MemberTypeId = MemberTypeId FROM MemberType 
		WHERE
			ShortName = 'PL' 
			AND DeletedDate IS NULL;
		---**************
		
		-- add to orgplayer table
		INSERT INTO [dbo].[OrgPlayer]
		(
			[UserId]
			,[OrganizationId]
			,[SportsId]
			,[ContractStatusId]
			,[MemberStatusId]
			,[JoinDate]
			,[JoinStatus]
			,[LastStatus]
			,[ReleaseDate]
			,[ReferredBy]
			,[LastRosterDate]
			,[MemberTypeId]
			,[IsActive]
			,[CreatedBy]
			,[CreatedDate]
		)
		OUTPUT inserted.PlayerId INTO @PlayerIdOUTPUT
		VALUES
		(
			@UserId
			,@OrganizationId
			,@SportsId
			,@StatusId
			,NULL
			,@CurDate
			,'M'
			,'M'
			,NULL
			,NULL
			,NULL
			,@MemberTypeId
			,1
			,@RequestingUserId
			,@CurDate
		)
			
		-- userStatus Active to all new player
		INSERT INTO  [dbo].[OrgUserStatus]
		(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
		VALUES
		(@OrganizationId, @UserId, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE LookUpName = 'activeUserstatus')
		,@CurDate, @RequestingUserId, @CurDate)
		
		IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
					WHERE UserId = @UserId
					AND SportsId = @SportsId
					AND DeletedDate IS NULL)
		BEGIN
			INSERT INTO [dbo].[PlayerDraft]
			(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
			VALUES
			(@UserId, @SportsId, 1, NULL,  @CurDate)
		END;
		
		SET @PlayerId = (SELECT Id FROM @PlayerIdOUTPUT);
		
		-- Player into seasonPlayer
		INSERT INTO [dbo].[SeasonPlayer]
		(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
		VALUES
		(@SeasonId, @PlayerId, @RequestingUserId, @CurDate,1);
		
		--update user as verificaton is complete
		UPDATE UnverifiedPlayer
		SET  IsVerified = 1 
		WHERE UserName = @UserName
			AND IsVerified = 0;
		
		SET @MsgType = 'OK'
		SET @MsgText = 'User is successfully added as organization player.'
	
	END;
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'User can''t be proceed for organization player.'
	END;
	
END;
	
	