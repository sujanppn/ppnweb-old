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

Updated By: Manoj Kumar Shrestha
Change Log Date: 06-Jun-2019
Desc: All day Flag returned and date format changed for all day Event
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
					,AllDayFlag
			   FROM [EventMeta] AS [EM]
			   LEFT JOIN [EventReminderLog] AS [ER] ON [ER].[EventMetaId] = [EM].[EventMetaId]
											   AND [ER].[Status] = 'C'
			   LEFT JOIN [TSqlToolbox].[DateTimeUtil].[Timezone] AS [Tz] ON [Tz].[Identifier] = [EM].[EventTimeZone]
			   WHERE ISNUMERIC([ReminderTime]) = 1
				    AND [StartDate] >= @UtcDate
				    AND ((DATEDIFF(MINUTE, DATEADD(MINUTE, (-1 * CAST([ReminderTime] AS INT)) - 2, [StartDate]), @UtcDate) > 0
						AND DATEDIFF(MINUTE, DATEADD(MINUTE, -1 * CAST([ReminderTime] AS INT), [StartDate]), @UtcDate) < [ReminderTime]))
					AND ER.ReminderlogId IS NULL
					AND EM.DeletedDate IS NULL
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
					,AllDayFlag
			   FROM [EventMeta] AS [EM]
			   LEFT JOIN [EventReminderLog] AS [ER] ON [ER].[EventMetaId] = [EM].[EventMetaId]
											   AND [ER].[Status] = 'C'
			   LEFT JOIN [TSqlToolbox].[DateTimeUtil].[Timezone] AS [Tz] ON [Tz].[Identifier] = [EM].[EventTimeZone]
			   WHERE ISNUMERIC([ReminderTime]) = 1
				    AND [StartDate] >= @UtcDate
				    AND ((DATEDIFF(MINUTE, DATEADD(MINUTE, (-1 * CAST(@DefaultNotificationTimeInMinute AS INT)) - 2, [StartDate]), @UtcDate) > 0
						AND DATEDIFF(MINUTE, DATEADD(MINUTE, -1 * CAST(@DefaultNotificationTimeInMinute AS INT), [StartDate]), @UtcDate) <
						@DefaultNotificationTimeInMinute))
					AND ER.ReminderlogId IS NULL
					AND EM.DeletedDate IS NULL)
					
			   SELECT DISTINCT [EventMetaId],
					[EventTypeId],
					[StartDate],
					CASE
					    WHEN CAST([StartDate] AS DATE) = CAST([LocalDate] AS DATE)
					    THEN (CASE WHEN AllDayFlag = 1 THEN 
							Concat('Today, ', FORMAT([StartDate], 'MM/dd/yyyy'),  ' ', IIF([LocationName] = '', '', '@ '+
					    [LocationName]))
							ELSE
							Concat('Today, ', FORMAT([StartDate], 'h:mm tt') , ' ', [TimeZoneShortName], ' ', IIF([LocationName] = '', '', '@ '+
					    [LocationName])) END )
					    WHEN DATEDIFF(Day, [LocalDate], [StartDate]) = 1
					    THEN (CASE WHEN AllDayFlag = 1 THEN
							Concat('Tomorrow, ',FORMAT([StartDate], 'MM/dd/yyyy') , ' ', IIF([LocationName] = '', '', '@ '+
					    [LocationName]))
							ELSE
							Concat('Tomorrow, ',FORMAT([StartDate], 'h:mm tt') , ' ', [TimeZoneShortName], ' ', IIF([LocationName] = '', '', '@ '+
					    [LocationName])) END)
					    ELSE (CASE WHEN AllDayFlag = 1 THEN
							Concat(FORMAT([StartDate], 'MM/dd/yyyy'), ' ', IIF([LocationName] = '', '', '@ '
								+[LocationName]))
							ELSE
							Concat(FORMAT([StartDate], 'MM/dd/yyyy, h:mm tt'), ' ', [TimeZoneShortName], ' ', IIF([LocationName] = '', '', '@ '
								+[LocationName])) END)
					    END AS [StartDateWithTimeZone],
					[ReminderDate],
					[ReminderTime],
					[IsTeamEvent],
					[OwnerUserId],
					[OwnerOrganizationId],
					[EventTitle]
					,EventStatusId
					,EventStatusName
					,AllDayFlag
			   FROM [cteEvents]
	    END;