
/* THIS PROCEDURE IS USED TO LIST THE EVENT OF USER
Created by:      Vivek Shrestha
Created Date:    6/30/2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 
Select * from EventType
Select * from EventMeta where ProgramTypeCode='benchmark' order by 1 desc

EXEC [dbo].[sp.EventMeta.GetList]
@UserID  = 1517
,@OwnerOrganizationId = 10
,@StartDate = '07/12/2017 12:00:00 AM'
,@EndDate = '09/12/2018 12:00:00 AM'
,@ShowAll  = 1
,@SeasonIds = '104'
,@SelectedTeam = 215
,@TimeZoneIdentifier = '345'
--,@EventTypeName = 'program'
--,@IsEvaluation = 1
--,@SignedupEventOnly = 1
,@IsMyAgenda = 1

EXEC [dbo].[sp.EventMeta.GetList]
@UserID  = 1517
,@StartDate = '2018-03-29 12:07:53.010'
,@EndDate = '2018-09-29 12:07:53.010'
,@OwnerOrganizationId = 10
,@TimeZoneIdentifier = 'Nepal Standard Time'
,@SportsId = 3
,@SelectedTeam = 0
,@SeasonIds = '104'
,@IsFeeRequired  = 0
,@EventMetaId  = null
,@EventTypeId  = NULL
,@IsSignUpRequired  = NULL
,@Ispublic = 1
,@ShowAll  = 1
,@PageNumber = 1
,@PageSize = 20

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 13-Mar-2017
Desc: Current season not checked for player

Updated By: Manoj Kumar Shrestha
Change Log Date: 26-Jan-2018
Desc: Multiple Season team Passed 

Updated By: Manoj Kumar Shrestha
Change Log Date: 02-MAR-2018
Desc: Event should not be listed after RecurrenceEndDate and before EventStartDate for Recurrence Event

*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetList]
(
	@EventMetaId BIGINT = 0
	,@OwnerOrganizationId INT = NULL
	,@SeasonIds	VARCHAR(100)				-- COMMA SEPERATED VALUE
	,@UserID INT = NULL
	,@EventTitle VARCHAR(512) = ''
	,@EventTypeId INT = NULL
	,@EventTypeName VARCHAR(100) = ''
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventStatusId INT= NULL
	,@IsFeeRequired BIT = NULL
	,@IsPersonalEvent BIT = NULL
	,@IsSignUpRequired BIT = NULL	
	,@SelectedTeam INT = NULL -- EventMeta SeasonTeamId, EventInvitees Type 'T'
	,@SeasonTeamIds VARCHAR(100) = NULL
	,@IsPrivate BIT = NULL
	,@ImportanceLevel char(1) = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@IsEvaluation BIT = NULL
	,@ProgramType VARCHAR(50) = ''
	,@IsMyAgenda BIT = 0 -- Team Event, Signup Event, Event CreatedBy
 	,@SignedupEventOnly BIT = NULL
	,@SportsId	INT = 0
	,@IsPublicEvent BIT = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
	
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	
	DECLARE @RootURL VARCHAR(100);
	
	 SET @RootURL = (SELECT [value] FROM ServerSetting WHERE [Name] = 'RootUrl' );
	
	EXEC [dbo].[sp.LastLoginUpdate]
	 @UserId = @UserID
	 
	/* insert into errorlog
	 (errorManual)
	 values('startdate:'+ cast(@StartDate as varchar(20)) + '  enddate:' + cast(@EndDate as varchar(20)) + '  @TimeZoneIdentifier:' + @TimeZoneIdentifier);*/ 
	-- temporary fixes for the old mobile app  
	IF @TimeZoneIdentifier = 'UTC' AND DATEDIFF(D,@StartDate,@EndDate) >= 6 
	BEGIN
		SET @EndDate = DATEADD(D,1,@EndDate );
	END; 
	
	
	-- Player selecting the Event List case 
     IF ISNULL(@OwnerOrganizationId,0) =  0
	BEGIN
		EXEC [dbo].[sp.EventMeta.GetList.Player]
		@EventMetaId      = @EventMetaId,
		@SeasonIds  = @SeasonIds, -- COMMA SEPERATED VALUE 
		@UserID = @UserID,
		@EventTitle  = @EventTitle,
		@EventTypeId  = @EventTypeId,
		@EventTypeName  = @EventTypeName,
		@StartDate  = @StartDate,
		@EndDate  = @EndDate,
		@EventStatusId = @EventStatusId,
		@IsFeeRequired  = @IsFeeRequired,
		@IsPersonalEvent = @IsPersonalEvent,
		@IsSignUpRequired  = @IsSignUpRequired,
		@SeasonTeamId = @SelectedTeam,
		@SeasonTeamIds = @SeasonTeamIds ,
		@IsPrivate = @IsPrivate ,
		@ImportanceLevel  = @ImportanceLevel,
		@TimeZoneIdentifier = @TimeZoneIdentifier,
		@IsEvaluation  = @IsEvaluation ,
		@ProgramType = @ProgramType ,
		@IsMyAgenda  = @IsMyAgenda ,
		@SignedupEventOnly = @SignedupEventOnly,
		@SportsId = @SportsId,
		@IsPublicEvent  = @IsPublicEvent,
		@PageNumber = @PageNumber,
		@PageSize = @PageSize,
		@ShowAll = @ShowAll
		
	END;
	ELSE  -- COACH SELECTING EventList
	BEGIN
	
		SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);

		DECLARE @TotalRecords INT = 0;
		DECLARE @MaxNumber INT;	
		DECLARE @CurrentDate DATE = GETUTCDATE();
		DECLARE @CoachId INT;


		-- Fix for mobile app issue - single season case
		IF (ISNULL(@SeasonIds, '') <> '' AND (select CHARINDEX(',', @SeasonIds)) = 0)
		BEGIN
			IF NOT EXISTS(SELECT 1 FROM OrgSeason WHERE OrganizationId = @OwnerOrganizationId AND SeasonId = CAST(@SeasonIds AS INT))
			BEGIN
				SET @SeasonIds = '';
				-- select first active season
				SELECT TOP 1 @SeasonIds = SeasonId FROM [udf.GetCurrentFutureOrgSeasonTeams] (@OwnerOrganizationId);
			END
		END

		

		-- inserting comma seperated value into temp table 
		SELECT 
		items
		INTO #Tmp_Seasons
		FROM [dbo].[SplitBy](@SeasonIds,',');
		
		-- inserting comma seperated value into temp table 
		CREATE TABLE #Tmp_SeasonTeams ( SeasonTeamId INT);
		
		INSERT INTO #Tmp_SeasonTeams(SeasonTeamId)
		SELECT 
		items AS SeasonTeamId
		--INTO #Tmp_SeasonTeams
		FROM [dbo].[SplitBy](@SeasonTeamIds,',');
		
		IF ISNULL(@selectedTeam,0) <> 0
		BEGIN
			INSERT INTO #Tmp_SeasonTeams (SeasonTeamId)
			values (@selectedTeam);
		END;
		
		
		Set @StartDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @StartDate )
		Set @EndDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @EndDate )

		CREATE TABLE #Tmp_EventType (EventTypeId INT);
		-- Override the value of EventTypeId by EventTypeName param if EventTypeName filter is passed
		IF (@EventTypeName IS NOT NULL AND @EventTypeName <> '')
		BEGIN
			INSERT INTO #Tmp_EventType (EventTypeId)
			SELECT ET.EventTypeId FROM SplitBy(@EventTypeName,',')  A
			INNER JOIN
				[dbo].[EventType] ET WITH (NOLOCK)
				ON ET.LookUpName = A.Items
			WHERE DeletedDate IS NULL 
		END;
		ELSE
		BEGIN
			INSERT INTO #Tmp_EventType (EventTypeId)
			SELECT ET.EventTypeId FROM [dbo].[EventType] ET WITH (NOLOCK)
			WHERE DeletedDate IS NULL 
		END;
			
			--SELECT @EventTypeId = ISNULL(EventTypeId,0) from EventType where LookUpName = @EventTypeName AND DeletedDate IS NULL
		
		-- If @StartDate and @EndDate is null, then select @EndDate as current date and start date as 7 days before @EndDate
		IF @EndDate IS NULL
			Set @EndDate = DATEADD(SS,-1,GETUTCDATE() + 1) --GETUTCDATE() + 1 - (1/(3600*24) )
		IF @StartDate IS NULL	
			Set @StartDate = DATEADD(DY,-7,@EndDate)
			
		-- CREATING Temporary Table
		CREATE TABLE #TBL_EventMeta
				(RowNumber1 INT, RowNumber INT, EventMetaId BIGINT,OwnerOrganizationId INT , OwnerUserID INT 
				,EventStatusId INT, EventTypeId INT, EventTitle VARCHAR(100), StartDate DATETIME, EndDate DATETIME
				,AllDayFlag BIT, RecurrenceRule VARCHAR(2000), RecurrenceID BIGINT, RecurrenceException VARCHAR(MAX)
				,IsActive BIT, AllowAddEdit BIT, ProgramTemplateId INT, ProgramTypeName VARCHAR(100), IsPrivate BIT, ImportanceLevel Char(1)
				,TeamRosterStatus VARCHAR(2), SeasonTeamId INT, SeasonTeamName VARCHAR(100), EventTimeZone VARCHAR(100));

		IF @IsMyAgenda = 0
		BEGIN
			IF ISNULL(@EventMetaId,0) = 0
			BEGIN
			
				
				-- IF COACH IS SELECTING OwnerOrganizationId should not be null
				IF ISNULL(@OwnerOrganizationId,0) <> 0  AND ISNULL(@UserId,0) <> 0 
				BEGIN
					
					-- SELECTING COACHID OF USER
					SELECT @CoachId = CoachId
					FROM
						[dbo].[OrganizationCoach] WITH (NOLOCK)
					WHERE 
						OrganizationId = @OwnerOrganizationId
						AND UserId = @UserId
						AND DeletedDate IS NULL;
					
					-- COACH IS RELEASED FROM ORGANIZTION S/HE CAN'T VIEW ANY EVENT
					--IF EXISTS(select 1 FROM OrgUserStatus OUS INNER JOIN ContractStatus CS ON CS.StatusId = OUS.UserStatusId WHERE UserId = @UserId AND  OrganizationId = @OwnerOrganizationId AND OUS.DeletedDate IS NULL AND CS.LookupName = 'releasedUserstatus')
					IF EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] OC WITH (NOLOCK)
								INNER JOIN 
									VWTerminatedUser VTU
									ON OC.OrganizationId = VTU.OrganizationId
									AND OC.UserId = VTU.UserId
								WHERE	OC.OrganizationId = @OwnerOrganizationId
								AND OC.UserId = @UserId
								AND OC.DeletedDate IS NULL)
					BEGIN
						SELECT * FROM #TBL_EventMeta
						RETURN;
					END;
								
					
					-- IF COACH IS NOT OF THE ORGANIZATION S/HE CAN NOT VIEW ANY EVENT RELATED TO ORGANIZATION
					IF @CoachId IS NULL
					BEGIN
						SELECT * FROM #TBL_EventMeta
						RETURN;
					END;
					
					IF @SignedupEventOnly = 1
					BEGIN
						INSERT INTO #TBL_EventMeta
							( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
							,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
							SELECT
								(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
								,ISNULL(E.[EventMetaId],0) AS EventMetaId
								,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
								,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
								,ISNULL(E.[EventStatusId],0) AS EventStatusId
								,ISNULL(E.[EventTypeId],0) AS EventTypeId
								,ISNULL(E.[EventTitle],'') AS EventTitle
								,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
								,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
								,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
								,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
								,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
								, [dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
								--,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
								,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
								, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
								,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
								,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
								,ISNULL(E.IsPrivate, 1) AS IsPrivate
								,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
								,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
								,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
								,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
								,E.EventTimeZone AS EventTimeZone
							FROM 
								[dbo].[EventMeta] E  WITH(NOLOCK)
							INNER JOIN 
								#Tmp_EventType T
								ON E.EventTypeId = T.EventTypeId
							LEFT JOIN
								[dbo].[ProgramType] PT WITH(NOLOCK) 
								ON E.EventTypeId = PT.EventTypeId 
								AND E.ProgramTypeCode = PT.ProgramTypeCode
								AND PT.DeletedDate IS NULL	
							LEFT JOIN
								[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
								ON E.SeasonTeamId = OST.SeasonTeamId
								AND OST.DeletedDate IS NULL
							LEFT JOIN
								[dbo].[InviteesAttendance] IA (NOLOCK)
								ON E.EventMetaId = IA.EventMetaId
								AND IA.UserId = @UserId
								AND IA.DeletedDate IS NULL
							WHERE 
								(ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
								AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
								AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
										AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> ''  AND ISNULL(E.RecurrenceEndDate,0) <> ''))
								AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
								AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
								AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
								--AND (ISNULL(@SelectedTeam,0) = 0 OR E.SeasonTeamId = @SelectedTeam)
								AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1)
								AND (E.DeletedDate IS NULL)	
					
					END;
					
					IF @SignedupEventOnly IS NULL
					BEGIN
					
						-- Checked Organization admin in parent organization also
						IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OwnerOrganizationId)) = 1 OR 
							([dbo].[Fn.AdminUserRole.check] (@UserId,@OwnerOrganizationId,'NAME')) = 'Org_Admin'
						-- organization admin and organization Executive Role
						BEGIN
						
							--**IF ISNULL(@SelectedTeam,0) = 0
							IF NOT EXISTS (SELECT 1 FROM #Tmp_SeasonTeams)
							BEGIN
								INSERT INTO #TBL_EventMeta
								( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
								SELECT
									(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
									,ISNULL(E.[EventMetaId],0) AS EventMetaId
									,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
									,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
									,ISNULL(E.[EventStatusId],0) AS EventStatusId
									,ISNULL(E.[EventTypeId],0) AS EventTypeId
									,ISNULL(E.[EventTitle],'') AS EventTitle
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
									,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
									,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
									,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
									, [dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
									--,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
									,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
									, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
									,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
									,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
									,ISNULL(E.IsPrivate, 1) AS IsPrivate
									,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
									,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
									,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
									,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
									,E.EventTimeZone AS EventTimeZone
								FROM 
									[dbo].[EventMeta] E  WITH(NOLOCK)
								INNER JOIN 
									#Tmp_EventType T
									ON E.EventTypeId = T.EventTypeId
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL	
								LEFT JOIN
									[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
									ON E.SeasonTeamId = OST.SeasonTeamId
									AND OST.DeletedDate IS NULL
								WHERE 
									(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
									AND  E.OwnerOrganizationId = @OwnerOrganizationId
									AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> '') )
									AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
									AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
									AND (ISNULL(PT.IsEvaluationRequired,0) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END))
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
									AND (E.DeletedDate IS NULL)									
									
						
												

								SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
				
															
								-- Insert event of User
								INSERT INTO #TBL_EventMeta
								( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
								SELECT 
									(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
									, 0 AS RowNumber
									,ISNULL(E.[EventMetaId],0) AS EventMetaId
									,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
									,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
									,ISNULL(E.[EventStatusId],0) AS EventStatusId
									,ISNULL(E.[EventTypeId],0) AS EventTypeId
									,ISNULL(E.[EventTitle],'') AS EventTitle
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
									,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
									,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
									,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
									,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
									,ISNULL(E.[IsActive],1) AS IsActive
									, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
									,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
									,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel
									,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
									,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
									,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
									,E.EventTimeZone AS EventTimeZone
								FROM 
									[dbo].[EventMeta] E WITH (NOLOCK)
								INNER JOIN 
									#Tmp_EventType T
									ON E.EventTypeId = T.EventTypeId
								INNER JOIN
									(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
										WHERE ((InviteeCode = @CoachId AND InviteeType = 'C') 
										OR (InviteeCode IN (SELECT SeasonTeamId 
																FROM [dbo].[OrgSeasonTeam]
																WHERE OrganizationId = @OwnerOrganizationId
																--AND RosterStatus ='A'
																AND DeletedDate IS NULL) AND InviteeType = 'T')
										OR (InviteeCode IN (SELECT OrgGroupId 
																FROM [dbo].[OrgGroup]
																WHERE OrganizationId = @OwnerOrganizationId) 
																	AND InviteeType = 'G') )
										AND DeletedDate IS NULL
										GROUP BY EventMetaId) EI 
									ON E.EventMetaId = EI.EventMetaId
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL
								LEFT JOIN
									[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
									ON E.SeasonTeamId = OST.SeasonTeamId
									AND OST.DeletedDate IS NULL							
								WHERE 
									(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
									AND (E.OwnerOrganizationId = @OwnerOrganizationId)
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
									AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
									AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
									AND (E.DeletedDate IS NULL)
									AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
								
								UPDATE 
									#TBL_EventMeta
								SET RowNumber = @MaxNumber + RowNumber1
								WHERE ISNULL(RowNumber,0) = 0;
								
								SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
								-- insert Signuped Event
								INSERT INTO #TBL_EventMeta
								( RowNumber1,RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle
								, StartDate, EndDate
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName, EventTimeZone)
								SELECT
									(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
									, 0 AS RowNumber
									,ISNULL(E.[EventMetaId],0) AS EventMetaId
									,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
									,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
									,ISNULL(E.[EventStatusId],0) AS EventStatusId
									,ISNULL(E.[EventTypeId],0) AS EventTypeId
									,ISNULL(E.[EventTitle],'') AS EventTitle
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
									,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
									,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
									,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
									, [dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
									--,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
									,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
									, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
									,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
									,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
									,ISNULL(E.IsPrivate, 1) AS IsPrivate
									,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
									,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
									,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
									,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
									,E.EventTimeZone AS EventTimeZone
								FROM 
									[dbo].[EventMeta] E  WITH(NOLOCK)
								INNER JOIN 
									#Tmp_EventType T
									ON E.EventTypeId = T.EventTypeId
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL	
								LEFT JOIN
									[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
									ON E.SeasonTeamId = OST.SeasonTeamId
									AND OST.DeletedDate IS NULL
								LEFT JOIN
									[dbo].[InviteesAttendance] IA (NOLOCK)
									ON E.EventMetaId = IA.EventMetaId
									AND IA.UserId = @UserId
									AND IA.DeletedDate IS NULL
								WHERE 
									(ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
									AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
									AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									--AND (ISNULL(@SelectedTeam,0) = 0 OR E.SeasonTeamId = @SelectedTeam)
									AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1)
									AND (E.DeletedDate IS NULL)
									AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
									
								UPDATE 
									#TBL_EventMeta
								SET RowNumber = @MaxNumber + RowNumber1
								WHERE ISNULL(RowNumber,0) = 0;
								
								-- Insert event INVITED AS COACH (eventCoach)
								SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
								INSERT INTO #TBL_EventMeta
								( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
								SELECT 
									(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
									, 0 AS RowNumber
									,ISNULL(E.[EventMetaId],0) AS EventMetaId
									,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
									,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
									,ISNULL(E.[EventStatusId],0) AS EventStatusId
									,ISNULL(E.[EventTypeId],0) AS EventTypeId
									,ISNULL(E.[EventTitle],'') AS EventTitle
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
									,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
									,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
									,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
									,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
									,ISNULL(E.[IsActive],1) AS IsActive
									, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
									,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
									,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel
									,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
									,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
									,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
									,E.EventTimeZone AS EventTimeZone
								FROM 
									[dbo].[EventMeta] E WITH (NOLOCK)
								INNER JOIN 
									#Tmp_EventType T
									ON E.EventTypeId = T.EventTypeId						
								INNER JOIN
									[dbo].[EventCoach] EC WITH (NOLOCK)
									ON E.EventMetaId = EC.EventMetaId
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL
								LEFT JOIN
									[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
									ON E.SeasonTeamId = OST.SeasonTeamId
									AND OST.DeletedDate IS NULL							
								WHERE 
									(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
									AND (E.OwnerOrganizationId = @OwnerOrganizationId)
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> '') )
									AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
									AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
									AND EC.CoachId = @CoachId
									AND (E.DeletedDate IS NULL)
									AND EC.DeletedDate IS NULL
									AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
									

								UPDATE 
									#TBL_EventMeta
								SET RowNumber = @MaxNumber + RowNumber1
								WHERE ISNULL(RowNumber,0) = 0;
							END;
								-- END OF SEASONTEAMID = 0
							ELSE
								BEGIN 
									-- SELECTING TEAM EVENT ONLY
									INSERT INTO #TBL_EventMeta
									( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
									,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
									SELECT
										(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
										,ISNULL(E.[EventMetaId],0) AS EventMetaId
										,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
										,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
										,ISNULL(E.[EventStatusId],0) AS EventStatusId
										,ISNULL(E.[EventTypeId],0) AS EventTypeId
										,ISNULL(E.[EventTitle],'') AS EventTitle
										,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
										,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
										,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
										,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
										,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
										,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
										,ISNULL(E.[IsActive],1) AS IsActive
										,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
										,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
										,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName	
										,E.IsPrivate AS IsPrivate
										,E.ImportanceLevel AS ImportanceLevel	
										,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
										,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
										,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
										,E.EventTimeZone AS EventTimeZone
									FROM 
										[dbo].[EventMeta] E  WITH(NOLOCK)
									INNER JOIN 
										#Tmp_EventType T
										ON E.EventTypeId = T.EventTypeId
									LEFT JOIN
										[dbo].[ProgramType] PT WITH(NOLOCK) 
										ON E.EventTypeId = PT.EventTypeId 
										AND E.ProgramTypeCode = PT.ProgramTypeCode
										AND PT.DeletedDate IS NULL
									LEFT JOIN
										[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
										ON E.SeasonTeamId = OST.SeasonTeamId
										AND OST.DeletedDate IS NULL								
									WHERE 
										E.OwnerOrganizationId = @OwnerOrganizationId
										AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
										AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
												AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> '') )
										AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
										AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
										AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
										--**AND  E.SeasonTeamId = @SelectedTeam
										AND  E.SeasonTeamId IN (SELECT SeasonTeamId FROM #Tmp_SeasonTeams)
										AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
										AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
										AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
										AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
										AND (E.DeletedDate IS NULL)
								
								
									
									SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;	
									
								
									-- Insert event of User
									INSERT INTO #TBL_EventMeta
									( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
									,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
									SELECT 
										(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
										, 0 AS RowNumber
										,ISNULL(E.[EventMetaId],0) AS EventMetaId
										,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
										,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
										,ISNULL(E.[EventStatusId],0) AS EventStatusId
										,ISNULL(E.[EventTypeId],0) AS EventTypeId
										,ISNULL(E.[EventTitle],'') AS EventTitle
										,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
										,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
										,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
										,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
										,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
										,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
										,ISNULL(E.[IsActive],1) AS IsActive
										,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
										,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
										,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
										,E.IsPrivate AS IsPrivate
										,E.ImportanceLevel AS ImportanceLevel
										,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
										,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
										,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
										,E.EventTimeZone AS EventTimeZone
									FROM 
										[dbo].[EventMeta] E WITH (NOLOCK)
									INNER JOIN 
										#Tmp_EventType T
										ON E.EventTypeId = T.EventTypeId
									INNER JOIN
										(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
											--**WHERE  InviteeCode = @SelectedTeam
											WHERE  InviteeCode IN (SELECT SeasonTeamId FROM #Tmp_SeasonTeams)
											AND InviteeType = 'T'
											AND DeletedDate IS NULL
										)  EI
										ON E.EventMetaId = EI.EventMetaId
									LEFT JOIN
										[dbo].[ProgramType] PT WITH(NOLOCK) 
										ON E.EventTypeId = PT.EventTypeId 
										AND E.ProgramTypeCode = PT.ProgramTypeCode
										AND PT.DeletedDate IS NULL
									LEFT JOIN
										[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
										ON E.SeasonTeamId = OST.SeasonTeamId
										AND OST.DeletedDate IS NULL	
									WHERE 
										(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
										AND (E.OwnerOrganizationId = @OwnerOrganizationId)
										AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
										AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
										AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
										AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
										AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
										AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
										AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
										AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
										AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
										AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
										AND (E.DeletedDate IS NULL)									
										AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
										
										
									UPDATE 
										#TBL_EventMeta
									SET RowNumber = @MaxNumber + RowNumber1
									WHERE ISNULL(RowNumber,0) = 0;
									
									
								END;	
								-- END OF SEASON TEAM SELECTED 
						
						END;
							-- END FOR Org ADMIN and Executive Role	
						ELSE -- COACH DO NOT HAVE ADMIN ROLE
							
							BEGIN
								--**IF ISNULL(@SelectedTeam,0) = 0
								IF NOT EXISTS (SELECT 1 FROM #Tmp_SeasonTeams)
									BEGIN
										INSERT INTO #TBL_EventMeta
										( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
										,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
										SELECT 
											(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
											,ISNULL(E.[EventMetaId],0) AS EventMetaId
											,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
											,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
											,ISNULL(E.[EventStatusId],0) AS EventStatusId
											,ISNULL(E.[EventTypeId],0) AS EventTypeId
											,ISNULL(E.[EventTitle],'') AS EventTitle
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
											,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
											,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
											,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
											,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
											,ISNULL(E.[IsActive],1) AS IsActive
											,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
											,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
											,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName	
											,E.IsPrivate AS IsPrivate
											,E.ImportanceLevel AS ImportanceLevel	
											,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
											,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
											,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
											,E.EventTimeZone AS EventTimeZone
										FROM 
											[dbo].[EventMeta] E  WITH(NOLOCK)
										INNER JOIN 
											#Tmp_EventType T
											ON E.EventTypeId = T.EventTypeId
										LEFT JOIN
											[dbo].[ProgramType] PT WITH(NOLOCK) 
											ON E.EventTypeId = PT.EventTypeId 
											AND E.ProgramTypeCode = PT.ProgramTypeCode
											AND PT.DeletedDate IS NULL
										LEFT JOIN
											[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
											ON E.SeasonTeamId = OST.SeasonTeamId
											AND OST.DeletedDate IS NULL	
										WHERE 
											E.OwnerOrganizationId = @OwnerOrganizationId
											AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
											AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
											AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
													AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
											AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
											AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
											AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
											AND (E.OwnerUserId = @UserId
												OR E.SeasonTeamId IN (SELECT OST.SeasonTeamId 
																		FROM [dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
																		INNER JOIN [dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
																			ON OST.SeasonTeamId = STC.SeasonTeamId
																		WHERE OrganizationId = @OwnerOrganizationId
																		AND STC.CoachId = @CoachId
																		--AND OST.RosterStatus ='A'
																		AND STC.DeletedDate IS NULL
																		AND OST.DeletedDate IS NULL))
											AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
											AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																			THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
											AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
											AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
											AND (E.DeletedDate IS NULL)
											
								
								
										SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
						
							
										INSERT INTO #TBL_EventMeta
										( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
										,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
										SELECT 
											(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
											, 0 AS RowNumber
											,ISNULL(E.[EventMetaId],0) AS EventMetaId
											,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
											,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
											,ISNULL(E.[EventStatusId],0) AS EventStatusId
											,ISNULL(E.[EventTypeId],0) AS EventTypeId
											,ISNULL(E.[EventTitle],'') AS EventTitle
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
											,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
											,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
											,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
											,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
											,ISNULL(E.[IsActive],1) AS IsActive
											,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
											,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
											,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
											,E.IsPrivate AS IsPrivate
											,E.ImportanceLevel AS ImportanceLevel
											,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
											,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
											,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
											,E.EventTimeZone AS EventTimeZone
										FROM 
											[dbo].[EventMeta] E WITH (NOLOCK)
										INNER JOIN 
											#Tmp_EventType T
											ON E.EventTypeId = T.EventTypeId
										INNER JOIN
											(SELECT EventMetaId FROM [dbo].[EventInvitees]  WITH (NOLOCK)
												WHERE ((InviteeCode = @CoachId AND InviteeType = 'C') 
															OR (InviteeCode IN (SELECT OST.SeasonTeamId 
																		FROM [dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
																		INNER JOIN [dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
																			ON OST.SeasonTeamId = STC.SeasonTeamId
																		WHERE OrganizationId = @OwnerOrganizationId
																		AND STC.CoachId = @CoachId
																		--AND OST.RosterStatus = 'A'
																		AND STC.DeletedDate IS NULL
																		AND OST.DeletedDate IS NULL) AND InviteeType = 'T')
															OR(InviteeCode IN (SELECT OG.OrgGroupId
																			FROM [dbo].[OrgGroup] OG WITH (NOLOCK)
																			INNER JOIN [dbo].[OrgGroupMember] OGM WITH (NOLOCK)
																				ON OG.OrgGroupId = OGM.OrgGroupId
																			INNER JOIN [dbo].[OrganizationCoach] OC WITH (NOLOCK)
																				ON OG.OrganizationId = OC.OrganizationId
																				AND OGM.UserId = OC.UserId
																			WHERE OG.OrganizationId = @OwnerOrganizationId) AND InviteeType = 'G'))
												AND DeletedDate IS NULL
												GROUP BY EventMetaId
											) EI
											ON E.EventMetaId = EI.EventMetaId
										LEFT JOIN
											[dbo].[ProgramType] PT WITH(NOLOCK) 
											ON E.EventTypeId = PT.EventTypeId 
											AND E.ProgramTypeCode = PT.ProgramTypeCode
											AND PT.DeletedDate IS NULL
										LEFT JOIN
											[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
											ON E.SeasonTeamId = OST.SeasonTeamId
											AND OST.DeletedDate IS NULL	
										WHERE 
											(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
											AND (E.OwnerOrganizationId = @OwnerOrganizationId)
											AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
											AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
											AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> '') )
											AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
											AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
											AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
											AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
											AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																			THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
											AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
											AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END )
											AND (E.DeletedDate IS NULL)
											AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
										
										UPDATE 
											#TBL_EventMeta
										SET RowNumber = @MaxNumber + RowNumber1
										WHERE ISNULL(RowNumber,0) = 0;
										
										SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
										-- insert Signuped Event
										INSERT INTO #TBL_EventMeta
										( RowNumber1,RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle
										, StartDate, EndDate
										,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
										SELECT
											(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
											, 0 AS RowNumber
											,ISNULL(E.[EventMetaId],0) AS EventMetaId
											,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
											,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
											,ISNULL(E.[EventStatusId],0) AS EventStatusId
											,ISNULL(E.[EventTypeId],0) AS EventTypeId
											,ISNULL(E.[EventTitle],'') AS EventTitle
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
											,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
											,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
											,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
											, [dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
											--,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
											,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
											, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
											,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
											,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
											,ISNULL(E.IsPrivate, 1) AS IsPrivate
											,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
											,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
											,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
											,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
											,E.EventTimeZone AS EventTimeZone
										FROM 
											[dbo].[EventMeta] E  WITH(NOLOCK)
										INNER JOIN 
											#Tmp_EventType T
											ON E.EventTypeId = T.EventTypeId
										LEFT JOIN
											[dbo].[ProgramType] PT WITH(NOLOCK) 
											ON E.EventTypeId = PT.EventTypeId 
											AND E.ProgramTypeCode = PT.ProgramTypeCode
											AND PT.DeletedDate IS NULL	
										LEFT JOIN
											[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
											ON E.SeasonTeamId = OST.SeasonTeamId
											AND OST.DeletedDate IS NULL
										LEFT JOIN
											[dbo].[InviteesAttendance] IA (NOLOCK)
											ON E.EventMetaId = IA.EventMetaId
											AND IA.UserId = @UserId
											AND IA.DeletedDate IS NULL
										WHERE 
											(ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
											AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
											AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
													AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
											AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
											AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
											AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
											--AND (ISNULL(@SelectedTeam,0) = 0 OR E.SeasonTeamId = @SelectedTeam)
											AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1)
											AND (E.DeletedDate IS NULL)
											AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
										

										UPDATE 
											#TBL_EventMeta
										SET RowNumber = @MaxNumber + RowNumber1
										WHERE ISNULL(RowNumber,0) = 0;
										
										-- SELECT ORGANIZATION EVENTS FOR COACH
										SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
										INSERT INTO #TBL_EventMeta
										( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
										,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
										SELECT 
											(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
											,ISNULL(E.[EventMetaId],0) AS EventMetaId
											,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
											,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
											,ISNULL(E.[EventStatusId],0) AS EventStatusId
											,ISNULL(E.[EventTypeId],0) AS EventTypeId
											,ISNULL(E.[EventTitle],'') AS EventTitle
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
											,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
											,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
											,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
											,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
											,ISNULL(E.[IsActive],1) AS IsActive
											,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
											,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
											,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
											,E.IsPrivate AS IsPrivate
											,E.ImportanceLevel AS ImportanceLevel
											,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
											,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
											,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
											,E.EventTimeZone AS EventTimeZone
										FROM 
											[dbo].[EventMeta] E  WITH(NOLOCK)
										INNER JOIN 
											#Tmp_EventType T
											ON E.EventTypeId = T.EventTypeId
										LEFT JOIN
											[dbo].[ProgramType] PT WITH(NOLOCK) 
											ON E.EventTypeId = PT.EventTypeId 
											AND E.ProgramTypeCode = PT.ProgramTypeCode
											AND PT.DeletedDate IS NULL
										LEFT JOIN
											[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
											ON E.SeasonTeamId = OST.SeasonTeamId
											AND OST.DeletedDate IS NULL	
										WHERE 
											(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
											AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
													AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
											AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
											AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
											AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
											AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
											AND (E.OwnerOrganizationId = @OwnerOrganizationId)
											AND (E.OwnerUserId = @UserId 
												OR (E.OwnerOrganizationId IN (SELECT OC.OrganizationId FROM 
																	[dbo].[OrganizationCoach] OC WITH (NOLOCK)
																--INNER JOIN
																--	VWOrgUserLatestStatus VUL
																--	ON OC.OrganizationId = VUL.OrganizationId
																--	AND OC.UserId = VUL.UserId
																--WHERE OC.UserId = @UserID AND VUL.UserStatusId NOT IN (Select StatusId FROM
																--ContractStatus WHERE UseFor ='userstatus' AND LookupName ='releasedUserstatus')
																Where OC.DeletedDate IS NULL)))
											AND E.IsOrganizationEvent = 1
											AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
											AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																							THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
											AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
											AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
											AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
											AND (E.DeletedDate IS NULL)
											AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)

											UPDATE #TBL_EventMeta
											SET RowNumber = @MaxNumber + RowNumber1
											WHERE ISNULL(RowNumber,0) = 0;
										
										-- Insert event INVITED AS COACH
										SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
										INSERT INTO #TBL_EventMeta
										( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
										,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
										SELECT 
											(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
											, 0 AS RowNumber
											,ISNULL(E.[EventMetaId],0) AS EventMetaId
											,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
											,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
											,ISNULL(E.[EventStatusId],0) AS EventStatusId
											,ISNULL(E.[EventTypeId],0) AS EventTypeId
											,ISNULL(E.[EventTitle],'') AS EventTitle
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
											,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
											,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
											,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
											,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
											,ISNULL(E.[IsActive],1) AS IsActive
											,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
											,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
											,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
											,E.IsPrivate AS IsPrivate
											,E.ImportanceLevel AS ImportanceLevel
											,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
											,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
											,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
											,E.EventTimeZone AS EventTimeZone
										FROM 
											[dbo].[EventMeta] E WITH (NOLOCK)
										INNER JOIN 
											#Tmp_EventType T
											ON E.EventTypeId = T.EventTypeId
										INNER JOIN
											[dbo].[EventCoach] EC WITH (NOLOCK)
											ON E.EventMetaId = EC.EventMetaId
										LEFT JOIN
											[dbo].[ProgramType] PT WITH(NOLOCK) 
											ON E.EventTypeId = PT.EventTypeId 
											AND E.ProgramTypeCode = PT.ProgramTypeCode
											AND PT.DeletedDate IS NULL
										LEFT JOIN
											[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
											ON E.SeasonTeamId = OST.SeasonTeamId
											AND OST.DeletedDate IS NULL	
										WHERE 
											(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
											AND (E.OwnerOrganizationId = @OwnerOrganizationId)
											AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
											AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
											AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> ''  AND ISNULL(E.RecurrenceEndDate,0) <> ''))
											AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
											AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
											AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
											AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
											AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																			THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
											AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
											AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END )
											AND EC.CoachId = @CoachId
											AND (E.DeletedDate IS NULL)
											AND EC.DeletedDate IS NULL
											AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
											
											
										UPDATE 
											#TBL_EventMeta
										SET RowNumber = @MaxNumber + RowNumber1
										WHERE ISNULL(RowNumber,0) = 0;
										
									END;
									-- END OF SEASONTEAMID = 0
								ELSE -- CASE OF SEASON TEAM SELECTED
									BEGIN
										-- SELECTING TEAM EVENT ONLY
										INSERT INTO #TBL_EventMeta
										( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
										,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
										SELECT 
											(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
											,ISNULL(E.[EventMetaId],0) AS EventMetaId
											,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
											,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
											,ISNULL(E.[EventStatusId],0) AS EventStatusId
											,ISNULL(E.[EventTypeId],0) AS EventTypeId
											,ISNULL(E.[EventTitle],'') AS EventTitle
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
											,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
											,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
											,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
											,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
											,ISNULL(E.[IsActive],1) AS IsActive
											,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit		
											,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
											,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName	
											,E.IsPrivate AS IsPrivate
											,E.ImportanceLevel AS ImportanceLevel
											,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
											,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
											,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
											,E.EventTimeZone AS EventTimeZone
										FROM 
											[dbo].[EventMeta] E  WITH(NOLOCK)
										INNER JOIN 
											#Tmp_EventType T
											ON E.EventTypeId = T.EventTypeId
										LEFT JOIN
											[dbo].[ProgramType] PT WITH(NOLOCK) 
											ON E.EventTypeId = PT.EventTypeId 
											AND E.ProgramTypeCode = PT.ProgramTypeCode
											AND PT.DeletedDate IS NULL
										LEFT JOIN
											[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
											ON E.SeasonTeamId = OST.SeasonTeamId
											AND OST.DeletedDate IS NULL	
										WHERE 
											E.OwnerOrganizationId = @OwnerOrganizationId
											AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
											AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
													AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> '') )
											AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
											AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
											AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
											--**AND  E.SeasonTeamId = @SelectedTeam
											AND  E.SeasonTeamId IN (SELECT SeasonTeamId FROM #Tmp_SeasonTeams)
											AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
											AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
											AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																			THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
											AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
											AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
											AND (E.DeletedDate IS NULL)
											
										

										SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;							
										
										-- Insert event Invited for User
										INSERT INTO #TBL_EventMeta
										( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
										,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
										SELECT 
											(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
											, 0 AS RowNumber
											,ISNULL(E.[EventMetaId],0) AS EventMetaId
											,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
											,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
											,ISNULL(E.[EventStatusId],0) AS EventStatusId
											,ISNULL(E.[EventTypeId],0) AS EventTypeId
											,ISNULL(E.[EventTitle],'') AS EventTitle
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
											,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
											,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
											,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
											,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
											,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
											,ISNULL(E.[IsActive],1) AS IsActive
											,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
											,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
											,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
											,E.IsPrivate AS IsPrivate
											,E.ImportanceLevel AS ImportanceLevel
											,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
											,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
											,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
											,E.EventTimeZone AS EventTimeZone
										FROM 
											[dbo].[EventMeta] E WITH (NOLOCK)
										INNER JOIN 
											#Tmp_EventType T
											ON E.EventTypeId = T.EventTypeId
										INNER JOIN
											(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
												--**WHERE InviteeCode = @SelectedTeam
												WHERE InviteeCode IN (SELECT SeasonTeamId FROM #Tmp_SeasonTeams)
												AND InviteeType = 'T'
												AND DeletedDate IS NULL
											) EI
											ON E.EventMetaId = EI.EventMetaId
										LEFT JOIN
											[dbo].[ProgramType] PT WITH(NOLOCK) 
											ON E.EventTypeId = PT.EventTypeId 
											AND E.ProgramTypeCode = PT.ProgramTypeCode
											AND PT.DeletedDate IS NULL
										LEFT JOIN
											[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
											ON E.SeasonTeamId = OST.SeasonTeamId
											AND OST.DeletedDate IS NULL	
										WHERE 
											(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
											AND (E.OwnerOrganizationId = @OwnerOrganizationId)
											AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
											AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
											AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
											AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
											AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
											AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
											AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																			THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
											AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
											AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
											AND (E.DeletedDate IS NULL)
											AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
											

										UPDATE 
											#TBL_EventMeta
										SET RowNumber = @MaxNumber + RowNumber1
										WHERE ISNULL(RowNumber,0) = 0;
									END;	
									-- END OF SEASON TEAM SELECTED
								
							END;
								
					END;
				END;
				-- END OF COACH SECTION
					
				
			END;
		END;
			
			IF @IsMyAgenda = 1
			-- to list event that shows in myagenda
			BEGIN
				-- FOR COACH
				IF ISNULL(@OwnerOrganizationId,0) <> 0  AND ISNULL(@UserId,0) <> 0 
				BEGIN
					
					-- SELECTING COACHID OF USER
					SELECT @CoachId = CoachId
					FROM
						[dbo].[OrganizationCoach] WITH (NOLOCK)
					WHERE 
						OrganizationId = @OwnerOrganizationId
						AND UserId = @UserId
						AND DeletedDate IS NULL;
					
					-- IF COACH IS EXPIRED OR RELEASED S/HE CAN NOT VIEW ANY EVENT RELATED TO ORGANIZATION
					IF @CoachId IS NULL
					BEGIN
						RETURN;
					END;
					
					-- Checked Organization admin in parent organization also
					IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OwnerOrganizationId)) = 1 OR 
						([dbo].[Fn.AdminUserRole.check] (@UserId,@OwnerOrganizationId,'NAME')) = 'Org_Admin'
					-- organization admin and organization Executive Role
					BEGIN
						INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
					SELECT 
						(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
						,ISNULL(E.[EventTitle],'') AS EventTitle
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
						,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
						,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
						,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
						,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
						,ISNULL(E.[IsActive],1) AS IsActive
						,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
						,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
						,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
						,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
						,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
						,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
						,E.EventTimeZone AS EventTimeZone
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					INNER JOIN 
						#Tmp_EventType T
						ON E.EventTypeId = T.EventTypeId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
					LEFT JOIN
						[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
						ON E.SeasonTeamId = OST.SeasonTeamId
						AND OST.DeletedDate IS NULL
					WHERE 
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
						AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
						AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND E.OwnerOrganizationId  = @OwnerOrganizationId
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
					END;
					--=============
					-- Insert event INVITED AS COACH
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
					SELECT 
						((ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) + @MaxNumber)  AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
						,ISNULL(E.[EventTitle],'') AS EventTitle
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
						,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
						,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
						,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
						,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
						,ISNULL(E.[IsActive],1) AS IsActive
						, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
						,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
						,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
						,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
						,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
						,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
						,E.EventTimeZone AS EventTimeZone
					FROM 
						[dbo].[EventMeta] E WITH (NOLOCK)
					INNER JOIN 
						#Tmp_EventType T
						ON E.EventTypeId = T.EventTypeId						
					INNER JOIN
						[dbo].[EventCoach] EC WITH (NOLOCK)
						ON E.EventMetaId = EC.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL	
					LEFT JOIN
						[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
						ON E.SeasonTeamId = OST.SeasonTeamId
						AND OST.DeletedDate IS NULL
					WHERE 
						(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
						AND (E.OwnerOrganizationId = @OwnerOrganizationId)
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
						AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
						AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
														THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
						AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND EC.CoachId = @CoachId
						AND (E.DeletedDate IS NULL)
						AND EC.DeletedDate IS NULL
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
						
					--=============	self created or team created event ==========
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
					SELECT 
						((ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) + @MaxNumber) AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
						,ISNULL(E.[EventTitle],'') AS EventTitle
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
						,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
						,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
						,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
						,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
						,ISNULL(E.[IsActive],1) AS IsActive
						,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
						,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
						,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
						,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
						,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
						,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
						,E.EventTimeZone AS EventTimeZone
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					INNER JOIN 
						#Tmp_EventType T
						ON E.EventTypeId = T.EventTypeId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
					LEFT JOIN
						[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
						ON E.SeasonTeamId = OST.SeasonTeamId
						AND OST.DeletedDate IS NULL
					WHERE 
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
						AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
						AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND (E.OwnerUserId = @UserId
							OR E.SeasonTeamId IN (SELECT OST.SeasonTeamId 
													FROM [dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
													INNER JOIN [dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
														ON OST.SeasonTeamId = STC.SeasonTeamId
													WHERE OrganizationId = @OwnerOrganizationId
													AND STC.CoachId = @CoachId
													--AND OST.RosterStatus ='A'
													AND STC.DeletedDate IS NULL
													AND OST.DeletedDate IS NULL))
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
					
					-- ONLY ACCEPTED/SIGNUPED EVENT	
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					INSERT INTO #TBL_EventMeta
						( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
						,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName,EventTimeZone)
						SELECT 
							((ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) + @MaxNumber)  AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
							,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
							,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
							,ISNULL(E.[EventStatusId],0) AS EventStatusId
							,ISNULL(E.[EventTypeId],0) AS EventTypeId
							,ISNULL(E.[EventTitle],'') AS EventTitle
							,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
							,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
							,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
							,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
							,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
							,[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
							,ISNULL(E.[IsActive],1) AS IsActive
							,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
							,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
							,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
							,E.IsPrivate AS IsPrivate
							,E.ImportanceLevel AS ImportanceLevel
							,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
							,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
							,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
							,E.EventTimeZone AS EventTimeZone
						FROM 
							[dbo].[EventMeta] E  WITH(NOLOCK)
						INNER JOIN 
							#Tmp_EventType T
							ON E.EventTypeId = T.EventTypeId
						INNER JOIN
							(SELECT ISNULL(IA.EventMetaId, EI.EventMetaId) AS EventMetaId
							FROM 
								[dbo].[InviteesAttendance] IA WITH (NOLOCK)
							LEFT JOIN
								[dbo].[EventInvitees] EI WITH (NOLOCK)
								ON IA.EventInviteesId = EI.EventInviteesId
								AND EI.DeletedDate IS NULL
							WHERE
								IA.UserId = @UserId
								AND (IsSignUped = 1 OR AcceptEvent = 1)
								AND IA.DeletedDate IS NULL) IA
							ON E.EventMetaId = IA.EventMetaId
						LEFT JOIN
							[dbo].[ProgramType] PT WITH(NOLOCK) 
							ON E.EventTypeId = PT.EventTypeId 
							AND E.ProgramTypeCode = PT.ProgramTypeCode
							AND PT.DeletedDate IS NULL
						LEFT JOIN
							[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
							ON E.SeasonTeamId = OST.SeasonTeamId
							AND OST.DeletedDate IS NULL	
						WHERE
							(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (ISNULL(E.SeasonId,0) IN (SELECT items FROM #Tmp_Seasons) OR (SELECT COUNT(*) FROM #Tmp_Seasons) = 0)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR (ISNULL(E.RecurrenceRule,'') <> '' AND ISNULL(E.RecurrenceEndDate,0) <> ''))
							AND @StartDate <= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.RecurrenceEndDate ELSE @StartDate END)
							AND  @EndDate >= (CASE WHEN E.RecurrenceEndDate IS NOT NULL THEN E.StartDate ELSE @EndDate END)
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)	
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
															THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
							AND (E.DeletedDate IS NULL)
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							AND ISNULL(PT.ProgramTypeName,'') = (CASE WHEN @IsEvaluation = 1 THEN PT.ProgramTypeName ELSE ISNULL(PT.ProgramTypeName,'') END)
				END;		
				
				
				
			END;
			
		--SELECT * INTO #Tbl_EventMeta1 FROM  #Tbl_EventMeta where 1 = 0;
			
		/*IF @IsEvaluation = 1
		BEGIN
			insert into #Tbl_EventMeta1 
			select * from #Tbl_EventMeta where ProgramTypeName <> '';
			
				
		END;
		ELSE
		BEGIN
			INSERT into #Tbl_EventMeta1 
			select * from #Tbl_EventMeta;
		END;*/
		
		CREATE TABLE #Tmp_ProgramType (ProgramType VARCHAR(30));
		IF @ProgramType IS NOT NULL
		BEGIN
		INSERT INTO #Tmp_ProgramType (ProgramType)
		SELECT CONVERT(VARCHAR(30), Items) From dbo.SplitBy(@ProgramType,',')
		END;

		--Select 
		-- SELECTING DATA FROM TEMP TABLE 
		SELECT 
			T.*,
			 CAST((CASE WHEN EM.ParentEventId IS NOT NULL THEN 1 
				WHEN EXISTS (SELECT 1 FROM [dbo].[EventMeta] E1 WITH (NOLOCK) WHERE E1.ParentEventId = T.EventMetaId AND DeletedDate IS NULL)
					THEN 1 ELSE 0 END) AS BIT) AS IsSeriesIndividual,
			dbo.[Fn.EventLocation.Get] (T.EventMetaId) AS Location,
			ET.EventTypeName AS EventType,
			ES.EventStatusName,
			ET.Color AS Color, 
			EM.EventMetaGuid AS EventMetaGuid,
			EM.SeasonTeamId AS SeasonTeamId,
			EM.IsPublicEvent AS IsPublicEvent,
			(SELECT COUNT(*) FROM Tryouts TR WITH(NOLOCK) WHERE TR.EventMetaId = T.EventMetaId
						AND TR.DeletedDate IS NULL
						AND TR.InviteStatus = 'J') AS JoinedCount,
			CASE WHEN VW.InviteesCount > 0 THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END AS HasInvitees
			,EM.MaxMemberAllowed AS MaxMemberAllowed
			,ISNULL((SELECT COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
					WHERE IA.EventMetaId = T.EventMetaId
					AND (IA.IsSignUped = 1 )
					AND IA.DeletedDate IS NULL),0) AS SignupedCount
			,[dbo].[Fn.Event.CanJoin] (T.EventMetaId, @UserId) AS IsInvited
			,ISNULL(OI.OrganizationName,'') AS OrganizationName
			,ISNULL(OS.SeasonName,'') AS SeasonName
			,EM.IsSignupRequired AS IsSignupRequired
			,ISNULL(GS.OpponentTeamName,EM.Opponent) AS Opponent
			,ISNUll(CAST(GS.TeamScore AS VARCHAR(50)) ,'') +' - ' +ISNUll(CAST(GS.OpponentScore AS VARCHAR(50)),'') AS GameScore 
			,(SELECT (CASE GameRosterStatus WHEN 'A' THEN 'Approved' WHEN 'R' THEN 'Rejected' WHEN 'S' THEN 'Saved' WHEN 'N' THEN 'New' END )
				FROM GameRoster WHERE GameRosterId = T.EventMetaId ) AS GameRosterStatus
			, ISNULL((SELECT  @RootURL + OST.RosterPhoto 
				FROM OrgSeasonTeam OST WHERE OST.SeasonTeamId = T.SeasonTeamId),'') AS SeasonTeamLogo
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (T.EventTimeZone,EM.[StartDate] ) AS StartDateWithEventTimezone
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (T.EventTimeZone,EM.[EndDate] ) AS EndDateWithEventTimezone
			,(SELECT ShortName FROM TSqlToolbox.DateTimeUtil.Timezone WHERE Identifier = T.EventTimeZone) AS EventTimeZoneShortName
		FROM #TBL_EventMeta T
		JOIN
			EventMeta EM WITH (NOLOCK) ON T.EventMetaId = EM.EventMetaId
		JOIN
			EventType ET ON ET.EventTypeId = T.EventTypeId
		JOIN
			EventStatus ES ON ES.EventStatusId = EM.EventStatusId
		JOIN 
			[VW_EventInviteesCount] VW ON T.EventMetaId = VW.EventMetaId
		LEFT JOIN 
			GMGameStat GS WITH (NOLOCK) ON T.EventMetaId = GS.GameRosterId
		LEFT JOIN
			[dbo].[EventUnSubscribe] EU WITH (NOLOCK)
			ON EM.EventMetaId = EU.EventMetaId
			AND EU.UserId = @UserId
			AND EU.IsUnSubscribed = 1
			AND EU.DeletedDate IS NULL
		LEFT JOIN
			OrganizationInfo OI WITH (NOLOCK)
			ON OI.OrganizationId = EM.OwnerOrganizationId
		LEFT JOIN
			OrgSeason OS WITH (NOLOCK)
			ON OS.SeasonId = EM.SeasonId
		WHERE 
			ET.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND EU.EventUnSubscribeId IS NULL
			AND (@IsPublicEvent IS NULL OR ISNULL(EM.IsPublicEvent,0) =  @IsPublicEvent)
			AND ((ISNULL(@ProgramType,'') = '') OR (EM.ProgramTypeCode IN (SELECT ProgramType FROM #Tmp_ProgramType)))
			AND T.EventTitle LIKE '%'+ ISNULL(@EventTitle,'') +'%'
			AND
			(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		GROUP BY 
			T.RowNumber1, T.RowNumber, T.EventMetaId,T.OwnerOrganizationId, T.OwnerUserID, T.EventStatusId, T.EventTypeId, T.EventTitle, T.StartDate, T.EndDate,em.ParentEventId, ET.EventTypeName
			,T.AllDayFlag, T.RecurrenceRule, T.RecurrenceID, T.RecurrenceException, T.IsActive, T.AllowAddEdit, T.ProgramTemplateId, ProgramTypeName, ET.COlor, EM.EventMetaGuid, EM.SeasonTeamId, T.IsPrivate, T.ImportanceLevel
			, T.TeamRosterStatus , T.SeasonTeamId , T.SeasonTeamName, T.EventTimeZone, ES.EventStatusName, VW.InviteesCount,EM.IsPublicEvent
			,EM.MaxMemberAllowed ,OI.OrganizationName, OS.SeasonName, EM.IsSignupRequired,
			GS.OpponentTeamName,GS.TeamScore,GS.OpponentScore,Em.Opponent,EM.Startdate,EM.EndDate
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #TBL_EventMeta

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
				 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END

		--DROP TABLE #TBL_EventMeta1;
		DROP TABLE #Tmp_ProgramType;
	END;
END
