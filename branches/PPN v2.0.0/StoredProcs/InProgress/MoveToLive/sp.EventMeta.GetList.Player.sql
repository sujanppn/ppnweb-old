
/* THIS PROCEDURE IS USED TO LIST THE EVENT OF USER
Created by:      Suraj Shrestha
Created Date:    11-Jul-2017
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 
Select * from EventType
Select * from EventMeta where ProgramTypeCode='benchmark' order by 1 desc

EXEC [dbo].[sp.EventMeta.GetList.Player]
@UserID  = 1185
,@StartDate = '11/01/2020'
,@EndDate = '11/26/2020'
,@SportsId = 1
,@ShowAll  = 0
,@SeasonIds = ''
,@SeasonTeamId = 0
,@TimeZoneIdentifier = '0'
,@PageSize = 20
,@PageNumber = 1

EXEC [dbo].[sp.EventMeta.GetList]
@UserID  = 335
,@StartDate = '2017-01-24 12:07:53.010'
,@EndDate = '2017-03-01 12:07:53.010'
,@OwnerOrganizationId = 0
,@TimeZoneIdentifier = 'Nepal Standard Time'
,@SportsId = 1
,@SelectedTeam = 0
,@SeasonIds = ''
,@IsFeeRequired  = 0
,@EventMetaId  = null
,@EventTypeId  = NULL
,@IsSignUpRequired  = NULL
,@ShowAll  = 0
,@PageNumber = 1
,@PageSize = 20

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 13-Mar-2017
Desc: Current season not checked for player


Updated By: Manoj Kumar Shrestha
Change Log Date: 02-MAR-2018
Desc: Event should not be listed after RecurrenceEndDate and before EventStartDate for Recurrence Event
*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetList.Player]
(@EventMetaId               BIGINT=0,
 @SeasonIds           VARCHAR(100), -- COMMA SEPERATED VALUE 
 @UserID                       INT=NULL,
 @EventTitle          VARCHAR(512)='',
 @EventTypeId                  INT=NULL,
 @EventTypeName       VARCHAR(100)='',
 @StartDate               DATETIME=NULL,
 @EndDate                 DATETIME=NULL,
 @EventStatusId                INT=NULL,
 @IsFeeRequired                BIT=NULL,
 @IsPersonalEvent              BIT=NULL,
 @IsSignUpRequired             BIT=NULL,
 @SeasonTeamId                 INT=NULL,
 @SeasonTeamIds                VARCHAR(100)=NULL,
 @IsPrivate                    BIT=NULL,
 @ImportanceLevel          CHAR(1)=NULL,
 @TimeZoneIdentifier NVARCHAR(100)='Central Standard Time',
 @IsEvaluation                 BIT=NULL,
 @ProgramType          VARCHAR(50)='',
 @IsMyAgenda                   BIT=0,
 @SignedupEventOnly            BIT=NULL,
 @SportsId                     INT=0,
 @IsPublicEvent                BIT=NULL,
 @PageNumber                   INT=1,
 @PageSize                     INT=1,
 @ShowAll                      INT=1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	SET @TimeZoneIdentifier=[TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);

	SET @StartDate=[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@TimeZoneIdentifier, @StartDate);
	SET @EndDate=[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@TimeZoneIdentifier, @EndDate);

	SELECT [items]
	INTO [#Tmp_Seasons]
	FROM [dbo].[SplitBy](@SeasonIds, ',');
		   
	-- inserting comma seperated value into temp table 
	CREATE TABLE #Tmp_SeasonTeams ( SeasonTeamId INT);
		
	INSERT INTO #Tmp_SeasonTeams(SeasonTeamId)
	SELECT 
	items AS SeasonTeamId
	--INTO #Tmp_SeasonTeams
	FROM [dbo].[SplitBy](@SeasonTeamIds,',');
	
	IF ISNULL(@SeasonTeamId,0) <> 0
	BEGIN
		INSERT INTO #Tmp_SeasonTeams (SeasonTeamId)
		values (@SeasonTeamId);
	END;

	--select count(*) from #Tmp_SeasonTeams
	
	CREATE TABLE [#Tmp_ProgramType]([ProgramType] VARCHAR(30));
	IF @ProgramType IS NOT NULL
	BEGIN
		INSERT INTO [#Tmp_ProgramType]([ProgramType])
		   SELECT CONVERT(VARCHAR(30), [Items])
		   FROM [dbo].[SplitBy](@ProgramType, ',');
	END;


	SELECT DISTINCT
		[em].[EventMetaId],
		[em].[OwnerOrganizationId],
		[oi].[OrganizationName],
		[em].[OwnerUserID],
		[em].[EventStatusId],
		[em].[EventTypeId],
		[em].[EventTitle],
		[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier, [EM].[StartDate]) AS [StartDate],
		[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier, [EM].[EndDate]) AS   [EndDate],
		[EM].[StartDate] AS StartDateUTC,
		[EM].[EndDate] AS EndDateUTC,
		[em].[AllDayFlag],
		[dbo].[fn.RecurrenceRule.DateconvertToLocal]([EM].[EndDate], @TimeZoneIdentifier, [EM].[RecurrenceRule]) AS [RecurrenceRule],
		ISNULL([EM].[RecurrenceID], 0) AS   [RecurrenceID],
		[dbo].[Fn.AllException.GetUTCToLocal](@TimeZoneIdentifier, [EM].[RecurrenceException]) AS [RecurrenceException],
		[em].[IsActive],
		CAST((CASE
				WHEN [em].[OwnerUserID] = @UserId
				THEN 1
				ELSE 0
				END) AS BIT) AS  [AllowAddEdit],
		[em].[ProgramTemplateId],
		[pt].[ProgramTypeName],
		[em].[IsPrivate],
		[em].[ImportanceLevel],
		[ost].[RosterStatus] AS  [TeamRosterStatus],
		[em].[SeasonTeamId],
		[ost].[SeasonTeamName],
		CAST((CASE
				WHEN [em].[ParentEventId] IS NOT NULL
				THEN 1
				WHEN EXISTS
			(
				SELECT 1
				FROM [dbo].[EventMeta] AS [E1] WITH (NOLOCK)
				WHERE [E1].[ParentEventId] = [EM].[EventMetaId]
					AND [DeletedDate] IS NULL
			)
				THEN 1
				ELSE 0
				END) AS BIT) AS   [IsSeriesIndividual],
		[em].[Location],
		[et].[EventTypeName],
		[es].[EventStatusName] AS  [EventStatusName],
		[et].[Color],
		[em].[EventMetaGUID],
		--[ost].[SeasonTeamId],
		[em].[IsPublicEvent],
				
		(
		  SELECT COUNT(1)
		  FROM [Tryouts] AS [TR] WITH (NOLOCK)
		  WHERE [TR].[EventMetaId] = [em].[EventMetaId]
			   AND [TR].[DeletedDate] IS NULL
			   AND [TR].[InviteStatus] = 'J'
		) AS     [JoinedCount],
			CAST(0 AS BIT) AS    [HasInvitees],
			[em].[MaxMemberAllowed],
		(
		  SELECT COUNT(1)
		  FROM [dbo].[InviteesAttendance] AS [IA] WITH (NOLOCK)
		  WHERE [IA].[EventMetaId] = [em].[EventMetaId]
			   AND [IA].[DeletedDate] IS NULL
			   AND ([IA].[IsSignUped] = 1
				   OR [AcceptEvent] = 1)
		) AS    [SignupedCount],
--[dbo].[Fn.Event.CanJoin]([em].[EventMetaId], @UserId)
		CAST(1 AS BIT) AS   [IsInvited],
		[os].[SeasonName]
		,EM.IsSignupRequired
		,ISNULL(GS.OpponentTeamName,EM.Opponent) AS Opponent
		,ISNUll(CAST(GS.TeamScore AS VARCHAR(50)) ,'') +' - ' +ISNUll(CAST(GS.OpponentScore AS VARCHAR(50)),'') AS GameScore 
		,(SELECT GameRosterStatus FROM GameRoster WHERE GameRosterId = EM.EventMetaId ) AS GameRosterStatus

		INTO #TBL_EventList
		FROM [EventMeta] AS [em]
		INNER JOIN [EventType] AS [et] ON [em].[EventTypeId] = [et].[EventTypeId]
								  AND (ISNULL(@EventTypeId, 0) = 0
									  OR [et].[EventTypeId] = @EventTypeId)
								  AND (IsNULL(@EventTypeName, '') = ''
									  OR [et].[EventTypeName] = @EventTypeName)
		INNER JOIN [EventStatus] AS [es] ON [em].[EventStatusId] = [es].[EventStatusId]
									AND (ISNULL(@EventStatusId, 0) = 0
										OR [es].[EventStatusId] = @EventStatusId)
		LEFT JOIN [ProgramType] AS [pt] ON [em].[ProgramTypeCode] = [pt].[ProgramTypeCode]
								   AND [et].[EventTypeId] = [pt].[EventTypeId]
		LEFT JOIN 
			GMGameStat GS WITH (NOLOCK) ON EM.EventMetaId = GS.GameRosterId
		LEFT JOIN [OrganizationInfo] AS [oi] ON [em].[OwnerOrganizationId] = [oi].[OrganizationId]
		LEFT JOIN [OrgSeason] AS [os] ON [em].[SeasonId] = [os].[SeasonId]
								 AND (ISNULL(@SeasonIds, '') = ''
									 OR [em].[SeasonId] IN
									(
										SELECT [items]
										FROM [#Tmp_Seasons]
									))
		LEFT JOIN [OrgSeasonTeam] AS [ost] ON [em].[SeasonTeamId] = [ost].[SeasonTeamId]
		LEFT JOIN [VW_EventInvitees] AS [ei] ON [em].[EventMetaId] = [ei].[EventMetaId]
									   AND ([ei].[UserId] = @UserId)
		LEFT JOIN [InviteesAttendance] AS [ia] ON [em].[EventMetaId] = [ia].[EventMetaId]
										AND ([ia].[UserID] = @UserId)
										AND ([IA].[IsSignUped] = 1
											OR [IA].[AcceptEvent] = 1)
		LEFT JOIN [EventSubscribe] AS [esub] ON [em].[EventMetaId] = [esub].[EventMetaId]
									   AND ([esub].[UserId] = @UserId)
		LEFT JOIN [dbo].[EventUnSubscribe] AS [EU] WITH (NOLOCK) ON [EM].[EventMetaId] = [EU].[EventMetaId]
													   AND [EU].[UserId] = @UserId
													   AND [EU].[IsUnSubscribed] = 1
													   AND [EU].[DeletedDate] IS NULL
		WHERE [em].[DeletedDate] IS NULL
			AND ISNULL([em].[IsHideFromCalendar],0) = 0
			AND (([em].[StartDate] >= @StartDate
				OR @StartDate BETWEEN [em].[StartDate] AND [em].[EndDate])
				AND ([em].[EndDate] <= @EndDate
					OR @EndDate BETWEEN [em].[StartDate] AND [em].[EndDate])
				OR [em].[RecurrenceRule] <> '')
			AND @StartDate <= (CASE WHEN EM.RecurrenceEndDate IS NOT NULL THEN EM.RecurrenceEndDate ELSE @StartDate END)
			AND  @EndDate >= (CASE WHEN EM.RecurrenceEndDate IS NOT NULL THEN EM.StartDate ELSE @EndDate END)
			AND (EM.SeasonTeamId IN (SELECT SeasonTeamId FROM  #Tmp_SeasonTeams) OR (SELECT COUNT(*) FROM #Tmp_SeasonTeams) = 0)
			AND (
-- created by myself
			[em].[OwnerUserID] = @UserId
			OR (
-- if an orgEvent
			[em].[IsOrganizationEvent] = 1
			AND [em].[OwnerOrganizationId] IN
			  (
				 SELECT [op].[OrganizationId]
				 FROM [OrgPlayer] AS [op]
				 INNER JOIN [OrgUserStatus] AS [ous] 
					ON [op].[OrganizationId] = [ous].[OrganizationId]
					AND OP.UserId = OUS.UserId
				 INNER JOIN [ContractStatus] AS [cs] ON [ous].[UserStatusId] = [cs].[StatusId]
												AND [cs].[LookupName] <> 'releasedUserstatus'
				 WHERE [op].[UserId] = @UserId
					  AND [op].[OrganizationId] = [oi].[OrganizationId]
					  AND [oi].[OrganizationId] IS NOT NULL
			  ))
			OR (
-- if Team Event
			[em].[SeasonTeamId] IN
			  (
				SELECT OSTR.SeasonTeamId
				FROM 
					dbo.OrgSeasonTeamRoster OSTR 
				INNER JOIN				 
					[OrgPlayer] AS [op]
					ON OP.PlayerId = OSTR.PlayerId
				INNER JOIN [OrgUserStatus] AS [ous] 
					ON [op].[OrganizationId] = [ous].[OrganizationId]
					AND OP.UserId = OUS.UserId
				INNER JOIN [ContractStatus] AS [cs] 
					ON [ous].[UserStatusId] = [cs].[StatusId]
					AND [cs].[LookupName] <> 'releasedUserstatus'
				 WHERE [op].[UserId] = @UserId
					  AND OSTR.DeletedDate IS NULL
					  AND OP.DeletedDate IS NULL
			  ))
			OR (
-- if is an invitee
			ISNULL([IA].[InviteesAttendanceId], 0) = (CASE
												WHEN @SignedupEventOnly = 1
												THEN [IA].[InviteesAttendanceId]
												ELSE ISNULL([IA].[InviteesAttendanceId], 0)
												END)
			AND [OI].[DefaultSportsId] = @SportsId
			
			AND ([EI].[EventMetaId] IS NOT NULL
				OR [IA].[InviteesAttendanceId] IS NOT NULL
				OR [esub].[EventSubscribeId] IS NOT NULL)))
			AND [EU].[EventMetaId] IS NULL
		   ORDER BY [EventMetaId] DESC

		IF (ISNULL(@ShowAll,0) = 1)
		BEGIN
			SELECT * FROM #TBL_EventList
		END
		

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			DECLARE @TotalRecords INT = 0;
			SELECT @TotalRecords = COUNT(1) FROM #TBL_EventList
			;with cte as ( Select 
				(ROW_NUMBER() OVER(ORDER BY [StartDate])) AS RowNumber, * from #TBL_EventList
			)
			SELECT * 
				FROM cte
				WHERE 
					(@ShowAll = 1 OR (RowNumber > ((@PageNumber-1) * @PageSize))) AND 
					((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) + @PageSize))
				ORDER BY [StartDate] DESC

			SELECT
				@PageNumber AS PageNumber
				,@PageSize AS PageSize
				,@TotalRecords AS TotalRecords
				,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END

		DROP TABLE #TBL_EventList;

	    END;