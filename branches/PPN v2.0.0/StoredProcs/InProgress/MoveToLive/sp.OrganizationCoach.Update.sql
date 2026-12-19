/*
Created by:      Prashant
Created Date:    3/2/2015
Desc:            Update Data to [dbo].[OrganizationCoach] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrganizationCoach.Update]
@ActionType  = 'UPDATE'
,@CoachId = 0
,@UserId = 0
,@OrganizationId = 0
,@SportsId = 0
,@AvailableId = ''
,@ReportTo = 0
,@ContractStatusId = 0
,@MemberStatusId = 0
,@JoinDate = ''
,@JoinStatus = ''
,@LastStatus = ''
,@ReleaseDate = ''
,@ReferredBy = 0
,@LastRosterDate = ''
,@IsActive = 1
,@CreatedBy = 0
,@CreatedDate = ''
,@UpdatedBy = 0
,@UpdatedDate = ''
,@DeletedBy = 0
,@DeletedDate = ''
,@CoachTitle = ''
,@CoachNote = ''
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By:  Manoj Kumar Shrestha
Change Log Date: 16-Jun-2015
Desc: Default Organization Role 'Org_Coach' assigned to the Coach when adding the coach
*/

ALTER PROCEDURE [dbo].[sp.OrganizationCoach.Update]
(
	@ActionType VARCHAR(10)
	,@CoachId INT = 0
	,@UserId INT
	,@OrganizationId INT = 0
	,@SportsId INT = NULL
	,@AvailableId SMALLINT = NULL
	,@MemberTypeId INT = NULL
	--,@CoachTitleId INT = NULL
	,@ReportTo INT = NULL
	--,@CoachType VARCHAR(2) = NULL
	,@ContractStatusId INT = NULL
	,@MemberStatusId INT = NULL
	,@JoinDate DATE = NULL
	,@JoinStatus VARCHAR(2) =  NULL
	,@LastStatus VARCHAR(1) = NULL
	,@ReleaseDate DATE = NULL
	,@ReferredBy INT = NULL
	,@LastRosterDate DATE = NULL
	,@IsActive BIT = NULL
	,@CreatedBy INT = NULL
	,@CreatedDate DATETIME = NULL
	,@UpdatedBy INT = NULL
	,@UpdatedDate DATETIME = NULL
	,@DeletedBy INT = NULL
	,@DeletedDate DATETIME = NULL
	,@CoachTitle VARCHAR(2) = NULL
	,@CoachNote VARCHAR(500) = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	SET @ReturnPrimaryID = ''
	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	
	--SELECTING SportsId
	IF ISNULL(@SportsId,0) = 0
	BEGIN
		SELECT @SportsId = DefaultSportsId 
		FROM
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		WHERE
			OI.OrganizationId = @OrganizationId;
	END;

IF NOT EXISTS(SELECT 1 FROM [dbo].[UserInfo] WITH(NOLOCK) WHERE UserId= ISNULL(@UserId,0) AND DeletedDate Is NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='User does not exist.'
		RETURN;
	END

IF (
	(@ActionType <> 'ADD')
	AND NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WHERE [CoachId] = @CoachId)
)
BEGIN
	SET @ReturnPrimaryID = ''
	SET @MsgType='ERROR'
	SET @MsgText='OrganizationCoach Record does not exist.'
	RETURN;
END
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[OrganizationCoach]
				(
					[UserId]
					,[OrganizationId]
					,[SportsId]
					,[AvailableId]
					--,[CoachRoleId]
					,[ReportTo]
					--,[CoachType]
					,[MemberTypeId]
					--,[CoachTitleId]
					,[ContractStatusId]
					,[MemberStatusId]
					,[JoinDate]
					,[JoinStatus]
					,[LastStatus]
					,[ReleaseDate]
					,[ReferredBy]
					,[LastRosterDate]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
					--,[CoachTitle]
					,[CoachNote]
				)
				VALUES
				(
					@UserId
					,@OrganizationId
					,@SportsId
					,@AvailableId
					--,@CoachRoleId
					,@ReportTo
					--,@CoachType
					,@MemberTypeId
					--,@CoachTitleId
					,@ContractStatusId
					,@MemberStatusId
					,@JoinDate
					,@JoinStatus
					,@LastStatus
					,@ReleaseDate
					,@ReferredBy
					,@LastRosterDate
					,@IsActive
					,@CreatedBy
					,@CreatedDate
					--,@CoachTitle
					,@CoachNote
				)

				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			

				-- INSERT COACH USER STATUS	WHEN JOINED															
				INSERT INTO [dbo].[OrgUserStatus]
				(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy , CreatedDate)
				VALUES
				(@OrganizationId, @UserId, (select StatusId from ContractStatus WHERE LookupName =  'activeuserstatus'), @CurrentDate, NULL, @CurrentDate);
									
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in inserting into OrganizationCoach.'
			END CATCH 
			
			-- ADDING Organization role for coach
			EXEC [dbo].[sp.OrganizationUserRoles.Update]
				@ActionType = 'ADD'
				,@OrganizationRoleId = 0
				,@OrganizationId = @OrganizationId
				,@UserId = @UserId
				,@RoleName = 'Org_Coach'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			BEGIN TRY
				UPDATE [dbo].[OrganizationCoach]
				SET
					[AvailableId] = CASE WHEN ISNULL(@AvailableId,'') = '' THEN [AvailableId] ELSE @AvailableId END
				--	,[CoachRoleId] = CASE WHEN ISNULL(@CoachRoleId,0) = 0 THEN [CoachRoleId] ELSE @CoachRoleId END
					,[ReportTo] = CASE WHEN ISNULL(@ReportTo,0) = 0 THEN [ReportTo] ELSE @ReportTo END
					--,[CoachType] = CASE WHEN ISNULL(@CoachType,'') = '' THEN [CoachType] ELSE @CoachType END
					--,[CoachTitleId] = CASE WHEN ISNULL(@CoachTitleId,0) = 0 THEN [CoachTitleId] ELSE @CoachTitleId END
					,[MemberTypeId] = CASE WHEN ISNULL(@MemberTypeId,0) = 0 THEN [MemberTypeId] ELSE @MemberTypeId END
					,[ContractStatusId] = CASE WHEN ISNULL(@ContractStatusId,0) = 0 THEN [ContractStatusId] ELSE @ContractStatusId END
					,[MemberStatusId] = CASE WHEN ISNULL(@MemberStatusId,0) = 0 THEN [MemberStatusId] ELSE @MemberStatusId END
					,[JoinDate] = CASE WHEN ISNULL(@JoinDate,'') = '' THEN [JoinDate] ELSE @JoinDate END
					,[JoinStatus] = CASE WHEN ISNULL(@JoinStatus,'') = '' THEN [JoinStatus] ELSE @JoinStatus END
					,[LastStatus] = CASE WHEN ISNULL(@LastStatus,'') = '' THEN [LastStatus] ELSE @LastStatus END
					,[ReleaseDate] = CASE WHEN ISNULL(@ReleaseDate,'') = '' THEN [ReleaseDate] ELSE @ReleaseDate END
					,[ReferredBy] = CASE WHEN ISNULL(@ReferredBy,0) = 0 THEN [ReferredBy] ELSE @ReferredBy END
					,[LastRosterDate] = CASE WHEN ISNULL(@LastRosterDate,'') = '' THEN [LastRosterDate] ELSE @LastRosterDate END
					,[IsActive] = CASE WHEN ISNULL(@IsActive,1) = 1 THEN [IsActive] ELSE @IsActive END
					,[UpdatedBy] = CASE WHEN ISNULL(@UpdatedBy,0) = 0 THEN [UpdatedBy] ELSE @UpdatedBy END
					,[UpdatedDate] = CASE WHEN ISNULL(@UpdatedDate,'') = '' THEN [UpdatedDate] ELSE @UpdatedDate END
					--,[CoachTitle] = CASE WHEN ISNULL(@CoachTitle,'') = '' THEN [CoachTitle] ELSE @CoachTitle END
					,[CoachNote] = CASE WHEN ISNULL(@CoachNote,'') = '' THEN [CoachNote] ELSE @CoachNote END
				WHERE CoachId = @CoachId


				SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@CoachId)
				SET @MsgType='OK'
				SET @MsgText='Data edited successfully.'
			END TRY
			BEGIN CATCH
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating into OrganizationCoach.'
			END CATCH 
		END
	END
	ELSE
	BEGIN
	
		--deleting coach Roles
		IF EXISTS (SELECT 1 FROM OrganizationInfo 
					WHERE 
						OrganizationId = @OrganizationId
						AND UserId = @UserId
						AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Coach is owner of some organization. Please check it first.'
			RETURN;
		END;
		
		UPDATE [dbo].[OrganizationCoach]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
		WHERE CoachId = @CoachId
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@CoachId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
		
		DECLARE @v_organizationId INT, @v_UserId INT, @OrganizationRoleId INT;
		
		SELECT @v_organizatIonId = OrganizationId, @v_UserId = UserId
		FROM
			[dbo].[OrganizationCoach] WITH (NOLOCK)
		WHERE CoachId = @CoachId;
		
		DECLARE V_CUR CURSOR FOR 
			SELECT OrganizationRoleId 
			FROM
				[dbo].[OrganizationUserRoles] WITH (NOLOCK)
			WHERE
				OrganizationId = @v_OrganizationId
				AND UserId = @v_UserId;
		
		OPEN V_CUR
		
		FETCH NEXT FROM V_CUR INTO @OrganizationRoleId
		
		WHILE @@FETCH_STATUS = 0
			BEGIN
				EXEC [dbo].[sp.OrganizationUserRoles.Update]
					@ActionType = 'DELETE'
					,@OrganizationRoleId = @OrganizationRoleId
					,@DeletedBy  = @V_UserId
					,@DeletedDate = @CurrentDate
				FETCH NEXT FROM V_CUR INTO @OrganizationRoleId
				
			END;
		
		CLOSE V_CUR;
		DEALLOCATE V_CUR;
			
		
	END
END





