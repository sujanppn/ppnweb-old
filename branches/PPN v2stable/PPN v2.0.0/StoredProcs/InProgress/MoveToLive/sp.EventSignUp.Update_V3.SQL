
/*THIS PROCEDURE IS USED TO SAVE EVENTINVITEES IN EVENTATTENDANCE ( TO MARK USER IS SIGNUPED OR ACCEPTED THE EVENT)
@Created By: Manoj Kumar Shrestha
Created Date: 02-APR-2015
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);
EXEC [dbo].[sp.EventSignUp.Update_v3]
	@EventMetaId		 = 3565
	, @UserId  = 335
	, @IsSignUped = 1
	,@AcceptFlag = 0
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText

*/

/*
Updated By: Manoj	
Change Log Date: 30-Jul-2015
Desc: 

Updated By: Manoj	
Change Log Date: 03-Nov-2015
Desc: Signup by user if event is Organization event or Team Event

Updated By: Manoj	
Change Log Date: 07-Nov-2015
Desc: In InviteesAttendance Table Reference is changed into 'EventMeta' instead of 'EventInvitees'

*/

ALTER PROCEDURE [dbo].[sp.EventSignUp.Update_V3]
(
	@EventMetaId			INT
	,@UserId				INT
	,@IsSignUped			BIT = 0
	,@AcceptFlag			BIT = 0
	,@RequestingUserId		INT = null
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @EventInviteesId INT = NULL;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @MaxAllowed INT, @InviteesCnt INT, @InviteesInWaitCnt INT;
	DECLARE @UserEmail VARCHAR(300), @JoinFrom VARCHAR(20);
	DECLARE @Tbl_external TABLE (Id INT);
	DECLARE @OrganizationId INT;
	DECLARE @IsOrganizationEvent BIT, @IsTeamEvent BIT, @SeasonTeamId INT,@SeasonId INT;
	DECLARE @v_EventMetaId BIGINT, @SportsId INT, @ReturnPrimaryID INT;
	
	
	IF NOT EXISTS(SELECT 1 FROM [dbo].[EventMeta] WITH(NOLOCK) 
					WHERE EventMetaId = @EventMetaId AND DeletedDate Is NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Event does not exist.'
		RETURN;
	END;
	
	
	

	-- DO NOT ALLOW SIGNUP OR ATTEND IF EVENT IS PAST EVENT
	/*IF ((SELECT EndDate from EventMeta Where EventMetaId = @EventMetaId AND DeletedDate IS NULL) < GETUTCDATE())
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You cannot do this action for a past event.'
		RETURN;
	END*/
	
	-- if EventStatus is Completed, do not allow to signup or unsign
	IF EXISTS (SELECT 1 from EventMeta Where EventMetaId = @EventMetaId AND 
					EventStatusId IN (select EventStatusId FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE LookupName IN ('completed', 'cancelled')))
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You cannot sign up completed or cancelled event.'
		RETURN;
	END
	
	IF (SELECT ISNULL(FeeAmount,0) FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL) > 0
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='For Paid event use web version to signup'
		RETURN;
	END;
	
	--========== SELECTING OWNER ORGANIZATION ========= IS EVENT IS ORGANIZATION EVENT OR TEAM EVENT OR NONE
	SELECT @OrganizationId = OwnerOrganizationId, @IsOrganizationEvent = IsOrganizationEvent, @IsTeamEvent = IsTeamEvent
		, @SeasonTeamId = SeasonTeamId, @SeasonId = SeasonId
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
			
	
	--==== ONLY ADMIN COACH OF ORGANIZAITON OR SELF CAN SIGNUP FOR EVENT
	IF @RequestingUserId <> @UserId
	BEGIN
		IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) <> 1 AND 
			([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) <> 'Org_Admin' 
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='You are not authorized person to Signup'
			RETURN;
		END;
	END;
		
	SELECT @SportsId = DefaultSportsId
	FROM
		[dbo].[OrganizationInfo] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId;
		
	--========= SELECTING USER EMAIL
	SELECT @UserEmail = UserEmail 
	FROM 
		[dbo].[UserInfo] WITH (NOLOCK)
	WHERE 
		UserId = @UserId
		AND DeletedDate IS NULL;
		
	--DECLARE @hasAttended BIT = 0
	--IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
	--				JOIN
	--			ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
	--			Where EM.EventMetaId = @EventMetaId
	--			AND PT.IsEvaluationRequired = 1
	--			AND EM.DeletedDate IS NULL) 
	--BEGIN
	--	IF EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId AND ProgramTypeCode = 'TRYOUT' AND CheckAttendance = 1)
	--		SET @hasAttended = 1
	--END

	--SELECTING EventInviteesId
	SELECT @EventInviteesId = [dbo].[Fn.EventInviteesId.Get] (@EventMetaId, @UserId);
	
	--=========== FOR EXTERNAL INVITEES OR EMAIL INVITEES =======	
	IF EXISTS (SELECT 1 FROM [dbo].[EventEmailInvitation] WITH (NOLOCK) 
				WHERE EventMetaId = @EventMetaId AND InviteeEmail = @UserEmail AND DeletedDate IS NULL)
		OR EXISTS (SELECT 1 FROM [dbo].[EventSubscribe] WITH (NOLOCK)
				WHERE  EventMetaId = @EventMetaId AND UserId = @UserId AND DeletedDate IS NULL)
	BEGIN
		
		/*-- ========== CHECKING JOINED FROM EXTERNAL INVITATION ===========
		IF EXISTS (SELECT 1 FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
					INNER JOIN [dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EI.EventInviteesId = IA.EventInviteesId
					WHERE EI.EventMetaId = @EventMetaId
					AND EI.InviteeType = 'U'
					AND IA.UserId = @UserId
					AND EI.DeletedDate IS NULL
					AND IA.DeletedDate IS NULL
					AND (ISNULL(IA.IsSignUped,0) = 1 OR ISNULL(IA.AcceptEvent,0) = 1))
		BEGIN
			SET @MsgType='NOTICE'
			SET @MsgText='User already signed up or accepted the event'
			RETURN;
		END;*/
		
		--=========== CHECKING JOINED FROM INTERNAL INVITATIAON =============
		IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
					WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
					AND UserId = @UserId AND DeletedDate Is NULL
					AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1))
		BEGIN
			SET @MsgType='OK'
			SET @MsgText='User already signed up or accepted the event'
			RETURN;
		END;
		
		--========== CHECK IF USER IS Player Type or Not 
		IF EXISTS (SELECT 1 FROM [dbo].[UserInfo] UI WITH (NOLOCK)
						INNER JOIN [dbo].[EditionCategory] E WITH (NOLOCK)
							ON UI.EditionCategoryId = E.EditionCategoryId
						WHERE
							UI.UserId = @UserId
							AND E.ShortName = 'PL')
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
						WHERE
							UserId = @UserId
							AND SportsId = @SportsId
							AND DeletedDate IS NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='User doesn''t have a Sports Profile for "' + (SELECT SportsName FROM [dbo].[SportsType] WITH (NOLOCK) WHERE SportsId = @SportsId) + '". Please add the sports profile';
				RETURN;
			END;
			
			-- register user as player of organization
			IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
						WHERE
							UserId = @UserId
							AND OrganizationId = @OrganizationId
							AND DeletedDate IS NULL)
		BEGIN
			-- register user as player of organization
			EXEC [dbo].[sp.OrgPlayer.Update]
			@ActionType  = 'ADD'
			,@UserId = @UserId
			,@OrganizationId = @OrganizationId
			,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT
		END;
		ELSE
		BEGIN
			SELECT @ReturnPrimaryID = PlayerId FROM [dbo].[OrgPlayer] WITH (NOLOCK)
				WHERE
					UserId = @UserId
					AND OrganizationId = @OrganizationId
					AND DeletedDate IS NULL
		END;
		
		IF NOT EXISTS (SELECT 1 FROM [dbo].[SeasonPlayer] WITH (NOLOCK)
						WHERE 
							SeasonId = @SeasonId
							AND PlayerId = @ReturnPrimaryID)
		BEGIN
			INSERT INTO [dbo].[SeasonPlayer]
			(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
			VALUES
			(@SeasonId, @ReturnPrimaryID, NULL,@CurrentDate, 1);
		END;
		END;
		
		-- to check join from 
		--SELECT  @JoinFrom = (CASE WHEN IsSystemGenerated = 1 THEN 'Email' ELSE 'Public' END)
		--FROM 
		--	[dbo].[EventEmailInvitation] WITH (NOLOCK)
		--WHERE
		--	EventMetaId = @EventMetaId 
		--	AND InviteeEmail = @UserEmail 
		--	AND DeletedDate IS NULL;
		
		IF @IsSignUped = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
		BEGIN
			-- SELECTING MAXIMUM MEMBER ALLOWED FOR THE EVENT
			SELECT @MaxAllowed = MaxMemberAllowed 
			FROM 
				[dbo].[EventMeta] WITH (NOLOCK)
			WHERE 
				EventMetaId = @EventMetaId;
				
			SET @MaxAllowed = ISNULL(@MaxAllowed,0);
				
			--SELECTING TOTAL INVITEES SIGNED UP
			SELECT @InviteesCnt = COUNT(*) 
			FROM 
				[dbo].[InviteesAttendance] WITH (NOLOCK)
			WHERE 
				(EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees] WITH (NOLOCK)
											WHERE EventMetaId = @EventMetaId AND InviteeType IN ('P','U') AND DeletedDate IS NULL)
					OR EventMetaId = @EventMetaId)
				AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
				AND DeletedDate IS NULL;
				
			--SELECTING TOTAL INVITEES SIGNED UP IN WAITING LIST
			SELECT @InviteesInWaitCnt = COUNT(*) 
			FROM 
				[dbo].[InviteesAttendance] WITH (NOLOCK)
			WHERE 
				(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
				AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
				AND ISInWaitingList = 1
				AND DeletedDate IS NULL;
			
			-- IF Invitees signed up is less than Maximum Member Allowed
			IF @InviteesCnt < @MaxAllowed
			BEGIN
				IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
							WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
							AND UserId = @UserId
							AND DeletedDate IS NULL)
				BEGIN
					UPDATE  [dbo].[InviteesAttendance]
					SET
						IsSignUped = @IsSignUped
						, AcceptEvent =  @AcceptFlag
						, SignUpDate = @CurrentDate
						, SignupBy = (CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)
						, IsInWaitingList = NULL
						, UpdatedDate = @CurrentDate
						, UpdatedBy	= @RequestingUserId
					WHERE 
						(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId			
						AND DeletedDate IS NULL;
				END;
				
				-- IN CASE OF INTERNAL INVITEES (DATA ALREADY INSERTED INTO EventInvitees)
				ELSE IF ISNULL(@EventInviteesId,0) <> 0 
				BEGIN
					
					-- USING THE INTERNAL INVITEES INVITEEID, INSERT INTO ATTENDANCE
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent, SignUpDate,SignupBy)
					VALUES
						(@EventMetaId, @EventInviteesId, @UserId, @IsSignUped, @AcceptFlag, @CurrentDate
						,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)  );
				END;
				ELSE																			
				BEGIN
					--INSERT INTO [dbo].[EventInvitees] 
					--(EventMetaId, InviteeType, InviteeCode, IsActive, CreatedBy, CreatedDate, JoinFrom)
					--OUTPUT inserted.EventInviteesId INTO @Tbl_external
					--VALUES (@EventMetaId, 'U', @UserId, 1, NULL, @CurrentDate, @JoinFrom );
					
					--SELECT @EventInviteesId = Id FROM @Tbl_external;
					
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId,  UserId, IsSignUped, AcceptEvent, SignUpDate,SignupBy)
					VALUES
						(@EventMetaId, @UserId, @IsSignUped, @AcceptFlag, @CurrentDate
						,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END) );
				END;
					
				IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
						JOIN
					ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
					Where EM.EventMetaId = @EventMetaId
					AND PT.IsEvaluationRequired = 1
					AND EM.DeletedDate IS NULL) 
				BEGIN
					-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
					IF EXISTS(SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId AND DeletedDate IS NULL)
						BEGIN
							INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
							SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 0
						END
						ELSE
						BEGIN
							UPDATE Tryouts
							SET
								InviteStatus = 'J'
								, IsInWaitingList = 0
								, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
								, UpdatedDate = @CurrentDate
								, UpdatedBy	= @RequestingUserId
							WHERE
								EventMetaId = @EventMetaId
								AND UserId = @UserId
								AND DeletedDate IS NULL;
						END;
					END;
				END
								
				SET @MsgType='OK'
				SET @MsgText='Successful'
			END;
			-- IF Invitees are greater than Max. Member allowed and Waiting list is allowed
			ELSE IF @InviteesCnt >= @MaxAllowed 
				AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1  
															AND WaitingListAllowed = 1 AND DeletedDate Is NULL)
			BEGIN
				IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
							WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
							AND UserId = @UserId
							AND DeletedDate IS NULL)
				BEGIN
					UPDATE  [dbo].[InviteesAttendance]
					SET
						IsSignUped = @IsSignUped
						, AcceptEvent =  @AcceptFlag
						, SignUpDate = @CurrentDate
						, SignupBy = (CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)
						, IsInWaitingList = 1
						, UpdatedDate = @CurrentDate
						, UpdatedBy	= @RequestingUserId
					WHERE 
						(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId			
						AND DeletedDate IS NULL;
				END;
				-- IF EVENT IS INVITED AS EXTERNAL INVITEES AND INTERNAL INVITEES BOTH FOR USER
				-- IN CASE OF INTERNAL INVITEES (DATA ALREADY INSERTED INTO EventInvitees)
				ELSE IF ISNULL(@EventInviteesId,0) <> 0 
				BEGIN
					
					-- USING THE INTERNAL INVITEES INVITEEID, INSERT INTO ATTENDANCE
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent, SignUpDate, SignupBy)
					VALUES
						(@EventMetaId, @EventInviteesId, @UserId, @IsSignUped, @AcceptFlag, @CurrentDate
						,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
				END;

				ELSE
				BEGIN
					--INSERT INTO [dbo].[EventInvitees] 
					--(EventMetaId, InviteeType, InviteeCode, IsActive, CreatedBy, CreatedDate, JoinFrom)
					--OUTPUT inserted.EventInviteesId INTO @Tbl_external
					--VALUES (@EventMetaId, 'U', @UserId, 1, NULL, @CurrentDate, @JoinFrom );
					
					--SELECT @EventInviteesId = Id FROM @Tbl_external;
					
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId,  UserId, IsSignUped, SignUpDate, IsInWaitingList, SignupBy)
					VALUES
						(@EventMetaId, @UserId, @IsSignUped, @CurrentDate, 1
						,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
				END;
					
				IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
						JOIN
					ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
					Where EM.EventMetaId = @EventMetaId
					AND PT.IsEvaluationRequired = 1
					AND EM.DeletedDate IS NULL) 
				BEGIN
					-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
					IF EXISTS(SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
						BEGIN
							INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
							SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 1
						END
						ELSE
						BEGIN
							UPDATE Tryouts
							SET
								InviteStatus = 'J'
								, IsInWaitingList = 1
								, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
								, UpdatedDate = @CurrentDate
								, UpdatedBy	= @RequestingUserId
							WHERE
								EventMetaId = @EventMetaId
								AND UserId = @UserId
								AND DeletedDate IS NULL;
						END;
					END;
				END
					
				SET @MsgType='OK'
				SET @MsgText='You are queued in Waiting List at number '+ CAST((@InviteesInWaitCnt + 1) AS VARCHAR(10))
			
			END;
			ELSE
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Quota for the Event is already full.'
			END;
			
		END;
			-- EVENT ACCEPT CASE
		ELSE IF @AcceptFlag = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND ISNULL(IsSignUpRequired,0) = 0 AND DeletedDate Is NULL)
		BEGIN
			IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
							WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
							AND UserId = @UserId
							AND DeletedDate IS NULL)
			BEGIN
				UPDATE  [dbo].[InviteesAttendance]
				SET
					IsSignUped = @IsSignUped
					, AcceptEvent =  @AcceptFlag
					, SignUpDate = @CurrentDate
					, IsInWaitingList = 0
					, UpdatedDate = @CurrentDate
					, UpdatedBy	= @RequestingUserId
				WHERE 
					(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
					AND UserId = @UserId			
					AND DeletedDate IS NULL;
			END;
			ELSE IF ISNULL(@EventInviteesId,0) <> 0 
			BEGIN
				
				-- USING THE INTERNAL INVITEES INVITEEID, INSERT INTO ATTENDANCE
				INSERT INTO [dbo].[InviteesAttendance]
					(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent, SignUpDate)
				VALUES
					(@EventMetaId, @EventInviteesId, @UserId, @IsSignUped, @AcceptFlag, @CurrentDate);
			END;
			ELSE
			BEGIN
				--INSERT INTO [dbo].[EventInvitees] 
				--(EventMetaId, InviteeType, InviteeCode, IsActive, CreatedBy, CreatedDate, JoinFrom)
				--OUTPUT inserted.EventInviteesId INTO @Tbl_external
				--VALUES (@EventMetaId, 'U', @UserId, 1, NULL, @CurrentDate, @JoinFrom );
				
				--SELECT @EventInviteesId = Id FROM @Tbl_external;
				
				INSERT INTO [dbo].[InviteesAttendance]
					(EventMetaId, UserId, AcceptEvent, SignUpDate)
				VALUES
					(@EventMetaId, @UserId, @AcceptFlag, @CurrentDate);
			END;
				
			-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
			IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
					JOIN
				ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
				Where EM.EventMetaId = @EventMetaId
				AND PT.IsEvaluationRequired = 1
				AND EM.DeletedDate IS NULL) 
			BEGIN
				-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
				IF EXISTS(SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
				BEGIN
					IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
					BEGIN
						INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
						SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 0
					END
					ELSE
					BEGIN
						UPDATE Tryouts
						SET
							InviteStatus = 'J'
							, IsInWaitingList = 0
							, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
							, UpdatedDate = @CurrentDate
							, UpdatedBy	= @RequestingUserId
						WHERE
							EventMetaId = @EventMetaId
							AND UserId = @UserId
							AND DeletedDate IS NULL;
					END;
				END;
			END
	
			SET @MsgType='OK'
			SET @MsgText='Successful'
		END;
		ELSE IF @IsSignUped = 1 AND NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Event Is Not for SignUp'
		END;
		ELSE IF @AcceptFlag = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Event Is Not for Attend'
		END;
	
	END;
	--========= FOR INTERNAL INVITEES
	ELSE 
	BEGIN
	
		--========== CHECK IF USER IS Player Type or Not 
		IF EXISTS (SELECT 1 FROM [dbo].[UserInfo] UI WITH (NOLOCK)
						INNER JOIN [dbo].[EditionCategory] E WITH (NOLOCK)
							ON UI.EditionCategoryId = E.EditionCategoryId
						WHERE
							UI.UserId = @UserId
							AND E.ShortName = 'PL')
		BEGIN
			IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
						WHERE
							UserId = @UserId
							AND SportsId = @SportsId
							AND DeletedDate IS NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='You don''t have a Sports Profile for "' + (SELECT SportsName FROM [dbo].[SportsType] WITH (NOLOCK) WHERE SportsId = @SportsId) + '". Please add the sports profile';
				RETURN;
			END;
			
			-- register user as player of organization
			EXEC [dbo].[sp.OrgPlayer.Update]
			@ActionType  = 'ADD'
			,@UserId = @UserId
			,@OrganizationId = @OrganizationId
			,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT
		END;
		-- IF EVENT IS ORGANIZATION EVENT OR TEAM EVENT
		IF ISNULL(@IsOrganizationEvent,0) = 1 OR ISNULL(@IsTeamEvent,0) = 1 OR ISNULL(@EventInviteesId,0) <> 0
		BEGIN
			--===== CHECK IF USER ALREADY SIGNUPED/ ACCEPTED THE EVENT ======
			IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
					WHERE EventMetaId = @EventMetaId
					AND UserId = @UserId AND DeletedDate Is NULL
					AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1))
			BEGIN
				SET @MsgType='OK'
				SET @MsgText='User already signed up or accepted the event'
				RETURN;
			END;
			
			--===== Signup Required Event and User signuped then check max allowed number ========
			IF @IsSignUped = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] 
				WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
			BEGIN
				-- SELECTING MAXIMUM MEMBER ALLOWED FOR THE EVENT
				SELECT @MaxAllowed = MaxMemberAllowed 
				FROM 
					[dbo].[EventMeta] WITH (NOLOCK)
				WHERE 
					EventMetaId = @EventMetaId;
					
				SET @MaxAllowed = ISNULL(@MaxAllowed,0);
				
				--SELECTING TOTAL NUMBER OF USER SIGNUPED
				SELECT @InviteesCnt = COUNT(*) 
				FROM 
					[dbo].[InviteesAttendance] WITH (NOLOCK)
				WHERE 
					EventMetaId = @EventMetaId
					AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
					AND DeletedDate IS NULL;
					
				--SELECTING TOTAL NUMBER OF USER SIGNUPED IN WAITING LIST
				SELECT @InviteesInWaitCnt = COUNT(*) 
				FROM 
					[dbo].[InviteesAttendance] WITH (NOLOCK)
				WHERE 
					EventMetaId = @EventMetaId
					AND ISInWaitingList = 1
					AND DeletedDate IS NULL;
				
				-- IF USERS signed up is less than Maximum Member Allowed
				IF @InviteesCnt < @MaxAllowed
				BEGIN
					IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
							WHERE EventMetaId = @EventMetaId
							AND UserId = @UserId
							AND DeletedDate IS NULL)
					BEGIN
						UPDATE  [dbo].[InviteesAttendance]
						SET
							IsSignUped = @IsSignUped
							, AcceptEvent =  @AcceptFlag
							, SignUpDate = @CurrentDate
							, SignupBy = (CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)
							, IsInWaitingList = 0
							, UpdatedDate = @CurrentDate
							, UpdatedBy	= @RequestingUserId
						WHERE 
							EventMetaId = @EventMetaId
							AND UserId = @UserId			
							AND DeletedDate IS NULL;
					END;
					ELSE
					BEGIN
						INSERT INTO [dbo].[InviteesAttendance]
							(EventMetaId, UserId, IsSignUped, SignUpDate, SignupBy)
						VALUES
							( @EventMetaId, @UserId, @IsSignUped, @CurrentDate
							,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
					END;
					/*INSERT INTO [dbo].[InviteesAttendance]
							(EventMetaId, UserId, IsSignUped, SignUpDate)
					VALUES
						( @EventMetaId, @UserId, @IsSignUped, @CurrentDate);*/
									
					-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
					IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
								JOIN
							ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
							Where EM.EventMetaId = @EventMetaId
							AND PT.IsEvaluationRequired = 1
							AND EM.DeletedDate IS NULL) 
					BEGIN
						-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
						IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
						BEGIN
							IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
							BEGIN
								INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
								SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 0
							END
							ELSE
							BEGIN
								UPDATE Tryouts
								SET InviteStatus = 'J' 
								, UpdatedBy = @RequestingUserId
								, UpDatedDate = @CurrentDate
								, IsInWaitingList = 0
								, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
								WHERE 
									EventMetaId = @EventMetaId
									AND UserId = @UserID
									AND DeletedDate IS NULL;
							END;
						END;
					END
					SET @MsgType='OK'
					SET @MsgText='Successful'
				END;
				-- IF Waiting list is allowed and attendees are more than max allowed
				ELSE IF @InviteesCnt >= @MaxAllowed 
					AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1  
																AND WaitingListAllowed = 1 AND DeletedDate Is NULL)
				BEGIN
					IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
									WHERE EventMetaId = @EventMetaId
									AND UserId = @UserId
									AND DeletedDate IS NULL)
					BEGIN
						UPDATE  [dbo].[InviteesAttendance]
						SET
							IsSignUped = @IsSignUped
							, AcceptEvent =  @AcceptFlag
							, SignUpDate = @CurrentDate
							, SignupBy = (CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)
							, IsInWaitingList = 1
							, UpdatedDate = @CurrentDate
							, UpdatedBy	= @RequestingUserId
						WHERE 
							EventMetaId = @EventMetaId
							AND UserId = @UserId			
							AND DeletedDate IS NULL;
					END;
					ELSE
					BEGIN
						INSERT INTO [dbo].[InviteesAttendance]
							(EventMetaId, UserId, IsSignUped, SignUpDate, IsInWaitingList, SignupBy)
						VALUES
							( @EventMetaId, @UserId, @IsSignUped, @CurrentDate, 1
							,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
					END;
					/*INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId, UserId, IsSignUped, SignUpDate, IsInWaitingList)
					VALUES
						( @EventMetaId, @UserId, @IsSignUped, @CurrentDate, 1);	*/				
						
					-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
					IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
							JOIN
						ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
						Where EM.EventMetaId = @EventMetaId
						AND PT.IsEvaluationRequired = 1
						AND EM.DeletedDate IS NULL) 
					BEGIN
						-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
						IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
						BEGIN
							IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
							BEGIN
								INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
								SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @userId, 1
							END
							ELSE
							BEGIN
								UPDATE Tryouts
								SET InviteStatus = 'J' 
								, UpdatedBy = @RequestingUserId
								, UpDatedDate = @CurrentDate
								, IsInWaitingList = 1
								, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
								WHERE 
									EventMetaId = @EventMetaId
									AND UserId = @UserID
									AND DeletedDate IS NULL;
							END;
						END;
					END
						
					SET @MsgType='OK'
					SET @MsgText='You are queued in Waiting List at number '+ CAST((@InviteesInWaitCnt + 1) AS VARCHAR(10))
				
				END;
				ELSE
				BEGIN
					SET @MsgType='ERROR'
					SET @MsgText='Quota for the Event is already full.'
					RETURN;
				END;
				
				
				
			END;
			ELSE IF @AcceptFlag = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND ISNULL(IsSignUpRequired,0) = 0 AND DeletedDate Is NULL)
			BEGIN	
				IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
							WHERE EventMetaId = @EventMetaId
							AND UserId = @UserId
							AND DeletedDate IS NULL)
				BEGIN
					UPDATE  [dbo].[InviteesAttendance]
					SET
						IsSignUped = @IsSignUped
						, AcceptEvent =  @AcceptFlag
						, SignUpDate = @CurrentDate
						, SignupBy = (CASE WHEN @IsSignuped = 1 THEN @RequestingUserId ELSE NULL END)
						, IsInWaitingList = 0
						, UpdatedDate = @CurrentDate
						, UpdatedBy	= @RequestingUserId
					WHERE 
						EventMetaId = @EventMetaId
						AND UserId = @UserId			
						AND DeletedDate IS NULL;
				END;
				ELSE
				BEGIN
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId, UserId, IsSignUped, SignUpDate, SignupBy)
					VALUES
						( @EventMetaId, @UserId, @IsSignUped, @CurrentDate
						,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
				END;
				/*INSERT INTO [dbo].[InviteesAttendance]
					(EventMetaId, UserId, AcceptEvent, SignUpDate)
				VALUES
					( @EventMetaId, @UserId, @AcceptFlag, @CurrentDate);*/
				

				-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
				IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
						JOIN
					ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
					Where EM.EventMetaId = @EventMetaId
					AND PT.IsEvaluationRequired = 1
					AND EM.DeletedDate IS NULL) 
				BEGIN
					-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
					IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
						BEGIN
							
							INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
							SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 0
						END
						ELSE
						BEGIN
							UPDATE Tryouts
							SET InviteStatus = 'J' 
							, UpdatedBy = @RequestingUserId
							, UpDatedDate = @CurrentDate
							, IsInWaitingList = 0
							, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
							WHERE 
								EventMetaId = @EventMetaId
								AND UserId = @UserID
								AND DeletedDate IS NULL;
						END;
					END;
				END

					
				SET @MsgType='OK'
				SET @MsgText='Successful'
			END;
			ELSE IF @IsSignUped = 1 AND NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Event Is Not for SignUp'
				RETURN;
			END;
			ELSE IF @AcceptFlag = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
				BEGIN
					SET @MsgType='ERROR'
					SET @MsgText='Event Is Not for Attend'
					RETURN;
				END;
		END;
		ELSE IF (ISNULL(@EventInviteesId,0) = 0)
		BEGIN
		/*-- IF event is not invited to the User
		IF (@EventInviteesId IS NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Signup/Attend not allowed for this Event.'
			RETURN;
		END;*/
					
			--=========== CHECKING JOINED FORM INTERNAL INVITATIAON =============
			-- IF EVENT IS INVITED TO USER, HE CAN SIGNUP
			-- UPDATE IF DATA ALREADY EXIST
			IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId AND DeletedDate Is NULL
						AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1))
			BEGIN
				SET @MsgType='OK'
				SET @MsgText='User already signed up or accepted the event'
				RETURN;
			END;
			
			
			
			--==========
			IF @IsSignUped = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
			BEGIN
				-- SELECTING MAXIMUM MEMBER ALLOWED FOR THE EVENT
				SELECT @MaxAllowed = MaxMemberAllowed 
				FROM 
					[dbo].[EventMeta] WITH (NOLOCK)
				WHERE 
					EventMetaId = @EventMetaId;
					
				SET @MaxAllowed = ISNULL(@MaxAllowed,0);
					
				IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
						JOIN
					ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
					Where EM.EventMetaId = @EventMetaId
					AND PT.IsEvaluationRequired = 1
					AND EM.DeletedDate IS NULL) 
				BEGIN
					
					--SELECTING TOTAL INVITEES SIGNED UP
					SELECT @InviteesCnt = COUNT(*) 
					FROM 
						[dbo].[InviteesAttendance] WITH (NOLOCK)
					WHERE 
						(EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees] WITH (NOLOCK)
												WHERE EventMetaId = @EventMetaId AND InviteeType IN ('P','U') AND DeletedDate IS NULL)
							OR EventMetaId = @EventMetaId )
						AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
						AND DeletedDate IS NULL;
						
					--SELECTING TOTAL INVITEES SIGNED UP IN WAITING LIST
					SELECT @InviteesInWaitCnt = COUNT(*) 
					FROM 
						[dbo].[InviteesAttendance] WITH (NOLOCK)
					WHERE 
						(EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees] WITH (NOLOCK)
												WHERE EventMetaId = @EventMetaId AND InviteeType IN ('P','U') AND DeletedDate IS NULL)
							OR EventMetaId = @EventMetaId)
						AND ISInWaitingList = 1
						AND DeletedDate IS NULL;
				
				END;
				ELSE
				BEGIN				
					--SELECTING TOTAL INVITEES SIGNED UP
					SELECT @InviteesCnt = COUNT(*) 
					FROM 
						[dbo].[InviteesAttendance] WITH (NOLOCK)
					WHERE 
						(EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees] WITH (NOLOCK)
												WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL)
							OR EventMetaId = @EventMetaId)
						AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
						AND DeletedDate IS NULL;
						
					--SELECTING TOTAL INVITEES SIGNED UP IN WAITING LIST
					SELECT @InviteesInWaitCnt = COUNT(*) 
					FROM 
						[dbo].[InviteesAttendance] WITH (NOLOCK)
					WHERE 
						(EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees] WITH (NOLOCK)
												WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL)
							OR EventMetaId = @EventMetaId)
						AND ISInWaitingList = 1
						AND DeletedDate IS NULL;
				END;
				
				-- IF Invitees signed up is less than Maximum Member Allowed
				IF @InviteesCnt < @MaxAllowed
				BEGIN
					IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
							WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
							AND UserId = @UserId
							AND DeletedDate IS NULL)
					BEGIN
						UPDATE  [dbo].[InviteesAttendance]
						SET
							IsSignUped = @IsSignUped
							, AcceptEvent =  @AcceptFlag
							, SignUpDate = @CurrentDate
							, SignupBy = (CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)
							, IsInWaitingList = 0
							, UpdatedDate = @CurrentDate
							, UpdatedBy	= @UserId
						WHERE 
							(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
							AND UserId = @UserId			
							AND DeletedDate IS NULL;
					END;
					ELSE
					BEGIN
						INSERT INTO [dbo].[InviteesAttendance]
							(EventMetaId, UserId, IsSignUped, SignUpDate, SignupBy)
						VALUES
							(@EventMetaId, @UserId, @IsSignUped, @CurrentDate
							,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
					END;
					
					-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
					IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
								JOIN
							ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
							Where EM.EventMetaId = @EventMetaId
							AND PT.IsEvaluationRequired = 1
							AND EM.DeletedDate IS NULL) 
					BEGIN
						-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
						IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
						BEGIN
							IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
							BEGIN
								INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
								SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 0
							END
							ELSE
							BEGIN
								UPDATE Tryouts
								SET InviteStatus = 'J' 
								, UpdatedBy = @RequestingUserId
								, UpDatedDate = @CurrentDate
								, IsInWaitingList = 0
								, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
								WHERE 
									EventMetaId = @EventMetaId
									AND UserId = @UserID
									AND DeletedDate IS NULL;
							END;
						END;
					END
					SET @MsgType='OK'
					SET @MsgText='Successful'
				END;
				-- IF Invitees are greater than Max. Member allowed and Waiting list is allowed
				ELSE IF @InviteesCnt >= @MaxAllowed 
					AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1  
																AND WaitingListAllowed = 1 AND DeletedDate Is NULL)
				BEGIN
					IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
									WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
									AND UserId = @UserId
									AND DeletedDate IS NULL)
					BEGIN
						UPDATE  [dbo].[InviteesAttendance]
						SET
							IsSignUped = @IsSignUped
							, AcceptEvent =  @AcceptFlag
							, SignUpDate = @CurrentDate
							, SignupBy = (CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)
							, IsInWaitingList = 1
							, UpdatedDate = @CurrentDate
							, UpdatedBy	= @RequestingUserId
						WHERE 
							(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
							AND UserId = @UserId			
							AND DeletedDate IS NULL;
					END;
					ELSE
					BEGIN
						INSERT INTO [dbo].[InviteesAttendance]
							(EventMetaId, EventInviteesId, UserId, IsSignUped, SignUpDate, IsInWaitingList, SignupBy)
						VALUES
							(@EventMetaId, @EventInviteesId, @UserId, @IsSignUped, @CurrentDate, 1
							,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
					END;
						
					-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
					IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
							JOIN
						ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
						Where EM.EventMetaId = @EventMetaId
						AND PT.IsEvaluationRequired = 1
						AND EM.DeletedDate IS NULL) 
					BEGIN
						-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
						IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
						BEGIN
							IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
							BEGIN
								INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
								SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 1
							END
							ELSE
							BEGIN
								UPDATE Tryouts
								SET InviteStatus = 'J' 
								, UpdatedBy = @RequestingUserId
								, UpDatedDate = @CurrentDate
								, IsInWaitingList = 1
								, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
								WHERE 
									EventMetaId = @EventMetaId
									AND UserId = @UserID
									AND DeletedDate IS NULL;
							END;
						END;
					END
						
					SET @MsgType='OK'
					SET @MsgText='You are queued in Waiting List at number '+ CAST((@InviteesInWaitCnt + 1) AS VARCHAR(10))
				
				END;
				ELSE
				BEGIN
					SET @MsgType='ERROR'
					SET @MsgText='Quota for the Event is already full.'
					RETURN;
				END;
				
				
				
			END;
			ELSE IF @AcceptFlag = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND ISNULL(IsSignUpRequired,0) = 0 AND DeletedDate Is NULL)
			BEGIN
				IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
								WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
								AND UserId = @UserId
								AND DeletedDate IS NULL)
				BEGIN
					UPDATE  [dbo].[InviteesAttendance]
					SET
						IsSignUped = @IsSignUped
						, AcceptEvent =  @AcceptFlag
						, SignUpDate = @CurrentDate
						, SignupBy = (CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END)
						, IsInWaitingList = 0
						, UpdatedDate = @CurrentDate
						, UpdatedBy	= @RequestingUserId
					WHERE 
						(EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId			
						AND DeletedDate IS NULL;
				END;
				ELSE
				BEGIN
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId, EventInviteesId, UserId, AcceptEvent, SignUpDate, SignupBy)
					VALUES
						(@EventMetaId, @EventInviteesId, @UserId, @AcceptFlag, @CurrentDate
						,(CASE WHEN @IsSignUped = 1 THEN @RequestingUserId ELSE NULL END));
				END;

				-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
				IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
						JOIN
					ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
					Where EM.EventMetaId = @EventMetaId
					AND PT.IsEvaluationRequired = 1
					AND EM.DeletedDate IS NULL) 
				BEGIN
					-- ONLY PLAYER SHOULD INSERT INTO TYROUT TABLE
					IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK) JOIN EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId WHERE UI.UserId = @UserId AND EC.EditionCategoryName = 'Player' AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL)
					BEGIN
						IF NOT EXISTS(SELECT 1 FROM Tryouts WHERE EventMetaId = @EventMetaId AND UserId = @UserId)
						BEGIN
							INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy, IsInWaitingList)
							SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @RequestingUserId, 0
						END
						ELSE
						BEGIN
							UPDATE Tryouts
							SET InviteStatus = 'J' 
							, UpdatedBy = @RequestingUserId
							, UpDatedDate = @CurrentDate
							, IsInWaitingList = 0
							, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
							WHERE 
								EventMetaId = @EventMetaId
								AND UserId = @UserID
								AND DeletedDate IS NULL;
						END;
					END;
				END

					
				SET @MsgType='OK'
				SET @MsgText='Successful'
			END;
			ELSE IF @IsSignUped = 1 AND NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Event Is Not for SignUp'
				RETURN;
			END;
			ELSE IF @AcceptFlag = 1 AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Event Is Not for Attend'
				RETURN;
			END;
		END;
	END;
END;