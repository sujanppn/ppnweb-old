
/*THIS PROCEDURE IS USED TO SAVE EVENTINVITEES IN EVENTATTENDANCE ( TO MARK USER IS SIGNUPED OR ACCEPTED THE EVENT)
@Created By: Manoj Kumar Shrestha
Created Date: 02-APR-2015
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100);
EXEC [dbo].[sp.EventSignUp.Update]
	@EventMetaId		 = 40982
	, @UserId  = 335
	,@RequestingUserId =335
	, @AcceptType = 'S'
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
--for paid event only after payment signup is done
--Incase of series individual event check payment from EventPaymentDtl table

*/

ALTER PROCEDURE [dbo].[sp.EventSignUp.Update]
(
	@EventMetaId			INT
	,@UserId				INT
	,@AcceptType			CHAR(1) -- 'A' for Accept, 'S' for Signup, 'W' for Waiting, 'I' for interest
	,@RequestingUserId		INT =  NULL
	,@MsgType				VARCHAR(10) =	NULL OUTPUT
	,@MsgText				VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @EventInviteesId INT = NULL, @IsParent BIT;
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @MaxAllowed INT, @InviteesCnt INT, @InviteesInWaitCnt INT;
	DECLARE @UserEmail VARCHAR(300), @JoinFrom VARCHAR(20);
	DECLARE @Tbl_external TABLE (Id INT);
	DECLARE @OrganizationId INT, @IsSignupRequired BIT;
	DECLARE @IsOrganizationEvent BIT, @IsTeamEvent BIT, @SeasonTeamId INT,@SeasonId INT, @FeeAmount NUMERIC(12,2);
	DECLARE @v_EventMetaId BIGINT, @SportsId INT, @ReturnPrimaryID INT, @IsRequestingUserCoach BIT;
	DECLARE @ParentEventId BIGINT, @SingleFeeForGroupEvent BIT, @EventFee NUMERIC(12,2);
	
	
	IF NOT EXISTS(SELECT 1 FROM [dbo].[EventMeta] WITH(NOLOCK) 
					WHERE EventMetaId = @EventMetaId AND DeletedDate Is NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Event does not exist.'
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM UserInfo UI WITH (NOLOCK)
				INNER JOIN
					EditionCategory EC WITH (NOLOCK)
					ON EC.EditionCategoryId = UI.EditionCategoryId
				WHERE
					EC.ShortName = 'co')
	BEGIN
		SET @IsRequestingUserCoach = 1
	END;
	ELSE
	BEGIN
		SET @IsRequestingUserCoach = 0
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
	
	---
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @Userid
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	
	--========== SELECTING OWNER ORGANIZATION ========= IS EVENT IS ORGANIZATION EVENT OR TEAM EVENT OR NONE
	SELECT @OrganizationId = OwnerOrganizationId, @IsOrganizationEvent = IsOrganizationEvent, @IsTeamEvent = IsTeamEvent
		, @SeasonTeamId = SeasonTeamId, @SeasonId = SeasonId, @IsSignupRequired = IsSignupRequired, @FeeAmount = FeeAmount,@ParentEventId = ParentEventId
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
		
	IF @ParentEventId IS NULL
		SET @ParentEventId = @EventMetaId
		
	-- Single Fee for Group Event is true (Only one payment is done for all the event) 
	-- so to mark logical payment (we actually do signup only) we just need to add event in payment detail table
	SELECT  @SingleFeeForGroupEvent = ISNULL(SingleFeeForGroupEvent,0), @EventFee = ISNULL(FeeAmount,0)
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @ParentEventId;
		
	-- IF Signle fee for Group Event Is true . 
	-- Logical payment
	IF @SingleFeeForGroupEvent = 1
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] WITH (NOLOCK)
						WHERE
							EventMetaId = @ParentEventId
							AND PaidBy = @UserId)
		BEGIN
			INSERT INTO EventPaymentDtl
			(EventPaymentId, EventMetaId, EventFee)
			SELECT EP.EventPaymentId, @EventMetaId, @EventFee 
			FROM 
				[dbo].[EventPayment] EP WITH (NOLOCK)
			LEFT JOIN
				dbo.EventPaymentDtl EPD
				ON EP.EventPaymentId = EPD.EventPaymentId
				AND EPD.EventMetaId = @EventMetaId
			WHERE
				EP.EventMetaId = @ParentEventId
				AND PaidBy = @UserId
				AND EPD.EventPaymentDtlId IS NULL;
		END;
	END;
		
	--==== ONLY ADMIN COACH OF ORGANIZAITON OR SELF CAN SIGNUP FOR EVENT
	IF @RequestingUserId <> @UserId
	BEGIN
		IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) <> 1 AND 
			([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) <> 'Org_Admin' 
			AND @IsParent <> 1
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Unauthorized access. Only admin coach, parent or self can signup the event.'
			RETURN;
		END;
	END;	
		
		
	SELECT @SportsId = DefaultSportsId
	FROM
		[dbo].[OrganizationInfo] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId;
		
	--================
	IF ISNULL(@AcceptType,'') = ''  
	BEGIN
		IF @IsSignupRequired = 1 
			SET @AcceptType = 'S'
		ELSE
			SET @AcceptType = 'A'
	END;
		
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
		
	--SELECTING TOTAL NUMBER OF USER SIGNUPED IN WAITING LIST
	SELECT @InviteesInWaitCnt = COUNT(*) 
	FROM 
		[dbo].[InviteesAttendance] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND ISInWaitingList = 1
		AND DeletedDate IS NULL;
		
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
			INSERT INTO [dbo].[PlayerDraft]
			( UserId, SportsId, DraftPositionId,CreatedDate)
			VALUES
			(@UserId, @SportsId
				, (SELECT TOP 1 PositionId FROM [dbo].[Position] WITH (NOLOCK) WHERE SportsId = @SportsId AND DeletedDate IS NULL), @CurrentDate)
		
			/*SET @MsgType='ERROR'
			SET @MsgText='You don''t have a Sports Profile for "' + (SELECT SportsName FROM [dbo].[SportsType] WITH (NOLOCK) WHERE SportsId = @SportsId) + '". Please add the sports profile';
			RETURN;*/
		END;
		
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
			
		--select @ReturnPrimaryID as playerid1
		END;
		ELSE
		BEGIN
			SELECT @ReturnPrimaryID = PlayerId FROM [dbo].[OrgPlayer] WITH (NOLOCK)
				WHERE
					UserId = @UserId
					AND OrganizationId = @OrganizationId
					AND DeletedDate IS NULL
		END;
		
		--select @ReturnPrimaryID as playerid2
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
	
	--========== CHECK IF USER IS Coach Type or Not 
	IF EXISTS (SELECT 1 FROM [dbo].[UserInfo] UI WITH (NOLOCK)
					INNER JOIN [dbo].[EditionCategory] E WITH (NOLOCK)
						ON UI.EditionCategoryId = E.EditionCategoryId
					WHERE
						UI.UserId = @UserId
						AND E.ShortName = 'CO')
	BEGIN
				
		IF NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
						WHERE
							UserId = @UserId
							AND OrganizationId = @OrganizationId
							AND DeletedDate IS NULL)
		BEGIN
			-- register user as Coach of organization
			
			EXEC [dbo].[sp.OrganizationCoach.Update]
			@ActionType  = 'ADD'
			,@CoachId = 0
			,@UserId = @UserId
			,@OrganizationId = @OrganizationId
			,@SportsId = @SportsId
			,@AvailableId = 1
			,@IsActive = 1
			,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT
			
		END;
							
	END;
	
	--=========== FOR EXTERNAL INVITEES OR EMAIL INVITEES =======	
	/*IF EXISTS (SELECT 1 FROM [dbo].[EventEmailInvitation] WITH (NOLOCK) 
				WHERE EventMetaId = @EventMetaId AND InviteeEmail = @UserEmail AND DeletedDate IS NULL)
		OR EXISTS (SELECT 1 FROM [dbo].[EventSubscribe] WITH (NOLOCK)
				WHERE  EventMetaId = @EventMetaId AND UserId = @UserId AND DeletedDate IS NULL)*/
	BEGIN
					
		IF  @AcceptType IN  ('S','A')
		BEGIN
		
			--=========== CHECKING JOINED FORM INTERNAL INVITATIAON =============
			IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId AND DeletedDate Is NULL
						AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
						)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Already signed up or accepted the event'
				RETURN;
			END;
			
			IF @AcceptType= 'S' AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
			BEGIN
				print 'manoj1'									
				IF @InviteesCnt >= @MaxAllowed
				BEGIN
					SET @MsgType='ERROR'
					SET @MsgText='Quota is already saturated'
					RETURN;
				END;								
				-- IF Invitees signed up is less than Maximum Member Allowed
				ELSE
				BEGIN
					IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
								WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
								AND UserId = @UserId
								AND DeletedDate IS NULL)
					BEGIN
						UPDATE  [dbo].[InviteesAttendance]
						SET
							IsSignUped = 1
							, AcceptEvent =  0
							, SignUpDate = @CurrentDate
							, SignupBy = (CASE WHEN @AcceptType = 'S' THEN @RequestingUserId ELSE NULL END)
							, AttendanceFlag = (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
							, AttendanceDate = (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END)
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
						-- FEE IS REQUIRED THEN FIRST PLAYER HAVE TO PAY
						IF @FeeAmount  > 0
						BEGIN
							IF EXISTS (SELECT 1 FROM dbo.EventPayment
										WHERE
											EventMetaId = @EventMetaId
											AND PaidBy = @UserId)
								OR EXISTS (SELECT 1 FROM
											dbo.EventPayment EP
											INNER JOIN
												dbo.EventPaymentDtl EPD
											ON EP.EventPaymentId = EPD.EventPaymentId
											WHERE
												EP.PaidBy = @UserId
												AND EPD.EventMetaId = @EventMetaId)
							BEGIN
								INSERT INTO [dbo].[InviteesAttendance]
									(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent, SignUpDate,SignupBy, AttendanceFlag, AttendanceDate)
								VALUES
									(@EventMetaId, @EventInviteesId, @UserId, 1, 0, @CurrentDate
									,(CASE WHEN @AcceptType = 'S' THEN @RequestingUserId ELSE NULL END)
									, (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
									,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END));
							END;	
						END
						ELSE  -- SIGN UP ONLY
						BEGIN
							INSERT INTO [dbo].[InviteesAttendance]
								(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent, SignUpDate,SignupBy, AttendanceFlag, AttendanceDate)
							VALUES
								(@EventMetaId, @EventInviteesId, @UserId, 1, 0, @CurrentDate
								,(CASE WHEN @AcceptType = 'S' THEN @RequestingUserId ELSE NULL END)
								, (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
								,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END));
						END;
					END;
					ELSE																			
					BEGIN
						-- FEE IS REQUIRED THEN FIRST PLAYER HAVE TO PAY
						IF @FeeAmount  > 0
						BEGIN
							IF EXISTS (SELECT 1 FROM dbo.EventPayment
										WHERE
											EventMetaId = @EventMetaId
											AND PaidBy = @UserId)
								OR EXISTS (SELECT 1 FROM
											dbo.EventPayment EP
											INNER JOIN
												dbo.EventPaymentDtl EPD
											ON EP.EventPaymentId = EPD.EventPaymentId
											WHERE
												EP.PaidBy = @UserId
												AND EPD.EventMetaId = @EventMetaId)
							BEGIN
								INSERT INTO [dbo].[InviteesAttendance]
									(EventMetaId,  UserId, IsSignUped, AcceptEvent, SignUpDate,SignupBy, AttendanceFlag, AttendanceDate)
								VALUES
									(@EventMetaId, @UserId, 1, 0, @CurrentDate
									,(CASE WHEN @AcceptType = 'S' THEN @RequestingUserId ELSE NULL END) 
									, (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
									,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END));
							END;
						END;
						ELSE
						BEGIN
							INSERT INTO [dbo].[InviteesAttendance]
								(EventMetaId,  UserId, IsSignUped, AcceptEvent, SignUpDate,SignupBy, AttendanceFlag, AttendanceDate)
							VALUES
								(@EventMetaId, @UserId, 1, 0, @CurrentDate
								,(CASE WHEN @AcceptType = 'S' THEN @RequestingUserId ELSE NULL END) 
								, (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
								,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END));
						END;
					END;
					
						
					
									
					SET @MsgType='OK'
					SET @MsgText='Successful'
				END;
								
			END;
			-- for Event Accept
			ELSE IF @AcceptType = 'A' AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND ISNULL(IsSignUpRequired,0) = 0 AND DeletedDate Is NULL)
			BEGIN
				IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
								WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
								AND UserId = @UserId
								AND DeletedDate IS NULL)
				BEGIN
					UPDATE  [dbo].[InviteesAttendance]
					SET
						IsSignUped = 0
						, AcceptEvent =  1
						, SignUpDate = @CurrentDate
						, AttendanceFlag = (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
						, AttendanceDate = (CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END)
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
						(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent, SignUpDate,UpdatedBy, AttendanceFlag, AttendanceDate)
					VALUES
						(@EventMetaId, @EventInviteesId, @UserId, 0, 1, @CurrentDate,@RequestingUserId
						,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
						,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END));
				END;
				ELSE
				BEGIN
					
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId, UserId, AcceptEvent, SignUpDate,SignUpBy, AttendanceFlag, AttendanceDate)
					VALUES
						(@EventMetaId, @UserId, 1, @CurrentDate, @RequestingUserId
						,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN 1 ELSE 0 END)
						,(CASE WHEN @IsRequestingUserCoach = 1 AND @RequestingUserId <> @UserId THEN @CurrentDate ELSE NULL END));
				END;
				
				
				SET @MsgType='OK'
				SET @MsgText='Successful'
			END;
			ELSE IF @AcceptType = 'S' AND NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 0 AND DeletedDate Is NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Event Is Not for SignUp'
			END;
			ELSE IF @AcceptType = 'A' AND EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE EventMetaId = @EventMetaId AND IsSignUpRequired = 1 AND DeletedDate Is NULL)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Event Is Not for Attend'
			END;
			IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
				INNER JOIN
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
						INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
						SELECT @eventMetaId, @userId,[dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId),'J', GETUTCDATE(), @userId, 0
					END
					ELSE
					BEGIN
						UPDATE Tryouts
						SET
							InviteStatus = 'J'
							, IsInWaitingList = 0
							, TryoutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId)
							, UpdatedDate = @CurrentDate
							, UpdatedBy	= @UserId
						WHERE
							EventMetaId = @EventMetaId
							AND UserId = @UserId
							AND DeletedDate IS NULL;
					END;
				END;
			END
		END;
		-- Waiting list for the event
		ELSE IF  @AcceptType = 'W'
		BEGIN 
			--=========== checking if user already signuped =============
			IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId AND DeletedDate Is NULL
						AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
						)
			BEGIN
				SET @MsgType='OK'
				SET @MsgText='Already signed up or accepted the event'
				RETURN;
			END;
			--=========== user already in waitin list =============
			ELSE IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId AND DeletedDate Is NULL
						AND ISNULL(IsInWaitingList,0) = 1
						)
			BEGIN
				SET @MsgType='OK'
				SET @MsgText='Already in waiting list for the event'
				RETURN;
			END;
			
			IF @InviteesCnt >= @MaxAllowed
			BEGIN
				IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
							WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
							AND UserId = @UserId
							AND DeletedDate IS NULL)
				BEGIN
					UPDATE  [dbo].[InviteesAttendance]
					SET
						IsInWaitingList = 1
						, AcceptEvent =  0
						, IsSignUped = 0
						,WaitedDate = @CurrentDate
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
						(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent,IsInWaitingList, WaitedDate, SignupBy)
					VALUES
						(@EventMetaId, @EventInviteesId, @UserId, 0, 0,1, @CurrentDate, @RequestingUserId  );
				END;
				ELSE																			
				BEGIN
					
					INSERT INTO [dbo].[InviteesAttendance]
						(EventMetaId,  UserId, IsSignUped, AcceptEvent,IsInWaitingList, WaitedDate, SignupBy)
					VALUES
						(@EventMetaId, @UserId, 0, 0,1, @CurrentDate, @RequestingUserId );
				END;

			END;
			ELSE
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Seat is available'
				RETURN;
			END;
			
			SET @MsgType='OK'
			SET @MsgText='Successful'
		END;
		-- only interested for event
		ELSE IF  @AcceptType = 'I'
		BEGIN 
			--=========== checking if user already signuped =============
			IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId AND DeletedDate Is NULL
						AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
						)
			BEGIN
				SET @MsgType='OK'
				SET @MsgText='Already signed up or accepted the event'
				RETURN;
			END;
			--=========== user already in waitin list =============
			ELSE IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId AND DeletedDate Is NULL
						AND ISNULL(IsInWaitingList,0) = 1
						)
			BEGIN
				SET @MsgType='OK'
				SET @MsgText='Already in waiting list for the event'
				RETURN;
			END;
			--=========== user already in waitin list =============
			ELSE IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance] WITH (NOLOCK)
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId AND DeletedDate Is NULL
						AND ISNULL(IsInterested,0) = 1
						)
			BEGIN
				SET @MsgType='OK'
				SET @MsgText='Already interested for the event'
				RETURN;
			END;
			
			
			IF EXISTS (SELECT 1 FROM [dbo].[InviteesAttendance]
						WHERE (EventInviteesId = @EventInviteesId OR EventMetaId = @EventMetaId)
						AND UserId = @UserId
						AND DeletedDate IS NULL)
			BEGIN
				UPDATE  [dbo].[InviteesAttendance]
				SET
					IsInWaitingList = 0
					, AcceptEvent =  0
					, IsSignUped = 0
					,IsInterested = 1
					,InterestedDate = @CurrentDate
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
					(EventMetaId, EventInviteesId, UserId, IsSignUped, AcceptEvent,IsInterested, InterestedDate, SignupBy)
				VALUES
					(@EventMetaId, @EventInviteesId, @UserId, 0, 0,1, @CurrentDate, @RequestingUserId  );
			END;
			ELSE																			
			BEGIN
				
				INSERT INTO [dbo].[InviteesAttendance]
					(EventMetaId,  UserId, IsSignUped, AcceptEvent,IsInterested, InterestedDate, SignupBy)
				VALUES
					(@EventMetaId, @UserId, 0, 0,1, @CurrentDate, @RequestingUserId );
			END;
				
			
							
			SET @MsgType='OK'
			SET @MsgText='Successful'
			
		END;
		
		
		--**************************************
		--**************************************
		--**************************************
		--========== CHECK IF USER IS Player Type or Not 
		/*IF EXISTS (SELECT 1 FROM [dbo].[UserInfo] UI WITH (NOLOCK)
						INNER JOIN [dbo].[EditionCategory] E WITH (NOLOCK)
							ON UI.EditionCategoryId = E.EditionCategoryId
						WHERE
							UI.UserId = @UserId
							AND E.ShortName = 'PL')
			AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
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
		END;*/
		
	
	END;
	
END;