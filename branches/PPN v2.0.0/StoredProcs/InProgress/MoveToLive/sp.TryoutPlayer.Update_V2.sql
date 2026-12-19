

/*THIS PROCEDURE IS USED TO UPDATE THE TRYOUT PLAYER'S CONTRACT STATUS
@Created By: Vivek Shrestha
Created Date: 2-JUL-20015
Test: 

Select * from TryoutPosition Where TryoutContractId = (Select TryoutContractId from TryoutContract Where TryoutId=7)
Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
--Select * from ContractStatus where StatusId = 14
EXEC [dbo].[sp.TryoutPlayer.Update]
@TryoutId	= 7
,@HasAttended = 1
,@ContractStatusId = 14
,@OfferedPositionId = NULL
,@OtherPositionIds = '3'
,@Paid = 1
,@Amount = 101.00
,@ContractTypeId = NULL
,@RequestingUserId = 3
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TryoutPlayer.Update_V2]
(
	@TryoutId INT
	,@TryoutNumber INT = NULL
	,@HasAttended BIT = NULL
	,@ContractStatusId INT = NULL
	,@OfferedPositionId INT = NULL
	,@OtherPositionIds VARCHAR(500) = NULL
	,@Paid BIT = NULL
	,@Amount DECIMAL (10,4) = NULL
	,@ContractTypeId INT = NULL
	,@RequestingUserId INT
	,@MsgType VARCHAR(20) OUTPUT
	,@MsgText VARCHAR(300) OUTPUT
	,@StatusName VARCHAR(50) = '' OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	Set @MsgType = 'ERROR'
	Set @MsgText = ''
	Set @StatusName = ''
	DECLARE @OwnerOrganizationId INT
	DECLARE @Tmp_tbl TABLE (Id INT);
	DECLARE @TryoutContractId INT, @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @OfferedSeasonTeamId INT, @OfferedSeasonId INT,  @PlayerId INT , @IsSignUped INT,@IsSignupRequired BIT;
	
	Declare @EventMetaId INT, @userId INT
	Select @EventMetaId = EventMetaId, @userId = UserId from Tryouts Where TryoutId = @TryoutId AND DeletedDate IS NULL
	
	SELECT @IsSignUped = 1
	FROM
		[dbo].[InviteesAttendance] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId
		AND UserId = @userId
		AND IsSignuped =1
		
	IF  @IsSignUped IS NULL
		SET  @IsSignUped = 0
	
	IF @EventMetaId IS NULL
	BEGIN
		Set @MsgText = 'Tryout or Event not found.'
		RETURN;
	END;
	
	IF EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND TryoutNumber = @TryoutNumber AND TryoutId != @TryoutId AND DeletedDate IS NULL)
	BEGIN
		SET @MsgText = 'Tryout number is already used.'
		RETURN;
	END
	

	-- CHECKING FOR Requesting User Permission
	-- SELECTING OWNER USER OF EVENT
	SELECT OwnerUserId AS UserId
	INTO #TmpUser
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	-- SELECTING ASSIGNED COACH OF EVENT
	INSERT INTO #TmpUser (UserId)
	SELECT OC.UserId
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EC.CoachId = OC.CoachId
	WHERE 
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL;
		
	-- SELECTING OwnerOrganization
	SELECT @OwnerOrganizationId = OwnerOrganizationId, @IsSignupRequired = IsSignupRequired
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	-- SELECTING OfferedSeason and SeasonTeam
	SELECT @OfferedSeasonId = OfferedSeasonId, @OfferedSeasonTeamId = OfferedSeasonTeamId
	FROM
		[dbo].[TryoutEvent] WITH (NOLOCK)
	WHERE TryoutEventId = @EventMetaId;
		
	-- SELECTING ADMIN AND REGIONAL COACH OF THE EVENT CREATED ORGANIZATION
	IF @OwnerOrganizationId IS NOT NULL
	BEGIN
		INSERT INTO #TmpUser (UserId)
		SELECT OUR.UserId
		FROM 
			[dbo].[OrganizationUserRoles] OUR WITH (NOLOCK)
		INNER JOIN
			[dbo].[UserRole] UR WITH (NOLOCK)
			ON OUR.UserRoleId = UR.UserRoleId
		WHERE 
			OUR.OrganizationId = @OwnerOrganizationId
			AND UR.RoleName IN ('Org_Admin','Org_Executive')
			AND OUR.DeletedDate IS NULL
			AND UR.DeletedDate IS NULL;
	END;
		
	-- Requesting User Permission check END
	
	Select CAST(Items as int) as PositionId into #TmpPosition from [dbo].SplitBy(@OtherPositionIds, ',');

	IF @RequestingUserId IN ( SELECT UserId FROM #TmpUser)
	BEGIN
		Begin Transaction TryoutContract
		--HANDLE VALUE 0 CASE FOR CONTRACTSTATUSID AND OFFEREDPOSITIONID
		IF @ContractStatusId = 0
			BEGIN
				SET @ContractStatusId = NULL
			END 
		IF (@ContractStatusId IS NOT NULL AND (Select UseFor from ContractStatus where StatusId = @ContractStatusId AND DeletedDate IS NULL) != 'evaluation')
		BEGIN
			Set @MsgText = 'Invalid contract status.'
			RETURN;
		END

		IF @HasAttended IS NOT NULL
		BEGIN
			DECLARE @inviteStatus CHAR = ''
			IF @HasAttended = 1
			BEGIN
				SET @inviteStatus = 'J'
			END
			ELSE IF  @IsSignUped = 1
			BEGIN
				SET @inviteStatus = 'J'
			END
			ELSE
			BEGIN
				SET @inviteStatus = 'P'
			END;
			
			Update Tryouts Set InviteStatus = @inviteStatus Where TryoutId = @TryoutId AND DeletedDate IS NULL
			
			IF EXISTS(SELECT 1 FROM InviteesAttendance Where EventMetaId = @EventMetaId AND UserID = @userId AND DeletedDate IS NULL)
				Update InviteesAttendance SET AttendanceFlag = @HasAttended Where EventMetaId = @EventMetaId AND UserID = @userId AND DeletedDate IS NULL
			ELSE
				INSERT INTO InviteesAttendance(EventMetaId, UserID, AttendanceFlag, UpdatedBy, UpdatedDate, AttendanceDate
				, IsSignUped, AcceptEvent,SignupDate)
				Values (@EventMetaId, @userId, @HasAttended, @RequestingUserId, @CurrentDate, @CurrentDate
				, (CASE WHEN @IsSignupRequired = 1 THEN 1 ELSE 0 END), (CASE WHEN @IsSignupRequired = 1 THEN 0 ELSE 1 END), @CurrentDate)

			-- IF ATTENDED, THEN AUTO-SIGNUP/ACCEPTED BY THE USER.
			IF (@HasAttended = 1)
			BEGIN
				UPDATE InviteesAttendance SET 
					IsSignUped = (CASE WHEN EM.IsSignupRequired = 1 THEN 1 ELSE 0 END)
					,AcceptEvent = (CASE WHEN EM.IsSignupRequired <> 1 THEN 1 ELSE 0 END)
					,AttendanceFlag = 1
					FROM InviteesAttendance IA JOIN EventMeta EM ON IA.EventMetaId = EM.EventMetaId 
					WHERE EM.EventMetaId = @EventMetaId  
					AND IA.UserID = @RequestingUserId 
					AND IA.DeletedDate IS NULL
					AND EM.DeletedDate IS NULL
			END
		END

		IF EXISTS (Select 1 FROM TryoutContract Where TryoutId = @TryoutId AND DeletedDate IS NULL)
		BEGIN
			Declare @IsContractStatusChanged BIT = 0
			IF (Select ContractStatusId From TryoutContract Where TryoutId = @TryoutId AND DeletedDate IS NULL) != @ContractStatusId
			BEGIN
				Set @IsContractStatusChanged = 1
			END
			IF @OfferedPositionId = 0
			BEGIN
				SET @OfferedPositionId = NULL
			END
			
			BEGIN TRY
				Update TryoutContract Set 
					ContractStatusId = @ContractStatusId
					,ContractChangedDate = CASE WHEN @IsContractStatusChanged = 1 THEN GETUTCDATE() ELSE ContractChangedDate END
					,OfferedPositionId = @OfferedPositionId
					,Paid = @Paid
					,Amount = @Amount
					,ContractType = @ContractTypeId
					,UpdatedBy = @RequestingUserId
					,UpdatedDate = GETUTCDATE()
					Where TryoutId = @TryoutId AND DeletedDate IS NULL

				Update Tryouts Set TryoutNumber = @TryoutNumber where TryoutId = @TryoutId
				
				SELECT @TryoutContractId = TryoutContractId FROM [dbo].[TryoutContract] WHERE TryoutId = @TryoutId AND DeletedDate IS NULL
				
				UPDATE [dbo].[TryoutPosition]
				SET 
					DeletedBy =  @RequestingUserId
					,DeletedDate = @CurrentDate
				WHERE
					TryoutContractId = @TryoutContractId
					AND DeletedDate IS NULL
					AND PositionId NOT IN ( SELECT PositionId FROM #TmpPosition );
					
				INSERT INTO TryoutPosition
				(TryoutContractId, PositionId, CreatedDate)
				SELECT @TryoutContractId, PositionId, @CurrentDate
				FROM 
					#TmpPosition
				WHERE 
					PositionId NOT IN (SELECT PositionId FROM [dbo].[TryoutPosition] WHERE TryoutContractId = @TryoutContractId AND DeletedDate IS NULL)
					
					

				

				Set @MsgType = 'OK'
				Set @MsgText = 'Data updated successfully.'

			END TRY
			BEGIN CATCH
				Rollback Transaction TryoutContract
				Set @MsgType = 'ERROR'
				Set @MsgText = 'Data could not be updated.'
				RETURN;
			END CATCH
		END
		ELSE
		BEGIN
			
			BEGIN TRY
				Insert Into TryoutContract (TryoutId, ContractStatusId, ContractChangedDate, OfferedPositionId, Paid, Amount, ContractType, CreateDate, CreatedBy)
				OUTPUT Inserted.TryoutContractId INTO @Tmp_tbl
				VALUES
					(@TryoutId, @ContractStatusId, GETUTCDATE(), @OfferedPositionId, @Paid, @Amount, @ContractTypeId, GETUTCDATE(), @RequestingUserId)

				Update Tryouts Set TryoutNumber = @TryoutNumber where TryoutId = @TryoutId
				
				SELECT @TryoutContractId = Id FROM @Tmp_tbl
				
				INSERT INTO TryoutPosition
				(TryoutContractId, PositionId, CreatedDate)
				SELECT @TryoutContractId, PositionId, @CurrentDate
				FROM 
					#TmpPosition;

				

				Set @MsgType = 'OK'
				Set @MsgText = 'Data updated successfully.'
			END TRY
			BEGIN CATCH
				ROLLBACK Transaction TryoutContract
				Set @MsgType = 'ERROR'
				Set @MsgText = 'Data could not be updated.'
				RETURN;
			END CATCH
		END

		--========== ADDED BY MANOJ ======== 28-JUL-2015 ===== TO JOIN TRYOUT PLAYER IN ORGANIZATION ============
		IF @ContractStatusId IS NOT NULL
		BEGIN
			SET @StatusName = (Select StatusName as StatusName from ContractStatus CS Where StatusId = @ContractStatusId )
			IF @StatusName = 'offer'
			BEGIN
				DECLARE @V_userId INT,  @SportsId INT;
				DECLARE @ReturnPrimaryID INT, @MemberTypeId INT, @V_ContractStatusId INT, @MemberStatusId INT;
				
				SELECT @V_userId = UserId FROM [dbo].[Tryouts] WITH (NOLOCK)
					WHERE TryoutId = @TryoutId
					AND DeletedDate IS NULL
					AND InviteStatus = 'J';

				SELECT @MemberTypeId = MemberTypeId FROM [dbo].[MemberType] WHERE ShortName = 'PL' AND DeletedDate IS NULL;
				
				SELECT @V_ContractStatusId = StatusId FROM [dbo].[ContractStatus] 
								WHERE StatusName = 'Offered' AND UseFor = 'contract'
								AND DeletedDate IS NULL;
								
				SELECT @MemberStatusId = MemberStatusId FROM [dbo].[MemberStatus]
								WHERE StatusName = 'Active' AND DeletedDate IS NULL;
									
					
				
				-- SELECTING OWNER USER OF EVENT
				Select @SportsId = OI.DefaultSportsId 
				FROM
					EventMeta EM WITH (NOLOCK)
				INNER JOIN 
					OrganizationInfo OI WITH (NOLOCK) 
					ON OI.OrganizationId  = EM.OwnerOrganizationId
				Where EventMetaId = @EventMetaId 
					AND EM.DeletedDate IS NULL 
					AND OI.DeletedDate IS NULL
			
				IF ISNULL(@V_userId,0) = 0 OR ISNULL(@OwnerOrganizationId,0) = 0 OR ISNULL(@SportsId,0) = 0
				BEGIN
					ROLLBACK Transaction TryoutContract
					Set @MsgType = 'ERROR'
					Set @MsgText = 'Error while joining Organization'
					RETURN;
				END;
			
				
				IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] OP WITH (NOLOCK) 
								WHERE OP.UserId = @V_userId
								AND OP.OrganizationId = @OwnerOrganizationId
								AND OP.DeletedDate IS NULL)
				BEGIN
					BEGIN TRY
					EXEC [dbo].[sp.OrgPlayer.Update]
						@ActionType  = 'ADD'
						,@UserId = @V_userId
						,@OrganizationId = @OwnerOrganizationId
						,@SportsId = @SportsId
						,@ContractStatusId =  @V_ContractStatusId
						,@MemberStatusId = @MemberStatusId
						,@JoinDate = @CurrentDate
						,@JoinStatus = 'M'
						,@LastStatus = 'M'
						,@ReleaseDate = NULL
						,@ReferredBy = NULL
						,@LastRosterDate = NULL
						,@MemberTypeId =  @MemberTypeId
						,@IsActive = 1
						,@CreatedBy = @RequestingUserId
						,@CreatedDate = @CurrentDate
						,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
						,@MsgType =	@MsgType OUTPUT
						,@MsgText =	@MsgText OUTPUT					
					END TRY	
			
					BEGIN CATCH
						ROLLBACK Transaction TryoutContract
						Set @MsgType = 'ERROR'
						Set @MsgText = 'Error while joining Organization'
						RETURN;
					END CATCH
				END;
				
								
				--ELSE
				--BEGIN
				--	IF EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK) 
				--				WHERE UserId = @V_userId
				--				AND OrganizationId = @OrganizationId
				--				AND SportsId = @SportsId
				--				AND DeletedDate IS NULL)
				--	BEGIN
				--		UPDATE 
				--			[dbo].[OrgPlayer]
				--		SET 
				--			DeletedBy = NULL
				--			,DeletedDate = NULL
				--		WHERE
				--			UserId = @V_userId
				--			AND OrganizationId = @OrganizationId
				--			AND SportsId = @SportsId
				--			AND DeletedDate IS NOT NULL;
				--	END;
						
				--END;
				 
				
				
				--========= 11-May-2016 ==============
				-- getting PlayerId
				SELECT @PlayerId = PlayerId
				FROM 
					[dbo].[OrgPlayer] WITH (NOLOCK)
				WHERE
					UserId = @V_userId
					AND OrganizationId = @OwnerOrganizationId
				
				/* INSERTING PLAYER IN SEASON TEAM IS PENDING
				IF @OfferedSeasonTeamId IS NOT NULL
				BEGIN
					SELECT SeasonId FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK)
					WHERE
						SeasonTeamId = @OfferedSeasonTeamId;
				END;
				*/
				IF @OfferedSeasonId IS NOT NULL 
					AND NOT EXISTS (SELECT 1 FROM [dbo].[SeasonPlayer] WITH (NOLOCK) 
									WHERE SeasonId = @OfferedSeasonId
									AND PlayerId = @PlayerId
									AND DeletedDate IS NULL)
				BEGIN
					BEGIN TRY
						INSERT INTO [dbo].[SeasonPlayer]
						(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
						VALUES
						(@OfferedSeasonId, @PlayerId, @RequestingUserId, @CurrentDate, 1);
					
					END TRY
				
					BEGIN CATCH
						ROLLBACK Transaction TryoutContract
						Set @MsgType = 'ERROR'
						Set @MsgText = 'Error while joining Season'
						RETURN;
					END CATCH 
					
				END;
				
				
			
				IF @MsgType = 'ERROR'
				BEGIN
					ROLLBACK Transaction TryoutContract
					RETURN;
				END;
			END;
			
		END;
		IF @StatusName IS NULL
			SET @StatusName = ''
			
		COMMIT TRANSACTION TryoutContract;
	END
	ELSE
	BEGIN
		Set @MsgText = 'You do not have sufficient permission for this action.'
		RETURN;
	END
END;

