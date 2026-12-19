/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
	@ActionType = 'UPDATE'
	,@EventMetaId = 2785
	,@OwnerOrganizationId  = 2
	,@RequestingUserID  = 3
	,@TournamentUrl = 'abldjld'
	, @Location = 'ktm'
	,@InviteeXML = ''
	,@EventCoachesXML=''
	,@EmailInviteesXML =''
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@ReturnGUID = @ReturnGUID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID, @ReturnGUID 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
	@ActionType = 'UPDATE'
	,@EventMetaId = 970
	,@OwnerOrganizationId  = 2
	,@OwnerUserID  = 3
	,@EventTypeId  = 5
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
Created by:      Prashant
Created Date:    3/19/2015
Desc:            Update Data to [dbo].[EventMeta]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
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
Updated By: Manoj Kumar Shrestha		
Change Log Date: 26-May-2015
Desc: Remove the Email queue insert statement (Email queue Insert from front part )

Updated By : Manoj Kumar Shrestha
Change Log Date: 25-Aug-2015
Desc: If EventType is 'Game' Then insert into game roster table at the time of eventMeta Insert

Updated By : Manoj Kumar Shrestha
Change Log Date : 09-Oct-2015
Desc : If User Want to Unsubscribe the Event s/he can Unsubscribed it simply sending UnSubscribedFlag = 1
	(inserted into new table EventUnSubscribe)
	
Updated By: Deepshikha Khadgi		
Change Log Date: 24-May-2016
Desc: to add, update and delete Locations

Updated By: Manoj Kumar Shrestha	
Change Log Date: 07-Jul-2016, 13-Sep-2017
Desc: Event Coach add/update issue resolve

Updated By: Manoj Kumar Shrestha	
Change Log Date: 021-Dec-2018
Desc: @OpponentTeamId parameter added
*/


