
/*
EXEC  [dbo].[sp.UserSignedupEvents.get]
	@UserId = 318
	,@IsSignuped = 1
	,@IsAcceptEvent  = 1
	,@StartDate		 = '7-1-2015'
	,@EndDate		 = '10-3-2016'
	,@TimeZoneIdentifier  = 'Central Standard Time'
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 1
	,@ShowAll  = 1	
*/

--,@EventAcceptType	CHAR(1)  -- 'S' SIGNEDUP, 'A' ACCEPTED AND NULL FOR BOTH TYPE
ALTER PROCEDURE [dbo].[sp.UserSignedupEvents.get]
(
	@UserId		INT
	,@IsSignuped	BIT	= 1
	,@IsAcceptEvent BIT = 1
	,@StartDate		DATETIME = NULL
	,@EndDate		DATETIME = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@OwnerOrganizationId INT = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1	
)
AS

BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);

	DECLARE @TotalRecords INT = 0;
	
	-- converting local Time Zone to the UTC
	SET @StartDate =  [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@StartDate );
	SET @EndDate =  [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@EndDate );

	--CREATING Temporary Table
	--CREATE TABLE #Tmp_Event(RowNumber INT IDENTITY, EventMetaId BIGINT, EventTitle VARCHAR(500), Description VARCHAR(MAX)
	--, EventType VARCHAR(500),AllDayFlag BIT, StartDate VARCHAR(12), EndDate VARCHAR(12),StartTime VARCHAR(12)
	--, EndTime VARCHAR(12), RepeatFrequency VARCHAR(5000)
	--,Location VARCHAR(600), ReminderTime VARCHAR(50),IsActive BIT, AllowAddEdit BIT, EventMetaGUID VARCHAR(50));
	
	

	-- Temp table to store eventMeta only
	CREATE TABLE #Tmp_EventSignedup ( EventMetaId BIGINT);

	-- if both signup and accept event is required
	IF @IsSignuped = 1 AND @IsAcceptEvent = 1
	BEGIN
		INSERT INTO #Tmp_EventSignedup (EventMetaId)
		SELECT ISNULL(IA.EventMetaId, EI.EventMetaId)
		FROM 
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		LEFT JOIN
			[dbo].[EventInvitees] EI WITH (NOLOCK)
			ON IA.EventInviteesId = EI.EventInviteesId
		WHERE
			IA.UserId = @UserId
			AND (IA.IsSignUped = @IsSignuped
				OR IA.AcceptEvent = @IsAcceptEvent)
			AND IA.DeletedDate IS NULL
			AND EI.DeletedDate IS NULL
	END;
	ELSE	
	BEGIN
		/*INSERT INTO #Tmp_EventSignedup (EventMetaId)
		SELECT EVENTMetaId 
		FROM 
			[dbo].[InviteesAttendance]  WITH (NOLOCK)
		WHERE 
			UserId = @UserId
			AND IsSignUped = 1
			AND DeletedDate IS NULL
			AND EventMetaId IS NOT NULL;*/
			
		INSERT INTO #Tmp_EventSignedup (EventMetaId)
		SELECT ISNULL(IA.EventMetaId, EI.EventMetaId)
		FROM 
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		LEFT JOIN
			[dbo].[EventInvitees] EI WITH (NOLOCK)
			ON IA.EventInviteesId = EI.EventInviteesId
		WHERE
			IA.UserId = @UserId
			AND IA.IsSignUped = @IsSignuped
			AND IA.AcceptEvent = @IsAcceptEvent
			AND IA.DeletedDate IS NULL
			AND EI.DeletedDate IS NULL		
	END;
	
	-- CREATING Temporary Table
	CREATE TABLE #TBL_EventMeta
			(RowNumber INT, EventMetaId BIGINT, OwnerOrganizationId INT , OwnerUserID INT 
			,EventStatusId INT, EventTypeId INT, EventTitle VARCHAR(100), StartDate DATETIME, EndDate DATETIME
			,Location VARCHAR(600), AllDayFlag BIT, RecurrenceRule VARCHAR(2000), RecurrenceID BIGINT, RecurrenceException VARCHAR(MAX)
			,IsActive BIT, AllowAddEdit BIT, ProgramTemplateId INT, ProgramTypeName VARCHAR(100), IsPrivate BIT, ImportanceLevel Char(1)
			,TeamRosterStatus VARCHAR(2), SeasonTeamId INT, SeasonTeamName VARCHAR(100));

	-- select all detail of event and filter by start and end date
	--INSERT INTO #TBL_EventMeta
	--(RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
	--,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName)
	
	Select * from 
	(SELECT 
		(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
		,ISNULL(E.[EventMetaId],0) AS EventMetaId
		,E.EventMetaGuid AS EventMetaGuid
		,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
		,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
		,ISNULL(E.[EventStatusId],0) AS EventStatusId
		,ISNULL(E.[EventTypeId],0) AS EventTypeId
		,ISNULL(ET.[EventTypeName],0) AS EventType
		,ET.Color AS Color
		,ISNULL(E.[EventTitle],'') AS EventTitle
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
		,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
		,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
		,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
		,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
		,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
		,ISNULL(E.[IsActive],1) AS IsActive
		,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
		,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
		,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
		,E.IsPrivate AS IsPrivate
		,E.ImportanceLevel AS ImportanceLevel
		,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
		,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
		,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
		,Count(TR.UserId) as JoinedCount
	FROM
		#Tmp_EventSignedup T
	INNER JOIN
		[dbo].[EventMeta] E WITH (NOLOCK)
		ON T.EventMetaId = E.EventMetaId
	LEFT JOIN
		[dbo].[EventType] ET WITH (NOLOCK)
		ON E.EventTypeId = ET.EventTypeId
	LEFT JOIN
		[dbo].[ProgramType] PT WITH(NOLOCK) 
		ON E.EventTypeId = PT.EventTypeId 
		AND E.ProgramTypeCode = PT.ProgramTypeCode
		AND PT.DeletedDate IS NULL
	LEFT JOIN
		Tryouts TR WITH(NOLOCK) ON TR.EventMetaId = E.EventMetaId
		AND TR.DeletedDate IS NULL
		AND TR.InviteStatus = 'J'
	LEFT JOIN
		[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
		ON E.SeasonTeamId = OST.SeasonTeamId
		AND OST.DeletedDate IS NULL
	WHERE
		(((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
				AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
			OR ISNULL(E.RecurrenceRule,'') <> '' )
		AND (ISNULL(E.SeasonId,0) = 0 OR E.SeasonId IN (SELECT SeasonId FROM VWCurrentSeason)) /*TO CHECK ACTIVE/CURRENT ALL SEASON */
		GROUP BY 
		E.EventMetaId, E.OwnerOrganizationId, E.OwnerUserID, E.EventStatusId, E.EventTypeId, ET.EventTypeName, E.EventTitle, E.StartDate, E.EndDate, ([dbo].[Fn.EventLocation.Get](E.EventMetaId))
		,E.AllDayFlag, E.RecurrenceRule, E.RecurrenceID, E.RecurrenceException, E.IsActive, E.ProgramTemplateId, ProgramTypeName, ET.COlor
		,E.EventMetaGuid, E.SeasonTeamId, E.IsPrivate, E.ImportanceLevel, OST.RosterStatus, OST.SeasonTeamName
		) Tbl
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	--GROUP BY 
	--	Tbl.RowNumber, Tbl.EventMetaId,Tbl.OwnerOrganizationId, Tbl.OwnerUserID, Tbl.EventStatusId, Tbl.EventTypeId, Tbl.EventTitle, Tbl.StartDate, Tbl.EndDate, Tbl.Location
	--	,Tbl.AllDayFlag, Tbl.RecurrenceRule, Tbl.RecurrenceID, Tbl.RecurrenceException, Tbl.IsActive, Tbl.AllowAddEdit, Tbl.ProgramTemplateId, ProgramTypeName, Tbl.Color, Tbl.EventMetaGuid
	--	,Tbl.SeasonTeamId, Tbl.IsPrivate, Tbl.ImportanceLevel, Tbl.TeamRosterStatus, Tbl.SeasonTeamName
	--select * from #Tmp_EventSignedup order by 1

	--select * from  #Tmp_Event
	
	
	--SELECT * FROM #TBL_EventMeta
	
	 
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

	DROP TABLE #TBL_EventMeta;

	drop table #Tmp_EventSignedup
END;