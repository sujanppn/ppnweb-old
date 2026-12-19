/*
Created by:      Prashant
Created Date:    3/19/2015
Desc:            Update Data to [dbo].[EventMeta]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMeta.IndividualInsert]
	@OwnerOrganizationId  = 2
	,@OwnerUserID  = 3
	,@EventTypeId  = 5
	,@EventTitle = 'Test Cup Tournament 2015'
	,@EventDates = -- table input
	,@EventTimeZone = '-300'
	,@AllDayFlag = 0
	,@Description = 'Test'
	,@Remarks = ''
	,@Location = ''
	,@IsTeamEvent = 0
	,@EventStatusId = 1
	,@CheckAttendance = false
	,@CreatedBy = 3
	,@OpponentTeamId = null
	,@Opponent = ''
	,@IsPublicEvent = 0
	,@IsSignUpRequired = 1
	,@SignUpDueDate = '7/19/2015 12:00:00 AM'
	,@IsPublished = 0
	,@PublishedDate = '7/19/2015 4:45:50 AM'
	,@FeeAmount = 0
	,@MaxMemberAllowed = 100
	,@ReminderTime = '0'
	,@IsOrganizationEvent = 1
	,@WaitingListAllowed = 1
	,@VisibilityFlag = 1
	,@InviteeXML = '<INVITEES></INVITEES>'
	,@EventCoachesXML = '<EVENTCOACHES></EVENTCOACHES>'
	,@SeasonTeamId = 0
	,@ProgramTypeCode = 'TRYOUT'
	,@EmailInviteesXML = '<EMAILINVITEES><INVITEE>rupendraj@ppnsports.com</INVITEE><INVITEE>admin@radiantnepal.com</INVITEE><INVITEE>rupendra@radiantnepal.com</INVITEE></EMAILINVITEES>'
	,@AgeGroupId = null
	,@ProgramTemplateId = null
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 

*/