ALTER PROCEDURE [dbo].[sp.EventMeta.UpdateDetails_v2]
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
	,@UserId	INT = NULL
	,@RequestingUserId INT = NULL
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
	,@EventImageRemove BIT = 0
	,@EventDocument	VARCHAR(500) = ''
	,@EventDocumentRemove BIT = 0
	,@DeleteAllIndividualEvents BIT = 0
	,@UpdateSeriesIndividual BIT = 0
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
	DECLARE @EventMetaOUTPUT TABLE (Id INT);
	DECLARE @ParentEventId3 BIGINT, @PreSingleFeeForGroupEvent bit,@PreFeeAmount NUMERIC(12,2),@PreSurveyId INT
		,@Cnt1 INT,@Cnt2 INT, @IsTeamEventPrev BIT;
	DECLARE @IsParent BIT = 0
	
	IF ISNULL(@UserId,0) = 0 
		SET @UserId = @RequestingUserId;
	
	IF @ReturnGUID IS NULL
		SET @ReturnGUID = ''

	IF @FeeAmount > 5000
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Event fee should not exceed 5000.'
		RETURN;
	END;

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] WHERE [EventMetaId] = @EventMetaId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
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
				AND UserId = @RequestingUserId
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
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT

	/*-- if EventStatus is Completed, do not allow to change 
	IF EXISTS (SELECT 1 from EventMeta Where EventMetaId = @EventMetaId AND 
					EventStatusId = (select EventStatusId FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE EventStatusName ='Completed'))
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You cannot edit the completed event'
		RETURN;
	END*/

	/*IF NOT EXISTS(SELECT 1 FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WHERE Identifier = @EventTimeZone)
		BEGIN
			SET @EventTimeZone = 'Central Standard Time'
		END*/
		
	SET @EventTimeZone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@EventTimeZone);
	
	SET @UserTimezone = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@UserTimezone);
	
	-- Converting RecurrenceRule's UNTIL datetime into UTC Datetime
	DECLARE @ConvertedRecurrenceRule VARCHAR(1000)
	EXEC [dbo].[sp.RecurrenceRule.DateconvertToUTC]
		@EndDate = @EndDate
		,@EventTimeZone = @EventTimeZone
		,@RecurrenceRule = @RecurrenceRule
		,@ConvertedRecurrenceRule = @ConvertedRecurrenceRule OUTPUT
		
	SET @RecurrenceRule = @ConvertedRecurrenceRule
	
	--=============================
	


	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @StartDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@StartDate) 
	DECLARE @EndDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@EndDate) 
	DECLARE @SignUpDueDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@SignUpDueDate) 
	DECLARE @MaxTryOutNumber INT,@AttendeeCnt INT;
	DECLARE @EventTypeName VARCHAR(40);
	DECLARE @ReturnPrimaryID1 VARCHAR(25);
	DECLARE @EventOwnerUserId INT, @PrevEventTypeId INT, @PrevSeasonTeamId INT, @PrevEventTypeName VARCHAR(40);
	DECLARE @OldRecurrenceException VARCHAR(1000);
	
	
	-- IF ActionType Is 'DELETE' AND DELETE ALL INDIVIDUAL SERIES IS ALSO TRUE
	IF @ActionType = 'DELETE' AND @DeleteAllIndividualEvents = 1 
	BEGIN
		CREATE TABLE #Tmp_IndividualEvent
		(EventMetaId BIGINT);
		
		DECLARE @ParentEventId2 BIGINT, @IndividualEventId BIGINT;
		
		-- find out the parent Event
		SELECT @ParentEventId2 = ParentEventId FROM  [dbo].[EventMeta] WITH (NOLOCK)
		WHERE
			EventMetaId = @EventMetaId;
		
		-- inserting child events
		-- Given Event itself as parent
		IF @ParentEventId2 IS NULL 
		BEGIN
			-- SELECTING CHILD EVENTS
			INSERT INTO #Tmp_IndividualEvent (EventMetaId)
			SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK)
			WHERE
				ParentEventId = @EventMetaId;
				
			INSERT INTO #Tmp_IndividualEvent (EventMetaId) VALUES (@EventMetaId);
		END;
		ELSE
		BEGIN
			-- SELECTING CHILD EVENTS WITH GIVEN EVENTS
			INSERT INTO #Tmp_IndividualEvent (EventMetaId)
			SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK)
			WHERE
				ParentEventId = @ParentEventId2;
			
			-- adding parent event
			INSERT INTO #Tmp_IndividualEvent (EventMetaId)
			SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK)
			WHERE
				EventMetaId = @ParentEventId2;			
		END;
	END;

	-- EVENT Unsubscribed by user Invited
	IF @UnSubscribeFlag = 1 AND @ActionType = 'DELETE'
	BEGIN
		IF  @DeleteAllIndividualEvents = 1 
		BEGIN	
			INSERT INTO EventUnSubscribe (EventMetaId, UserId, IsUnSubscribed, CreatedDate)
			SELECT EventMetaId,@UserId, 1, @CurrentDate
			FROM #Tmp_IndividualEvent;			
		END;
		ELSE
		BEGIN		
			INSERT INTO EventUnSubscribe (EventMetaId, UserId, IsUnSubscribed, CreatedDate)
			VALUES
				(@EventMetaId, @UserId, 1, @CurrentDate);
		END;
		SET @ReturnPrimaryID = ''
		SET @MsgType='OK'
		SET @MsgText='Event Unsubscribed.'
		RETURN;	
	END;
	ELSE
	BEGIN

		IF @ActionType IN ('UPDATE') 
		BEGIN
		print 'manoj1'
			---========== CHECKING OwnerUser, PREVIOUS EventType and SeasonTeamId Before update/delete
			SELECT @EventOwnerUserId = OwnerUserId, @PrevEventTypeId = EventTypeId, @PrevSeasonTeamId = SeasonTeamId
				,@IsTeamEventPrev = IsTeamEvent
			FROM 
				[dbo].[EventMeta]
			WHERE 
				EventMetaId = @EventMetaId;
			
			IF @RequestingUserId <> @EventOwnerUserId 
			AND ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OwnerOrganizationId)) <> 1 AND 
			([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OwnerOrganizationId,'NAME')) <> 'Org_Admin'
			AND ( EXISTS (SELECT 1 FROM SeasonTeamCoach SC
						   INNER JOIN 
							  OrganizationCoach OC
							  ON OC.CoachId = SC.CoachId
						   WHERE
							  OC.UserId = @RequestingUserId
							  AND SC.CoachTitle = 'AC'
							  AND SC.DeletedDate IS NULL
							  AND OC.DeletedDate IS NULL)
			 OR EXISTS (SELECT 1 FROM SeasonTeamCoach SC
						   INNER JOIN 
							  OrganizationCoach OC
							  ON OC.CoachId = SC.CoachId
						   WHERE
							  OC.UserId = @RequestingUserId
							  AND SC.CoachTitle IN ('HC','TM','RC')
							  AND @IsTeamEvent = 0
							  AND SC.DeletedDate IS NULL
							  AND OC.DeletedDate IS NULL))
			OR ( @UserId = @EventOwnerUserId AND @IsParent <> 1 AND @OwnerOrganizationId = 0)
			OR ( @UserId <> @EventOwnerUserId AND @OwnerOrganizationId = 0)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='You do not have permission to edit the Event'
				RETURN;
			END;
			
			IF (@IsExceptionUpdateOnly = 1)
			BEGIN
				
				SELECT @OldRecurrenceException = RecurrenceException
				FROM 
					[dbo].[EventMeta]
				WHERE EventMetaId = @EventMetaId
				AND DeletedDate IS NULL;
				
				UPDATE EventMeta 
				Set RecurrenceException = (CASE WHEN @OldRecurrenceException = @RecurrenceException THEN @RecurrenceException ELSE
											[dbo].[Fn.LastException.GetLocalToUTC](@UserTimezone, @RecurrenceException) END)
				Where EventMetaId = @EventMetaId
				AND DeletedDate IS NULL

				SET @ReturnPrimaryID = ''
				SET @MsgType='OK'
				SET @MsgText='Data updated successfully.'
				RETURN;
			END
		END;

		
		ELSE IF @ActionType IN ('DELETE') 
		BEGIN
			DECLARE @HasAccess BIT, @HasReadAccess BIT
			EXEC [dbo].[sp.EventMeta.CheckPermission]
			@EventMetaId = @EventMetaId
			,@UserID = @UserId
			,@OwnerOrganizationId = @OwnerOrganizationId
			,@HasPermission  = @HasAccess OUTPUT
			,@HasReadPermission = @HasReadAccess OUTPUT
			
			IF (@HasAccess != 1)
			BEGIN
				IF  @DeleteAllIndividualEvents = 1 
				BEGIN	
					INSERT INTO EventUnSubscribe (EventMetaId, UserId, IsUnSubscribed, CreatedDate)
					SELECT T.EventMetaId,@UserId, 1, @CurrentDate
					FROM 
						#Tmp_IndividualEvent T
					LEFT JOIN
						EventUnSubscribe EU WITH (NOLOCK)
						ON T.EventMetaId = EU.EventMetaId
						AND EU.UserId = @UserId
						AND EU.DeletedDate IS NULL
					WHERE 
						EU.EventUnSubscribeId IS NULL
					;			
				END;
				ELSE
				BEGIN
					IF NOT EXISTS(SELECT 1 FROM EventUnSubscribe WHERE EventMetaId = @EventMetaId AND UserId = @UserId AND DeletedDate IS NULL)
					BEGIN
									
						INSERT INTO EventUnSubscribe(EventMetaId, UserId, IsUnSubscribed, CreatedDate)
						VALUES
							(@EventMetaId, @UserId, 1, @CurrentDate)
					END
				END;

				SET @ReturnPrimaryID = ''
				SET @MsgType='OK'
				SET @MsgText='Event Unsubscribed.'
				RETURN;
			END
		END
		
	/*SET @SignUpDueDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@SignUpDueDate);
	SET @PublishedDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@PublishedDate);*/

	IF @SeasonTeamId = 0
		SET @SeasonTeamId = NULL;
	IF @OfferedSeasonId = 0
		SET @OfferedSeasonId = NULL;
	IF @OfferedSeasonTeamId = 0
		SET @OfferedSeasonTeamId = NULL;

	IF (@ActionType <> 'DELETE')
	BEGIN
		
		-- Selecting EventType
		SELECT @EventTypeName = LookUpName
		FROM 
			[dbo].[EventType] WITH (NOLOCK)
		WHERE 
			EventTypeId = @EventTypeId
			AND DeletedDate IS NULL;
			
		/*Season Team can select later after creating event
		IF ((Select EventTypeName from EventType 
				Where EventTypeId = @EventTypeId 
					AND DeletedDate IS NULL) = 'Game' 
					AND ISNULL(@SeasonTeamId, 0) = 0)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Season Team must be selected for EventType-Game.'
			RETURN;
		END*/
		
		
		IF (@ActionType = 'ADD')
		BEGIN
			/*IF ISNULL(@CreatedDate,'') = ''
				SET @CurrentDate = @CreatedDate*/
				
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
				,ReservationId
				,RecurrenceEndDate
			)
			 OUTPUT inserted.EventMetaId INTO @EventMetaOUTPUT
			 VALUES
			(
				@OwnerOrganizationId
				,@UserId
				,@SeasonId
				,(CASE WHEN @EventTypeId = 0 THEN NULL ELSE @EventTypeId END)
				,@EventTitle
				,@StartDateUTC
				,@EndDateUTC
				,@EventTimeZone
				,@AllDayFlag
				,@IsPrivate
				,@ImportanceLevel
				,@RecurrenceRule
				,(case when @RecurrenceID = 0 THEN NULL ELSE @RecurrenceID END)
				,[dbo].[Fn.LastException.GetLocalToUTC] (@UserTimezone, @RecurrenceException)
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
				,@ParentEventId
				,@EventDocumentName
				,@SingleFeeForGroupEvent
				,@ReservationId
				,@RecurrenceEndDate
			)
			-- do not user @@IDENTITY
			--SET @EventMetaId = @@IDENTITY
			SELECT @EventMetaId = Id FROM @EventMetaOUTPUT;
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@EventMetaId)
			
			EXEC [dbo].[sp.DiscountAppliedToEvents.UpdateBulk]
			@DiscountIds = @DiscountIds
			,@EventMetaId = @EventMetaId
			,@RequestingUserId = @RequestingUserId
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT

			
			
			--======= FOR LOCATION
			IF @LocationId > 0
			BEGIN
				EXEC [dbo].[sp.EventMetaLocation.Update]
					@ActionType  = 'ADD'
					,@EventMetaId = @EventMetaId
					,@LocationId = @LocationId
					,@RequestingUserId = @RequestingUserId
			END

			--======= FOR TRYOUT
			IF @EventTypeName = 'program' AND @ProgramTypeCode = 'TRYOUT'
			BEGIN
				INSERT INTO [dbo].[TryoutEvent]
				(TryoutEventId, OfferedSeasonId, OfferedSeasonTeamId, CreatedDate)
				VALUES
				(@EventMetaId, @OfferedSeasonId, @OfferedSeasonTeamId, GETUTCDATE())
			END;
			
							
			-- FOR TOURNAMENT ONLY
			IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK) 
						WHERE EventTypeId = @EventTypeId 
						AND LookupName = 'tournament'
						AND DeletedDate IS NULL)
			BEGIN
				INSERT INTO [dbo].[EventTournament]
				( EventMetaId, TournamentUrl, CreatedDate)
				Values
				(@EventMetaId, @TournamentUrl, @CurrentDate);
				
				-- IF SeasonTeamId is not null
				IF @SeasonTeamId IS NOT NULL
				BEGIN
					-- IF TEAM ROSTER IS ALREADY APPROVED THEN APPOVE THE GAME ROSTER ALSO
					IF EXISTS (SELECT 1 FROM dbo.OrgSeasonTeam WHERE SeasonTeamId = @SeasonTeamId 
								AND RosterStatus = 'A'
								AND DeletedDate IS NULL)
					BEGIN
						EXEC [dbo].[sp.GameRoster.Update]
						@ActionType = 'ADD'
						,@GameRosterId  = @EventMetaId
						,@SeasonTeamId = @SeasonTeamId
						,@GameRosterStatus  = 'A'
						,@RosterName = @EventTitle
						,@CreatedBy  = @RequestingUserId
						,@CreatedDate = @CurrentDate
						,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
						,@MsgType =	@MsgType OUTPUT
						,@MsgText =	@MsgText OUTPUT
						
						EXEC [dbo].[SP.DefaultGameRoster.update]
						@GameRosterId  = @EventMetaId ,
						@SeasonTeamId 	= @SeasonTeamId,
						@RequestingUserId = @RequestingUserId,
						@CurDate	= @CurrentDate
					END
					ELSE
					BEGIN
						EXEC [dbo].[sp.GameRoster.Update]
						@ActionType = 'ADD'
						,@GameRosterId  = @EventMetaId
						,@SeasonTeamId = @SeasonTeamId
						,@GameRosterStatus  = 'N'
						,@RosterName = @EventTitle
						,@CreatedBy  = @RequestingUserId
						,@CreatedDate = @CurrentDate
						,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
						,@MsgType =	@MsgType OUTPUT
						,@MsgText =	@MsgText OUTPUT
					END;
				END;
				
			END;
			
			--=========	ADDING EVENTNOTES == 06-OCT-2015 ===
			IF ISNULL(@Remarks,'') <> ''
			BEGIN
				EXEC [dbo].[sp.EventNotes.Update]
				@ActionType  = 'ADD'
				,@EventNoteId = 0
				,@EventMetaId = @EventMetaId
				,@EventNote = @Remarks
				,@IsActive = 1
				,@RequestingUserId = @RequestingUserId 
				,@CreatedDate = @CurrentDate
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
			END;
				
			IF @EventTypeName = 'game' 
				AND @SeasonTeamId IS NOT NULL
			BEGIN
				IF EXISTS (SELECT 1 FROM dbo.OrgSeasonTeam WHERE SeasonTeamId = @SeasonTeamId 
								AND RosterStatus = 'A'
								AND DeletedDate IS NULL)
				BEGIN
					EXEC [dbo].[sp.GameRoster.Update]
					@ActionType = 'ADD'
					,@GameRosterId  = @EventMetaId
					,@SeasonTeamId = @SeasonTeamId
					,@GameRosterStatus  = 'A'
					,@RosterName = @EventTitle
					,@CreatedBy  = @RequestingUserId
					,@CreatedDate = @CurrentDate
					,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
					,@MsgType =	@MsgType OUTPUT
					,@MsgText =	@MsgText OUTPUT
					
					EXEC [dbo].[SP.DefaultGameRoster.update]
					@GameRosterId  = @EventMetaId ,
					@SeasonTeamId 	= @SeasonTeamId,
					@RequestingUserId = @RequestingUserId,
					@CurDate	= @CurrentDate
				END
				ELSE
				BEGIN
					EXEC [dbo].[sp.GameRoster.Update]
					@ActionType = 'ADD'
					,@GameRosterId  = @EventMetaId
					,@SeasonTeamId = @SeasonTeamId
					,@GameRosterStatus  = 'N'
					,@RosterName = @EventTitle
					,@CreatedBy  = @RequestingUserId
					,@CreatedDate = @CurrentDate
					,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
					,@MsgType =	@MsgType OUTPUT
					,@MsgText =	@MsgText OUTPUT
				END;
			END;

			SET @MsgType='OK'
			SET @MsgText='Data added successfully.1'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
		print 'manoj11'
			SELECT @OldRecurrenceException = RecurrenceException
				FROM 
					[dbo].[EventMeta]
				WHERE EventMetaId = @EventMetaId
				AND DeletedDate IS NULL;
				
			--======== CHECK THE QUOTA OF EVENT ==========
			SELECT @AttendeeCnt = COUNT(*) 
			FROM 
				[dbo].[InviteesAttendance] WITH (NOLOCK)
			WHERE 
				EventMetaId = @EventMetaId
				AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
				AND DeletedDate IS NULL;
				
			IF @AttendeeCnt > @MaxMemberAllowed
			BEGIN
				SET @ReturnPrimaryId = ''
				SET @MsgType='ERROR'
				SET @MsgText='Already signuped by more players than MaxMemberAllowed limit given.'
				RETURN;
			END;
				
			SELECT 
				@ParentEventId3 = ParentEventId 
				,@PreSingleFeeForGroupEvent = ISNULL(SingleFeeForGroupEvent,0) 
			--	,@PreFeeAmount = FeeAmount
			--	,@PreSurveyId = SurveyId
			FROM 
				[dbo].[EventMeta] WITH (NOLOCK) 
			WHERE 
				EventMetaId = @EventMetaId;
				
			IF @ParentEventId3 IS NULL 
				SET @ParentEventId3 = @EventMetaId;
			
			-- IF PAYMENT OF EVENT IS ALREADY DONE THEN NOT ALLOW TO CHANGE 'SingleFeeForGroupEvent'
			IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN [dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON PS.PaymentStatusId = EP.PaymentStatusId
						WHERE EventMetaId = @ParentEventId3
						AND PS.LookupName <> 'cancel')
			BEGIN
				IF NOT EXISTS (SELECT 1 FROM [dbo].[EventMeta] 
							WHERE EventMetaId = @EventMetaId 
							AND ISNULL(SingleFeeForGroupEvent,0) = ISNULL(@SingleFeeForGroupEvent,0))
				BEGIN
					SET @ReturnPrimaryID = ''
					SET @MsgType='ERROR'
					SET @MsgText='One of Event from group is paid. Not allowed to change SingleFeeForGroupEvent.'
					RETURN;
				END;
			END;
			
			--======= SingleFeeForGroupEvent IS true in Event but try to change FeeAmount, DiscountId and Suryvey Id
			IF @PreSingleFeeForGroupEvent = 1 AND @SingleFeeForGroupEvent = 1
			BEGIN
				IF ISNULL(@UpdateSeriesIndividual,0) = 0
				BEGIN
					SELECT 
						@PreFeeAmount = FeeAmount
						,@PreSurveyId = SurveyId
					FROM 
						[dbo].[EventMeta] WITH (NOLOCK) 
					WHERE 
						EventMetaId = @EventMetaId;
					
					-- getting Discount Id in tabular form
					SELECT 
						items
					INTO #Tmp_Discount
					FROM [dbo].[SplitBy](@DiscountIds,',');
					
					SET @Cnt1 = (SELECT COUNT(*) FROM #Tmp_Discount);
					
					SET @Cnt2 = (SELECT  COUNT(*)
					FROM
						DiscountAppliedToEvents D
					INNER JOIN
						#Tmp_Discount T
						ON T.items = D.DiscountId
					WHERE
						D.EventMetaId = @EventMetaId);
						
					IF @PreFeeAmount <> @FeeAmount OR @PreSurveyId <> @SurveyId OR @Cnt1 <> @Cnt2
					BEGIN
						SET @ReturnPrimaryID = 0
						SET @MsgType='ERROR'
						SET @MsgText='Not allowed to change EventFee, Survey and Discount coupon. Event used SingleFeeForGroupEvent'
						RETURN;					
					END;
				END;
			END;
				
			BEGIN TRANSACTION EventUpdate
				
			IF @UpdateSeriesIndividual = 1
			BEGIN
				--INSERT INTO ERRORLOG (errorManual) values ('UpdateSeriesIndividual');
				
				
				EXEC [dbo].[sp.EventMetaSeries.Update_V2]
				@ActionType = ''
					,@EventMetaId = @EventMetaId
					,@OwnerOrganizationId = @OwnerOrganizationId 
					,@SeasonId	= @SeasonId
					,@EventTypeId = @EventTypeId
					,@EventTitle = @EventTitle
					,@StartDate = @StartDate
					,@EndDate = @EndDate
					,@EventTimeZone = @EventTimeZone
					,@AllDayFlag = @AllDayFlag
					,@RecurrenceRule = @RecurrenceRule
					,@RecurrenceID = @RecurrenceID
					,@RecurrenceException = @RecurrenceException
					,@Description = @Description
					,@Remarks = @Remarks
					,@LocationId = @LocationId
					,@Location = @Location
					,@IsTeamEvent = @IsTeamEvent
					,@EventStatusId = @EventStatusId 
					,@CheckAttendance = @CheckAttendance
					,@IsActive = @IsActive
					,@UserId	= @UserId
					,@RequestingUserId = @RequestingUserId
					,@IsPublicEvent = @IsPublicEvent
					,@IsFeeRequired = @IsFeeRequired
					,@IsSignUpRequired = @IsSignUpRequired
					,@SignUpDueDate = @SignUpDueDate
					,@IsPublished = @IsPublished
					,@PublishedDate = @PublishedDate
					,@FeeAmount = @FeeAmount
					,@MaxMemberAllowed = @MaxMemberAllowed
					,@ReminderTime = @ReminderTime
					,@IsOrganizationEvent = @IsOrganizationEvent
					,@WaitingListAllowed = @WaitingListAllowed
					,@VisibilityFlag = @VisibilityFlag
					,@ReminderFlag = @ReminderFlag
					,@InviteeXML = @InviteeXML
					,@EventCoachesXML = @EventCoachesXML
					,@EmailInviteesXML = @EmailInviteesXML
					,@ProgramTypeCode	= @ProgramTypeCode
					,@AgeGroupId		= @AgeGroupId
					,@ProgramTemplateId = @ProgramTemplateId
					,@SeasonTeamId = @SeasonTeamId
					,@OpponentTeamId = @OpponentTeamId
					,@Opponent = @Opponent
					,@IsPrivate = @IsPrivate
					,@ImportanceLevel = @ImportanceLevel 
					,@UnSubscribeFlag = @UnSubscribeFlag
					,@OfferedSeasonId = @OfferedSeasonId
					,@OfferedSeasonTeamId = @OfferedSeasonTeamId
					,@HasSurvey	= @HasSurvey
					,@SurveyId	= @SurveyId	
					,@TournamentUrl	= @TournamentUrl
					,@IsExceptionUpdateOnly = @IsExceptionUpdateOnly
					,@UserTimezone  = @UserTimezone
					,@PlayerCanExecute	= @PlayerCanExecute
					,@CreditCardFeesByInvitee = @CreditCardFeesByInvitee 
					,@TransactionFeesByInvitee = @TransactionFeesByInvitee
					,@DiscountIds = @DiscountIds
					,@ParentEventId = @ParentEventId
					,@EventImage = @EventImage
					,@AddNewInviteesInAllIndividualEvents = @AddNewInviteesInAllIndividualEvents
					,@EventImageRemove =@EventImageRemove
					,@EventDocument	= @EventDocument
					,@SingleFeeForGroupEvent = @SingleFeeForGroupEvent
					,@EventDocumentRemove = @EventDocumentRemove
					,@EventDocumentName = @EventDocumentName
					,@DeleteAllIndividualEvents = @DeleteAllIndividualEvents
					,@ReturnPrimaryID	= @ReturnPrimaryID
					,@ReturnGUID		= @ReturnGUID
					,@MsgType	= @MsgType
					,@MsgText	= @MsgText
				
				IF @MsgType = 'ERROR' --OR @MsgType IS NULL
				BEGIN
					--declare @b int = @@TRANCOUNT;
					IF @@TRANCOUNT > 0
						ROLLBACK ;
					
					INSERT INTO ERRORLOG (errornumber, errorMessage, errorLine,errorProc, ErrorDate)
					values (Error_number(), Error_message(), Error_line(), 'EventMeta.Updatedetails_v2',@currentDate);
					/*INSERT INTO ERRORLOG (errorManual) values ('LAST1 @@TRANCOUNT : '+ cast(@@TRANCOUNT as varchar(10)) 
						+ '   b @@TRANCOUNT : '+ cast(@b as varchar(10)));*/
					RETURN;
				END;
				
			END;
			
				
			
			
			BEGIN TRY
						
			/*UPDATE [dbo].[EventMeta]
			SET
				SingleFeeForGroupEvent = @SingleFeeForGroupEvent
			WHERE
				EventMetaId = @EventMetaId;*/
				
			print 'manoj2'
			UPDATE [dbo].[EventMeta]
			SET
				[OwnerOrganizationId] = CASE WHEN ISNULL(@OwnerOrganizationId,0) = 0 THEN [OwnerOrganizationId] ELSE @OwnerOrganizationId END
				,[EventTypeId] = CASE WHEN ISNULL(@EventTypeId,0) = 0 THEN [EventTypeId] ELSE @EventTypeId END
				--,[SeasonId] = CASE WHEN ISNULL(@SeasonId,0) = 0 THEN [SeasonId] ELSE @SeasonId END
				,[EventTitle] = CASE WHEN ISNULL(@EventTitle,'') = '' THEN [EventTitle] ELSE @EventTitle END
				,[StartDate] = CASE WHEN ISNULL(@StartDate,'') = '' THEN [StartDate] ELSE @StartDateUTC END
				,[EndDate] = CASE WHEN ISNULL(@EndDate,'') = '' THEN [EndDate] ELSE @EndDateUTC END
				,[EventTimeZone] = CASE WHEN ISNULL(@EventTimeZone,'') = '' THEN [EventTimeZone] ELSE @EventTimeZone END
				,[AllDayFlag] = @AllDayFlag
				,[IsPrivate] = @IsPrivate
				,[ImportanceLevel] = @ImportanceLevel
				,[RecurrenceRule] = @RecurrenceRule --CASE WHEN ISNULL(@RecurrenceRule,'') = '' THEN NULL ELSE @RecurrenceRule END
				,[RecurrenceID] = CASE WHEN ISNULL(@RecurrenceID,0) = 0 THEN [RecurrenceID] ELSE @RecurrenceID END
				,[RecurrenceException] = (CASE WHEN @OldRecurrenceException = @RecurrenceException THEN @RecurrenceException ELSE
											[dbo].[Fn.LastException.GetLocalToUTC](@UserTimezone, @RecurrenceException) END)
				--,[RecurrenceException] = @RecurrenceException -- CASE WHEN ISNULL(@RecurrenceException,'') = '' THEN [RecurrenceException] ELSE @RecurrenceException END
				,[Description] = @Description
				,[Remarks] = @Remarks
				,[Location] = @Location
				,[IsTeamEvent] =  @IsTeamEvent 
				,[EventStatusId] = @EventStatusId
				,[CheckAttendance] = @CheckAttendance
				,[IsActive] = @IsActive
				,[UpdatedBy] = @RequestingUserId
				,[UpdatedDate] =  @CurrentDate 
				,[IsPublicEvent] = @IsPublicEvent
				,[IsFeeRequired] = @IsFeeRequired
				,[IsSignUpRequired] = @IsSignUpRequired
				,[SignUpDueDate] = @SignUpDueDateUTC
				,[IsPublished] = @IsPublished --CASE WHEN ISNULL(@IsPublished,1) = 1 THEN [IsPublished] ELSE @IsPublished END
				,[PublishedDate] = @PublishedDate
				,[FeeAmount] = @FeeAmount
				,[MaxMemberAllowed] = @MaxMemberAllowed
				,[ReminderTime] = @ReminderTime
				,[IsOrganizationEvent] = @IsOrganizationEvent
				,[WaitingListAllowed] = @WaitingListAllowed
				,[VisibilityFlag] =  @VisibilityFlag
				,[ReminderFlag] = @ReminderFlag
				,[SeasonTeamId] =  @SeasonTeamId 
				,OpponentTeamId = @OpponentTeamId
				,[Opponent] = @Opponent
				,ProgramTypeCode = @ProgramTypeCode
				,ProgramTemplateId = @ProgramTemplateId
				,AgeGroupId = CASE WHEN ISNULL(@AgeGroupId,0) = 0 THEN [AgeGroupId] ELSE @AgeGroupId END
				,SurveyId = @SurveyId
				,HasSurvey = ISNULL(@HasSurvey,0)
				,PlayerCanExecute = ISNULL(@PlayerCanExecute,0)
				,CreditCardFeesByInvitee = @CreditCardFeesByInvitee
				,TransactionFeesByInvitee = @TransactionFeesByInvitee
				,EventImage = (CASE WHEN @EventImageRemove = 1 THEN '' WHEN @EventImageRemove = 0 AND ISNULL(@EventImage,'') <> '' THEN  @EventImage
							ELSE EventImage END)
				,EventDocument = (CASE WHEN @EventDocumentRemove = 1 THEN '' WHEN @EventDocumentRemove = 0 AND ISNULL(@EventDocument,'') <> '' THEN  @EventDocument
							ELSE EventDocument END)
				,EventDocumentName = @EventDocumentName
				,SingleFeeForGroupEvent = @SingleFeeForGroupEvent
				,ReservationId = @ReservationId
				,RecurrenceEndDate = @RecurrenceEndDate
				--,ParentEventId = @ParentEventId
			WHERE EventMetaId = @EventMetaId
			AND DeletedDate IS NULL
			print 'manoj3'
			-- associating discount Ids with EventMeta
			EXEC [dbo].[sp.DiscountAppliedToEvents.UpdateBulk]
			@DiscountIds = @DiscountIds
			,@EventMetaId = @EventMetaId
			,@RequestingUserId = @RequestingUserId
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT
			
			--=== update opponent in gameStat
			IF EXISTS (SELECT 1 FROM [dbo].[GMGameStat] WITH (NOLOCK)
						WHERE
							GameRosterId = @EventMetaId
							AND DeletedDate IS NULL)
			BEGIN
				UPDATE [dbo].[GMGameStat]
				SET
					OpponentTeamId = @OpponentTeamId,
					OpponentTeamName = @Opponent
				WHERE
					GameRosterId = @EventMetaId
					AND DeletedDate IS NULL;
				
			END;
			
			END TRY
			BEGIN CATCH
				SET @ReturnPrimaryID = 0
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating EventMeta'
				IF @@TRANCOUNT > 0
					ROLLBACK 
				RETURN;
			END CATCH
			print 'manoj4'
			--====== UPDATE LOCATION
			IF(@LocationId > 0)
			BEGIN
				DECLARE @ExistingLocationID BIGINT

				IF(EXISTS (SELECT 1 from [dbo].[EventMetaLocation] where EventMetaId = @EventMetaId and deleteddate is null))
					BEGIN
						Select @ExistingLocationID = LocationId 
						from [dbo].[EventMetaLocation] where EventMetaId = @EventMetaId and deleteddate is null

						IF(@ExistingLocationID != @LocationId)
						BEGIN
							EXEC [dbo].[sp.EventMetaLocation.Update]
							 @ActionType  = 'UPDATE'
							,@EventMetaId = @EventMetaId
							,@LocationId = @LocationId
							,@RequestingUserId = @RequestingUserId
						END
					END
				ELSE
					BEGIN
						EXEC [dbo].[sp.EventMetaLocation.Update]
							@ActionType  = 'ADD'
							,@EventMetaId = @EventMetaId
							,@LocationId = @LocationId
							,@RequestingUserId = @RequestingUserId
					END
			END
			ELSE
			BEGIN
				EXEC [dbo].[sp.EventMetaLocation.Update]
					@ActionType  = 'DELETE'
				,@EventMetaId = @EventMetaId
				,@LocationId = @LocationId
				,@RequestingUserId = @RequestingUserId
			END
			--======= FOR TRYOUT
			IF ISNULL(@ProgramTypeCode,'') = 'TRYOUT'
			BEGIN
				-- DATA NOT EXISTS IN TryoutEvent Table
				IF NOT EXISTS (SELECT 1 FROM [dbo].[TryoutEvent] WHERE TryoutEventId = @EventMetaId)
				BEGIN
					INSERT INTO [dbo].[TryoutEvent]
					(TryoutEventId, OfferedSeasonId, OfferedSeasonTeamId, CreatedDate)
					VALUES
					(@EventMetaId, @OfferedSeasonId, @OfferedSeasonTeamId, GETUTCDATE());
				END;
				ELSE
				BEGIN
					UPDATE [dbo].[TryoutEvent]
					SET OfferedSeasonId = @OfferedSeasonId
						,OfferedSeasonTeamId = @OfferedSeasonTeamId
						,UpdatedDate = GETUTCDATE()
					WHERE
						TryoutEventId = @EventMetaId;
				END;				
						
			END;
			ELSE
			BEGIN
				DELETE FROM [dbo].[TryoutEvent] WHERE TryoutEventId = @EventMetaId;
			END;
			
			--=== IF Event Type is changed
			IF @PrevEventTypeId <> @EventTypeId 
			BEGIN
				
				
				-- if previous event type is game/tournament but current event Type is not game/tournament
				IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
							WHERE EventTypeId = @PrevEventTypeId
							AND LookUpName IN ('game','tournament')
							AND DeletedDate IS NULL )
					AND NOT EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
							WHERE EventTypeId = @EventTypeId
							AND LookUpName IN ('game','tournament')
							AND DeletedDate IS NULL)
				BEGIN
					-- GAME ROSTER IS ALREADY APPROVED
					IF EXISTS (SELECT 1 FROM [dbo].[GameRoster] WITH (NOLOCK)
								WHERE GameRosterId = @EventMetaId 
								AND GameRosterStatus = 'A'
								AND DeletedDate IS NULL)
					BEGIN
						SET @ReturnPrimaryID = 0
						SET @MsgType = 'ERROR'
						SET @MsgText='Game roster is approved. You are not allowed to change the event type';
						IF @@TRANCOUNT > 0
							ROLLBACK 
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
							WHERE 
								GRP.GameRosterId = @EventMetaId
								
							DELETE FROM [dbo].[GameRosterPlayer] WHERE GameRosterId = @EventMetaId
							
							-- delete coach of gamerosterCoach
							DELETE FROM [dbo].[GameRosterCoach] WHERE GameRosterId = @EventMetaId 
							
							-- delete from GameLineUpCard
							DELETE FROM [dbo].[GameLineUpCard] WHERE GameRosterId = @EventMetaId 
							
							-- Delete from GameRoster
							DELETE FROM [dbo].[GameRoster] WHERE GameRosterId = @EventMetaId ;
						END TRY
						BEGIN CATCH
							SET @ReturnPrimaryID = 0
							SET @MsgType='ERROR'
							SET @MsgText='Error in updating event type'
							IF @@TRANCOUNT > 0
								ROLLBACK 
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
							WHERE EventTypeId = @PrevEventTypeId
							AND LookUpName IN ('game','tournament')
							AND DeletedDate IS NULL)
					AND @SeasonTeamId IS NOT NULL
				BEGIN
					
					IF EXISTS (SELECT 1 FROM dbo.OrgSeasonTeam WHERE SeasonTeamId = @SeasonTeamId 
								AND RosterStatus = 'A'
								AND DeletedDate IS NULL)
					BEGIN
						EXEC [dbo].[sp.GameRoster.Update]
						@ActionType = 'ADD'
						,@GameRosterId  = @EventMetaId
						,@SeasonTeamId = @SeasonTeamId
						,@GameRosterStatus  = 'A'
						,@RosterName = @EventTitle
						,@CreatedBy  = @RequestingUserId
						,@CreatedDate = @CurrentDate
						,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
						,@MsgType =	@MsgType OUTPUT
						,@MsgText =	@MsgText OUTPUT
						
						
						EXEC [dbo].[SP.DefaultGameRoster.update]
						@GameRosterId  = @EventMetaId ,
						@SeasonTeamId 	= @SeasonTeamId,
						@RequestingUserId = @RequestingUserId,
						@CurDate	= @CurrentDate
					END
					ELSE
					BEGIN
						EXEC [dbo].[sp.GameRoster.Update]
						@ActionType = 'ADD'
						,@GameRosterId  = @EventMetaId
						,@SeasonTeamId = @SeasonTeamId
						,@GameRosterStatus  = 'N'
						,@RosterName = @EventTitle
						,@CreatedBy  = @RequestingUserId
						,@CreatedDate = @CurrentDate
						,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
						,@MsgType =	@MsgType OUTPUT
						,@MsgText =	@MsgText OUTPUT
						
					END;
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
					IF @PrevSeasonTeamId IS NULL AND @SeasonTeamId IS NOT NULL
					BEGIN
						IF EXISTS (SELECT 1 FROM dbo.OrgSeasonTeam WHERE SeasonTeamId = @SeasonTeamId 
								AND RosterStatus = 'A'
								AND DeletedDate IS NULL)
						BEGIN
							EXEC [dbo].[sp.GameRoster.Update]
							@ActionType = 'ADD'
							,@GameRosterId  = @EventMetaId
							,@SeasonTeamId = @SeasonTeamId
							,@GameRosterStatus  = 'A'
							,@RosterName = @EventTitle
							,@CreatedBy  = @RequestingUserId
							,@CreatedDate = @CurrentDate
							,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
							,@MsgType =	@MsgType OUTPUT
							,@MsgText =	@MsgText OUTPUT
							
							EXEC [dbo].[SP.DefaultGameRoster.update]
							@GameRosterId  = @EventMetaId ,
							@SeasonTeamId 	= @SeasonTeamId,
							@RequestingUserId = @RequestingUserId,
							@CurDate	= @CurrentDate
						END
						ELSE
						BEGIN
							EXEC [dbo].[sp.GameRoster.Update]
							@ActionType = 'ADD'
							,@GameRosterId  = @EventMetaId
							,@SeasonTeamId = @SeasonTeamId
							,@GameRosterStatus  = 'N'
							,@RosterName = @EventTitle
							,@CreatedBy  = @RequestingUserId
							,@CreatedDate = @CurrentDate
							,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
							,@MsgType =	@MsgType OUTPUT
							,@MsgText =	@MsgText OUTPUT
						END;
					END;
				
					-- IF SEASON TEAM IS CHANGED
					IF @PrevSeasonTeamId <> @SeasonTeamId
					BEGIN
						-- GAME ROSTER IS ALREADY APPROVED
						IF EXISTS (SELECT 1 FROM [dbo].[GameRoster] WITH (NOLOCK)
								WHERE GameRosterId = @EventMetaId 
								AND GameRosterStatus = 'A'
								AND DeletedDate IS NULL)
						BEGIN
							SET @ReturnPrimaryID = 0
							SET @MsgType='ERROR'
							SET @MsgText='Game roster is approved. You are not allowed to change the season team'
							IF @@TRANCOUNT > 0
								ROLLBACK 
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
							WHERE 
								GRP.GameRosterId = @EventMetaId

							-- delete from GameLineUpCard
							DELETE FROM [dbo].[GameLineUpCard] WHERE GameRosterId = @EventMetaId 
								
							DELETE FROM [dbo].[GameRosterPlayer] WHERE GameRosterId = @EventMetaId
							
							-- delete coach of gamerosterCoach
							DELETE FROM [dbo].[GameRosterCoach] WHERE GameRosterId = @EventMetaId 
							
							
							
							END TRY
							BEGIN CATCH
								SET @ReturnPrimaryID = 0
								SET @MsgType='ERROR'
								SET @MsgText='Error in updating season team'
								IF @@TRANCOUNT > 0
									ROLLBACK 
								RETURN;
							END CATCH
							
							BEGIN
								IF EXISTS (SELECT 1 FROM dbo.OrgSeasonTeam WHERE SeasonTeamId = @SeasonTeamId 
											AND RosterStatus = 'A'
											AND DeletedDate IS NULL)
								BEGIN
									EXEC [dbo].[sp.GameRoster.Update]
									@ActionType = 'UPDATE'
									,@GameRosterId  = @EventMetaId
									,@SeasonTeamId = @SeasonTeamId
									,@GameRosterStatus  = 'A'
									,@RosterName = @EventTitle
									,@CreatedBy  = @RequestingUserId
									,@CreatedDate = @CurrentDate
									,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
									,@MsgType =	@MsgType OUTPUT
									,@MsgText =	@MsgText OUTPUT
									
									EXEC [dbo].[SP.DefaultGameRoster.update]
									@GameRosterId  = @EventMetaId ,
									@SeasonTeamId 	= @SeasonTeamId,
									@RequestingUserId = @RequestingUserId,
									@CurDate	= @CurrentDate
								END
								ELSE
								BEGIN
									EXEC [dbo].[sp.GameRoster.Update]
									@ActionType = 'UPDATE'
									,@GameRosterId  = @EventMetaId
									,@SeasonTeamId = @SeasonTeamId
									,@GameRosterStatus  = 'N'
									,@RosterName = @EventTitle
									,@CreatedBy  = @RequestingUserId
									,@CreatedDate = @CurrentDate
									,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
									,@MsgType =	@MsgType OUTPUT
									,@MsgText =	@MsgText OUTPUT
								END;
								
								
							
							END;
						END;
						
					END;
				END;
			END;
			
			
			
			
			--=== FOR TOURNAMENT
			IF  EXISTS (SELECT 1 FROM EventType WHERE EventTypeId = @EventTypeId AND LookupName = 'tournament') AND 
				EXISTS (SELECT 1 FROM [dbo].[EventTournament] WHERE EventMetaId = @EventMetaId)
			BEGIN
				UPDATE [dbo].[EventTournament]
				SET TournamentUrl = @TournamentUrl
				, UpdatedDate = @CurrentDate
				, DeletedDate  = NULL
				WHERE EventMetaId = @EventMetaId;
			END;
			ELSE IF  EXISTS (SELECT 1 FROM EventType WHERE EventTypeId = @EventTypeId AND LookupName = 'tournament') AND 
				NOT EXISTS (SELECT 1 FROM [dbo].[EventTournament] WHERE EventMetaId = @EventMetaId)
			BEGIN
				INSERT INTO [dbo].[EventTournament]
				( EventMetaId, TournamentUrl, CreatedDate)
				Values
				(@EventMetaId, @TournamentUrl, @CurrentDate);
			END;
			ELSE IF NOT EXISTS (SELECT 1 FROM EventType WHERE EventTypeId = @EventTypeId AND LookupName = 'tournament') AND 
				 EXISTS (SELECT 1 FROM [dbo].[EventTournament] WHERE EventMetaId = @EventMetaId)
			BEGIN
				DELETE FROM [dbo].[EventTournament]
				WHERE EventMetaId = @EventMetaId;
			END;
				 

			--=========	ADDING EVENTNOTES == 06-OCT-2015 ===
			IF ISNULL(@Remarks,'') <> ''
			BEGIN
				EXEC [dbo].[sp.EventNotes.Update]
				@ActionType  = 'ADD'
				,@EventNoteId = 0
				,@EventMetaId = @EventMetaId
				,@EventNote = @Remarks
				,@IsActive = 1
				,@RequestingUserId = @RequestingUserId 
				,@CreatedDate = @CurrentDate
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
			END;
			
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@EventMetaId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
			COMMIT ;
		END
	END
	ELSE
	BEGIN
		PRINT @CurrentDate
		PRINT @EventMetaId
		
		-- ALL RELATED INDIVIDUAL TO DELETE
		IF @DeleteAllIndividualEvents = 1
		BEGIN
			BEGIN TRANSACTION DeleteIndividualEvent
			
			-- delete from EventTournament table
			DELETE FROM [dbo].[EventTournament] WHERE EventMetaId IN (SELECT EventMetaId FROM #Tmp_IndividualEvent);
			
			-- DELETE FROM TryoutEvent Table
			DELETE FROM [dbo].[TryoutEvent] WHERE TryoutEventId IN (SELECT EventMetaId FROM #Tmp_IndividualEvent);
			
			-- if previous event type is game 
			IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
						WHERE EventTypeId = @PrevEventTypeId
						AND LookUpName IN ('game','tournament')
						AND DeletedDate IS NULL )
			BEGIN
				-- GAME ROSTER IS ALREADY APPROVED
				IF EXISTS (SELECT 1 FROM [dbo].[GameRoster] G WITH (NOLOCK)
							INNER JOIN
								#Tmp_IndividualEvent T
								ON G.GameRosterId = T.EventMetaId
							WHERE G.GameRosterStatus = 'A'
							AND G.DeletedDate IS NULL)
				BEGIN
					SET @ReturnPrimaryID = 0
					SET @MsgType='ERROR'
					SET @MsgText='Game roster is approved. You are not allowed delete the event'
					IF @@TRANCOUNT > 0
						ROLLBACK TRANSACTION 
					RETURN;
				END;
				
				BEGIN TRY
					-- delete all the player of gameroster AND player positions
					DELETE GRPP 
					FROM 
						[dbo].[GameRosterplayerPosition] GRPP
					INNER JOIN
						[dbo].[GameRosterPlayer] GRP
						ON GRPP.GameRosterPlayerId = GRP.GameRosterPlayerId
					INNER JOIN
						#Tmp_IndividualEvent T
						ON GRP.GameRosterId = T.EventMetaId
					
						
					DELETE FROM [dbo].[GameRosterPlayer] WHERE GameRosterId IN (SELECT EventMetaId FROM #Tmp_IndividualEvent)
					
					-- delete coach of gamerosterCoach
					DELETE FROM [dbo].[GameRosterCoach] WHERE GameRosterId IN (SELECT EventMetaId FROM #Tmp_IndividualEvent)
					
					-- delete from GameLineUpCard
					DELETE FROM [dbo].[GameLineUpCard] WHERE GameRosterId IN (SELECT EventMetaId FROM #Tmp_IndividualEvent)
					
					-- Delete from GameRoster
					DELETE FROM [dbo].[GameRoster] WHERE GameRosterId IN (SELECT EventMetaId FROM #Tmp_IndividualEvent) ;
				END TRY 
				BEGIN CATCH
					SET @ReturnPrimaryID = 0
					SET @MsgType='ERROR'
					SET @MsgText='Error in deleting gameroster'
					IF @@TRANCOUNT > 0
						ROLLBACK TRANSACTION 
					RETURN;
				END CATCH
			END;	
			
			-- delete from EventLocation
			DELETE FROM [dbo].EventMetaLocation where EventMetaId IN (SELECT EventMetaId FROM #Tmp_IndividualEvent)

			UPDATE EM
			SET 
				EM.[IsActive] = 0
				,EM.[DeletedDate] = @CurrentDate
				,EM.[DeletedBy] = @RequestingUserId
			FROM
				[dbo].[EventMeta] EM
			INNER JOIN
				#Tmp_IndividualEvent T
				ON EM.EventMetaId = T.EventMetaId
			WHERE EM.DeletedDate IS NULL;
			
			-- Delete all invite acceptances
			UPDATE IA
			SET 
				IA.DeletedDate = @CurrentDate
				,IA.DeletedBy = @RequestingUserId
			FROM
				[dbo].[InviteesAttendance] IA
			INNER JOIN
				#Tmp_IndividualEvent T
				ON IA.EventMetaId = T.EventMetaId
				
			-- Delete all the Event Invitees from the List
			UPDATE EI
			SET 
				EI.DeletedDate = @CurrentDate
				,EI.DeletedBy = @RequestingUserId
			FROM
				[dbo].[EventInvitees] EI
			INNER JOIN
				#Tmp_IndividualEvent T
				ON EI.EventMetaId = T.EventMetaId
				
			-- Delete all the Email Invitees from the list
			UPDATE EI
			SET
				EI.DeletedDate = @CurrentDate
				,EI.DeletedBy = @RequestingUserId
			FROM
				[dbo].[EventEmailInvitation] EI
			INNER JOIN
				#Tmp_IndividualEvent T
				ON EI.EventMetaId = T.EventMetaId
			
			
			-- Delete All the EventNotes from the list
			UPDATE E
			SET 
				[IsActive] = 0
			FROM 
				[dbo].[EventNotes] E
			INNER JOIN
				#Tmp_IndividualEvent T
				ON E.EventMetaId = T.EventMetaId
			

			-- Delete all tryouts that have already accepted or joined.
			UPDATE T 
			SET 
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			FROM
				[dbo].[Tryouts] T
			INNER JOIN
				#Tmp_IndividualEvent TE
				ON T.EventMetaId = TE.EventMetaId
				
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@EventMetaId)
			SET @MsgType='OK'
			SET @MsgText='Data deleted successfully.'
			
			COMMIT TRANSACTION ;
			
			
			
		END;
		ELSE
		BEGIN
			
			BEGIN TRANSACTION EventDelete
			
			-- delete from EventTournament table
			DELETE FROM [dbo].[EventTournament] WHERE EventMetaId = @EventMetaId
				
			-- DELETE FROM TryoutEvent Table
			DELETE FROM [dbo].[TryoutEvent] WHERE TryoutEventId = @EventMetaId;
			
			-- if previous event type is game 
			IF EXISTS (SELECT 1 FROM [dbo].[EventType] WITH (NOLOCK)
						WHERE EventTypeId = @PrevEventTypeId
						AND LookUpName IN ('game','tournament')
						AND DeletedDate IS NULL )
			BEGIN
				-- GAME ROSTER IS ALREADY APPROVED
				IF EXISTS (SELECT 1 FROM [dbo].[GameRoster] WITH (NOLOCK)
							WHERE GameRosterId = @EventMetaId 
							AND GameRosterStatus = 'A'
							AND DeletedDate IS NULL)
				BEGIN
					SET @ReturnPrimaryID = 0
					SET @MsgType='ERROR'
					SET @MsgText='Game roster is approved. You are not allowed delete the event'
					IF @@TRANCOUNT > 0
						ROLLBACK TRANSACTION 
					RETURN;
				END;
				
				BEGIN TRY
					-- delete all the player of gameroster AND player positions
					DELETE GRPP 
					FROM 
						[dbo].[GameRosterplayerPosition] GRPP
					INNER JOIN
						[dbo].[GameRosterPlayer] GRP
						ON GRPP.GameRosterPlayerId = GRP.GameRosterPlayerId
					WHERE 
						GRP.GameRosterId = @EventMetaId
						
					DELETE FROM [dbo].[GameRosterPlayer] WHERE GameRosterId = @EventMetaId
					
					-- delete coach of gamerosterCoach
					DELETE FROM [dbo].[GameRosterCoach] WHERE GameRosterId = @EventMetaId 
					
					-- delete from GameLineUpCard
					DELETE FROM [dbo].[GameLineUpCard] WHERE GameRosterId = @EventMetaId 
					
					-- Delete from GameRoster
					DELETE FROM [dbo].[GameRoster] WHERE GameRosterId = @EventMetaId ;
				END TRY 
				BEGIN CATCH
					SET @ReturnPrimaryID = 0
					SET @MsgType='ERROR'
					SET @MsgText='Error in deleting gameroster'
					IF @@TRANCOUNT > 0
						ROLLBACK TRANSACTION 
					RETURN;
				END CATCH
			END;
			
			-- delete from EventLocation
			DELETE FROM [dbo].EventMetaLocation where EventMetaId = @EventMetaId

			UPDATE [dbo].[EventMeta]
			SET 
				[IsActive] = 0
				,[DeletedDate] = @CurrentDate
				,[DeletedBy] = @RequestingUserId
			WHERE EventMetaId = @EventMetaId
			AND DeletedDate IS NULL;
			
			/*-- deleting all the discount Ids associated
			EXEC [dbo].[sp.DiscountAppliedToEvents.UpdateBulk]
			@DiscountIds = ''
			,@EventMetaId = @EventMetaId
			,@RequestingUserId = @RequestingUserId
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT*/
			
			-- deleting exception events
			UPDATE [dbo].[EventMeta]
			SET 
				[IsActive] = 0
				,[DeletedDate] = @CurrentDate
				,[DeletedBy] = @RequestingUserId
			WHERE RecurrenceId = @EventMetaId
			AND DeletedDate IS NULL;
			
			

			-- Delete all invite acceptances
			UPDATE [dbo].[InviteesAttendance]
			SET 
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE EventInviteesId IN (
				SELECT EventInviteesId FROM EventInvitees WHERE EventMetaId = @EventMetaId
			)

			-- Delete all the Event Invitees from the List
			UPDATE [dbo].[EventInvitees]
			SET 
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE [EventMetaId] = @EventMetaId
			
			-- Delete all the Email Invitees from the list
			UPDATE [dbo].[EventEmailInvitation]
			SET
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE [EventMetaId] = @EventMetaId
			
			-- Delete All the EventNotes from the list
			UPDATE [dbo].[EventNotes]
			SET 
				[IsActive] = 0
			WHERE EventMetaId = @EventMetaId

			-- Delete all tryouts that have already accepted or joined.
			UPDATE [dbo].[Tryouts]
			SET 
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE [EventMetaId] = @EventMetaId

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@EventMetaId)
			SET @MsgType='OK'
			SET @MsgText='Data deleted successfully.'
			
			COMMIT TRANSACTION ;
		END;
		--RETURN;
	END
	 

	SELECT @ReturnGUID = EventMetaGUID 
	FROM 
		[dbo].[EventMeta] 
	WHERE 
		EventMetaId = @EventMetaId;

	IF (@ActionType <> 'DELETE' AND ISNULL(@MsgType,'') <> 'ERROR')
	BEGIN

		--Initialize XML Pointer
		DECLARE @XmlPtr AS INT
		

		/*CREATE TABLE #TMPEventInvitees(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT)*/
		--CREATE TABLE #TMPQueuedEmail(ID INT IDENTITY(1,1), PlayerId INT, Email VARCHAR(500),FirstName VARCHAR(200), LastName VARCHAR(100) )
		CREATE TABLE #TMPEventCoaches(ID INT IDENTITY(1,1), CoachId INT)
		
		CREATE TABLE #TMPInviteesEmail(ID INT IDENTITY(1,1), InviteeEmail VARCHAR(200))
		
		--===== CHECKING FOR EMAIL INVITATION
		--IF (ISNULL(@EmailInviteesXML,'') <> '')
		IF @EmailInviteesXML IS NOT  NULL
		BEGIN
			INSERT INTO #TMPInviteesEmail( InviteeEmail)
			SELECT
				doc.col.value('.', 'nvarchar(200)') InviteeEmail
			FROM @EmailInviteesXML.nodes('/EMAILINVITEES/INVITEE') doc(col)

			/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @EmailInviteesXML;
			--INSERTING INVITEES EMAIL
			INSERT INTO #TMPInviteesEmail( InviteeEmail)
			SELECT X.InviteeEmail
			FROM OPENXML(@XmlPtr,'/EMAILINVITEES/INVITEE',2) WITH
			(
				InviteeEmail VARCHAR(200) '.'
			) X
			
			EXECUTE sp_xml_removedocument @XmlPtr*/
		END;
		
		--========= CHECKING FOR Organization Invitees
		--IF (ISNULL(@InviteeXML,'') <> '')
			Declare @duplicatePlayerInvitees VARCHAR(1000)
		
		
		--======= added on 16-Dec-2016 ====== by manoj ====== to add new invitees in child events 
		-- =========== only in the case of update ========== invite new Invitees for all invdividual Events ==
		IF @ActionType = 'UPDATE' AND @AddNewInviteesInAllIndividualEvents = 1
		BEGIN
			CREATE TABLE #Tmp_ChildEvent
			(EventMetaId BIGINT);
			
			DECLARE @ParentEventId1 BIGINT, @ChildEventId BIGINT;
			
			-- find out the parent Event
			SELECT @ParentEventId1 = ParentEventId FROM  [dbo].[EventMeta] WITH (NOLOCK)
			WHERE
				EventMetaId = @EventMetaId;
			
			-- inserting child events
			-- Given Event itself as parent
			IF @ParentEventId1 IS NULL 
			BEGIN
				-- SELECTING CHILD EVENTS
				INSERT INTO #Tmp_ChildEvent (EventMetaId)
				SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK)
				WHERE
					ParentEventId = @EventMetaId;
			END;
			ELSE
			BEGIN
				-- SELECTING CHILD EVENTS with out given event
				INSERT INTO #Tmp_ChildEvent (EventMetaId)
				SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK)
				WHERE
					ParentEventId = @ParentEventId1
					AND EventMetaId <> @EventMetaId;
				
				-- adding parent event
				INSERT INTO #Tmp_ChildEvent (EventMetaId)
				SELECT EventMetaId FROM [dbo].[EventMeta] WITH (NOLOCK)
				WHERE
					EventMetaId = @ParentEventId1;
			
			END;
				
			--=========
			IF @InviteeXML IS NOT NULL
			BEGIN
				CREATE TABLE #TMPEventInvitees(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
				
				-- SELECTING Invitees and insert into tmp table
				INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
				SELECT
					doc.col.value('@TYPE', 'char(1)') InviteeType
					,doc.col.value('.', 'int') InviteeCode 
				FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col);
				
				-- get deleted EventInvitees
				SELECT EI.InviteeType, EI.InviteeCode
				INTO #Tmp_TobeDeletedInvitees
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				LEFT JOIN
					#TMPEventInvitees T
					ON EI.InviteeType = T.InviteeType
					AND EI.InviteeCode = T.InviteeCode
				WHERE
					EI.EventMetaId = @EventMetaId
					AND EI.DeletedDate IS NULL
					AND T.Id IS NULL;
				
				-- Get New EventInvitees
				SELECT T.InviteeType, T.InviteeCode
				INTO #Tmp_TobeAddedInvitees
				FROM
					#TMPEventInvitees T
				LEFT JOIN
					[dbo].[EventInvitees] EI WITH (NOLOCK)
					ON EI.InviteeType = T.InviteeType
					AND EI.InviteeCode = T.InviteeCode
					AND EI.EventMetaId = @EventMetaId
					AND EI.DeletedDate IS NULL
				WHERE
					EI.EventInviteesId IS NULL;
					
					
				DECLARE @AddedInvitees VARCHAR(MAX), @AddedInviteesXML XML,@DeletedInvitees VARCHAR(MAX), @DeletedInviteesXML XML
				-- generating new invitees XML format
				SET  @AddedInvitees = '<INVITEES>' + ISNULL((SELECT STUFF((SELECT ' '+ 
											'<INVITE TYPE="' + InviteeType +'">' + CAST(InviteeCode AS VARCHAR(10)) + '</INVITE>'  							
										FROM #Tmp_TobeAddedInvitees WITH (NOLOCK) 
										FOR XML PATH (''), root('MyString'), type 
											 ).value('/MyString[1]','varchar(max)'),1,1,'')),'') + '</INVITEES>'
				SET @AddedInviteesXML = @AddedInvitees;
				
				-- generating removed invitees XML Format
				SET  @DeletedInvitees = '<INVITEES>' + ISNULL((SELECT STUFF((SELECT ' '+ 
											'<INVITE TYPE="' + InviteeType +'">' + CAST(InviteeCode AS VARCHAR(10)) + '</INVITE>'  							
										FROM #Tmp_TobeDeletedInvitees WITH (NOLOCK) 
										FOR XML PATH (''), root('MyString'), type 
											 ).value('/MyString[1]','varchar(max)'),1,1,'')),'') + '</INVITEES>'
				SET @DeletedInviteesXML = @DeletedInvitees;
				
				DECLARE @ChildEvent UT_EventMetaId;
				DECLARE @ChildParentId BIGINT;
				
				SET @ChildParentId = ISNULL(@ParentEventId1,@EventMetaId)
				INSERT INTO @ChildEvent
				SELECT EventMetaId FROM #Tmp_ChildEvent;
				
				-- add new invitees in child event
				EXEC [dbo].[sp.MultiEventNewInvitees.BulkInsert]
				@EventMeta  = @ChildEvent
				,@ParentEventId  = @ChildParentId
				,@NewInviteeXml = @AddedInviteesXML
				, @RequestingUserId  = @RequestingUserId
				, @MsgType	 =	@MsgType OUTPUT
				, @MsgText	 =	@MsgText OUTPUT
				
				-- removing invitees from child event who are removed from main event
				EXEC [dbo].[sp.MultiEventInvitees.BulkRemove]
				@EventMeta = @ChildEvent
				,@ParentEventId  = @ChildParentId
				, @TobeRemovedInviteeXML = @DeletedInviteesXML
				, @RequestingUserId  = @RequestingUserId
				, @MsgType	 =	@MsgType OUTPUT
				, @MsgText	 =	@MsgText OUTPUT
				
				/*
				-- using cursor
				DECLARE Cur_childEvent CURSOR FOR
				SELECT EventMetaId FROM #Tmp_ChildEvent;
				
				-- OPENING CURSOR AND FETCHING DATA
				OPEN Cur_childEvent;
				FETCH NEXT FROM Cur_childEvent INTO @ChildEventId;
				
				-- STARTING LOOP
				WHILE @@FETCH_STATUS = 0   
				BEGIN  
					-- add new invitees in child event
					EXEC [dbo].[sp.EventNewInvitees.BulkInsert]
					@EventMetaId  = @ChildEventId
					,@NewInviteeXml = @AddedInviteesXML
					, @RequestingUserId  = @RequestingUserId
					, @MsgType	 =	@MsgType OUTPUT
					, @MsgText	 =	@MsgText OUTPUT
					
					-- removing invitees from child event who are removed from main event
					EXEC [dbo].[sp.EventInvitees.BulkRemove]
					@EventMetaId  = @ChildEventId
					, @TobeRemovedInviteeXML = @DeletedInviteesXML
					, @RequestingUserId  = @RequestingUserId
					, @MsgType	 =	@MsgType OUTPUT
					, @MsgText	 =	@MsgText OUTPUT
					
					FETCH NEXT FROM Cur_childEvent INTO @ChildEventId;
				END;
				
				CLOSE Cur_childEvent;
				DEALLOCATE Cur_childEvent;*/
				
				DROP TABLE #Tmp_TobeAddedInvitees;
				DROP TABLE #Tmp_TobeDeletedInvitees;
			END;
			
			
			
		END;
		
		-- INSERTING INTO MAIN EVENT
		IF @InviteeXML IS NOT NULL 
		BEGIN
			IF @ActionType IN ('UPDATE') 
			BEGIN
			
				---========== CHECKING OwnerUser, PREVIOUS EventType and SeasonTeamId Before update/delete
				/*SELECT @PrevSeasonTeamId = SeasonTeamId,  FROM [dbo].[EventMeta]
				WHERE EventMetaId = @EventMetaId;*/
				
				IF  @IsTeamEventPrev = 1
				BEGIN
					IF @PrevSeasonTeamId <> @SeasonTeamId
					BEGIN
						DELETE TC
						FROM
							TryoutContract TC
						INNER JOIN
							Tryouts T
							ON T.TryoutId = TC.TryoutId
						INNER JOIN
							InviteesAttendance IA
							ON IA.EventMetaId = T.EventMetaId
							AND IA.UserId = T.UserId
						WHERE
							IA.EventMetaId = @EventMetaId 
							AND IA.SeasonTeamId = @PrevSeasonTeamId;
							
						DELETE T 
						FROM
							Tryouts T
						INNER JOIN
							InviteesAttendance IA
							ON IA.EventMetaId = T.EventMetaId
							AND IA.UserId = T.UserId
						WHERE
							IA.EventMetaId = @EventMetaId 
							AND IA.SeasonTeamId = @PrevSeasonTeamId;
							
						DELETE FROM InviteesAttendance 
						WHERE 
							EventMetaId = @EventMetaId 
							AND SeasonTeamId = @PrevSeasonTeamId;
							
						
					END;
				END;
				
			END;
		
			EXEC [dbo].[sp.EventInvitees.BulkInsert]
				@EventMetaId	= @EventMetaId
				, @InviteeXML = @InviteeXML
				, @IsActive = 1
				, @CreatedBy  = @RequestingUserId
				, @CreatedDate  = @CurrentDate
				, @MsgType	 =	@MsgType OUTPUT
				, @MsgText	 =	@MsgText OUTPUT
				, @DeletedPlayerNames = @duplicatePlayerInvitees OUTPUT
		END;
		
		
		--======= added on 16-Dec-2016 ====== by manoj ====== to add new invitees in child events --===== END
		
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
			
		

			/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @EventCoachesXML

					-- Insert Valid Teams to List
			INSERT INTO #TMPEventCoaches(CoachId)
			SELECT 
	
				X.CoachId   FROM
			OPENXML (@XmlPtr, '/EVENTCOACHES/EVENTCOACH', 2) WITH
			(
				CoachId INT '.'
			) X
			INNER JOIN 
				[dbo].[OrganizationCoach] OC WITH(NOLOCK) ON (OC.CoachId = X.CoachId)
			WHERE 
				OC.DeletedDate IS NULL

			EXECUTE sp_xml_removedocument @XmlPtr*/
		END

		

		-- Update EMail Queue
		DECLARE @Row_Id INT  = 0
		DECLARE @Row_Name VARCHAR(300) = ''
		DECLARE @Row_PlayerId INT  = 0
		DECLARE @Row_EmailTo NVARCHAR(500) = ''

		-- Messsage Template Details
		DECLARE @Row_Subject NVARCHAR(1000) = ''
		DECLARE @Row_Body NVARCHAR(maX) = ''
		DECLARE @Row_BCCEmailAddress NVARCHAR(200) = ''

		DEClARE @EmailAccountId INT = 0
		DECLARE @Row_FromEmail NVARCHAR(255) = ''
		DECLARE @Row_DisplayName NVARCHAR(25) = ''

		SELECT 
			@Row_Subject = [Subject]
			,@Row_Body = [Body]
			,@EmailAccountId = EmailAccountId
			,@Row_BCCEmailAddress = [BccEmailAddresses]
		FROM [dbo].[MessageTemplate] WITH(NOLOCK)
		WHERE 
			Name = 'EventInviteesMail'

		IF (ISNULL(@EmailAccountId,'') <> 0)
		BEGIN
			SELECT 
				@Row_FromEmail = [Email]
				,@Row_DisplayName = [DisplayName]
			FROM [dbo].[EmailAccount] WITH(NOLOCK)
			WHERE
				Id = @EmailAccountId
		END

	
		SET @Row_Id = 0
		DECLARE @Row_InviteeType CHAR(1) = ''
		DECLARE @Row_InviteeCode INT = 0
		
		--========= IF EVENT EMAIL INVITATION EXISTS ====

		--DELETE from InviteesAttendance when corresponding email-invitee is deleted.
		Update IA
		SET DeletedDate = @CurrentDate,
			DeletedBy = @RequestingUserId
		FROM
		InviteesAttendance IA
		JOIN
		UserInfo UI ON IA.UserID = UI.UserId 
		JOIN
		EventEmailInvitation EEI ON IA.EventMetaId = EEI.EventMetaId AND UI.UserEmail = EEI.InviteeEmail
		WHERE 
			EEI.EventMetaId = @EventMetaId
			AND InviteeEmail NOT IN (SELECT InviteeEmail FROM #TMPInviteesEmail)
			AND EEI.InviteeStatus NOT IN ('A','J')
			AND UI.DeletedDate IS NULL
			AND IA.DeletedDate IS NULL;

		-- DELETE FROM EventEmailInvitation
		UPDATE EventEmailInvitation
		SET DeletedDate = @CurrentDate,
			DeletedBy = @RequestingUserId
		WHERE 
			EventMetaId = @EventMetaId
			AND InviteeEmail NOT IN (SELECT InviteeEmail FROM #TMPInviteesEmail)
			AND DeletedDate IS NULL;
		
		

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
		SELECT @OwnerOrganizationId, @EventMetaId, InviteeEmail, 'P', 1, null, UI.UserId, @RequestingUserId, @CurrentDate
		FROM
			#TMPInviteesEmail T
		LEFT JOIN
			UserInfo UI ON T.InviteeEmail = UI.UserEmail AND UI.EmailVerified = 1 AND UI.DeletedDate IS NULL
		WHERE 
			InviteeEmail NOT IN (SELECT InviteeEmail FROM [dbo].[EventEmailInvitation] WITH (NOLOCK)
									WHERE EventMetaId = @EventMetaId
									And DeletedDate IS NULL)
			
		--========= INSERTING NEW ADDED COACH INTO EVENTCOACH
		INSERT INTO [dbo].[EventCoach]
		(EventMetaId, CoachId, IsActive, CreatedBy, CreatedDate)
		SELECT @EventMetaId, T.CoachId, 1, @RequestingUserId, GETUTCDATE()
		FROM 
			#TMPEventCoaches T
		LEFT JOIN 
			[dbo].[EventCoach] EC WITH (NOLOCK)
			ON T.CoachId = EC.CoachId
			AND EC.EventMetaId = @EventMetaId
			AND EC.DeletedDate IS NULL
		WHERE EC.EventCoachId IS NULL
		
		-- delete user not in temp table #TMPEventCoaches
		UPDATE 
			EC 
		SET
			EC.DeletedDate = GETUTCDATE()
			,EC.DeletedBy = @RequestingUserId
		FROM 
			[dbo].[EventCoach] EC
		LEFT JOIN
			#TMPEventCoaches T
			ON EC.CoachId = T.CoachId
		WHERE
			EC.EventMetaId = @EventMetaId
			AND EC.DeletedDate IS NULL
			AND T.CoachId IS NULL
		
		
		
		/*
		--SELECT * FROM #TMPEventCoaches
		IF EXISTS (SELECT 1 FROM #TMPEventCoaches)
		BEGIN
			EXEC [dbo].[sp.EventCoach.Update]
				@ActionType = 'DELETE'
				,@EventMetaId = @EventMetaId
				,@DeletedBy = @RequestingUserId
				,@MsgType = @MsgType OUTPUT
				,@MsgText = @MsgText OUTPUT
				,@ReturnPrimaryID  = ''

			
			DECLARE @Row_CoachId INT = 0;
			SET @Row_Id = 0

			WHILE EXISTS (SELECT 1 FROM #TMPEventCoaches WHERE ID > @Row_Id)
			BEGIN
				SELECT  TOP 1
					@Row_Id = ID
					,@Row_CoachId = CoachId
				FROM #TMPEventCoaches
				WHERE ID > @Row_Id
				ORDER BY Id
				SELECT * FROM [dbo].[EventCoach] WITH(NOLOCK) WHERE EventMetaId = @EventMetaId AND CoachId = @Row_CoachId AND DeletedDate Is NULL

				IF  NOT EXISTS (SELECT 1 FROM [dbo].[EventCoach] WITH(NOLOCK) WHERE EventMetaId = @EventMetaId AND CoachId = @Row_CoachId AND DeletedDate Is NULL)
				BEGIN
					EXEC [dbo].[sp.EventCoach.Update]
						@ActionType = 'ADD'
						,@EventCoachId = 0
						,@EventMetaId = @EventMetaId
						,@CoachId = @Row_CoachId
						,@IsActive = 1
						,@CreatedBy = @RequestingUserId
						,@CreatedDate = @CurrentDate
						,@MsgType = @MsgType OUTPUT
						,@MsgText = @MsgText OUTPUT
				END
						
					
			END
		END*/
			IF (@MsgType = 'OK' AND LEN(@duplicatePlayerInvitees) > 0)
			SET @MsgText = @MsgText + ' Invitees: ' + @duplicatePlayerInvitees + ' has been removed as they are already in the team invitees.'
	END; 
	
	END;
	
END
