
/*

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.RecurrenceEvent.Save]
	@ActionType = 'UPDATE'
	,@EventMetaId = 970
	,@OwnerOrganizationId  = 2
	,@OwnerUserID  = 3
	,@EventTypeId  = 5
	,@EventDates = '<ArrayOfRecurringEventDates>
					<RecurringEventDates>
						<StartDate>2015sep14223000</StartDate>
						<EndDate>2015sep14233000</EndDate>
					</RecurringEventDates>
					<RecurringEventDates>
						<StartDate>2015sep16223000</StartDate>
						<EndDate>2015sep16233000</EndDate>
					</RecurringEventDates>
				</ArrayOfRecurringEventDates>'
	,@IsCopyEvent = 1
	,@EventTitle = 'Test Cup Tournament 2015'
	,@StartDate = '7/18/2015 9:15:00 PM'
	,@EndDate = '7/19/2015 10:15:00 PM'
	,@EventTimeZone = '-300'
	,@AllDayFlag = 0
	,@RecurrenceRule = ''
	,@RecurrenceID = 0
	,@RecurrenceException = ''
	,@Description = 'Test'
	,@Remarks = ''
	,@Location = ''
	,@IsTeamEvent = 0
	,@EventStatusId = 1
	,@CheckAttendance = false
	,@CreatedBy = 3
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
	,@UnSubscribeFlag	BIT = 0
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 
-- 
*/

