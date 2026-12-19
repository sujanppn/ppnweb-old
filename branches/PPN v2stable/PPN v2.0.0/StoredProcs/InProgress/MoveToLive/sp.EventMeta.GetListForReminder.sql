
/*  THIS IS USED TO GET THE REMINDER for Event

Created by:     Deepshikha Khadgi
Created Date:    26th May, 2016
Desc:            To Get Data From [dbo].[sp.EventMeta.GetListForReminder]
Test: 
EXEC [dbo].[sp.EventMeta.GetListForReminder]
select * from [EventReminderLog]

Updated By: Vivek Shrestha
Change Log Date: 18th Jul, 2016
Desc: Actual SQL procedure written.
*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetListForReminder]
AS
	    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
		   SET NOCOUNT ON;
		   DECLARE @DefaultNotificationTimeInMinute      INT=20,
				 @UtcDate                         DATETIME=GETUTCDATE();
		   WITH cteEvents
			   AS (
			   SELECT [EM].[EventMetaId],
					[EventTypeId],
					[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([EM].[EventTimeZone], [EM].[StartDate]) AS [StartDate],
					[Tz].[ShortName] AS                                                                                                 [TimeZoneShortName],
					ISNULL([dbo].[fn.EventLocation.Get]([EM].[EventMetaId]), '') AS                                                     [LocationName],
					[LocalDate]=[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([EM].[EventTimeZone], @UtcDate),
					[ReminderTime],
					@UtcDate AS                                                                                                         [ReminderDate],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, (-1 * CAST([ReminderTime] AS INT)) - 2, [StartDate])) AS                   [Regular1],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, -1 * CAST([ReminderTime] AS INT), [StartDate])) AS                         [Regular2],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, (-1 * CAST(@DefaultNotificationTimeInMinute AS INT)) - 2, [StartDate])) AS [Default1],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, -1 * CAST(@DefaultNotificationTimeInMinute AS INT), [StartDate])) AS       [Default2],
					[IsTeamEvent],
					[OwnerUserId],
					[OwnerOrganizationId],
					[EventTitle]
					,EM.EventStatusId AS EventStatusId
					,(Select EventStatusName FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE EventStatusId = EM.EventStatusId AND DeletedDate IS NULL) AS EventStatusName
			   FROM [EventMeta] AS [EM]
			   LEFT JOIN [EventReminderLog] AS [ER] ON [ER].[EventMetaId] = [EM].[EventMetaId]
											   AND [ER].[Status] = 'C'
			   LEFT JOIN [TSqlToolbox].[DateTimeUtil].[Timezone] AS [Tz] ON [Tz].[Identifier] = [EM].[EventTimeZone]
			   WHERE ISNUMERIC([ReminderTime]) = 1
				    AND [StartDate] >= @UtcDate
				    AND ((DATEDIFF(MINUTE, DATEADD(MINUTE, (-1 * CAST([ReminderTime] AS INT)) - 2, [StartDate]), @UtcDate) > 0
						AND DATEDIFF(MINUTE, DATEADD(MINUTE, -1 * CAST([ReminderTime] AS INT), [StartDate]), @UtcDate) < [ReminderTime]))
					AND ER.ReminderlogId IS NULL
			   UNION ALL
			   SELECT [EM].[EventMetaId],
					[EventTypeId],
					[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([EM].[EventTimeZone], [EM].[StartDate]) AS [StartDate],
					[Tz].[ShortName] AS                                                                                                 [TimeZoneShortName],
					ISNULL([dbo].[fn.EventLocation.Get]([EM].[EventMetaId]), '') AS                                                     [LocationName],
					[LocalDate]=[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([EM].[EventTimeZone], @UtcDate),
					[ReminderTime],
					@UtcDate AS                                                                                                         [ReminderDate],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, (-1 * CAST([ReminderTime] AS INT)) - 2, [StartDate])) AS                   [Regular1],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, -1 * CAST([ReminderTime] AS INT), [StartDate])) AS                         [Regular2],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, (-1 * CAST(@DefaultNotificationTimeInMinute AS INT)) - 2, [StartDate])) AS [Default1],
--DATEDIFF(MINUTE, @UtcDate, DATEADD(MINUTE, -1 * CAST(@DefaultNotificationTimeInMinute AS INT), [StartDate])) AS       [Default2],
					[IsTeamEvent],
					[OwnerUserId],
					[OwnerOrganizationId],
					[EventTitle]
					,EM.EventStatusId AS EventStatusId
					,(Select EventStatusName FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE EventStatusId = EM.EventStatusId AND DeletedDate IS NULL) AS EventStatusName
			   FROM [EventMeta] AS [EM]
			   LEFT JOIN [EventReminderLog] AS [ER] ON [ER].[EventMetaId] = [EM].[EventMetaId]
											   AND [ER].[Status] = 'C'
			   LEFT JOIN [TSqlToolbox].[DateTimeUtil].[Timezone] AS [Tz] ON [Tz].[Identifier] = [EM].[EventTimeZone]
			   WHERE ISNUMERIC([ReminderTime]) = 1
				    AND [StartDate] >= @UtcDate
				    AND ((DATEDIFF(MINUTE, DATEADD(MINUTE, (-1 * CAST(@DefaultNotificationTimeInMinute AS INT)) - 2, [StartDate]), @UtcDate) > 0
						AND DATEDIFF(MINUTE, DATEADD(MINUTE, -1 * CAST(@DefaultNotificationTimeInMinute AS INT), [StartDate]), @UtcDate) <
						@DefaultNotificationTimeInMinute))
					AND ER.ReminderlogId IS NULL)
					
			   SELECT DISTINCT [EventMetaId],
					[EventTypeId],
					[StartDate],
					CASE
					    WHEN CAST([StartDate] AS DATE) = CAST([LocalDate] AS DATE)
					    THEN Concat('Today, ', CAST(FORMAT([StartDate], 'h:mm tt') AS VARCHAR(10)), ' ', [TimeZoneShortName], ' ', IIF([LocationName] = '', '', '@ '+
					    [LocationName]))
					    WHEN DATEDIFF(Day, [LocalDate], [StartDate]) = 1
					    THEN Concat('Tomorrow, ', CAST(FORMAT([StartDate], 'h:mm tt') AS VARCHAR(10)), ' ', [TimeZoneShortName], ' ', IIF([LocationName] = '', '', '@ '+
					    [LocationName]))
					    ELSE Concat(FORMAT([StartDate], 'MM/dd/yyyy, h:mm tt'), ' ', [TimeZoneShortName], ' ', IIF([LocationName] = '', '', '@ '+[LocationName]))
					    END AS [StartDateWithTimeZone],
					[ReminderDate],
					[ReminderTime],
					[IsTeamEvent],
					[OwnerUserId],
					[OwnerOrganizationId],
					[EventTitle]
					,EventStatusId
					,EventStatusName
			   FROM [cteEvents]
	    END;