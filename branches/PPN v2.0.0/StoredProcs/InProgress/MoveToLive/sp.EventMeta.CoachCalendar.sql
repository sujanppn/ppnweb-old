
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/*
    Test: 
	   exec [dbo].[sp.EventMeta.CoachCalendar] 
	   @OrganizationId = 10,
	   @CoachIds = '834', --'63,67,64,1162,1169,1255,1181,60',
	   @TimezoneIdentifier = '345',
	   @StartDate = '02/22/2019',
	   @EndDate = '02/23/2019',
	   @RequestingUserId = 1517,
	   @SeasonIds = 104,
	   @EventCoachOnly = 0

	   SELECT Convert(DateTime, DATEDIFF(DAY, 0, GETUTCDATE()))
	   select cast(GETUTCDATE() as date)
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.EventMeta.CoachCalendar]
(@OrganizationId              INT=NULL,
 @CoachIds           VARCHAR(500)=NULL,
--@EventTypeId                 INT=NULL,
--@EventStatusId               INT=NULL,
 @TimeZoneIdentifier VARCHAR(100)=NULL,
 @StartDate              DATETIME=NULL,
 @EndDate                DATETIME=NULL,
 @RequestingUserId            INT=NULL,
 @SeasonIds          VARCHAR(200)=NULL,
 @LocationId               BIGINT=NULL,
 @LocationName       VARCHAR(100)=NULL,
 @EventCoachOnly              BIT=NULL
)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   
		   DECLARE @RootURL VARCHAR(100)  ;
		   
		   SET @RootURL = (SELECT [value] FROM ServerSetting WHERE [Name] = 'RootUrl' );

		   IF OBJECT_ID('tempdb..#Tmp_Coaches') IS NOT NULL
			  BEGIN
				 DROP TABLE [#Tmp_Coaches]
			  END

		   IF OBJECT_ID('tempdb..#Tmp_EventMetaData') IS NOT NULL
			  BEGIN
				 DROP TABLE [#Tmp_EventMetaData]
			  END

		   DECLARE @CoachRole VARCHAR(100)='',
				 @AllowEdit          BIT=1;

		   IF(@TimeZoneIdentifier IS NULL
			 OR @TimeZoneIdentifier = '')
			  BEGIN
				 SET @TimeZoneIdentifier=[TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone]('Central Standard Time')
			  END
		   SET @TimeZoneIdentifier=[TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier)

		   IF @StartDate IS NULL
			  BEGIN
-- rounding datetime to midnight
				 SET @StartDate=CONVERT(DATETIME, DATEDIFF(DAY, 0, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier,
				 GETUTCDATE()
																												   )))
			  END
		   SET @EndDate=[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier, DATEADD(Day, 1, @StartDate))

		   SELECT @CoachRole=[dbo].[Fn.AdminUserRole.check](@RequestingUserId, @OrganizationId, 'Name');
		   IF(@CoachRole <> 'Org_Admin')
			  BEGIN
				 SET @AllowEdit=0
				 SELECT 0 AS               [EventMetaId],
					   NULL AS            [EventTitle],
					   0 AS               [EventTypeId],
					   NULL AS            [EventTypeName],
					   0 AS               [EventStatusId],
					   NULL AS            [EventStatusName],
					   0 AS               [CoachId],
					   @OrganizationId AS [OrganizationId],
					   0 AS               [OwnerUserId],
					   @StartDate AS      [StartDate],
					   @EndDate AS        [EndDate],
					   @AllowEdit AS      [CanEdit],
					   NULL AS            [RecurrenceID],
					   NULL AS            [RecurrenceRule],
					   NULL AS            [RecurrenceException],
					   NULL AS            [RecurrenceEndDate],
					   NULL AS            [LocationId],
					   NULL AS            [Location],
					   '' AS				[Color]
				 RETURN
			  END

		   SELECT [CoachId]=[oc].[CoachId],
				[UserId]=[our].[UserId],
				[OrganizationId]=[oc].[OrganizationId],
				[IsAdmin]=CASE
						    WHEN [ur].[RoleName] = 'Org_Admin'
						    THEN CAST(1 AS BIT)
						    ELSE CAST(0 AS BIT)
						    END
		   INTO [#Tmp_Coaches]
		   FROM [OrganizationUserRoles] AS [our]
		   INNER JOIN [UserRole] AS [ur] ON [our].[UserRoleId] = [ur].[UserRoleId]
									 AND [ur].[DeletedDate] IS NULL
		   INNER JOIN [OrganizationCoach] AS [oc] ON [oc].[UserId] = [our].[UserId]
											AND [our].[OrganizationId] = [oc].[OrganizationId]
											AND [oc].[DeletedDate] IS NULL
		   WHERE [our].[OrganizationId] = @OrganizationId
			    AND [our].[DeletedDate] IS NULL
			    AND [oc].[CoachId] IN
		   (
			  SELECT [items]
			  FROM [dbo].[SplitBy](@CoachIds, ',')
		   )
		   SELECT [em].[EventMetaId],
				[em].[EventTitle],
				[ec].[CoachId],
				[et].[EventTypeId],
				[et].[EventTypeName] AS EventType,
				ET.LookupName AS EventTypeLookUpName,
				[es].[EventStatusId],
				[es].[EventStatusName],
				[em].[OwnerOrganizationId] AS OwnerOrganizationId,
				[em].[OwnerUserId] AS    OwnerUserId,
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier, [em].[StartDate]) AS [StartDate],
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier, [em].[EndDate]) AS   [EndDate],
				@AllowEdit AS   [AllowAddEdit],
				[em].[RecurrenceID]
				--[em].[RecurrenceRule],
				,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (EM.EndDate,@TimeZoneIdentifier, EM.[RecurrenceRule])  AS RecurrenceRule,
				--[em].[RecurrenceException],
				[dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, EM.[RecurrenceException]) AS RecurrenceException,
				[em].[RecurrenceEndDate],
				[eml].[LocationId],
				dbo.[Fn.EventLocation.Get] (EM.EventMetaId) AS Location,
				[et].[Color]
				
				/*,ISNULL(EM.SeasonTeamId,0) AS SeasonTeamId
				,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
				,EM.EventTimeZone AS EventTimeZone
				,ISNULL(EM.IsPrivate, 1) AS IsPrivate
				,ISNULL(EM.ImportanceLevel,'L') AS ImportanceLevel
				,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
				,CAST(ISNULL(EM.[IsActive],1) AS BIT) AS IsActive
				, [dbo].[Fn.AllowEventEdit](EM.EventMetaId, @RequestingUserId) AS AllowAddEdit
				,ISNULL(EM.[ProgramTemplateId], 0) AS ProgramTemplateId
				,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
				,cast(ISNULL(EM.[AllDayFlag],1) as BIT) AS AllDayFlag
				
				,(SELECT COUNT(*) FROM Tryouts TR WITH(NOLOCK) WHERE TR.EventMetaId = EM.EventMetaId
						AND TR.DeletedDate IS NULL
						AND TR.InviteStatus = 'J') AS JoinedCount,
				(CASE WHEN VW.InviteesCount > 0 THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS HasInvitees
				,EM.MaxMemberAllowed AS MaxMemberAllowed
				,ISNULL((SELECT COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
						WHERE IA.EventMetaId = EM.EventMetaId
						AND (IA.IsSignUped = 1 )
						AND IA.DeletedDate IS NULL),0) AS SignupedCount
				,[dbo].[Fn.Event.CanJoin] (EM.EventMetaId, @RequestingUserId) AS IsInvited
				,ISNULL(OI.OrganizationName,'') AS OrganizationName
				,ISNULL(OS.SeasonName,'') AS SeasonName
				,EM.IsSignupRequired AS IsSignupRequired
				,ISNULL(GS.OpponentTeamName,EM.Opponent) AS Opponent
				,ISNUll(CAST(GS.TeamScore AS VARCHAR(50)) ,'') +' - ' +ISNUll(CAST(GS.OpponentScore AS VARCHAR(50)),'') AS GameScore 
				,(SELECT (CASE GameRosterStatus WHEN 'A' THEN 'Approved' WHEN 'R' THEN 'Rejected' WHEN 'S' THEN 'Saved' WHEN 'N' THEN 'New' END )
					FROM GameRoster WHERE GameRosterId = EM.EventMetaId ) AS GameRosterStatus
				, ISNULL((SELECT  @RootURL + OST.RosterPhoto 
					FROM OrgSeasonTeam OST WHERE OST.SeasonTeamId = EM.SeasonTeamId),'') AS SeasonTeamLogo
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate] ) AS StartDateWithEventTimezone
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[EndDate] ) AS EndDateWithEventTimezone
				,(SELECT ShortName FROM TSqlToolbox.DateTimeUtil.Timezone WHERE Identifier = EM.EventTimeZone) AS EventTimeZoneShortName
				,OS.SeasonId
				,EM.EventMetaGuid AS EventMetaGuid*/
				
				 INTO [#Tmp_EventMetaData]
		   FROM [EventMeta] AS [em]
		   INNER JOIN [EventType] AS [et] ON [em].[EventTypeId] = [et].[EventTypeId]
									  AND [et].[DeletedDate] IS NULL
		   INNER JOIN [EventStatus] AS [es] ON [em].[EventStatusId] = [es].[EventStatusId]
									    AND [es].[DeletedDate] IS NULL
		   LEFT JOIN [EventMetaLocation] AS [eml] ON [em].[EventMetaId] = [eml].[EventMetaId]
											AND [eml].[DeletedDate] IS NULL
											
			/*LEFT JOIN
				[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
				ON EM.SeasonTeamId = OST.SeasonTeamId
				AND OST.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[ProgramType] PT WITH(NOLOCK) 
				ON EM.EventTypeId = PT.EventTypeId 
				AND EM.ProgramTypeCode = PT.ProgramTypeCode
				AND PT.DeletedDate IS NULL	
			LEFT JOIN 
				[VW_EventInviteesCount] VW 
				ON EM.EventMetaId = VW.EventMetaId
			LEFT JOIN
				OrganizationInfo OI WITH (NOLOCK)
				ON OI.OrganizationId = EM.OwnerOrganizationId
			LEFT JOIN
				OrgSeason OS WITH (NOLOCK)
				ON OS.SeasonId = EM.SeasonId
			LEFT JOIN 
				GMGameStat GS WITH (NOLOCK) 
				ON EM.EventMetaId = GS.GameRosterId*/
				
		   LEFT JOIN [EventCoach] AS [ec] ON [em].[EventMetaId] = [ec].[EventMetaId]
									  AND [ec].[DeletedDate] IS NULL
		   WHERE [em].[OwnerOrganizationId] = @OrganizationId
			    AND ([eml].[LocationId] = @LocationId
				    OR @LocationId IS NULL
				    OR @LocationId = 0)
			    AND (@LocationName IS NULL
				    OR @LocationName = ''
				    OR [em].[Location] LIKE @LocationName+'%')
			    AND ([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier, [em].[StartDate]) <= @EndDate
		   AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZoneIdentifier, [em].[EndDate]) >= @StartDate)
				 AND ([em].[SeasonId] IN
					(
					    SELECT [items]
					    FROM [dbo].[SplitBy](@SeasonIds, ',')
					)
			  OR @SeasonIds IS NULL
			  OR @SeasonIds = '')
			  AND [em].[DeletedDate] IS NULL

