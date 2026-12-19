
/* join user to organization group member
Created by:      Manoj Kumar Shrestha
Created Date:   25-May-2017
Desc:            Update Data to [dbo].[OrgPlayer], OrgGroupMember 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.GroupMember.Join]
	@GroupGUID  = ''
	,@OrgGroupId  = 1144
	,@SeasonId = 0
	,@RequestingUserId  = 1336
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GroupMember.Join]
(
	@GroupGUID VARCHAR(50) = ''
	,@OrgGroupId INT = 0
	,@SeasonId	INT = 0
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId INT,  @CurDate DATETIME = GETUTCDATE(), @SportsId INT
	,@PlayerId INT, @CoachId INT, @EditionCategoryName VARCHAR(2);
	DECLARE @PlayerOutput TABLE (Id INT);
	DECLARE @CoachOutput TABLE (Id INT);
	--DECLARE @TeamRosterOutput TABLE (Id INT);
	
	IF ISNULL(@GroupGUID,'') = '' AND ISNULL(@OrgGroupId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please choose the Group'
		RETURN;
	END;
	
	IF ISNULL(@RequestingUserId,0) = 0 
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please choose the User'
		RETURN;
	END;
	
	IF ISNULL(@OrgGroupId,0) = 0
	BEGIN
		SELECT @OrgGroupId = OrgGroupId 
		FROM
			OrgGroup WITH (NOLOCK)
		WHERE
			GroupGUID = @GroupGUID;
	END;
	
	-- GET THE OrganizationId, SportsId 
	SELECT @OrganizationId = OG.OrganizationId, @SportsId = OI.DefaultSportsId
	FROM
		OrgGroup OG WITH (NOLOCK)
	INNER JOIN
		OrganizationInfo OI WITH (NOLOCK)
		ON OI.OrganizationId = OG.OrganizationId
	WHERE 
		OrgGroupId = @OrgGroupId;
		
	-- check if user is already group member of organization
	IF EXISTS (SELECT 1 FROM
					dbo.OrgGroupMember OGM
				WHERE
					OGM.OrgGroupId = @OrgGroupId
					AND OGM.UserId = @RequestingUserId
					AND OGM.DeletedDate IS NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='User has already joined the group';
		RETURN;		
	END;
	
	-- check the User EditionCategory
	SELECT @EditionCategoryName = EC.ShortName 
	FROM 
		[dbo].[UserInfo] UI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE
		UI.UserId = @RequestingUserId
		AND UI.DeletedDate IS NULL;
	
	-- IF USER IS PLAYER
	IF @EditionCategoryName = 'PL'
	BEGIN
	
		BEGIN TRANSACTION TeamPlayer
		--=== IF USER IS NOT JOINED TO THE GIVEN ORGANIZATION 
		IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
					WHERE UserId = @RequestingUserId
					AND OrganizationId = @OrganizationId
					AND DeletedDate IS NULL)
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[OrgPlayer]
				(
					[UserId]
					,[OrganizationId]
					,[SportsId]
					,[JoinDate]
					,[JoinStatus]
					,[LastStatus]
					,[MemberTypeId]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				OUTPUT inserted.PlayerId INTO @PlayerOutput
				VALUES
				(
					@RequestingUserId
					,@OrganizationId
					,@SportsId
					,@CurDate
					,'M'
					,'M'
					,(SELECT MemberTypeId FROM MemberType WHERE ShortName = 'PL')
					,1
					,@RequestingUserId
					,@CurDate
				);
					
				SELECT @PlayerId = Id FROM @PlayerOutput;
					
				-- userStatus Active to all new player
				INSERT INTO  [dbo].[OrgUserStatus]
				(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
				VALUES
				(@OrganizationId, @RequestingUserId, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE LookUpName = 'activeUserstatus')
				,@CurDate, @RequestingUserId, @CurDate);
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION TeamPlayer;
				SET @MsgType='ERROR'
				SET @MsgText='Error in joining as player'
				RETURN;
			END CATCH
			
			IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
						WHERE UserId = @RequestingUserId
						AND SportsId = @SportsId
						AND DeletedDate IS NULL)
			BEGIN
				BEGIN TRY
					INSERT INTO [dbo].[PlayerDraft]
					(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
					VALUES
					(@RequestingUserId, @SportsId, 1, NULL,  @CurDate);
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION TeamPlayer;
					SET @MsgType='ERROR'
					SET @MsgText='Error in inserting player draft'
					RETURN;
				END CATCH
			END;
		END;
	
		IF ISNULL(@PlayerId,0) = 0
		BEGIN
			SELECT @PlayerId = PlayerId
			FROM OrgPlayer 
			WHERE 
				OrganizationId = @OrganizationId
				AND UserId  = @RequestingUserId
				AND DeletedDate IS NULL;
		END;
		
		--======== INSERT INTO SeasonPlayer
		IF ISNULL(@SeasonId,0) <> 0	
			AND NOT EXISTS (SELECT 1 FROM SeasonPlayer
						WHERE 
							SeasonId  = @SeasonId
							AND PlayerId = @PlayerId
							AND DeletedDate IS NULL)
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[SeasonPlayer]
				(SeasonId, PlayerId, CreatedBy, CreatedDate,IsActive)
				VALUES
				(@SeasonId, @PlayerId,@RequestingUserId, @CurDate,1)
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION TeamPlayer;
				SET @MsgType='ERROR'
				SET @MsgText='Error in joining as season player'
				RETURN;
			END CATCH
		END;
	
	
		--======== INSERT INTO GROUP MEMBER
		IF NOT EXISTS (SELECT 1 FROM OrgGroupMember
						WHERE 
							OrgGroupId = @OrgGroupId
							AND UserId = @RequestingUserId
							AND DeletedDate IS NULL)
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[OrgGroupMember]
				(OrgGroupId, UserId, CreatedBy, CreatedDate)
				VALUES
				(@OrgGroupId, @RequestingUserId,@RequestingUserId, @CurDate)
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION TeamPlayer;
				SET @MsgType='ERROR'
				SET @MsgText='Error in joining as group member'
				RETURN;
			END CATCH
		END;
			

		COMMIT TRANSACTION TeamPlayer;
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
	
	END;
	-- IF USER IS Coach
	ELSE IF @EditionCategoryName = 'CO'
	BEGIN
	
		BEGIN TRANSACTION TeamCoach
		--=== IF USER IS NOT JOINED TO THE GIVEN ORGANIZATION 
		IF NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
					WHERE UserId = @RequestingUserId
					AND OrganizationId = @OrganizationId
					AND DeletedDate IS NULL)
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[OrganizationCoach]
				(
					[UserId]
					,[OrganizationId]
					,[SportsId]
					,AvailableId
					,ContractStatusId
					,MemberStatusId
					,[JoinDate]
					,[JoinStatus]
					,[LastStatus]
					,[MemberTypeId]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				OUTPUT inserted.CoachId INTO @CoachOutput
				VALUES
				(
					@RequestingUserId
					,@OrganizationId
					,@SportsId
					,(SELECT AvailableId FROM AvailableState WHERE LookupName = 'available')
					,(SELECT StatusId FROM ContractStatus WHERE LookupName = 'activeUserstatus')
					,(SELECT MemberStatusId FROM MemberStatus WHERE StatusName  = 'Active')
					,@CurDate
					,'M'
					,'M'
					,(SELECT MemberTypeId FROM MemberType WHERE ShortName = 'CO')
					,1
					,@RequestingUserId
					,@CurDate
				);
					
				SELECT @CoachId = Id FROM @CoachOutput;
					
				-- userStatus Active to all new coach
				INSERT INTO  [dbo].[OrgUserStatus]
				(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
				VALUES
				(@OrganizationId, @RequestingUserId, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE LookUpName = 'activeUserstatus')
				,@CurDate, @RequestingUserId, @CurDate);
				
				INSERT INTO OrganizationUserRoles
					(OrganizationId, UserId, UserRoleId)
				VALUES (@OrganizationId,@RequestingUserId,(SELECT UserRoleId FROM UserRole WHERE RoleName = 'Org_Coach'));
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION TeamCoach;
				SET @MsgType='ERROR'
				SET @MsgText='Error in joining as Coach'
				RETURN;
			END CATCH
			
			
		END;
	
			
		--======== INSERT INTO GROUP MEMBER
		IF NOT EXISTS (SELECT 1 FROM OrgGroupMember
						WHERE 
							OrgGroupId = @OrgGroupId
							AND UserId = @RequestingUserId
							AND DeletedDate IS NULL)
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[OrgGroupMember]
				(OrgGroupId, UserId, CreatedBy, CreatedDate)
				VALUES
				(@OrgGroupId, @RequestingUserId,@RequestingUserId, @CurDate)
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION TeamPlayer;
				SET @MsgType='ERROR'
				SET @MsgText='Error in joining as group member'
				RETURN;
			END CATCH
		END;
			

		COMMIT TRANSACTION TeamPlayer;
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
	
	END;
	
END;