
/*
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25), @ReturnGUID VARCHAR(50)
EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
	@ActionType = 'UPDATE'
	,@EventMetaId = 447
	,@OwnerOrganizationId  = 2
	,@RequestingUserID  = 3
	, @Location = 'ktm'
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

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.EventMeta.UpdateDetails_v2]
@ActionType  = 'ADD'
,@AllDayFlag = 0
--,@AttendeesXml = '<INVITEES></INVITEES>
,@CheckAttendance = 0
,@EventStatusId = 1
,@EventTitle = 'test tryout'
,@EventtypeId = 1
,@OwnerOrganizationId = 2
,@RequestingUserId = 3
,@ProgramTypeCode = 'TRYOUT'
,@StartDate = '7/8/2015'
,@EndDate = '7/17/2015'
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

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
	,@IsPrivate BIT =NULL
	,@ImportanceLevel CHAR(1) = NULL
	,@UnSubscribeFlag	BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnGUID		VARCHAR(50) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	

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
					
	IF @SeasonId = 0
		SET @SeasonId = NULL;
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



	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	DECLARE @StartDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@StartDate) 
	DECLARE @EndDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@EndDate) 
	DECLARE @SignUpDueDateUTC DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@SignUpDueDate) 
	DECLARE @MaxTryOutNumber INT;
	DECLARE @EventTypeName VARCHAR(40);
	DECLARE @ReturnPrimaryID1 VARCHAR(25);

	IF @UnSubscribeFlag = 1 AND @ActionType = 'DELETE'
	BEGIN
		INSERT INTO EventUnSubscribe (EventMetaId, UserId, IsUnSubscribed, CreatedDate)
		VALUES
			(@EventMetaId, @RequestingUserId, 1, @CurrentDate);
			
		SET @MsgType='OK'
		SET @MsgText='Event Unsubscribed.'
			
	END;
	ELSE
	BEGIN

		IF @ActionType IN ('DELETE', 'UPDATE') 
		BEGIN
			DECLARE @EventOwnerUserId INT ;
			SELECT @EventOwnerUserId = OwnerUserId FROM [dbo].[EventMeta]
			WHERE EventMetaId = @EventMetaId;
			
			IF @RequestingUserID <> @EventOwnerUserId 
				AND NOT EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
									WHERE OrganizationId = ISNULL(@OwnerOrganizationId,0)
									AND UserId = @RequestingUserID
									AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
														WHERE CategoryType = 'ORGANIZATION'
														AND ShortName IN ('OA','RC')
														AND DeletedDate IS NULL)
									AND DeletedDate IS NULL)
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='You do not have permission to edit the Event'
				RETURN;
			END;
		END;

	/*SET @SignUpDueDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@SignUpDueDate);
	SET @PublishedDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@PublishedDate);*/


	IF (@ActionType <> 'DELETE')
	BEGIN
		IF ((Select EventTypeName from EventType 
				Where EventTypeId = @EventTypeId 
					AND DeletedDate IS NULL) = 'Game' 
					AND ISNULL(@SeasonTeamId, 0) = 0)
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='Season Team must be selected for EventType-Game.'
			RETURN;
		END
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
				,[Opponent]
				,ProgramTypeCode
				,ProgramTemplateId
				,AgeGroupId
				
			)
			VALUES
			(
				@OwnerOrganizationId
				,@RequestingUserId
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
				,@RecurrenceException
				,@Description
				,@Remarks
				,@Location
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
				,@Opponent
				,@ProgramTypeCode
				,CASE WHEN @ProgramTemplateId = 0 THEN NULL ELSE @ProgramTemplateId END
				,(CASE WHEN @AgeGroupId = 0 THEN NULL ELSE @AgeGroupId END)
			)
			SET @EventMetaId = @@IDENTITY
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@EventMetaId)
			
			SELECT @EventTypeName = LookUpName
			FROM 
				[dbo].[EventType] WITH (NOLOCK)
			WHERE 
				EventTypeId = @EventTypeId
				AND DeletedDate IS NULL;
			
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
				,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
			END;
				
			IF @EventTypeName = 'game'
			BEGIN
				EXEC [dbo].[sp.GameRoster.Update]
				@ActionType = 'ADD'
				,@GameRosterId  = @EventMetaId
				,@SeasonTeamId = @SeasonTeamId
				,@GameRosterStatus  = 'N'
				,@CreatedBy  = @RequestingUserId
				,@CreatedDate = @CurrentDate
				,@ReturnPrimaryID = @ReturnPrimaryID1 OUTPUT
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
			END;

			SET @MsgType='OK'
			SET @MsgText='Data added successfully.1'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[EventMeta]
			SET
				[OwnerOrganizationId] = CASE WHEN ISNULL(@OwnerOrganizationId,0) = 0 THEN [OwnerOrganizationId] ELSE @OwnerOrganizationId END
				,[EventTypeId] = CASE WHEN ISNULL(@EventTypeId,0) = 0 THEN [EventTypeId] ELSE @EventTypeId END
				,[SeasonId] = CASE WHEN ISNULL(@SeasonId,0) = 0 THEN [SeasonId] ELSE @SeasonId END
				,[EventTitle] = CASE WHEN ISNULL(@EventTitle,'') = '' THEN [EventTitle] ELSE @EventTitle END
				,[StartDate] = CASE WHEN ISNULL(@StartDate,'') = '' THEN [StartDate] ELSE @StartDateUTC END
				,[EndDate] = CASE WHEN ISNULL(@EndDate,'') = '' THEN [EndDate] ELSE @EndDateUTC END
				,[EventTimeZone] = CASE WHEN ISNULL(@EventTimeZone,'') = '' THEN [EventTimeZone] ELSE @EventTimeZone END
				,[AllDayFlag] = CASE WHEN @AllDayFlag IS NULL THEN [AllDayFlag] ELSE @AllDayFlag END
				,[IsPrivate] = CASE WHEN @IsPrivate IS NULL THEN [IsPrivate] ELSE @IsPrivate END
				,[ImportanceLevel] = CASE WHEN ISNULL(@ImportanceLevel,'') = '' THEN '' ELSE @ImportanceLevel END
				,[RecurrenceRule] = @RecurrenceRule --CASE WHEN ISNULL(@RecurrenceRule,'') = '' THEN NULL ELSE @RecurrenceRule END
				,[RecurrenceID] = CASE WHEN ISNULL(@RecurrenceID,0) = 0 THEN [RecurrenceID] ELSE @RecurrenceID END
				,[RecurrenceException] = @RecurrenceException -- CASE WHEN ISNULL(@RecurrenceException,'') = '' THEN [RecurrenceException] ELSE @RecurrenceException END
				,[Description] = CASE WHEN ISNULL(@Description,'') = '' THEN '' ELSE @Description END
				,[Remarks] = CASE WHEN ISNULL(@Remarks,'') = '' THEN '' ELSE @Remarks END
				,[Location] = CASE WHEN ISNULL(@Location,'') = '' THEN '' ELSE @Location END
				,[IsTeamEvent] =  @IsTeamEvent 
				,[EventStatusId] = CASE WHEN ISNULL(@EventStatusId,0) = 0 THEN [EventStatusId] ELSE @EventStatusId END
				,[CheckAttendance] = CASE WHEN @CheckAttendance IS NULL THEN [CheckAttendance] ELSE @CheckAttendance END
				,[IsActive] = CASE WHEN @IsActive IS NULL THEN [IsActive] ELSE @IsActive END
				,[UpdatedBy] = CASE WHEN ISNULL(@RequestingUserId,0) = 0 THEN [UpdatedBy] ELSE @RequestingUserId END
				,[UpdatedDate] =  @CurrentDate 
				,[IsPublicEvent] = CASE WHEN @IsPublicEvent IS NULL THEN [IsPublicEvent] ELSE @IsPublicEvent END
				,[IsFeeRequired] = CASE WHEN @IsFeeRequired IS NULL THEN [IsFeeRequired] ELSE @IsFeeRequired END
				,[IsSignUpRequired] = CASE WHEN @IsSignUpRequired IS NULL THEN [IsSignUpRequired] ELSE @IsSignUpRequired END
				,[SignUpDueDate] = CASE WHEN ISNULL(@SignUpDueDateUTC,'') = '' THEN [SignUpDueDate] ELSE @SignUpDueDateUTC END
				,[IsPublished] = @IsPublished --CASE WHEN ISNULL(@IsPublished,1) = 1 THEN [IsPublished] ELSE @IsPublished END
				,[PublishedDate] = CASE WHEN ISNULL(@PublishedDate,'') = '' THEN [PublishedDate] ELSE @PublishedDate END
				,[FeeAmount] = CASE WHEN ISNULL(@FeeAmount,0.0) = 0.0 THEN [FeeAmount] ELSE @FeeAmount END
				,[MaxMemberAllowed] = CASE WHEN ISNULL(@MaxMemberAllowed,0) = 0 THEN [MaxMemberAllowed] ELSE @MaxMemberAllowed END
				,[ReminderTime] = CASE WHEN ISNULL(@ReminderTime,'') = '' THEN [ReminderTime] ELSE @ReminderTime END
				,[IsOrganizationEvent] = CASE WHEN @IsOrganizationEvent IS NULL THEN [IsOrganizationEvent] ELSE @IsOrganizationEvent END
				,[WaitingListAllowed] = CASE WHEN @WaitingListAllowed IS NULL THEN [WaitingListAllowed] ELSE @WaitingListAllowed END
				,[VisibilityFlag] = CASE WHEN @VisibilityFlag IS NULL THEN [VisibilityFlag] ELSE @VisibilityFlag END
				,[ReminderFlag] = CASE WHEN @ReminderFlag IS NULL THEN [ReminderFlag] ELSE @ReminderFlag END
				,[SeasonTeamId] =  @SeasonTeamId 
				,[Opponent] = CASE WHEN ISNULL(@Opponent,'') = '' THEN [Opponent] ELSE @Opponent END
				,ProgramTypeCode = CASE WHEN ISNULL(@ProgramTypeCode,'') = '' THEN [ProgramTypeCode] ELSE @ProgramTypeCode END
				,ProgramTemplateId = CASE WHEN ISNULL(@ProgramTemplateId,0) = 0 THEN [ProgramTemplateId] ELSE @ProgramTemplateId END
				,AgeGroupId = CASE WHEN ISNULL(@AgeGroupId,0) = 0 THEN [AgeGroupId] ELSE @AgeGroupId END
			WHERE EventMetaId = @EventMetaId
			AND DeletedDate IS NULL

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
				,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
			END;
			
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@EventMetaId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		PRINT @CurrentDate
		PRINT @EventMetaId
		
		
		UPDATE [dbo].[EventMeta]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @CurrentDate
			,[DeletedBy] = @RequestingUserId
		WHERE EventMetaId = @EventMetaId;
		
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
		IF @InviteeXML IS NOT NULL
		BEGIN
			EXEC [dbo].[sp.EventInvitees.BulkInsert_v3]
				@EventMetaId	= @EventMetaId
				, @InviteeXML = @InviteeXML
				, @IsActive = 1
				, @CreatedBy  = @RequestingUserId
				, @CreatedDate  = @CurrentDate
				, @MsgType	 =	@MsgType OUTPUT
				, @MsgText	 =	@MsgText OUTPUT
				, @DeletedPlayerNames = @duplicatePlayerInvitees OUTPUT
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
			WHERE 
				OC.DeletedDate IS NULL
				AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'));
			
		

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
			,CreatedBy
			,CreatedDate
		)
		SELECT @OwnerOrganizationId, @EventMetaId, InviteeEmail, 'P',1,null, @RequestingUserId, @CurrentDate
		FROM
			#TMPInviteesEmail T
		WHERE 
			InviteeEmail NOT IN (SELECT InviteeEmail FROM [dbo].[EventEmailInvitation] WITH (NOLOCK)
									WHERE EventMetaId = @EventMetaId
									And DeletedDate IS NULL)
			
		
	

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
		END
			IF (@MsgType = 'OK' AND LEN(@duplicatePlayerInvitees) > 0)
			SET @MsgText = @MsgText + ' Invitees: ' + @duplicatePlayerInvitees + ' has been removed as they are already in the team invitees.'
	END; 
	
	END;
	
END
