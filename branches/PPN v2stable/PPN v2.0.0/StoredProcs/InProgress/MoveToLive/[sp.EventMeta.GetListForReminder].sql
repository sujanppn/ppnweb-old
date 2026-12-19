/*  THIS IS USED TO GET THE REMINDER for Event

Created by:     Deepshikha Khadgi
Created Date:    26th May, 2016
Desc:            To Get Data From [dbo].[sp.EventMeta.GetListForReminder]
Test: 
EXEC [dbo].[sp.EventMeta.GetListForReminder]

*/

/*
Updated By: Vivek Shrestha
Change Log Date: 18th Jul, 2016
Desc: Actual SQL procedure written.
*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetListForReminder]

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

--uncomment
	--Select 
	--	EventMetaId,
	--	EventTypeId,
	--	StartDate,
	--	ReminderTime,
	--	GETUTCDATE() as ReminderDate,
	--	IsTeamEvent,
	--	OwnerUserId,
	--	OwnerOrganizationId,
	--	EventTitle
	--From EventMeta	
	--Where 
	--	Convert(date, GETUTCDATE()) = CONVERT(date,StartDate) 
	--	And	Convert(varchar,DATEDIFF(MINUTE, GetUTCDate(),StartDate)) = ReminderTime	
	--	And DeletedDate is null

--testing	
	--Select 
	--	EventMetaId,
	--	EventTypeId,
	--	StartDate,
	--	ReminderTime,
	--	GETUTCDATE() as ReminderDate,
	--	IsTeamEvent,
	--	OwnerUserId,
	--	OwnerOrganizationId,
	--	EventTitle
	--From EventMeta	
	--Where 
	--	EventMetaId = 3161

	Select 
		EM.EventMetaId,
		EventTypeId,
		[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate] ) AS StartDate,
		ReminderTime,
		GETUTCDATE() as ReminderDate,
		IsTeamEvent,
		OwnerUserId,
		OwnerOrganizationId,
		EventTitle
	From EventMeta EM 
	LEFT JOIN 
	EventReminderLog ER ON ER.EventMetaId = EM.EventMetaId
	Where ISNUMERIC(ReminderTime) = 1
	AND DATEDIFF(MINUTE, GETUTCDATE(), DATEADD(MINUTE, -1* CAST(ReminderTime AS INT), StartDate)) > 0 
	AND  DATEDIFF(MINUTE, GETUTCDATE(), DATEADD(MINUTE, -1* CAST(ReminderTime AS INT), StartDate)) < 2
	AND DeletedDate IS NULL
	AND ER.ReminderLogId IS NULL
END;
