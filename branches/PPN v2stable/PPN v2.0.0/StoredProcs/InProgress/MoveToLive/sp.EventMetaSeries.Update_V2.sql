/*
Created by:      Manoj Kumar Shrestha
Created Date:    13-Sep-2017
Desc:            Update Data to [dbo].[EventMeta]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMetaSeries.Update_v2]
 @EventTimeZone = 'Central Standard Time',
 @EventMetaId = 4545,
 @EventTitle =  'Mobile IndSeries 3' ,
 @OwnerOrganizationId =  2 ,
 @EventTypeId = 5,
 @ProgramTypeCode =  'EVALUATION' ,
 @ProgramTemplateId = 195,
 @AllDayFlag = 0,
 @StartDate =  '2/19/2017 8:00 AM' ,
 @EndDate =  '02/19/2017 9:00 AM' ,
 @IsTeamEvent = false,
 @SeasonTeamId = 0,
 @EventStatusId = 1,
 @Location = null,
 @Description =  '' ,
 @CheckAttendance = false,
@RecurrenceID = 0,
 @RecurrenceRule = null,
 @RecurrenceException = null,
 @Remarks =  '' ,
 @IsSignUpRequired = true,
 @SignUpDueDate = null,
 @IsPublicEvent = false,
 @IsPublished = false,
 @PublishedDate = null,
 @FeeAmount = 10,
 @VisibilityFlag = true,
 @MaxMemberAllowed = 70,
 @IsOrganizationEvent = false,
 @WaitingListAllowed = true,
 @ReminderTime = 0,
@EventCoachesXML ='',
 @EmailInviteesXML = '',
 @InviteeXML = '',
 @OpponentTeamId = null,
 @Opponent = ''  ,
@AgeGroupId = 0,
 @IsPrivate = false,
 @ImportanceLevel = ''   ,
  @SurveyId = 0,
 @HasSurvey = false,
 @TournamentUrl =''   ,
 @OfferedSeasonId = 0,
 @OfferedSeasonTeamId = null,
 @LocationId = NULL  ,
 @UserTimezone ='345',
 @CreditCardFeesByInvitee = true,
 @TransactionFeesByInvitee = true,
 @EventImage = ''  ,
 @EventImageRemove = false,
 @PlayerCanExecute = true,
 @AddNewInviteesInAllIndividualEvents = false,
 @EventDocument =  '' ,
 @EventDocumentRemove = false,
 @IsExceptionUpdateOnly = false,
 @SeasonId =  51 ,
 @DiscountIds = '',
 @ActionType =  'UPDATE' ,
@UpdateSeriesIndividual = true
,@RequestingUserid = 3

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 


*/

/*
Updated By: 
Change Log Date: 12-Sep-2017
Desc: new version check
*/