--SELECT *
--FROM [#Tmp_EventMetaData]
		   SELECT  distinct TC.IsAdmin, tem.*
		   FROM [#Tmp_Coaches] AS [tc]
		   CROSS APPLY [#Tmp_EventMetaData] AS [tem]
		   WHERE 1 = CASE
					  WHEN ISNULL(@EventCoachOnly, 0) = 1
					  THEN 0
					  ELSE 1
					  END
			    AND (([tc].[IsAdmin] = 1
					AND ISNULL(@CoachIds, '') = '')
				    OR ([tc].[IsAdmin] = 1
					   AND [tc].[CoachId] IN
					  (
						 SELECT [items]
						 FROM [dbo].[SplitBy](@CoachIds, ',')
					  )))
		   UNION ALL
		   SELECT  TC.IsAdmin, tem.*
		   FROM [#Tmp_Coaches] AS [tc]
		   LEFT JOIN [#Tmp_EventMetaData] AS [tem] ON [tc].[OrganizationId] = [tem].[OwnerOrganizationId]
											 AND ([tc].[CoachId] = [tem].[CoachId]
												 OR [tc].[UserId] = CASE
																    WHEN ISNULL(@EventCoachOnly, 0) = 0
																    THEN [tem].[OwnerUserId]
																    END)
		   WHERE([tc].[IsAdmin] = 0
			    AND ISNULL(@CoachIds, '') = '')
			   OR ([tc].[IsAdmin] = 0
				  AND [tc].[CoachId] IN
				 (
					SELECT [items]
					FROM [dbo].[SplitBy](@CoachIds, ',')
				 ))

	    END