ALTER PROCEDURE [dbo].[sp.RecurrenceEvent.Save]
(
	 @ActionType VARCHAR(10)
	,@EventMetaId INT = 0
	,@OwnerOrganizationId INT = NULL
	,@SeasonId INT = 0
	,@EventTypeId INT = NULL
	,@EventTitle VARCHAR(100) = NULL
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventDates XML = NULL
	,@EventTimeZone VARCHAR(100) = NULL
	,@AllDayFlag BIT = NULL
	,@RecurrenceRule VARCHAR(1000) = NULL
	,@RecurrenceID INT = NULL
	,@RecurrenceException VARCHAR(MAX) = NULL
	,@Description VARCHAR(MAX) = NULL
	,@Remarks VARCHAR(MAX) = NULL			-- use as Event Notes
	,@Location VARCHAR(600) = NULL
	,@IsTeamEvent BIT = NULL
	,@EventStatusId INT = NULL
	,@CheckAttendance BIT = NULL
	,@IsActive BIT = NULL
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
	,@ProgramTypeCode	VARCHAR(10) = NULL
	,@AgeGroupId		INT = NULL
	,@ProgramTemplateId INT = NULL
	,@SeasonTeamId INT = 0
	,@Opponent VARCHAR(100) = NULL
	,@IsCopyEvent BIT = NULL
	,@IsPrivate BIT = NULL
	,@ImportanceLevel char(1) = NULL
	,@UnSubscribeFlag	BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnGUID		VARCHAR(50) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	IF @IsCopyEvent = 1 AND ISNULL(@RecurrenceRule,'') <> '' 
	BEGIN
		BEGIN TRANSACTION Individual_Event
		
		-- get start date and end date for individual event
		DECLARE @v_StartDate DATETIME, @v_EndDate DATETIME
		SELECT
			T.C.value('StartDate[1]','DATETIME') AS StartDate
			,T.C.value('EndDate[1]','DATETIME') AS EndDate
		INTO #Tmp_EventDates
		FROM @EventDates.nodes('/ArrayOfRecurringEventDates/RecurringEventDates') T(C);
		
		-- cursor declaration
		DECLARE DateCursor CURSOR FOR
			SELECT  StartDate, EndDate FROM #Tmp_EventDates;
		
		-- cursor open
		OPEN DateCursor;	
		FETCH NEXT FROM DateCursor INTO @v_StartDate, @v_EndDate
		
		-- while loop to create individual event
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF @ActionType = 'UPDATE' AND ISNULL(@EventMetaId,0) <> 0 AND @StartDate = @v_StartDate AND @EndDate = @v_Enddate
			BEGIN
				EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
				@ActionType = @ActionType
				,@EventMetaId = @EventMetaId
				,@SeasonId = @SeasonId
				,@OwnerOrganizationId  = @OwnerOrganizationId
				,@EventTypeId  = @EventTypeId 
				,@EventTitle  = @EventTitle
				,@StartDate  = @StartDate
				,@EndDate  = @EndDate
				,@EventTimeZone  = @EventTimeZone
				,@AllDayFlag  = @AllDayFlag
				,@RecurrenceRule  = NULL
				,@RecurrenceID  = NULL
				,@RecurrenceException  = NULL
				,@Description  = @Description
				,@Remarks = @Remarks			
				,@Location = @Location
				,@IsTeamEvent  = @IsTeamEvent 
				,@EventStatusId  = @EventStatusId 
				,@CheckAttendance  = @CheckAttendance
				,@IsActive  = @IsActive
				,@RequestingUserId = @RequestingUserId
				,@IsPublicEvent  = @IsPublicEvent
				,@IsFeeRequired  = @IsFeeRequired
				,@IsSignUpRequired  = @IsSignUpRequired
				,@SignUpDueDate  = @SignUpDueDate
				,@IsPublished  = @IsPublished
				,@PublishedDate  = @PublishedDate
				,@FeeAmount  = @FeeAmount
				,@MaxMemberAllowed  = @MaxMemberAllowed
				,@ReminderTime = @ReminderTime
				,@IsOrganizationEvent  = @IsOrganizationEvent
				,@WaitingListAllowed  = @WaitingListAllowed 
				,@VisibilityFlag  = @VisibilityFlag
				,@ReminderFlag  = @ReminderFlag
				,@InviteeXML = @InviteeXML 
				,@EventCoachesXML = @EventCoachesXML 
				,@EmailInviteesXML = @EmailInviteesXML
				,@ProgramTypeCode = @ProgramTypeCode
				,@AgeGroupId	= @AgeGroupId
				,@ProgramTemplateId  = @ProgramTemplateId
				,@SeasonTeamId  = @SeasonTeamId
				,@Opponent = @Opponent
				,@IsPrivate = @IsPrivate
				,@ImportanceLevel = @ImportanceLevel
				,@UnSubscribeFlag = @UnSubscribeFlag
				,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
				,@ReturnGUID = @ReturnGUID OUTPUT
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
			END;
			ELSE
			BEGIN				
				EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
				 @ActionType = 'ADD'
				,@EventMetaId = 0
				,@OwnerOrganizationId  = @OwnerOrganizationId
				,@SeasonId = @SeasonId
				,@EventTypeId  = @EventTypeId 
				,@EventTitle  = @EventTitle
				,@StartDate  = @v_StartDate
				,@EndDate  = @v_EndDate
				,@EventTimeZone  = @EventTimeZone
				,@AllDayFlag  = @AllDayFlag
				,@RecurrenceRule  = NULL
				,@RecurrenceID  = NULL
				,@RecurrenceException  = NULL
				,@Description  = @Description
				,@Remarks = @Remarks			
				,@Location = @Location
				,@IsTeamEvent  = @IsTeamEvent 
				,@EventStatusId  = @EventStatusId 
				,@CheckAttendance  = @CheckAttendance
				,@IsActive  = @IsActive
				,@RequestingUserId = @RequestingUserId
				,@IsPublicEvent  = @IsPublicEvent
				,@IsFeeRequired  = @IsFeeRequired
				,@IsSignUpRequired  = @IsSignUpRequired
				,@SignUpDueDate  = @SignUpDueDate
				,@IsPublished  = @IsPublished
				,@PublishedDate  = @PublishedDate
				,@FeeAmount  = @FeeAmount
				,@MaxMemberAllowed  = @MaxMemberAllowed
				,@ReminderTime = @ReminderTime
				,@IsOrganizationEvent  = @IsOrganizationEvent
				,@WaitingListAllowed  = @WaitingListAllowed 
				,@VisibilityFlag  = @VisibilityFlag
				,@ReminderFlag  = @ReminderFlag
				,@InviteeXML = @InviteeXML 
				,@EventCoachesXML = @EventCoachesXML 
				,@EmailInviteesXML = @EmailInviteesXML
				,@ProgramTypeCode = @ProgramTypeCode
				,@AgeGroupId	= @AgeGroupId
				,@ProgramTemplateId  = @ProgramTemplateId
				,@SeasonTeamId  = @SeasonTeamId
				,@Opponent = @Opponent
				,@IsPrivate = @IsPrivate
				,@ImportanceLevel = @ImportanceLevel
				,@UnSubscribeFlag = @UnSubscribeFlag
				,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
				,@ReturnGUID = @ReturnGUID OUTPUT
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
			END;
			
			IF ISNULL(@MsgType,'') = 'ERROR'
			BEGIN
				ROLLBACK TRANSACTION Individual_Event;
				RETURN;
			END;
			
			FETCH NEXT FROM DateCursor INTO @v_StartDate, @v_EndDate
		END;
		
		CLOSE DateCursor;
		DEALLOCATE DateCursor;
		
		COMMIT TRANSACTION Individual_Event;
	END;
	ELSE
	BEGIN
		EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
			@ActionType = @ActionType
			,@EventMetaId = @EventMetaId
			,@OwnerOrganizationId  = @OwnerOrganizationId
			,@SeasonId = @SeasonId
			,@EventTypeId  = @EventTypeId 
			,@EventTitle  = @EventTitle
			,@StartDate  = @StartDate
			,@EndDate  = @EndDate
			,@EventTimeZone  = @EventTimeZone
			,@AllDayFlag  = @AllDayFlag
			,@RecurrenceRule  = @RecurrenceRule
			,@RecurrenceID  = @RecurrenceID
			,@RecurrenceException  = @RecurrenceException
			,@Description  = @Description
			,@Remarks = @Remarks			
			,@Location = @Location
			,@IsTeamEvent  = @IsTeamEvent 
			,@EventStatusId  = @EventStatusId 
			,@CheckAttendance  = @CheckAttendance
			,@IsActive  = @IsActive
			,@RequestingUserId = @RequestingUserId
			,@IsPublicEvent  = @IsPublicEvent
			,@IsFeeRequired  = @IsFeeRequired
			,@IsSignUpRequired  = @IsSignUpRequired
			,@SignUpDueDate  = @SignUpDueDate
			,@IsPublished  = @IsPublished
			,@PublishedDate  = @PublishedDate
			,@FeeAmount  = @FeeAmount
			,@MaxMemberAllowed  = @MaxMemberAllowed
			,@ReminderTime = @ReminderTime
			,@IsOrganizationEvent  = @IsOrganizationEvent
			,@WaitingListAllowed  = @WaitingListAllowed 
			,@VisibilityFlag  = @VisibilityFlag
			,@ReminderFlag  = @ReminderFlag
			,@InviteeXML = @InviteeXML 
			,@EventCoachesXML = @EventCoachesXML 
			,@EmailInviteesXML = @EmailInviteesXML
			,@ProgramTypeCode = @ProgramTypeCode
			,@AgeGroupId	= @AgeGroupId
			,@ProgramTemplateId  = @ProgramTemplateId
			,@SeasonTeamId  = @SeasonTeamId
			,@Opponent = @Opponent
			,@IsPrivate = @IsPrivate
		    ,@ImportanceLevel = @ImportanceLevel
			,@UnSubscribeFlag = @UnSubscribeFlag
			,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
			,@ReturnGUID = @ReturnGUID OUTPUT
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT
	END;
END;