/*
Updated By: 	
Change Log Date: 
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.EventMeta.IndividualInsert]
(
	@OwnerOrganizationId INT = NULL
	,@SeasonId	INT = 0
	,@EventTypeId INT = NULL
	,@EventTitle VARCHAR(100) = NULL
	,@EventDates  UT_EventDate READONLY
	,@EventTimeZone VARCHAR(100) = NULL
	,@AllDayFlag BIT = NULL
	,@Description VARCHAR(MAX) = NULL
	,@Remarks VARCHAR(1000) = NULL			-- use as Event Notes
	,@LocationId BIGINT = NULL
	,@Location VARCHAR(600) = NULL
	,@IsTeamEvent BIT = NULL
	,@EventStatusId INT = NULL
	,@CheckAttendance BIT = NULL
	,@IsActive BIT = NULL
	,@UserId 	INT = NULL
	,@RequestingUserId INT
	,@IsPublicEvent BIT = NULL
	,@IsFeeRequired BIT = NULL
	,@IsSignUpRequired BIT = NULL
	,@SignUpDueDate DATETIME = NULL
	,@IsPublished BIT = NULL
	,@PublishedDate DATETIME = NULL
	,@FeeAmount MONEY = NULL
	,@MaxMemberAllowed INT = NULL
	,@ReminderTime VARCHAR(50) = NULL
	,@IsOrganizationEvent BIT = NULL
	,@WaitingListAllowed BIT = NULL
	,@VisibilityFlag BIT = NULL
	,@ReminderFlag BIT = NULL
	,@ParentEventId     BIGINT = 0
	,@InviteeXML XML
	,@EventCoachesXML XML
	,@EmailInviteesXML XML
	,@ProgramTypeCode	VARCHAR(20) = NULL
	,@AgeGroupId		INT = NULL
	,@ProgramTemplateId INT = NULL
	,@SeasonTeamId INT = 0
	,@OpponentTeamId INT = null
	,@Opponent VARCHAR(100) = NULL
	,@IsPrivate BIT =NULL
	,@ImportanceLevel CHAR(1) = NULL
	,@UnSubscribeFlag	BIT = 0
	,@OfferedSeasonId 	INT = 0 -- added on 11-May-2016
	,@OfferedSeasonTeamId 	INT = 0
	,@HasSurvey		BIT = 0
	,@SurveyId		INT = 0
	,@TournamentUrl	VARCHAR(500) = NULL
	,@IsExceptionUpdateOnly BIT = 0
	,@UserTimezone  VARCHAR(100) = NULL
	,@PlayerCanExecute	BIT = 0
	,@CreditCardFeesByInvitee BIT = 0
	,@TransactionFeesByInvitee BIT = 0
	,@DiscountIds VARCHAR(200) = ''
	,@EventImage VARCHAR(512) = ''
	,@AddNewInviteesInAllIndividualEvents BIT = 0
	,@EventImageRemove BIT = 0
	,@EventDocument	VARCHAR(500) = ''
	,@EventDocumentRemove BIT = 0
	,@EventDocumentName	VARCHAR(500) = ''
	,@SingleFeeForGroupEvent BIT = 0
	,@ReservationId  BIGINT = NULL
	,@RecurrenceEndDate DATETIME = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnGUID		VARCHAR(50) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	--Select @LocationId as LocationID1
	DECLARE @EventMetaOUTPUT UT_EventMetaId--TABLE (EventMetaId BIGINT);
	DECLARE @ParentEventId3 BIGINT, @PreSingleFeeForGroupEvent bit,@PreFeeAmount NUMERIC(12,2),@PreSurveyId INT
		,@Cnt1 INT,@Cnt2 INT, @IsTeamEventPrev BIT,@ParentEventMetaId BIGINT;
	
	IF @ReturnGUID IS NULL
		SET @ReturnGUID = ''
		
	SET @ReturnPrimaryID = ''

	IF @FeeAmount > 5000
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Event fee should not exceed 5000.'
		RETURN;
	END;
	
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[EventType] WHERE EventTypeId = @EventTypeId 
					AND LookUpName = 'program' 
					AND DeletedDate IS NULL)
	BEGIN
		SET @ProgramTypeCode = NULL;
	END;
	
	IF @SurveyId = 0
		SET @SurveyId = NULL;
					
	IF @SeasonId = 0
		SET @SeasonId = NULL;

	-- For Coach SeasonId is Must
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] WITH (NOLOCK)
				WHERE OrganizationId = @OwnerOrganizationId
				AND UserId = @UserId
				AND DeletedDate IS NULL)
	BEGIN
		IF @SeasonId IS NULL
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Please choose the season'
			RETURN(1);
		END;
	END;
	
	SET @EventTimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@EventTimeZone);
	
	SET @UserTimezone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@UserTimezone);
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	--DECLARE @StartDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@StartDate) 
	--DECLARE @EndDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@EndDate) 
	DECLARE @SignUpDueDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@SignUpDueDate) 
	DECLARE @MaxTryOutNumber INT;
	DECLARE @EventTypeName VARCHAR(40);
	DECLARE @ReturnPrimaryID1 VARCHAR(25);
	DECLARE @EventOwnerUserId INT, @PrevEventTypeId INT, @PrevSeasonTeamId INT, @PrevEventTypeName VARCHAR(40);
	DECLARE @OldRecurrenceException VARCHAR(1000);
	
	IF @SeasonTeamId = 0
		SET @SeasonTeamId = NULL;
	IF @OfferedSeasonId = 0
		SET @OfferedSeasonId = NULL;
	IF @OfferedSeasonTeamId = 0
		SET @OfferedSeasonTeamId = NULL;
		
	-- Selecting EventType
	SELECT @EventTypeName = LookUpName
	FROM 
		[dbo].[EventType] WITH (NOLOCK)
	WHERE 
		EventTypeId = @EventTypeId
		AND DeletedDate IS NULL;
		
	--SELECT * FROM @EventDates;
	PRINT 'MAN 1'	
	INSERT INTO [dbo].[EventMeta]
	(
		 [OwnerOrganizationId]
		,[OwnerUserID]
		,[SeasonId]
		,[EventTypeId]
		,[EventTitle]
		,[StartDate]
		,[EndDate]
		,[EventTimeZone]
		,[AllDayFlag]
		,[IsPrivate]
		,[ImportanceLevel]
		,[RecurrenceRule]
		,[RecurrenceID]
		,[RecurrenceException]
		,[Description]
		,[Remarks]
		,[Location]
		,[IsTeamEvent]
		,[EventStatusId]
		,[CheckAttendance]
		,[IsActive]
		,[CreatedBy]
		,[CreatedDate]
		,[IsPublicEvent]
		,[IsFeeRequired]
		,[IsSignUpRequired]
		,[SignUpDueDate]
		,[IsPublished]
		,[PublishedDate]
		,[FeeAmount]
		,[MaxMemberAllowed]
		,[ReminderTime]
		,[IsOrganizationEvent]
		,[WaitingListAllowed]
		,[VisibilityFlag]
		,[ReminderFlag]
		,[SeasonTeamId]
		,OpponentTeamId
		,[Opponent]
		,ProgramTypeCode
		,ProgramTemplateId
		,AgeGroupId
		, SurveyId
		,HasSurvey
		,PlayerCanExecute
		,CreditCardFeesByInvitee 
		,TransactionFeesByInvitee
		,EventImage
		,EventDocument
		,ParentEventId
		,EventDocumentName
		,SingleFeeForGroupEvent
		--,ReservationId
		,RecurrenceEndDate
	)
	 OUTPUT inserted.EventMetaId INTO @EventMetaOUTPUT
	SELECT 
		@OwnerOrganizationId
		,@UserId
		,@SeasonId
		,(CASE WHEN @EventTypeId = 0 THEN NULL ELSE @EventTypeId END)
		,@EventTitle
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,StartDate) 
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,EndDate) 
		,@EventTimeZone
		,@AllDayFlag
		,@IsPrivate
		,@ImportanceLevel
		,NULL
		,NULL
		,NULL
	--	,@RecurrenceException
		,@Description
		,@Remarks
		,(CASE WHEN IsNull(@LocationId,0)=0 THEN @Location ELSE '' END)
		,@IsTeamEvent
		,(CASE WHEN @EventStatusId = 0 THEN NULL ELSE @EventStatusId END)
		,@CheckAttendance
		,@IsActive
		,@RequestingUserId
		,@CurrentDate
		,@IsPublicEvent
		,@IsFeeRequired
		,@IsSignUpRequired
		,@SignUpDueDateUTC
		,@IsPublished
		,@PublishedDate
		,@FeeAmount
		,@MaxMemberAllowed
		,@ReminderTime
		,@IsOrganizationEvent
		,@WaitingListAllowed
		,@VisibilityFlag
		,@ReminderFlag
		,@SeasonTeamId
		,@OpponentTeamId
		,@Opponent
		,@ProgramTypeCode
		,CASE WHEN @ProgramTemplateId = 0 THEN NULL ELSE @ProgramTemplateId END
		,(CASE WHEN @AgeGroupId = 0 THEN NULL ELSE @AgeGroupId END)
		,@SurveyId
		,ISNULL(@HasSurvey,0)
		,ISNULL(@PlayerCanExecute,0)
		,ISNULL(@CreditCardFeesByInvitee,1)
		,ISNULL(@TransactionFeesByInvitee,0)
		,ISNULL(@EventImage, '')
		,ISNULL(@EventDocument, '')
		,NULL
		,@EventDocumentName
		,@SingleFeeForGroupEvent
		--,@ReservationId
		,@RecurrenceEndDate
	FROM
		@EventDates ORDER BY StartDate;
		
	--SELECT * FROM @EventMetaOUTPUT
	
	IF ISNULL(@ParentEventId,0) = 0
	BEGIN
		SET @ParentEventMetaId = (SELECT TOP 1 EventMetaId
						FROM 
							@EventMetaOUTPUT ORDER BY EventMetaId);
	END;
	ELSE
	BEGIN
		SET @ParentEventMetaId = @ParentEventId;
	END;
							
	SET @ReturnPrimaryID = @ParentEventMetaId
	SET @ReturnGUID =  (SELECT EventMetaGUID FROM EventMeta WHERE EventMetaId = @ParentEventMetaId)
	--== UPDATE ParentEventId to newly inserted Events						
	UPDATE
		E
	SET
		E.ParentEventId = @ParentEventMetaId
	FROM
		EventMeta E
	INNER JOIN
		@EventMetaOUTPUT E1
		ON E.EventMetaId = E1.EventMetaId
	WHERE
		E1.EventMetaId <> @ParentEventMetaId
	
	
	--update in case of appended series
	UPDATE
		E
	SET
		E.RecurrenceEndDate = @RecurrenceEndDate
	FROM
		EventMeta E
	WHERE
		(E.EventMetaId = @ParentEventMetaId
		OR E.ParentEventId = @ParentEventMetaId)
		AND RecurrenceEndDate IS NULL
		
	--===========
	UPDATE
		EventMeta
	SET
		ReservationId = @ReservationId
	WHERE
		EventMetaId = @ParentEventMetaId
	
	-- DISCOUNT CODE APPLIED TO EVENTS
	EXEC [dbo].[sp.DiscountAppliedToMultiEvents.UpdateBulk]
	@DiscountIds = @DiscountIds
	,@EventMetaId = @EventMetaOUTPUT
	,@RequestingUserId = @RequestingUserId
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	
	--======= FOR LOCATION
	IF @LocationId > 0
	BEGIN
		INSERT INTO [dbo].[EventMetaLocation]
		(	
			[EventMetaId]
			,[LocationId]
			,[CreatedBy]
			,[CreatedDate]
			
		)
		SELECT	EventMetaId
			,@LocationId
			,@RequestingUserId
			,@CurrentDate
		FROM
			@EventMetaOUTPUT;
	END

	--======= FOR TRYOUT
	IF @EventTypeName = 'program' AND @ProgramTypeCode = 'TRYOUT'
	BEGIN
		INSERT INTO [dbo].[TryoutEvent]
		(TryoutEventId, OfferedSeasonId, OfferedSeasonTeamId, CreatedDate)
		SELECT
		EventMetaId, @OfferedSeasonId, @OfferedSeasonTeamId, @CurrentDate FROM @EventMetaOUTPUT;
	END;
	
					
	-- FOR TOURNAMENT ONLY
	IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK) 
				WHERE EventTypeId = @EventTypeId 
				AND LookupName = 'tournament'
				AND DeletedDate IS NULL)
	BEGIN
		INSERT INTO [dbo].[EventTournament]
		( EventMetaId, TournamentUrl, CreatedDate)
		SELECT
		EventMetaId, @TournamentUrl, @CurrentDate FROM @EventMetaOUTPUT;
		
		-- IF SeasonTeamId is not null
		IF @SeasonTeamId IS NOT NULL
		BEGIN
			INSERT INTO [dbo].[GameRoster]
			(
				[GameRosterId]
				,[SeasonTeamId]
				,[RosterName]
				,[GameRosterStatus]
				,[RosterFormation]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT EventMetaId ,@SeasonTeamId
				,''
				,'N'
				,null
				,@RequestingUserId
				,@CurrentDate
			FROM 
				@EventMetaOUTPUT;
		
			/*EXEC [dbo].[sp.GameRoster.Update]
			@ActionType = 'ADD'
			,@GameRosterId  = @EventMetaId
			,@SeasonTeamId = @SeasonTeamId
			,@GameRosterStatus  = 'N'
			,@CreatedBy  = @RequestingUserId
			,@CreatedDate = @CurrentDate
			,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT*/
		END;
		
	END;
	
	--=========	ADDING EVENTNOTES == 06-OCT-2015 ===
	IF ISNULL(@Remarks,'') <> ''
	BEGIN
		INSERT INTO [dbo].[EventNotes]
		(
			[EventMetaId]
			,[EventNote]
			,[IsActive]
			,[CreatedBy]
			,[CreatedDate]
		)
		SELECT
			EventMetaId
			,@Remarks
			,@IsActive
			,@RequestingUserId
			,@CurrentDate
		FROM
			@EventMetaOUTPUT;
		
	END;
		
	IF @EventTypeName = 'game' 
		AND @SeasonTeamId IS NOT NULL
	BEGIN
		INSERT INTO [dbo].[GameRoster]
		(
			[GameRosterId]
			,[SeasonTeamId]
			,[RosterName]
			,[GameRosterStatus]
			,[RosterFormation]
			,[CreatedBy]
			,[CreatedDate]
		)
		SELECT EventMetaId ,@SeasonTeamId
			,''
			,'N'
			,null
			,@RequestingUserId
			,@CurrentDate
		FROM 
			@EventMetaOUTPUT;
		
		
	END;
	
	CREATE TABLE #TMPEventCoaches(ID INT IDENTITY(1,1),EventMetaId BIGINT, CoachId INT)
		
	CREATE TABLE #TMPInviteesEmail(ID INT IDENTITY(1,1),EventMetaId BIGINT,  InviteeEmail VARCHAR(200))
	Declare @duplicatePlayerInvitees VARCHAR(1000)
		
	
	--Email Inivitees
	IF @EmailInviteesXML IS NOT  NULL
	BEGIN
		INSERT INTO #TMPInviteesEmail(EventMetaId, InviteeEmail)
		SELECT E.EventMetaId,
			doc.col.value('.', 'nvarchar(200)') InviteeEmail
		FROM @EmailInviteesXML.nodes('/EMAILINVITEES/INVITEE') doc(col) 
		CROSS JOIN
			@EventMetaOUTPUT  E

	END;
	
	IF @InviteeXML IS NOT NULL 
	BEGIN
		PRINT 'MANOJ CHECK 1'
		EXEC [dbo].[sp.MultiEventInvitees.BulkInsert]
			@EventMetaId = @EventMetaOUTPUT
			,@ParentEventMetaId	= @ParentEventMetaId
			, @InviteeXML = @InviteeXML
			, @IsActive = 1
			, @CreatedBy  = @RequestingUserId
			, @CreatedDate  = @CurrentDate
			, @MsgType	 =	@MsgType OUTPUT
			, @MsgText	 =	@MsgText OUTPUT
			, @DeletedPlayerNames = @duplicatePlayerInvitees OUTPUT

		--PRINT CAST(@InviteeXML AS VARCHAR(MAX))
		PRINT 'MANOJ CHECK 2'
	END;
	
	IF @EventCoachesXML IS NOT NULL
	BEGIN
		INSERT INTO #TMPEventCoaches(EventMetaId,CoachId)
		SELECT E.EventMetaId,
			doc.col.value('.', 'INT') CoachId
		FROM @EventCoachesXML.nodes('/EVENTCOACHES/EVENTCOACH') doc(col)
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON (OC.CoachId = doc.col.value('.', 'INT'))
		CROSS JOIN
			@EventMetaOUTPUT  E
		LEFT  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		LEFT JOIN 
			ContractStatus CS 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		WHERE 
			OC.DeletedDate IS NULL
			AND ISNULL(CS.LookupName,'') <> 'releasedUserstatus';
		
	END
	
	-- INSERTING DATA INTO EventEmailInvitation (NEW INVITEES ONLY)
	INSERT INTO [dbo].[EventEmailInvitation]
	( OrganizationId
		,EventMetaId
		,InviteeEmail
		,InviteeStatus
		,IsSystemGenerated
		,ReferralLink
		,UserId
		,CreatedBy
		,CreatedDate
	)
	SELECT @OwnerOrganizationId, EventMetaId, InviteeEmail, 'P', 1, null, UI.UserId, @RequestingUserId, @CurrentDate
	FROM
		#TMPInviteesEmail T
	LEFT JOIN
		UserInfo UI ON T.InviteeEmail = UI.UserEmail AND UI.EmailVerified = 1 AND UI.DeletedDate IS NULL
	WHERE 
		InviteeEmail NOT IN (SELECT InviteeEmail FROM [dbo].[EventEmailInvitation] EE WITH (NOLOCK)
								INNER JOIN @EventMetaOUTPUT E
									ON EE.EventMetaId = E.EventMetaId
								WHERE  EE.DeletedDate IS NULL)
		
	--========= INSERTING NEW ADDED COACH INTO EVENTCOACH
	INSERT INTO [dbo].[EventCoach]
	(EventMetaId, CoachId, IsActive, CreatedBy, CreatedDate)
	SELECT T.EventMetaId, T.CoachId, 1, @RequestingUserId, GETUTCDATE()
	FROM 
		#TMPEventCoaches T
	LEFT JOIN 
		[dbo].[EventCoach] EC WITH (NOLOCK)
		ON T.CoachId = EC.CoachId
		AND EC.EventMetaId = T.EventMetaId
		AND EC.DeletedDate IS NULL
	WHERE EC.EventCoachId IS NULL
		
	SET @MsgType='OK'
	SET @MsgText='Event created successfully.'
		
END;
	