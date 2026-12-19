
/*
-- FOR Event Individual insert
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.RecurrenceEvent.Save]
	@ActionType = 'UPDATE'
	,@EventMetaId = 817605
	,@AgeGroupId = null
	,@OwnerOrganizationId  = 2
	,@RequestingUserId  = 1517
	,@SeasonId = 14190
	,@EventTypeId  = 1016
	,@UserId = 1517
	,@EventDates = ''
	,@IsCopyEvent = 0
	,@EventTitle = 'amrit - new service 1'
	,@ProductShortName	='hello 1'
	,@ProductShortDescription = 'hello 2'
	,@StartDate = '2020-03-19T08:00:00'
	,@EndDate = '2020-03-19T09:00:00'
	,@EventTimeZone = 'Central Standard Time'
	,@AllDayFlag = 0
	,@RecurrenceRule = ''
	,@RecurrenceID = 0
	,@RecurrenceException = ''
	,@Description = ''
	,@Remarks = ''
	,@LocationId = null
	,@Location = null
	,@IsTeamEvent = 0
	,@EventStatusId = 1
	,@UserTimeZone = 345
	,@CheckAttendance = false
	,@Opponent = ''
	,@IsPublicEvent = 1
	,@IsSignUpRequired = 1
	,@SignUpDueDate = null
	,@IsPublished = 0
	,@PublishedDate = '2020-03-16'
	,@FeeAmount = 0
	,@MaxMemberAllowed = 100
	,@ReminderTime = '120'
	,@IsOrganizationEvent = 0
	,@WaitingListAllowed = 1
	,@VisibilityFlag = 1
	,@InviteeXML = '<INVITEES></INVITEES>'
	,@EventCoachesXML = '<EVENTCOACHES></EVENTCOACHES>'
	,@SeasonTeamId = null
	,@ProgramTypeCode = 'BENCHMARK'
	,@EmailInviteesXML = '<EMAILINVITEES></EMAILINVITEES>'
	,@ProgramTemplateId = null
	,@DiscountIds = ''
	,@EventDocumentName	= null
	,@SingleFeeForGroupEvent = null
	,@RecurrenceEndDate = null
--	,@ReturnPrimaryID = '' OUTPUT
--	,@ReturnGUID = '' OUTPUT
--	,@MsgType =	@MsgType OUTPUT
--	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 
*/
/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.RecurrenceEvent.Save]
	@ActionType = 'UPDATE'
	,@EventMetaId = 3089
	,@OwnerOrganizationId  = 2
	,@RequestingUserId  = 3
	,@SeasonId = 51
	,@EventTypeId  = 12
	,@EventDates = ''
	,@IsCopyEvent = 0
	,@EventTitle = '3rd one'
	,@StartDate = '7/18/2017 9:15:00 PM'
	,@EndDate = '7/19/2017 10:15:00 PM'
	,@EventTimeZone = 'Central Standard Time'
	,@AllDayFlag = 0
	,@RecurrenceRule = ''
	,@RecurrenceID = 0
	,@RecurrenceException = ''
	,@Description = 'Test'
	,@Remarks = ''
	,@LocationId = 6
	,@Location = ''
	,@IsTeamEvent = 0
	,@EventStatusId = 1
	,@CheckAttendance = false
	,OpponentTeamId = null
	,@Opponent = ''
	,@IsPublicEvent = 0
	,@IsSignUpRequired = 1
	,@SignUpDueDate = '7/19/2017 12:00:00 AM'
	,@IsPublished = 0
	,@PublishedDate = '7/19/2017 4:45:50 AM'
	,@FeeAmount = 0
	,@MaxMemberAllowed = 100
	,@ReminderTime = '0'
	,@IsOrganizationEvent = 1
	,@WaitingListAllowed = 1
	,@VisibilityFlag = 1
	,@InviteeXML = '<INVITEES></INVITEES>'
	,@EventCoachesXML = '<EVENTCOACHES></EVENTCOACHES>'
	,@SeasonTeamId = 0
	,@ProgramTypeCode = 'BENCHMARK'
	,@EmailInviteesXML = ''
	,@AgeGroupId = 0
	,@ProgramTemplateId = ''
	,@DiscountIds = ''
	,@EventDocumentName	= ''
	,@SingleFeeForGroupEvent = 0
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 
-- 
*/
ALTER PROCEDURE [dbo].[sp.RecurrenceEvent.Save] 
(
  @ActionType                           VARCHAR(10)
  ,@EventMetaId                         INT = 0
  ,@OwnerOrganizationId                 INT = NULL
  ,@SeasonId                            INT = 0
  ,@EventTypeId                         INT = NULL
  ,@EventTitle                          VARCHAR(100) = NULL
  ,@StartDate                           DATETIME = NULL
  ,@EndDate                             DATETIME = NULL
  ,@ProductShortName					VARCHAR(200) = NULL
  ,@ProductShortDescription				VARCHAR(200) = NULL
  ,@EventDates                          XML = NULL
  ,@EventTimeZone                       VARCHAR(100) = NULL
  ,@AllDayFlag                          BIT = NULL
  ,@DisableCashCheck					BIT = NULL
  ,@RecurrenceRule                      VARCHAR(1000) = NULL
  ,@RecurrenceID                        INT = NULL
  ,@RecurrenceException                 VARCHAR(MAX) = NULL
  ,@Description                         VARCHAR(MAX) = NULL
  ,@Remarks                             VARCHAR(MAX) = NULL -- use as Event Notes
  ,@LocationId                          BIGINT = NULL --added to track LocationId
  ,@Location                            VARCHAR(600) = NULL
  ,@IsTeamEvent                         BIT = NULL
  ,@EventStatusId                       INT = NULL
  ,@CheckAttendance                     BIT = NULL
  ,@IsActive                            BIT = NULL
  ,@UserId								INT
  ,@RequestingUserId                    INT
  ,@IsPublicEvent                       BIT = NULL
  ,@IsFeeRequired                       BIT = NULL
  ,@IsSignUpRequired                    BIT = NULL
  ,@SignUpDueDate                       DATETIME = NULL
  ,@IsPublished                         BIT = NULL
  ,@PublishedDate                       DATETIME = NULL
  ,@FeeAmount                           MONEY = NULL
  ,@MaxMemberAllowed                    INT = NULL
  ,@ReminderTime                        VARCHAR(50) = NULL
  ,@IsOrganizationEvent                 BIT = NULL
  ,@WaitingListAllowed                  BIT = NULL
  ,@VisibilityFlag                      BIT = NULL
  ,@ReminderFlag                        BIT = NULL
  ,@InviteeXML                          XML
  ,@EventCoachesXML                     XML
  ,@EmailInviteesXML                    XML
  ,@ProgramTypeCode                     VARCHAR(20) = NULL
  ,@AgeGroupId                          INT = NULL
  ,@ProgramTemplateId                   INT = NULL
  ,@SeasonTeamId                        INT = 0
  ,@OpponentTeamId                            INT = NULL
  ,@Opponent                            VARCHAR(100) = NULL
  ,@IsCopyEvent                         BIT = NULL
  ,@IsPrivate                           BIT = NULL
  ,@ImportanceLevel                     CHAR(1) = NULL
  ,@UnSubscribeFlag                     BIT = 0
  ,@HasSurvey                           BIT = 0
  ,@SurveyId                            INT = 0
  ,@TournamentUrl                       VARCHAR(500) = NULL
  ,@OfferedSeasonId                     INT = 0 -- added on 11-May-2016 (for Tryout only)
  ,@OfferedSeasonTeamId                 INT = 0
  ,@IsExceptionUpdateOnly               BIT = 0
  ,@UserTimezone                        VARCHAR(100) = NULL
  ,@PlayerCanExecute                    BIT = 0
  ,@CreditCardFeesByInvitee             BIT = 0
  ,@TransactionFeesByInvitee            BIT = 0
  ,@DiscountIds                         VARCHAR(200) = ''
  ,@ParentEventId                       BIGINT = 0
  ,@EventImage                          VARCHAR(512) = ''
  ,@AddNewInviteesInAllIndividualEvents BIT = 0
  ,@EventImageRemove                    BIT = 0
  ,@EventDocument                       VARCHAR(512) = ''
  ,@EventDocumentRemove                 BIT = 0
  ,@DeleteAllIndividualEvents           BIT = 0
  ,@UpdateSeriesIndividual              BIT = 0
  ,@EventDocumentName                   VARCHAR(500) = ''
  ,@SingleFeeForGroupEvent              BIT = 0
  ,@ReservationId                       BIGINT = NULL
  ,@RecurrenceEndDate					DATETIME = NULL
  ,@ReturnPrimaryID                     VARCHAR(25) = NULL OUTPUT
  ,@ReturnGUID                          VARCHAR(50) = NULL OUTPUT
  ,@MsgType                             VARCHAR(10) = NULL OUTPUT
  ,@MsgText                             VARCHAR(100) = NULL OUTPUT)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
    SET NOCOUNT ON;

    DECLARE @PrimaryEventId   BIGINT,           @PrimaryEventGUID VARCHAR(50), @cnt INT = 1;
	DECLARE @SeasonStartDate DATE, @SeasonEndDate DATE

    IF @SurveyId = 0
        SET @SurveyId = NULL;
	IF @ReservationId = 0
		SET @ReservationId = NULL;
	
	IF  ISNULL(@ReservationId,0) <> 0
	BEGIN
		IF ISNULL(@LocationId,0) = 0
		BEGIN
			SET @ReturnPrimaryID  = ''
			SET @ReturnGUID  = ''
			SET @MsgType  = 'ERROR'
			SET @MsgText  = 'Location not selected'
			RETURN;
		END;
		ELSE		
		BEGIN
			IF NOT EXISTS (SELECT 1
						FROM 
							Reservation R WITH (NOLOCK)
						INNER JOIN
							Station S WITH (NOLOCK)
							ON S.StationId = R.StationId
						INNER JOIN
							Location L WITH (NOLOCK)
							ON L.LocationId = S.LocationId
						WHERE
							R.ReservationId = @ReservationId
							AND L.LocationId = @LocationId)
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'Please choose the valid loaction for the resevation.'
				RETURN;
			END;
		END;
	END;
	
	-- IF RequestingUserId is coach 
	IF EXISTS (SELECT 1 FROM OrganizationCoach WHERE UserId = @RequestingUserId AND DeletedDate IS NULL)
	BEGIN
		SELECT @SeasonStartDate = SeasonStartDate, @SeasonEndDate = SeasonEndDate 
		FROM	
			OrgSeason OS
		WHERE	
			OS.SeasonId = @SeasonId
			AND OS.DeletedDate IS NULL;
			
		IF @RecurrenceEndDate IS NOT NULL
		BEGIN
			IF @RecurrenceEndDate > @SeasonEndDate
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'Event dates should be within Season Start Date and End Date.'
				RETURN;
			END;
		END;
		ELSE
		BEGIN
			IF @EndDate > @SeasonEndDate
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'Event dates should be within Season Start Date and End Date.'
				RETURN;
			END;
		END;
		
		IF @StartDate < @SeasonStartDate
		BEGIN
			SET @ReturnPrimaryID  = ''
			SET @ReturnGUID  = ''
			SET @MsgType  = 'ERROR'
			SET @MsgText  = 'Event dates should be within Season Start Date and End Date.'
			RETURN;
		END;
	
	END;
	
	
    IF @IsCopyEvent = 1    AND ISNULL(@RecurrenceRule, '') <> ''
	BEGIN
		
		BEGIN TRANSACTION Individual_Event

		SELECT @EventImage = EventImage
		FROM   [dbo].[EventMeta] WITH (NOLOCK)
		WHERE  EventMetaId = @EventMetaId;

		SET  @RecurrenceEndDate = NULL
		
		SELECT T.C.value('StartDate[1]', 'DATETIME') AS StartDate,
			   T.C.value('EndDate[1]', 'DATETIME')   AS EndDate
		INTO   #Tmp_EventDates
		FROM   @EventDates.nodes('/ArrayOfRecurringEventDates/RecurringEventDates') T(C)
		--WHERE  T.C.value('StartDate[1]', 'DATETIME') <= DATEADD(DD,1, @RecurrenceEndDate);
		
		--SELECT 'MA1', * FROM #Tmp_EventDates
		DECLARE @TmpDates AS UT_EventDate;
		
		
		--SELECT 'MA2',* FROM @TmpDates
		IF @ActionType = 'ADD'
		BEGIN
		 print 'barahi1'
		 
			INSERT INTO @TmpDates 
			SELECT * FROM #Tmp_EventDates --where startdate  <= DATEADD(DD,1, @RecurrenceEndDate);
		
			EXEC [dbo].[sp.EventMeta.IndividualInsert]
			@OwnerOrganizationId = @OwnerOrganizationId,
			@SeasonId = @SeasonId,
			@EventTypeId = @EventTypeId,
			@EventTitle = @EventTitle,
			@ProductShortName = @ProductShortName,
			@ProductShortDescription = @ProductShortDescription,
			@EventDates = @TmpDates,
			@EventTimeZone = @EventTimeZone,
			@AllDayFlag = @AllDayFlag,
			@DisableCashCheck = @DisableCashCheck,
			@Description = @Description,
			@Remarks = @Remarks,
			@LocationId = @LocationId,
			@Location = @Location,
			@IsTeamEvent = @IsTeamEvent,
			@EventStatusId = @EventStatusId,
			@CheckAttendance = @CheckAttendance,
			@IsActive = @IsActive,
			@UserId = @UserId,
			@ParentEventId = @ParentEventId,
			@RequestingUserId = @RequestingUserId,
			@IsPublicEvent = @IsPublicEvent,
			@IsFeeRequired = @IsFeeRequired,
			@IsSignUpRequired = @IsSignUpRequired,
			@SignUpDueDate = @SignUpDueDate,
			@IsPublished = @IsPublished,
			@PublishedDate = @PublishedDate,
			@FeeAmount = @FeeAmount,
			@MaxMemberAllowed = @MaxMemberAllowed,
			@ReminderTime = @ReminderTime,
			@IsOrganizationEvent = @IsOrganizationEvent,
			@WaitingListAllowed = @WaitingListAllowed,
			@VisibilityFlag = @VisibilityFlag,
			@ReminderFlag = @ReminderFlag,
			@InviteeXML = @InviteeXML,
			@EventCoachesXML = @EventCoachesXML,
			@EmailInviteesXML = @EmailInviteesXML,
			@ProgramTypeCode = @ProgramTypeCode,
			@AgeGroupId = @AgeGroupId,
			@ProgramTemplateId = @ProgramTemplateId,
			@SeasonTeamId = @SeasonTeamId,
			@OpponentTeamId = @OpponentTeamId,
			@Opponent = @Opponent,
			@IsPrivate = @IsPrivate,
			@ImportanceLevel = @ImportanceLevel,
			@UnSubscribeFlag = @UnSubscribeFlag,
			@HasSurvey = @HasSurvey,
			@SurveyId = @SurveyId,
			@TournamentUrl = @TournamentUrl,
			@OfferedSeasonId = @OfferedSeasonId,
			@OfferedSeasonTeamId = @OfferedSeasonTeamId,
			@IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
			@UserTimezone = @UserTimezone,
			@PlayerCanExecute = @PlayerCanExecute,
			@CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
			@TransactionFeesByInvitee = @TransactionFeesByInvitee,
			@EventImage = @EventImage,
			@EventImageRemove = @EventImageRemove,
			@EventDocument = @EventDocument,
			@EventDocumentRemove = @EventDocumentRemove,
			@DiscountIds = @DiscountIds,
			@AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
			@SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
			@ReservationId = @ReservationId,
			@RecurrenceEndDate = @RecurrenceEndDate,
			@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
			@ReturnGUID = @ReturnGUID OUTPUT,
			@MsgType = @MsgType OUTPUT,
			@MsgText = @MsgText OUTPUT
			
			--SET @ReturnPrimaryID = @ReturnPrimaryID
			--SET @ReturnGUID = @ReturnGUID
			
			IF ISNULL(@MsgType, '') = 'ERROR'
			BEGIN
				IF @@TRANCOUNT > 0
					ROLLBACK TRANSACTION Individual_Event;

				RETURN;
			END;
			
			COMMIT TRANSACTION Individual_Event;
		END;
		ELSE IF  @ActionType = 'UPDATE'
		BEGIN
			-- ALREADY A PART OF INDIVIDUAL SERIES
			IF EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId AND ParentEventId IS NOT NULL)
			OR EXISTS (SELECT 1 FROM EventMeta WHERE ParentEventId = @EventMetaId AND DeletedDate IS NULL)
			BEGIN
				SET @ReturnPrimaryID  = ''
				SET @ReturnGUID  = ''
				SET @MsgType  = 'ERROR'
				SET @MsgText  = 'This event is already part of individual Series';
				IF @@TRANCOUNT > 0
					ROLLBACK TRANSACTION Individual_Event;
				RETURN;
			END;
			
			-- update the current Event
			EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
			@ActionType = 'UPDATE',
			@EventMetaId = @EventMetaId,
			@OwnerOrganizationId = @OwnerOrganizationId,
			@SeasonId = @SeasonId,
			@EventTypeId = @EventTypeId,
			@EventTitle = @EventTitle,
			@ProductShortName = @ProductShortName,
			@ProductShortDescription = @ProductShortDescription,
			@StartDate = @StartDate,
			@EndDate = @EndDate,
			@EventTimeZone = @EventTimeZone,
			@AllDayFlag = @AllDayFlag,
			@DisableCashCheck = @DisableCashCheck,
			@RecurrenceRule = NULL,
			@RecurrenceID = @RecurrenceID,
			@RecurrenceException = @RecurrenceException,
			@Description = @Description,
			@Remarks = @Remarks,
			@LocationId = @LocationId,
			@Location = @Location,
			@IsTeamEvent = @IsTeamEvent,
			@EventStatusId = @EventStatusId,
			@CheckAttendance = @CheckAttendance,
			@IsActive = @IsActive,
			@UserId = @UserId,
			@RequestingUserId = @RequestingUserId,
			@IsPublicEvent = @IsPublicEvent,
			@IsFeeRequired = @IsFeeRequired,
			@IsSignUpRequired = @IsSignUpRequired,
			@SignUpDueDate = @SignUpDueDate,
			@IsPublished = @IsPublished,
			@PublishedDate = @PublishedDate,
			@FeeAmount = @FeeAmount,
			@MaxMemberAllowed = @MaxMemberAllowed,
			@ReminderTime = @ReminderTime,
			@IsOrganizationEvent = @IsOrganizationEvent,
			@WaitingListAllowed = @WaitingListAllowed,
			@VisibilityFlag = @VisibilityFlag,
			@ReminderFlag = @ReminderFlag,
			@InviteeXML = @InviteeXML,
			@EventCoachesXML = @EventCoachesXML,
			@EmailInviteesXML = @EmailInviteesXML,
			@ProgramTypeCode = @ProgramTypeCode,
			@AgeGroupId = @AgeGroupId,
			@ProgramTemplateId = @ProgramTemplateId,
			@SeasonTeamId = @SeasonTeamId,
			@OpponentTeamId = @OpponentTeamId,
			@Opponent = @Opponent,
			@IsPrivate = @IsPrivate,
			@ImportanceLevel = @ImportanceLevel,
			@UnSubscribeFlag = @UnSubscribeFlag,
			@HasSurvey = @HasSurvey,
			@SurveyId = @SurveyId,
			@TournamentUrl = @TournamentUrl,
			@OfferedSeasonId = @OfferedSeasonId,
			@OfferedSeasonTeamId = @OfferedSeasonTeamId,
			@IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
			@UserTimezone = @UserTimezone,
			@PlayerCanExecute = @PlayerCanExecute,
			@CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
			@TransactionFeesByInvitee = @TransactionFeesByInvitee,
			@EventImage = @EventImage,
			@EventImageRemove = @EventImageRemove,
			@EventDocument = @EventDocument,
			@EventDocumentRemove = @EventDocumentRemove,
			@DeleteAllIndividualEvents = @DeleteAllIndividualEvents,
			@DiscountIds = @DiscountIds,
			@ParentEventId = NULL,
			@AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
			@UpdateSeriesIndividual = @UpdateSeriesIndividual,
			@EventDocumentName = @EventDocumentName,
			@SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
			@ReservationId = @ReservationId,
			@RecurrenceEndDate = @RecurrenceEndDate,
			@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
			@ReturnGUID = @ReturnGUID OUTPUT,
			@MsgType = @MsgType OUTPUT,
			@MsgText = @MsgText OUTPUT
				
			-- FOR REST OF THE SERIES INDIVIDUAL
			SET @ParentEventId = @EventMetaId;
			
			-- DATE SERIES
			INSERT INTO @TmpDates 
			SELECT * FROM #Tmp_EventDates where startdate  <> @StartDate;
			
			EXEC [dbo].[sp.EventMeta.IndividualInsert]
			@OwnerOrganizationId = @OwnerOrganizationId,
			@SeasonId = @SeasonId,
			@EventTypeId = @EventTypeId,
			@EventTitle = @EventTitle,
			@EventDates = @TmpDates,
			@EventTimeZone = @EventTimeZone,
			@AllDayFlag = @AllDayFlag,
			@DisableCashCheck = @DisableCashCheck,
			@Description = @Description,
			@Remarks = @Remarks,
			@LocationId = @LocationId,
			@Location = @Location,
			@IsTeamEvent = @IsTeamEvent,
			@EventStatusId = @EventStatusId,
			@CheckAttendance = @CheckAttendance,
			@IsActive = @IsActive,
			@UserId = @UserId,
			@ParentEventId = @ParentEventId,
			@RequestingUserId = @RequestingUserId,
			@IsPublicEvent = @IsPublicEvent,
			@IsFeeRequired = @IsFeeRequired,
			@IsSignUpRequired = @IsSignUpRequired,
			@SignUpDueDate = @SignUpDueDate,
			@IsPublished = @IsPublished,
			@PublishedDate = @PublishedDate,
			@FeeAmount = @FeeAmount,
			@MaxMemberAllowed = @MaxMemberAllowed,
			@ReminderTime = @ReminderTime,
			@IsOrganizationEvent = @IsOrganizationEvent,
			@WaitingListAllowed = @WaitingListAllowed,
			@VisibilityFlag = @VisibilityFlag,
			@ReminderFlag = @ReminderFlag,
			@InviteeXML = @InviteeXML,
			@EventCoachesXML = @EventCoachesXML,
			@EmailInviteesXML = @EmailInviteesXML,
			@ProgramTypeCode = @ProgramTypeCode,
			@AgeGroupId = @AgeGroupId,
			@ProgramTemplateId = @ProgramTemplateId,
			@SeasonTeamId = @SeasonTeamId,
			@OpponentTeamId = @OpponentTeamId,
			@Opponent = @Opponent,
			@IsPrivate = @IsPrivate,
			@ImportanceLevel = @ImportanceLevel,
			@UnSubscribeFlag = @UnSubscribeFlag,
			@HasSurvey = @HasSurvey,
			@SurveyId = @SurveyId,
			@TournamentUrl = @TournamentUrl,
			@OfferedSeasonId = @OfferedSeasonId,
			@OfferedSeasonTeamId = @OfferedSeasonTeamId,
			@IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
			@UserTimezone = @UserTimezone,
			@PlayerCanExecute = @PlayerCanExecute,
			@CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
			@TransactionFeesByInvitee = @TransactionFeesByInvitee,
			@EventImage = @EventImage,
			@EventImageRemove = @EventImageRemove,
			@EventDocument = @EventDocument,
			@EventDocumentRemove = @EventDocumentRemove,
			@DiscountIds = @DiscountIds,
			@AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
			@SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
			@ReservationId = @ReservationId,
			@RecurrenceEndDate = @RecurrenceEndDate,
			@ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
			@ReturnGUID = @ReturnGUID OUTPUT,
			@MsgType = @MsgType OUTPUT,
			@MsgText = @MsgText OUTPUT
			
			--SET @ReturnPrimaryID = @ReturnPrimaryID
			--SET @ReturnGUID = @ReturnGUID
			
			
			IF @MsgType = 'ERROR' --OR @MsgType IS NULL
			BEGIN
				--INSERT INTO ERRORLOG (errorManual) values ('recurrenceEvent after ERROR NULL');
				IF @@TRANCOUNT > 0
					ROLLBACK TRANSACTION Individual_Event;

				RETURN;
			END;
			
			COMMIT TRANSACTION Individual_Event;
		
		END;
		/*BEGIN
			-- get start date and end date for individual event
			DECLARE @v_StartDate DATETIME,
					@v_EndDate   DATETIME				

			-- cursor declaration
			DECLARE DateCursor CURSOR FOR
			  SELECT StartDate,
					 EndDate
			  FROM   #Tmp_EventDates;

			-- cursor open
			OPEN DateCursor;

			FETCH NEXT FROM DateCursor INTO @v_StartDate, @v_EndDate

			-- while loop to create individual event
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF @ActionType = 'UPDATE'
					AND ISNULL(@EventMetaId, 0) <> 0
					AND @StartDate = @v_StartDate
					AND @EndDate = @v_Enddate
				BEGIN
					EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
					  @ActionType = @ActionType,
					  @EventMetaId = @EventMetaId,
					  @SeasonId = @SeasonId,
					  @OwnerOrganizationId = @OwnerOrganizationId,
					  @EventTypeId = @EventTypeId,
					  @EventTitle = @EventTitle,
					  @StartDate = @StartDate,
					  @EndDate = @EndDate,
					  @EventTimeZone = @EventTimeZone,
					  @AllDayFlag = @AllDayFlag,
					  @RecurrenceRule = NULL,
					  @RecurrenceID = NULL,
					  @RecurrenceException = NULL,
					  @Description = @Description,
					  @Remarks = @Remarks,
					  @LocationId = @LocationId,
					  @Location = @Location,
					  @IsTeamEvent = @IsTeamEvent,
					  @EventStatusId = @EventStatusId,
					  @CheckAttendance = @CheckAttendance,
					  @IsActive = @IsActive,
					  @UserId = @UserId ,
					  @RequestingUserId = @RequestingUserId,
					  @IsPublicEvent = @IsPublicEvent,
					  @IsFeeRequired = @IsFeeRequired,
					  @IsSignUpRequired = @IsSignUpRequired,
					  @SignUpDueDate = @SignUpDueDate,
					  @IsPublished = @IsPublished,
					  @PublishedDate = @PublishedDate,
					  @FeeAmount = @FeeAmount,
					  @MaxMemberAllowed = @MaxMemberAllowed,
					  @ReminderTime = @ReminderTime,
					  @IsOrganizationEvent = @IsOrganizationEvent,
					  @WaitingListAllowed = @WaitingListAllowed,
					  @VisibilityFlag = @VisibilityFlag,
					  @ReminderFlag = @ReminderFlag,
					  @InviteeXML = @InviteeXML,
					  @EventCoachesXML = @EventCoachesXML,
					  @EmailInviteesXML = @EmailInviteesXML,
					  @ProgramTypeCode = @ProgramTypeCode,
					  @AgeGroupId = @AgeGroupId,
					  @ProgramTemplateId = @ProgramTemplateId,
					  @SeasonTeamId = @SeasonTeamId,
					  @Opponent = @Opponent,
					  @IsPrivate = @IsPrivate,
					  @ImportanceLevel = @ImportanceLevel,
					  @UnSubscribeFlag = @UnSubscribeFlag,
					  @HasSurvey = @HasSurvey,
					  @SurveyId = @SurveyId,
					  @TournamentUrl = @TournamentUrl,
					  @OfferedSeasonId = @OfferedSeasonId,
					  @OfferedSeasonTeamId = @OfferedSeasonTeamId,
					  @IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
					  @UserTimezone = @UserTimezone,
					  @PlayerCanExecute = @PlayerCanExecute,
					  @CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
					  @TransactionFeesByInvitee = @TransactionFeesByInvitee,
					  @EventImage = @EventImage,
					  @EventImageRemove = @EventImageRemove,
					  @EventDocument = @EventDocument,
					  @EventDocumentRemove = @EventDocumentRemove,
					  @DeleteAllIndividualEvents = @DeleteAllIndividualEvents,
					  @ParentEventId = @ParentEventId,
					  @DiscountIds = @DiscountIds,
					  @AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
					  @UpdateSeriesIndividual = @UpdateSeriesIndividual,
					  @EventDocumentName = @EventDocumentName,
					  @SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
					  @RecurrenceEndDate = @RecurrenceEndDate,
					  @ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
					  @ReturnGUID = @ReturnGUID OUTPUT,
					  @MsgType = @MsgType OUTPUT,
					  @MsgText = @MsgText OUTPUT

					IF ISNULL(@ParentEventId, 0) = 0
					BEGIN
						SET @ParentEventId = @ReturnPrimaryID;
						SET @PrimaryEventGUID = @ReturnGUID;
					END;
				END;
				

				IF ISNULL(@MsgType, '') = 'ERROR'
				BEGIN
					ROLLBACK TRANSACTION Individual_Event;

					RETURN;
				END;
					
				SET @cnt = @cnt + 1;

				FETCH NEXT FROM DateCursor INTO @v_StartDate, @v_EndDate
			END;

			CLOSE DateCursor;

			DEALLOCATE DateCursor;

			COMMIT TRANSACTION Individual_Event;

			SET @ReturnPrimaryID = @ParentEventId
			SET @ReturnGUID = @PrimaryEventGUID
		END;*/
    END;
    ELSE
	BEGIN
		
		
		EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
		  @ActionType = @ActionType,
		  @EventMetaId = @EventMetaId,
		  @OwnerOrganizationId = @OwnerOrganizationId,
		  @SeasonId = @SeasonId,
		  @EventTypeId = @EventTypeId,
		  @EventTitle = @EventTitle,
		  @ProductShortName = @ProductShortName,
		  @ProductShortDescription = @ProductShortDescription,
		  @StartDate = @StartDate,
		  @EndDate = @EndDate,
		  @EventTimeZone = @EventTimeZone,
		  @AllDayFlag = @AllDayFlag,
		  @DisableCashCheck = @DisableCashCheck,
		  @RecurrenceRule = @RecurrenceRule,
		  @RecurrenceID = @RecurrenceID,
		  @RecurrenceException = @RecurrenceException,
		  @Description = @Description,
		  @Remarks = @Remarks,
		  @LocationId = @LocationId,
		  @Location = @Location,
		  @IsTeamEvent = @IsTeamEvent,
		  @EventStatusId = @EventStatusId,
		  @CheckAttendance = @CheckAttendance,
		  @IsActive = @IsActive,
		  @UserId = @UserId,
		  @RequestingUserId = @RequestingUserId,
		  @IsPublicEvent = @IsPublicEvent,
		  @IsFeeRequired = @IsFeeRequired,
		  @IsSignUpRequired = @IsSignUpRequired,
		  @SignUpDueDate = @SignUpDueDate,
		  @IsPublished = @IsPublished,
		  @PublishedDate = @PublishedDate,
		  @FeeAmount = @FeeAmount,
		  @MaxMemberAllowed = @MaxMemberAllowed,
		  @ReminderTime = @ReminderTime,
		  @IsOrganizationEvent = @IsOrganizationEvent,
		  @WaitingListAllowed = @WaitingListAllowed,
		  @VisibilityFlag = @VisibilityFlag,
		  @ReminderFlag = @ReminderFlag,
		  @InviteeXML = @InviteeXML,
		  @EventCoachesXML = @EventCoachesXML,
		  @EmailInviteesXML = @EmailInviteesXML,
		  @ProgramTypeCode = @ProgramTypeCode,
		  @AgeGroupId = @AgeGroupId,
		  @ProgramTemplateId = @ProgramTemplateId,
		  @SeasonTeamId = @SeasonTeamId,
		  @OpponentTeamId = @OpponentTeamId,
		  @Opponent = @Opponent,
		  @IsPrivate = @IsPrivate,
		  @ImportanceLevel = @ImportanceLevel,
		  @UnSubscribeFlag = @UnSubscribeFlag,
		  @HasSurvey = @HasSurvey,
		  @SurveyId = @SurveyId,
		  @TournamentUrl = @TournamentUrl,
		  @OfferedSeasonId = @OfferedSeasonId,
		  @OfferedSeasonTeamId = @OfferedSeasonTeamId,
		  @IsExceptionUpdateOnly = @IsExceptionUpdateOnly,
		  @UserTimezone = @UserTimezone,
		  @PlayerCanExecute = @PlayerCanExecute,
		  @CreditCardFeesByInvitee = @CreditCardFeesByInvitee,
		  @TransactionFeesByInvitee = @TransactionFeesByInvitee,
		  @EventImage = @EventImage,
		  @EventImageRemove = @EventImageRemove,
		  @EventDocument = @EventDocument,
		  @EventDocumentRemove = @EventDocumentRemove,
		  @DeleteAllIndividualEvents = @DeleteAllIndividualEvents,
		  @DiscountIds = @DiscountIds,
		  @ParentEventId = @ParentEventId,
		  @AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents,
		  @UpdateSeriesIndividual = @UpdateSeriesIndividual,
		  @EventDocumentName = @EventDocumentName,
		  @SingleFeeForGroupEvent = @SingleFeeForGroupEvent,
		  @ReservationId = @ReservationId,
		  @RecurrenceEndDate = @RecurrenceEndDate,
		  @ReturnPrimaryID = @ReturnPrimaryID OUTPUT,
		  @ReturnGUID = @ReturnGUID OUTPUT,
		  @MsgType = @MsgType OUTPUT,
		  @MsgText = @MsgText OUTPUT
		  
		 
	END;
 END; 