ALTER PROCEDURE [dbo].[sp.EventMetaSeries.Update_V2]
(
	@ActionType VARCHAR(10)
	,@EventMetaId INT = 0
	,@OwnerOrganizationId INT = NULL
	,@SeasonId	INT = 0
	,@EventTypeId INT = NULL
	,@EventTitle VARCHAR(100) = NULL
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventTimeZone VARCHAR(100) = NULL
	,@AllDayFlag BIT = NULL
	,@RecurrenceRule VARCHAR(1000) = NULL
	,@RecurrenceID INT = NULL
	,@RecurrenceException VARCHAR(MAX) = NULL
	,@Description VARCHAR(MAX) = NULL
	,@Remarks VARCHAR(1000) = NULL			-- use as Event Notes
	,@LocationId BIGINT = NULL
	,@Location VARCHAR(600) = NULL
	,@IsTeamEvent BIT = NULL
	,@EventStatusId INT = NULL
	,@CheckAttendance BIT = NULL
	,@IsActive BIT = NULL
	,@UserId	 INT = NULL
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
	,@ParentEventId BIGINT = 0
	,@EventImage VARCHAR(512) = ''
	,@AddNewInviteesInAllIndividualEvents BIT = 0
	,@EventDocumentName	VARCHAR(500) = ''
	,@SingleFeeForGroupEvent BIT = 0
	,@EventImageRemove BIT = 0
	,@EventDocument	VARCHAR(500) = ''
	,@EventDocumentRemove BIT = 0
	,@DeleteAllIndividualEvents BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnGUID		VARCHAR(50) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @ReturnPrimaryID1 VARCHAR(25), @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @EventMeta UT_EventMetaId
	DECLARE @PreSingleFeeForGroupEvent BIT,@SurveyId2 INT,@SurveyId1 INT,@FeeAmount2 NUMERIC(12,2), @FeeAmount1 NUMERIC(12,2)
	
	DECLARE @PreEventTypeId INT, @PreEventTitle VARCHAR(100), @PreStartDate DATETIME, @PreEndDate DATETIME
	,@PreEventTimeZone VARCHAR(200), @PreDescription VARCHAR(MAX), @PreRemarks VARCHAR(MAX)
	,@PreIsTeamEvent BIT, @PreEventStatusId INT, @PreCheckAttendance BIT, @PreIsFeeRequired BIT
	,@PreIsSignUpRequired BIT , @PreFeeAmount NUMERIC(17,2) , @PreMaxMemberAllowed INT, @PreIsOrganizationEvent BIT
	,@PreWaitingListAllowed BIT, @PreSeasonTeamId INT,@PreOpponentTeamId INT, @PreOpponent VARCHAR(100), @PreProgramTypeCode VARCHAR(10)
	,@PreProgramTemplateId INT ,@PreAgeGroupId INT, @PreSurveyId INT, @PreHasSurvey BIT, @PrePlayerCanExecute BIT
	,@PreCreditCardFeesByInvitee BIT, @PreTransactionFeesByInvitee BIT
	,@PreEventImage VARCHAR(512), @PreEventDocument VARCHAR(500), @PreSeasonId INT, @PreAllDayFlag BIT
	,@StartTimeDiff INT, @EndTimeDiff INT, @PreLocationId INT, @PreIsPrivate BIT, @PreImportanceLevel CHAR(1)
	,@PreIsPublicEvent BIT, @PreEventDocumentName VARCHAR(500);
				
	DECLARE @IsEventTypeIdChanged BIT = 1, @IsEventTitleChanged BIT = 1, @IsStartDateChanged BIT = 1, @IsEndDateChanged BIT = 1
	,@IsEventTimeZoneChanged BIT = 1, @IsDescriptionChanged BIT = 1, @IsRemarksChanged BIT = 1
	,@IsTeamEventChanged BIT = 1, @IsEventStatusIdChanged BIT = 1, @IsCheckAttendanceChanged BIT = 1, @IsFeeRequiredChanged BIT = 1
	,@IsSignUpRequiredChanged BIT = 1 , @IsFeeAmountChanged BIT = 1 , @IsMaxMemberAllowedChanged BIT = 1
	,@IsOrganizationEventChanged BIT = 1,@IsWaitingListAllowedChanged BIT = 1, @IsSeasonTeamIdChanged BIT = 1
	,@IsOpponentTeamIdChanged BIT = 1 ,@IsOpponentChanged BIT = 1, @IsProgramTypeCodeChanged BIT = 1,@IsProgramTemplateIdChanged BIT = 1 
	,@IsAgeGroupIdChanged BIT = 1, @IsSurveyIdChanged BIT = 1, @IsHasSurveyChanged BIT = 1, @IsPlayerCanExecuteChanged BIT = 1
	,@IsCreditCardFeesByInviteeChanged BIT = 1, @IsTransactionFeesByInviteeChanged BIT = 1
	,@IsEventImageChanged BIT = 1, @IsEventDocumentChanged BIT = 1,@IsSeasonIdChanged BIT = 1,@IsLocationIdChanged BIT = 1
	,@IsPrivateChanged BIT = 1, @IsImportanceLevelChanged BIT = 1, @IsPublicEventChanged BIT = 1, @IsEventDocumentNameChanged BIT = 1
	;
				
				
	SELECT @PreEventTypeId = EventTypeId, @PreEventTitle = EventTitle, @PreStartDate = StartDate
	,@PreEndDate = EndDate, @PreEventTimeZone = EventTimeZone, @PreDescription = Description, @PreRemarks = Remarks
	,@PreIsTeamEvent = IsTeamEvent,@PreEventStatusId = EventStatusId, @PreCheckAttendance = CheckAttendance
	,@PreIsFeeRequired = IsFeeRequired ,@PreIsSignUpRequired = IsSignUpRequired, @PreFeeAmount =  FeeAmount
	,@PreMaxMemberAllowed = MaxMemberAllowed,@PreIsOrganizationEvent = IsOrganizationEvent
	,@PreWaitingListAllowed = WaitingListAllowed,@PreSeasonTeamId = SeasonTeamId,@PreOpponentTeamId = OpponentTeamId
	,@PreOpponent = Opponent
	,@PreProgramTypeCode = ProgramTypeCode,@PreProgramTemplateId = ProgramTemplateId,@PreAgeGroupId = AgeGroupId
	,@PreSurveyId = SurveyId,@PreHasSurvey = HasSurvey,@PrePlayerCanExecute = PlayerCanExecute
	,@PreCreditCardFeesByInvitee = CreditCardFeesByInvitee,@PreTransactionFeesByInvitee = TransactionFeesByInvitee
	,@PreEventImage = EventImage, @PreEventDocument = EventDocument, @PreSeasonId = SeasonId,@PreAllDayFlag = AllDayFlag
	,@PreIsPrivate = IsPrivate, @PreImportanceLevel = ImportanceLevel, @PreIsPublicEvent = IsPublicEvent
	,@PreEventDocumentName = EventDocumentName
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	
	DECLARE @StartDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@StartDate) 
	DECLARE @EndDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@EndDate) 
	
	
	IF @PreEventDocumentName = @EventDocumentName
		SET @IsEventDocumentNameChanged = 0
	
		
	IF @PreEventTypeId = @EventTypeId
		SET @IsEventTypeIdChanged = 0
		
	IF @PreSeasonId = @SeasonId
		SET @IsSeasonIdChanged = 0
		
	IF @PreAllDayFlag = @AllDayFlag
		SET @AllDayFlag = NULL;
		
	IF @PreEventTitle = @EventTitle
		SET @IsEventTitleChanged = 0;
		
	-- start date diffence in minute
	SET @StartTimeDiff = DATEDIFF(MINUTE,@PreStartDate, @StartDateUTC)
		
	SET @EndTimeDiff = DATEDIFF(MINUTE,@PreEndDate, @EndDateUTC)
	
	IF @PreEventTimeZone = @EventTimeZone
		SET @IsEventTimeZoneChanged = 0;
	
	IF @PreDescription = @Description
		SET @Description = NULL;
	
	IF @PreRemarks = @Remarks
		SET @IsRemarksChanged = 0;
	
	IF @PreIsTeamEvent = @IsTeamEvent
		SET @IsTeamEvent = NULL;
	
	IF @PreEventStatusId = @EventStatusId
		SET @EventStatusId = NULL;
		
	IF @PreCheckAttendance = @CheckAttendance
		SET @CheckAttendance = NULL;
		
	IF @PreIsFeeRequired = @IsFeeRequired 
		SET @IsFeeRequired = NULL;		
	
	IF @PreIsSignUpRequired = @IsSignUpRequired
		SET @IsSignUpRequired = NULL;
	
	IF @PreFeeAmount = @FeeAmount
	BEGIN
		SET @FeeAmount = NULL;
		SET @IsFeeAmountChanged = 0;
	END;
	--==
	IF @PreMaxMemberAllowed = @MaxMemberAllowed
		SET @MaxMemberAllowed = NULL;
	
	IF @PreIsOrganizationEvent = @IsOrganizationEvent
		SET @IsOrganizationEvent = NULL;
		
	IF @PreWaitingListAllowed = @WaitingListAllowed
		SET @WaitingListAllowed = NULL;
	
	IF @PreSeasonTeamId = @SeasonTeamId
		SET @IsSeasonTeamIdChanged = 0;
	
	IF ISNULL(@PreOpponentTeamId,'') = ISNULL(@OpponentTeamId,'')
		SET @IsOpponentTeamIdChanged = 0;
		
	IF ISNULL(@PreOpponent,'') = ISNULL(@Opponent,'')
		SET @IsOpponentChanged = 0;
		
	IF @PreProgramTypeCode = @ProgramTypeCode
		SET @IsProgramTypeCodeChanged = 0
		--SET @ProgramTypeCode = NULL;
	
	IF @PreProgramTemplateId = @ProgramTemplateId
		SET @ProgramTemplateId = NULL;
	
	IF @PreAgeGroupId = @AgeGroupId
		SET @AgeGroupId = NULL;
		
	IF @PreSurveyId = @SurveyId
	BEGIN
		SET @SurveyId = NULL;
		SET @IsSurveyIdChanged = 0;
	END;
	
	IF @PreHasSurvey = @HasSurvey
		SET @HasSurvey = NULL;
	
	IF @PrePlayerCanExecute = @PlayerCanExecute
		SET @PlayerCanExecute = NULL;
		
	IF @PreCreditCardFeesByInvitee = @CreditCardFeesByInvitee
		SET @CreditCardFeesByInvitee = NULL;
	
	IF @PreTransactionFeesByInvitee = @TransactionFeesByInvitee
		SET @TransactionFeesByInvitee = NULL;
		
	IF @PreEventImage = @EventImage
		SET @IsEventImageChanged = 0;
	
	IF @PreEventDocument = @EventDocument
		SET @IsEventDocumentChanged = 0;
	
	IF @PreIsPrivate = @IsPrivate
		SET @IsPrivateChanged = 0
	
	IF @PreImportanceLevel = @ImportanceLevel
		SET @IsImportanceLevelChanged = 0
	
	IF @PreIsPublicEvent = @IsPublicEvent
		SET @IsPublicEventChanged = 0
	
	--======== FIND OUT INDIVIDUAL SERIES EVENTS
	CREATE TABLE #TmpSeriesEvents (EventMetaId BIGINT);
		
	SELECT @ParentEventId = ParentEventId FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId;
	IF @ParentEventId IS NULL 
	BEGIN
		INSERT INTO #TmpSeriesEvents (EventMetaId)
		SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE ParentEventId = @EventMetaId;
	END;
	ELSE
	BEGIN
		INSERT INTO #TmpSeriesEvents (EventMetaId)
		SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK) 
		WHERE ParentEventId = @ParentEventId 
		AND EventMetaId <> @EventMetaId
		AND DeletedDate IS NULL;
		
		INSERT INTO #TmpSeriesEvents (EventMetaId)
		VALUES
		(@ParentEventId);
	END;
	
	--======== CHECK THE QUOTA OF EVENT ==========
	IF EXISTS ( SELECT 1 FROM 
				(SELECT IA.EventMetaId, COUNT(*) AttendeeCnt 
				FROM #TmpSeriesEvents T
				INNER JOIN
					InviteesAttendance IA
					ON T.EventMetaId = IA.EventMetaId
				WHERE
					(ISNULL(IA.IsSignUped,0) = 1 OR ISNULL(IA.AcceptEvent,0) = 1)
					AND IA.DeletedDate IS NULL
				GROUP BY IA.EventMetaId ) A
				WHERE A.AttendeeCnt > @MaxMemberAllowed)
	BEGIN
		SET @ReturnPrimaryId = ''
		SET @MsgType='ERROR'
		SET @MsgText='Already signuped by more players than MaxMemberAllowed limit given.'
		RETURN;
	END;
		
	
	--==============
	CREATE TABLE #TMPEventCoaches(ID INT IDENTITY(1,1), CoachId INT);
	
	CREATE TABLE #TMPInviteesEmail(ID INT IDENTITY(1,1), InviteeEmail VARCHAR(200));
	
	IF @EmailInviteesXML IS NOT  NULL
	BEGIN
		INSERT INTO #TMPInviteesEmail( InviteeEmail)
		SELECT
			doc.col.value('.', 'nvarchar(200)') InviteeEmail
		FROM @EmailInviteesXML.nodes('/EMAILINVITEES/INVITEE') doc(col)

		-- get deleted EventInvitees FROM MAIL
		SELECT EEI.InviteeEmail
		INTO #Tmp_TobeDeletedInviteeEmail
		FROM
			[dbo].[EventEmailInvitation] EEI WITH (NOLOCK)
		LEFT JOIN
			#TMPInviteesEmail T
			ON EEI.InviteeEmail = T.InviteeEmail
		WHERE
			EEI.EventMetaId = @EventMetaId
			AND EEI.DeletedDate IS NULL
			AND T.InviteeEmail IS NULL;
		
		-- Get New EventInvitees from Mail
		SELECT T.InviteeEmail
		INTO #Tmp_TobeAddedInviteeEmail
		FROM
			#TMPInviteesEmail T
		LEFT JOIN
			[dbo].[EventEmailInvitation] EEI WITH (NOLOCK)
			ON EEI.InviteeEmail = T.InviteeEmail
			AND EEI.EventMetaId = @EventMetaId
			AND EEI.DeletedDate IS NULL
		WHERE
			EEI.EventEmailInvitationId IS NULL;
		
	END;
	
	-- ========= CHECKING FOR COACH OF EVENT========
	--IF (ISNULL(@EventCoachesXML,'') <> '')
	IF @EventCoachesXML IS NOT NULL
	BEGIN
		INSERT INTO #TMPEventCoaches(CoachId)
		SELECT
			doc.col.value('.', 'INT') CoachId
		FROM @EventCoachesXML.nodes('/EVENTCOACHES/EVENTCOACH') doc(col)
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON (OC.CoachId = doc.col.value('.', 'INT'))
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
			
		-- get new EventCoach
		SELECT T.CoachId
		INTO #Tmp_TobeAddedEventCoach
		FROM
			#TMPEventCoaches T
		LEFT JOIN
			[dbo].[EventCoach] EC WITH (NOLOCK)
			ON EC.CoachId = T.CoachId
			AND EC.EventMetaId = @EventMetaId
			AND EC.DeletedDate IS NULL
		WHERE
			EC.EventCoachId IS NULL;
		
		-- get deleted coach from eventcoach
		SELECT EC.CoachId
		INTO #Tmp_TobeDeletedEventCoach
		FROM
			[dbo].[EventCoach] EC WITH (NOLOCK)
		LEFT JOIN
			#TMPEventCoaches T
			ON EC.CoachId = T.CoachId
		WHERE
			EC.EventMetaId = @EventMetaId
			AND EC.DeletedDate IS NULL
			AND T.CoachId IS NULL;
	
	END
	

	SELECT @SurveyId1 = SurveyId, @FeeAmount1 = FeeAmount ,@PreSingleFeeForGroupEvent = ISNULL(SingleFeeForGroupEvent,0) 
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		 EventMetaId = @EventMetaId;
	
	
	---********************************
	----======= SingleFeeForGroupEvent IS FALSE CHANGED TO TRUE BUT SUVERYID OR FEEAMOUNT IS DIFFERENT IN GROUP EVENT
	IF @PreSingleFeeForGroupEvent = 0 AND @SingleFeeForGroupEvent = 1
	BEGIN
		-- not to update survey in series events
		IF @SurveyId IS NULL
		BEGIN
			IF EXISTS(SELECT 1 FROM EventMeta EM WITH (NOLOCK)
						INNER JOIN
							#TmpSeriesEvents T
							ON EM.EventMetaId = T.EventMetaId
						WHERE
							EM.SurveyId <> @SurveyId1)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText='Group Event has different Survey '
				--IF @@TRANCOUNT > 0
				--	ROLLBACK TRANSACTION EventUpdate
				RETURN;
			END;			
			
		END;
		
		-- not to update feeAmount is series events
		IF @FeeAmount IS NULL
		BEGIN
			IF EXISTS(SELECT 1 FROM EventMeta EM WITH (NOLOCK)
						INNER JOIN
							#TmpSeriesEvents T
							ON EM.EventMetaId = T.EventMetaId
					WHERE
						EM.FeeAmount <> @FeeAmount1)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText='Group Event has different EventFee'
				--IF @@TRANCOUNT > 0
				--	ROLLBACK TRANSACTION EventUpdate
				RETURN;
			END;
			
		END;
	END;
	BEGIN TRY
		UPDATE EM
		SET
			[EventTypeId] = CASE WHEN @IsEventTypeIdChanged = 0 THEN [EventTypeId] ELSE @EventTypeId END
			--,[SeasonId] = CASE WHEN @IsSeasonIdChanged = 0 THEN [SeasonId] ELSE @SeasonId END
			,[EventTitle] = CASE WHEN @IsEventTitleChanged = 0 THEN [EventTitle] ELSE @EventTitle END
			,[StartDate] = DATEADD(MINUTE,@StartTimeDiff,StartDate)
			,[EndDate] = DATEADD(MINUTE,@EndTimeDiff,EndDate)
			,[EventTimeZone] = CASE WHEN @IsEventTimeZoneChanged = 0 THEN [EventTimeZone] ELSE @EventTimeZone END
			,[AllDayFlag] = CASE WHEN @AllDayFlag IS NULL THEN [AllDayFlag] ELSE @AllDayFlag END
			,[IsPrivate] = CASE WHEN @IsPrivateChanged = 0 THEN [IsPrivate] ELSE @IsPrivate END
			,[ImportanceLevel] = CASE WHEN @IsImportanceLevelChanged = 0 THEN [ImportanceLevel] ELSE @ImportanceLevel END
			--,[RecurrenceRule] = @RecurrenceRule --CASE WHEN ISNULL(@RecurrenceRule,'') = '' THEN NULL ELSE @RecurrenceRule END
			--,[RecurrenceID] = CASE WHEN ISNULL(@RecurrenceID,0) = 0 THEN [RecurrenceID] ELSE @RecurrenceID END
			--,[RecurrenceException] = (CASE WHEN @OldRecurrenceException = @RecurrenceException THEN @RecurrenceException ELSE
			--							[dbo].[Fn.LastException.GetLocalToUTC](@UserTimezone, @RecurrenceException) END)
			--,[RecurrenceException] = @RecurrenceException -- CASE WHEN ISNULL(@RecurrenceException,'') = '' THEN [RecurrenceException] ELSE @RecurrenceException END
			,[Description] = CASE WHEN @Description IS NULL THEN Description ELSE @Description END
			,[Remarks] = CASE WHEN @IsRemarksChanged = 0 THEN Remarks ELSE @Remarks END
			--,[Location] = @Location
			,[IsTeamEvent] = CASE WHEN @IsTeamEvent IS NULL THEN IsTeamEvent ELSE @IsTeamEvent END
			,[EventStatusId] = CASE WHEN @EventStatusId IS NULL THEN EventStatusId ELSE @EventStatusId END
			,[CheckAttendance] = CASE WHEN @CheckAttendance IS NULL THEN CheckAttendance ELSE @CheckAttendance END
			--,[IsActive] = @IsActive
			,[UpdatedBy] = @RequestingUserId
			,[UpdatedDate] =  @CurrentDate 
			,[IsPublicEvent] = CASE WHEN @IsPublicEventChanged = 0 THEN [IsPublicEvent] ELSE @IsPublicEvent END
			,[IsFeeRequired] = CASE WHEN @IsFeeRequired IS NULL THEN IsFeeRequired ELSE @IsFeeRequired END
			,[IsSignUpRequired] = CASE WHEN @IsSignUpRequired IS NULL THEN IsSignUpRequired ELSE @IsSignUpRequired END
			--,[SignUpDueDate] = @SignUpDueDateUTC
			--,[IsPublished] = @IsPublished --CASE WHEN ISNULL(@IsPublished,1) = 1 THEN [IsPublished] ELSE @IsPublished END
			--,[PublishedDate] = @PublishedDate
			,[FeeAmount] = CASE WHEN @FeeAmount IS NULL THEN FeeAmount ELSE @FeeAmount END
			,[MaxMemberAllowed] = CASE WHEN @MaxMemberAllowed IS NULL THEN MaxMemberAllowed ELSE @MaxMemberAllowed END
			--,[ReminderTime] = @ReminderTime
			,[IsOrganizationEvent] = CASE WHEN @IsOrganizationEvent IS NULL THEN IsOrganizationEvent ELSE @IsOrganizationEvent END
			,[WaitingListAllowed] = CASE WHEN @WaitingListAllowed IS NULL THEN WaitingListAllowed ELSE @WaitingListAllowed END
			--,[VisibilityFlag] =  @VisibilityFlag
			--,[ReminderFlag] = @ReminderFlag
			,[SeasonTeamId] =  CASE WHEN @IsSeasonTeamIdChanged = 0 THEN SeasonTeamId ELSE @SeasonTeamId END
			,[OpponentTeamId] = CASE WHEN @OpponentTeamId IS NULL THEN OpponentTeamId ELSE @OpponentTeamId END
			,[Opponent] = CASE WHEN @Opponent IS NULL THEN Opponent ELSE @Opponent END
			,ProgramTypeCode = CASE WHEN @IsProgramTypeCodeChanged = 1 THEN @ProgramTypeCode ELSE ProgramTypeCode END
			,ProgramTemplateId = CASE WHEN @ProgramTemplateId IS NULL THEN ProgramTemplateId ELSE @ProgramTemplateId END
			,AgeGroupId = CASE WHEN ISNULL(@AgeGroupId,0) = 0 THEN [AgeGroupId] ELSE @AgeGroupId END
			,SurveyId = CASE WHEN @SurveyId IS NULL THEN SurveyId ELSE @SurveyId END
			,HasSurvey = CASE WHEN @HasSurvey IS NULL THEN HasSurvey ELSE @HasSurvey END
			,PlayerCanExecute = CASE WHEN @PlayerCanExecute IS NULL THEN PlayerCanExecute ELSE @PlayerCanExecute END
			,CreditCardFeesByInvitee = CASE WHEN @CreditCardFeesByInvitee IS NULL THEN CreditCardFeesByInvitee ELSE @CreditCardFeesByInvitee END
			,TransactionFeesByInvitee = CASE WHEN @TransactionFeesByInvitee IS NULL THEN TransactionFeesByInvitee ELSE @TransactionFeesByInvitee END
			,EventImage = (CASE WHEN @EventImageRemove = 1 THEN '' WHEN @EventImageRemove = 0 AND ISNULL(@EventImage,'') <> '' 
				AND @IsEventImageChanged = 1 THEN  @EventImage ELSE EventImage END)
			,EventDocument = (CASE WHEN @EventDocumentRemove = 1 THEN '' WHEN @EventDocumentRemove = 0 
				AND ISNULL(@EventDocument,'') <> '' AND @IsEventDocumentChanged = 1 THEN  @EventDocument	ELSE EventDocument END)
			,EventDocumentName = CASE WHEN @IsEventDocumentNameChanged = 0 THEN EventDocumentName ELSE @EventDocumentName END
			,SingleFeeForGroupEvent = @SingleFeeForGroupEvent 
			--,ParentEventId = @ParentEventId
		FROM
			[dbo].[EventMeta] EM
		INNER JOIN
			#TmpSeriesEvents T
			ON EM.EventMetaId = T.EventMetaId
		WHERE EM.DeletedDate IS NULL;
	END TRY
	BEGIN CATCH
		SET @ReturnPrimaryID = ''
		SET @MsgType = 'ERROR'
		SET @MsgText='Error in updating series Event'
		--IF @@TRANCOUNT > 0
			--ROLLBACK TRANSACTION EventUpdate
		RETURN;
	END CATCH
	
	--=== update opponent in gameStat
	IF EXISTS (SELECT 1 FROM [dbo].[GMGameStat] G WITH (NOLOCK)
				INNER JOIN
					#TmpSeriesEvents T
					ON G.GameRosterId = T.EventMetaId
				WHERE G.DeletedDate IS NULL)
	BEGIN
		BEGIN TRY
			UPDATE G
			SET
				G.OpponentTeamId = (CASE WHEN @IsOpponentTeamIdChanged = 1 THEN @OpponentTeamId ELSE G.OpponentTeamId END)
				,G.OpponentTeamName = (CASE WHEN @IsOpponentChanged = 1 THEN @Opponent ELSE OpponentTeamName END)
			FROM 
				[dbo].[GMGameStat] G
			INNER JOIN
				#TmpSeriesEvents T
				ON G.GameRosterId = T.EventMetaId
			WHERE G.DeletedDate IS NULL;
		END TRY			
		BEGIN CATCH
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText='Error in updating opponent'
			--IF @@TRANCOUNT > 0
				--ROLLBACK TRANSACTION EventUpdate
			RETURN;
		END CATCH
		
	END;
	
	--====== UPDATE LOCATION
		SELECT @PreLocationId = LocationId from [dbo].[EventMetaLocation] WHERE EventMetaId = @EventMetaId AND deleteddate IS NULL;
		
		IF ISNULL(@PreLocationId,0) = ISNULL(@LocationId,0)
			SET @IsLocationIdChanged = 0
				
		IF @IsLocationIdChanged = 1
		BEGIN
			IF(@LocationId > 0)
			BEGIN
				BEGIN TRY
					MERGE
						EventMetaLocation EL
					USING
						#TmpSeriesEvents T
						ON EL.EventMetaId = T.EventMetaId
					WHEN MATCHED THEN
						UPDATE SET EL.LocationId = (CASE WHEN @IsLocationIdChanged = 0 THEN EL.LocationId ELSE @LocationId END)
								,EL.UpdatedBy = @RequestingUserId
								,EL.UpdatedDate = @CurrentDate
					WHEN NOT MATCHED  BY TARGET THEN
						INSERT (EventMetaId	,[LocationId],[CreatedBy],[CreatedDate])
						VALUES (T.EventMetaId, @LocationId,@RequestingUserId, @CurrentDate);
				END TRY			
				BEGIN CATCH
					SET @ReturnPrimaryID = ''
					SET @MsgType = 'ERROR'
					SET @MsgText='Error in updating Location'
					--IF @@TRANCOUNT > 0
						--ROLLBACK TRANSACTION EventUpdate
					RETURN;
				END CATCH
				
			END
			ELSE
			BEGIN
				DELETE [dbo].[EventMetaLocation] WHERE EventMetaId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
			
			END;
		END;
		
		--======= FOR TRYOUT
		IF ISNULL(@ProgramTypeCode,'') = 'TRYOUT' AND @IsProgramTypeCodeChanged = 1
		BEGIN
			BEGIN TRY
				MERGE
					TryoutEvent TE
				USING
					#TmpSeriesEvents T
					ON T.EventMetaId = TE.EventMetaId
				WHEN MATCHED THEN
					UPDATE SET TE.OfferedSeasonId = @OfferedSeasonId
							,TE.OfferedSeasonTeamId = @OfferedSeasonTeamId
							,TE.UpdatedDate = @CurrentDate
				WHEN NOT MATCHED BY TARGET THEN
					INSERT (TryoutEventId, OfferedSeasonId, OfferedSeasonTeamId, CreatedDate)
						VALUES
						(T.EventMetaId, @OfferedSeasonId, @OfferedSeasonTeamId, @Currentdate);
			END TRY
			BEGIN CATCH
				SET @ReturnPrimaryID = ''
				SET @MsgType = 'ERROR'
				SET @MsgText='Error in updating TroutEvent'
				--IF @@TRANCOUNT > 0
					--ROLLBACK TRANSACTION EventUpdate
				RETURN;
			END CATCH
				
					
		END;
		ELSE IF @IsProgramTypeCodeChanged = 1 AND ISNULL(@ProgramTypeCode,'') <> 'TRYOUT'
		BEGIN
			DELETE FROM [dbo].[TryoutEvent] WHERE TryoutEventId IN (SELECT EventMetaId FROM #TmpSeriesEvents);
		END;
		
		--=== IF Event Type is changed
		IF @IsEventTypeIdChanged = 1
		BEGIN
			-- if previous event type is game/tournament but current event Type is not game/tournament
			IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
						WHERE EventTypeId = @PreEventTypeId
						AND LookUpName IN ('game','tournament')
						AND DeletedDate IS NULL )
				AND NOT EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
						WHERE EventTypeId = @EventTypeId
						AND LookUpName IN ('game','tournament')
						AND DeletedDate IS NULL)
			BEGIN
				-- GAME ROSTER IS ALREADY APPROVED				
				IF EXISTS (SELECT 1 FROM [dbo].[GameRoster] G WITH (NOLOCK)
							INNER JOIN
								#TmpSeriesEvents T
								ON G.GameRosterId = T.EventMetaId
							WHERE G.GameRosterStatus = 'A'
							AND G.DeletedDate IS NULL)
				BEGIN
					SET @ReturnPrimaryID = 0
					SET @MsgType = 'ERROR'
					SET @MsgText='Game roster is approved. You are not allowed to change the event type'
					--IF @@TRANCOUNT > 0
						--ROLLBACK TRANSACTION EventUpdate
					RETURN;
				END;
				ELSE
				BEGIN
					BEGIN TRY
						-- delete all the player of gameroster AND player positions
						DELETE GRPP 
						FROM 
							[dbo].[GameRosterplayerPosition] GRPP
						INNER JOIN
							[dbo].[GameRosterPlayer] GRP
							ON GRPP.GameRosterPlayerId = GRP.GameRosterPlayerId
						INNER JOIN
							#TmpSeriesEvents T
							ON GRP.GameRosterId = T.EventMetaId
							
						DELETE FROM [dbo].[GameRosterPlayer] WHERE GameRosterId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
						
						-- delete coach of gamerosterCoach
						DELETE FROM [dbo].[GameRosterCoach] WHERE GameRosterId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
						
						-- delete from GameLineUpCard
						DELETE FROM [dbo].[GameLineUpCard] WHERE GameRosterId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
						
						-- Delete from GameRoster
						DELETE FROM [dbo].[GameRoster] WHERE GameRosterId IN (SELECT EventMetaId FROM #TmpSeriesEvents) ;
					END TRY
					BEGIN CATCH
						SET @ReturnPrimaryID = 0
						SET @MsgType='ERROR'
						SET @MsgText='Error in updating event type'
						--IF @@TRANCOUNT > 0
							--ROLLBACK TRANSACTION EventUpdate
						RETURN;
					END CATCH
				END;
			END;
			-- if current event type is game/tournament and previous event type is not game/tournament 
			ELSE IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
						WHERE EventTypeId = @EventTypeId
						AND LookUpName IN ('game','tournament')
						AND DeletedDate IS NULL)
				AND NOT EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
						WHERE EventTypeId = @PreEventTypeId
						AND LookUpName IN ('game','tournament')
						AND DeletedDate IS NULL)
				AND ISNULL(@SeasonTeamId,0) <> 0
			BEGIN
				declare @c int = @@TRANCOUNT
				BEGIN TRY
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
						#TmpSeriesEvents;
				
				END TRY
				BEGIN CATCH
					--ROLLBACK ;
										
					SET @ReturnPrimaryID = 0
					SET @MsgType='ERROR'
					SET @MsgText='Error in updating event type'
					
					
					--INSERT INTO ERRORLOG (errornumber, errorMessage, errorLine,errorProc, ErrorDate)
					--values (Error_number(), Error_message(), Error_line(), 'EventMetaSeries.Update_v2',@currentDate);
					RETURN;
				END CATCH
				
			END;			
		END;
		-- END OF EVENT TYPE CHANGED
		ELSE -- IF PREV EVENT AND CURRENT EVENT IS SAME TYPE
		BEGIN
			-- FOR GAME TYPE EVENT
			IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
						WHERE EventTypeId = @EventTypeId
						AND LookUpName IN ('game','tournament')
						AND DeletedDate IS NULL)
			BEGIN
				-- IF PREV. SEASON TEAM IS NULL AND CURRENT SEASON TEAM IS NOT NULL
				IF @PreSeasonTeamId IS NULL AND @SeasonTeamId IS NOT NULL
				BEGIN
					BEGIN TRY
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
							#TmpSeriesEvents;
					END TRY
					BEGIN CATCH
						SET @ReturnPrimaryID = 0
						SET @MsgType='ERROR'
						SET @MsgText='Error in updating event type'
						--IF @@TRANCOUNT > 0
							--ROLLBACK TRANSACTION EventUpdate
						RETURN;
					END CATCH
				END;
				
				
			
				-- IF SEASON TEAM IS CHANGED
				IF @PreSeasonTeamId <> @SeasonTeamId
				BEGIN
					-- GAME ROSTER IS ALREADY APPROVED
					IF EXISTS (SELECT 1 FROM [dbo].[GameRoster] G WITH (NOLOCK)
								INNER JOIN
									#TmpSeriesEvents T
									ON G.GameRosterId = T.EventMetaId
							WHERE G.GameRosterStatus = 'A'
							AND G.DeletedDate IS NULL)
					BEGIN
						SET @ReturnPrimaryID = 0
						SET @MsgType='ERROR'
						SET @MsgText='Game roster is approved. You are not allowed to change the season team'
						--IF @@TRANCOUNT > 0
							--ROLLBACK TRANSACTION EventUpdate
						RETURN;
					END;
					ELSE
					BEGIN
						BEGIN TRY
						-- delete all the player of gameroster AND player positions
						DELETE GRPP 
						FROM 
							[dbo].[GameRosterplayerPosition] GRPP
						INNER JOIN
							[dbo].[GameRosterPlayer] GRP
							ON GRPP.GameRosterPlayerId = GRP.GameRosterPlayerId
						INNER JOIN
							#TmpSeriesEvents T
							ON GRP.GameRosterId  = T.EventMetaId
						

						-- delete from GameLineUpCard
						DELETE FROM [dbo].[GameLineUpCard] WHERE GameRosterId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
							
						DELETE FROM [dbo].[GameRosterPlayer] WHERE GameRosterId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
						
						-- delete coach of gamerosterCoach
						DELETE FROM [dbo].[GameRosterCoach] WHERE GameRosterId IN (SELECT EventMetaId FROM #TmpSeriesEvents)
						
						
						
						END TRY
						BEGIN CATCH
							SET @ReturnPrimaryID = 0
							SET @MsgType='ERROR'
							SET @MsgText='Error in updating season team'
							--IF @@TRANCOUNT > 0
								--ROLLBACK TRANSACTION EventUpdate
							RETURN;
						END CATCH
						
						BEGIN TRY
							UPDATE G
							SET
								--[GameRosterId] = CASE WHEN ISNULL(@GameRosterId,0) = 0 THEN [GameRosterId] ELSE @GameRosterId END
								[SeasonTeamId] = @SeasonTeamId 
								,[GameRosterStatus] = 'N'
								,[UpdatedBy] = @RequestingUserId
								,[CreatedDate] = @CurrentDate
							FROM
								[dbo].[GameRoster] G
							INNER JOIN
								#TmpSeriesEvents T
								ON G.GameRosterId = T.EventMetaId
						END TRY
						BEGIN CATCH
							SET @ReturnPrimaryID = 0
							SET @MsgType='ERROR'
							SET @MsgText='Error in updating season team'
							--IF @@TRANCOUNT > 0
								--ROLLBACK TRANSACTION EventUpdate
							RETURN;
						END CATCH
					
						
						
					END;
					
				END;
			END;
		END;
		--=== FOR TOURNAMENT
		IF  EXISTS (SELECT 1 FROM EventType WHERE EventTypeId = @EventTypeId AND LookupName = 'tournament') AND 
			NOT EXISTS (SELECT 1 FROM EventType WHERE EventTypeId = @PreEventTypeId AND LookupName = 'tournament')
		BEGIN
			BEGIN TRY
				MERGE
					[dbo].[EventTournament] ET
				USING
					#TmpSeriesEvents T
					ON ET.EventMetaId = T.EventMetaId
				WHEN MATCHED THEN
					UPDATE SET ET.TournamentUrl = @TournamentUrl
							, ET.UpdatedDate = @CurrentDate
				WHEN NOT MATCHED BY TARGET THEN
					INSERT( EventMetaId, TournamentUrl, CreatedDate)
					Values
					(T.EventMetaId, @TournamentUrl, @CurrentDate);
			END TRY
			BEGIN CATCH
				SET @ReturnPrimaryID = 0
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating event type'
				--IF @@TRANCOUNT > 0
					--ROLLBACK TRANSACTION EventUpdate
				RETURN;
			END CATCH
			
		END;
		ELSE IF NOT EXISTS (SELECT 1 FROM EventType WHERE EventTypeId = @EventTypeId AND LookupName = 'tournament') AND 
			 EXISTS (SELECT 1 FROM EventType WHERE EventTypeId = @PreEventTypeId AND LookupName = 'tournament')
		BEGIN
			DELETE FROM [dbo].[EventTournament]
			WHERE EventMetaId IN (SELECT EventMetaId FROM #TmpSeriesEvents);
		END;
		
		INSERT INTO @EventMeta 
		SELECT * FROM #TmpSeriesEvents;
		-- associating discount Ids with EventMeta
		EXEC [dbo].[sp.DiscountAppliedToMultiEvents.UpdateBulk]
		@DiscountIds = @DiscountIds
		,@EventMetaId = @EventMeta
		,@RequestingUserId = @RequestingUserId
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
		
		IF @MsgType = 'ERROR'
		BEGIN
			--IF @@TRANCOUNT > 0
				--ROLLBACK TRANSACTION EventUpdate
			RETURN;
		END
		
		--*************
		--===== EMAIL INVITATION
		-- INSERTING DATA INTO EventEmailInvitation (NEW INVITEES ONLY)
		BEGIN TRY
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
			SELECT @OwnerOrganizationId, TE.EventmetaId, T.InviteeEmail, 'P', 1, null, UI.UserId, @RequestingUserId, @CurrentDate
			FROM
				#Tmp_TobeAddedInviteeEmail T
			CROSS JOIN
				#TmpSeriesEvents TE
			LEFT JOIN
				UserInfo UI 
				ON T.InviteeEmail = UI.UserEmail 
				AND UI.EmailVerified = 1 
				AND UI.DeletedDate IS NULL
			WHERE 
				T.InviteeEmail NOT IN (SELECT InviteeEmail FROM [dbo].[EventEmailInvitation] EI WITH (NOLOCK)
										INNER JOIN
											#TmpSeriesEvents TE1
											ON EI.EventMetaId = TE1.EventMetaId
										WHERE EI.DeletedDate IS NULL)
									
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = 0
			SET @MsgType='ERROR'
			SET @MsgText='Error in updating Email invitation'
			--IF @@TRANCOUNT > 0
				--ROLLBACK TRANSACTION EventUpdate
			RETURN;
		END CATCH
									
		--DELETE from InviteesAttendance when corresponding email-invitee is deleted.
		BEGIN TRY
			Update IA
			SET DeletedDate = @CurrentDate,
				DeletedBy = @RequestingUserId
			FROM
			InviteesAttendance IA
			JOIN
			UserInfo UI ON IA.UserID = UI.UserId 
			JOIN
			EventEmailInvitation EEI ON IA.EventMetaId = EEI.EventMetaId AND UI.UserEmail = EEI.InviteeEmail
			INNER JOIN
				#TmpSeriesEvents TE
				ON EEI.EventMetaId = TE.EventMetaId
			INNER JOIN
				#Tmp_TobeDeletedInviteeEmail T
				ON T.InviteeEmail = EEI.InviteeEmail
			WHERE 
				EEI.InviteeStatus NOT IN ('A','J')
				AND UI.DeletedDate IS NULL
				AND IA.DeletedDate IS NULL;

			-- DELETE FROM EventEmailInvitation
			UPDATE  EEI 
			SET DeletedDate = @CurrentDate,
				DeletedBy = @RequestingUserId
			FROM 
				EventEmailInvitation EEI
			INNER JOIN
				#TmpSeriesEvents TE
				ON EEI.EventMetaId = TE.EventMetaId
			INNER JOIN
				#Tmp_TobeDeletedInviteeEmail T
				ON T.InviteeEmail = EEI.InviteeEmail
			WHERE 
				EEI.DeletedDate IS NULL;
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = 0
			SET @MsgType='ERROR'
			SET @MsgText='Error in updating email invitees'
			--IF @@TRANCOUNT > 0
				--ROLLBACK TRANSACTION EventUpdate
			RETURN;
		END CATCH
		
		
		

		--========= INSERTING NEW ADDED COACH INTO EVENTCOACH
		BEGIN TRY
			INSERT INTO [dbo].[EventCoach]
			(EventMetaId, CoachId, IsActive, CreatedBy, CreatedDate)
			SELECT TE.EventMetaId, T.CoachId, 1, @RequestingUserId, GETUTCDATE()
			FROM 
				#Tmp_TobeAddedEventCoach T
			 CROSS JOIN
				#TmpSeriesEvents TE
			LEFT JOIN 
				[dbo].[EventCoach] EC WITH (NOLOCK)
				ON T.CoachId = EC.CoachId
				AND EC.EventMetaId = TE.EventMetaId
				AND EC.DeletedDate IS NULL
			WHERE EC.EventCoachId IS NULL
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = 0
			SET @MsgType='ERROR'
			SET @MsgText='Error in updating event coach'
			--IF @@TRANCOUNT > 0
				--ROLLBACK TRANSACTION EventUpdate
			RETURN;
		END CATCH
		
		-- delete user not in temp table #TMPEventCoaches
		BEGIN TRY
			UPDATE 
				EC 
			SET
				EC.DeletedDate = GETUTCDATE()
				,EC.DeletedBy = @RequestingUserId
			FROM 
				[dbo].[EventCoach] EC
			INNER JOIN
				#Tmp_TobeDeletedEventCoach T
				ON EC.CoachId = T.CoachId
			INNER JOIN
				#TmpSeriesEvents TE
				ON EC.EventMetaId = TE.EventMetaId
			WHERE
				EC.DeletedDate IS NULL
		END TRY
		BEGIN CATCH
			SET @ReturnPrimaryID = 0
			SET @MsgType='ERROR'
			SET @MsgText='Error in updating event coach'
			--IF @@TRANCOUNT > 0
				--ROLLBACK TRANSACTION EventUpdate
			RETURN;
		END CATCH
	
	SET @MsgType='OK'
	SET @MsgText='OK'	
END;
		
	