
/* THIS PROCEDURE IS USED TO LIST THE PUBLIC EVENT OF ORGANIZATION
Created by:      Vivek Shrestha
Created Date:    6/30/2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test:

Declare @curDate DATETIME = GETUTCDATE()
EXEC [dbo].[sp.EventPublic.GetList]
@OwnerOrganizationId = 2
,@StartDate = '2020-03-07'
,@EndDate = '2020-03-09'
,@ShowAll  = 1
,@SeasonIds = ''
,@SelectedTeam = 0
,@TimeZoneIdentifier = '345'
,@RootUrl = 'https://api.ppnsports.com'
--,@EventTypeName = 'program'
,@PPNDomain = '6toolu'
--,@IsEvaluation = 1
*/

/*
Updated By:
Change Log Date: 19-Sep-2017
Desc: Search by locationName

*/
ALTER PROCEDURE [dbo].[sp.EventPublic.GetList]
(
	@OwnerOrganizationId INT = 0
	,@PPNDomain VARCHAR(200) = ''
	,@SeasonIds	VARCHAR(100)				-- COMMA SEPERATED VALUE
	,@EventTitle VARCHAR(512) = ''
	,@EventTypeId INT = NULL
	,@EventTypeName VARCHAR(100) = ''
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventStatusId INT= NULL
	,@IsFeeRequired BIT = NULL
	,@IsPersonalEvent BIT = NULL
	,@IsSignUpRequired BIT = NULL	
	,@SelectedTeam INT = NULL
	,@IsPrivate BIT = NULL
	,@ImportanceLevel char(1) = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@IsEvaluation BIT = NULL
	,@ProgramType VARCHAR(50) = ''
	,@RootUrl VARCHAR(60) = 'https://api.ppnsports.com'
	,@IsMyAgenda BIT = 0
	,@SportsId	INT = 0
	,@LocationId INT = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
	
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;


	/*IF NOT EXISTS(SELECT 1 FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WHERE Identifier = @TimeZoneIdentifier)
		BEGIN
			SET @TimeZoneIdentifier = 'Central Standard Time'
		END*/
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);

	DECLARE @TotalRecords INT = 0;
	DECLARE @MaxNumber INT;	
	DECLARE @CurrentDate DATE = GETUTCDATE();
	DECLARE @CoachId INT;

	-- CREATING Temporary Table
	CREATE TABLE #TBL_EventMeta
			(RowNumber1 INT, RowNumber INT, EventMetaId BIGINT,OwnerOrganizationId INT , OwnerUserID INT 
			,EventStatusId INT, EventTypeId INT, IsAlwaysVisible BIT, EventTitle VARCHAR(100), ProductShortName VARCHAR(200), ProductShortDescription VARCHAR(200)
			,StartDate DATETIME, EndDate DATETIME
			,AllDayFlag BIT, RecurrenceRule VARCHAR(2000), RecurrenceID BIGINT, RecurrenceException VARCHAR(MAX)
			,IsActive BIT, AllowAddEdit BIT, ProgramTemplateId INT, ProgramTypeName VARCHAR(100), IsPrivate BIT, ImportanceLevel Char(1)
			,TeamRosterStatus VARCHAR(2), SeasonTeamId INT, SeasonTeamName VARCHAR(100), EventImage VARCHAR(800),SeatsAvailable INT
			, LocationName VARCHAR(300), Location VARCHAR(500), LocationForMap VARCHAR(600), StartDateWithTimeZone DATETIME,EndDateWithTimeZone DATETIME
			, EventTimeZone VARCHAR(100), TimeZoneDisplayName VARCHAR(300),TimeZoneShortName VARCHAR(200) , EventType VARCHAR(60)
			, EventStatusName VARCHAR(50), Color VARCHAR(20), EventMetaGuid UNIQUEIDENTIFIER, FeeAmount NUMERIC(12,2)
			,IsSignUpRequired BIT, EventTypeLookUpName VARCHAR(100), Opponent VARCHAR(100), JoinedCount INT , HasInvitees BIT);

	
	--There has to be either ownerOrganizationId or PPNDomain
	IF ISNULL(@OwnerOrganizationId, 0) = 0
	BEGIN
		SELECT @OwnerOrganizationId = OrganizationId FROM OrganizationInfo WHERE PPNDomain = @PPNDomain AND DeletedDate IS NULL
		IF (ISNULL(@OwnerOrganizationId, 0) = 0)
		BEGIN
			--Return empty table
			SELECT * FROM #TBL_EventMeta
		END
	END
	
	

	-- inserting comma seperated value into temp table 
	SELECT 
	items
	INTO #Tmp_Seasons
	FROM [dbo].[SplitBy](@SeasonIds,',');
	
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
	ELSE IF ISNULL(@EventTypeName,'') = '' AND ISNULL(@EventTypeId,0) <> 0
	BEGIN
		INSERT INTO #Tmp_EventType (EventTypeId)
		VALUES (@EventTypeId);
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
		
	

	INSERT INTO #TBL_EventMeta
	( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, IsAlwaysVisible, EventTitle, ProductShortName, ProductShortDescription, StartDate, EndDate
	,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName, EventImage,SeatsAvailable,LocationName,Location, LocationForMap, StartDateWithTimeZone
	, EndDateWithTimeZone, EventTimeZone,TimeZoneDisplayName, TimeZoneShortName, EventType, EventStatusName, Color, EventMetaGuid, FeeAmount
	,IsSignUpRequired, EventTypeLookUpName, Opponent, JoinedCount, HasInvitees)
	SELECT
		(ROW_NUMBER() OVER(ORDER BY E.[EndDate])) AS RowNumber
		,ISNULL(E.[EventMetaId],0) AS EventMetaId
		,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
		,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
		,ISNULL(E.[EventStatusId],0) AS EventStatusId
		,ISNULL(E.[EventTypeId],0) AS EventTypeId
		,ISNULL(ET.[IsAlwaysVisible],0) AS IsAlwaysVisible
		,ISNULL(E.[EventTitle],'') AS EventTitle
		,ISNULL(E.[ProductShortName],'') AS ProductShortName
		,ISNULL(E.[ProductShortDescription],'') AS ProductShortDescription
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
		,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
		,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
		,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
		, [dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
		--,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
		,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
		,CAST(0 AS BIT) AS AllowAddEdit
		,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
		,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
		,ISNULL(E.IsPrivate, 1) AS IsPrivate
		,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
		,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
		,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
		,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
		,(CASE WHEN ISNULL(E.EventImage,'') <>  '' THEN @RootUrl + E.EventImage WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN  @RootUrl + OI.ProfilePhoto
			ELSE '' END) AS EventImage
		,CASE WHEN (E.MaxMemberAllowed - (SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL))<0 THEN 
			 0 ELSE (E.MaxMemberAllowed - (SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL)) END
			 AS SeatsAvailable
		,VL.LocationName
		,VL.LocationName1 AS Location
		,VL.LocationForMap AS LocationForMap
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
		, E.EventTimeZone As EventTimeZone
		,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
		,(SELECT ShortName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneShortName
		,ET.EventTypeName AS EventType,
		ES.EventStatusName,
		ET.Color AS Color, 
		E.EventMetaGuid AS EventMetaGuid,
		E.FeeAmount AS FeeAmount ,
		E.IsSignUpRequired as IsSignUpRequired,
		ET.LookUpName as EventTypeLookUpName,
		E.Opponent as Opponent,	
		(SELECT COUNT(*) FROM Tryouts TR WHERE  TR.EventMetaId = E.EventMetaId AND TR.InviteStatus = 'J' AND TR.DeletedDate IS NULL) AS JoinedCount,		
		(CASE WHEN VW.InviteesCount > 0 THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS HasInvitees
		
	FROM 
		[dbo].[EventMeta] E  WITH(NOLOCK)
	INNER JOIN 
		#Tmp_EventType T
		ON E.EventTypeId = T.EventTypeId
	INNER JOIN
		EventType ET 
		ON ET.EventTypeId = E.EventTypeId
	INNER JOIN
		EventStatus ES 
		ON ES.EventStatusId = E.EventStatusId
	INNER JOIN 
		[VW_EventInviteesCount] VW 
		ON E.EventMetaId = VW.EventMetaId
	LEFT JOIN
		[dbo].[VWEventLocation] VL 
		ON E.EventMetaId = VL.EventMetaId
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
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON E.OwnerOrganizationId = OI.OrganizationId
	LEFT JOIN
		[dbo].[EventMetaLocation] EL WITH (NOLOCK)
		ON E.EventMetaId = EL.EventMetaId
	WHERE
		E.OwnerOrganizationId = @OwnerOrganizationId
		AND  (E.IsPublicEvent = 1 AND ISNULL(ET.IsAlwaysVisible,0) <> 1)
		AND ((ISNULL(@ProgramType,'') = '') OR (E.ProgramTypeCode = @ProgramType))
		AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
			--	AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
				AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate))  )
		AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
		AND( E.EventTitle LIKE '%'+ ISNULL(@EventTitle,'') +'%' OR VL.LocationName LIKE '%'+ ISNULL(@EventTitle,'') +'%')
		AND (ISNULL(@SelectedTeam,0) = 0 OR E.SeasonTeamId = @SelectedTeam)
		AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
		AND (ISNULL(PT.IsEvaluationRequired,0) = (CASE WHEN @IsEvaluation IS NULL THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END))
		AND (ISNULL(@LocationId, 0) = 0 OR (ISNULL(@LocationId, 0) > 0 AND EL.LocationId = @LocationId))
		AND (E.DeletedDate IS NULL)
		AND (ES.EventStatusName <> 'Cancelled')


		

	-- Code Block Start - Fetching Services and Products event types without considering their start/end dates i.e they are always fetched
	INSERT INTO #TBL_EventMeta
	( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, IsAlwaysVisible, EventTitle, ProductShortName, ProductShortDescription, StartDate, EndDate
	,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel, TeamRosterStatus , SeasonTeamId , SeasonTeamName, EventImage,SeatsAvailable,LocationName,Location, LocationForMap, StartDateWithTimeZone
	, EndDateWithTimeZone, EventTimeZone,TimeZoneDisplayName, TimeZoneShortName, EventType, EventStatusName, Color, EventMetaGuid, FeeAmount
	,IsSignUpRequired, EventTypeLookUpName, Opponent, JoinedCount, HasInvitees)
	SELECT
		(ROW_NUMBER() OVER(ORDER BY E.[EndDate])) AS RowNumber
		,ISNULL(E.[EventMetaId],0) AS EventMetaId
		,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
		,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
		,ISNULL(E.[EventStatusId],0) AS EventStatusId
		,ISNULL(E.[EventTypeId],0) AS EventTypeId
		,ISNULL(ET.[IsAlwaysVisible],0) AS IsAlwaysVisible
		,ISNULL(E.[EventTitle],'') AS EventTitle
		,ISNULL(E.[ProductShortName],'') AS ProductShortName
		,ISNULL(E.[ProductShortDescription],'') AS ProductShortDescription
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
		,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
		,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
		,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
		, [dbo].[Fn.AllException.GetUTCToLocal] (@TimeZoneIdentifier, E.[RecurrenceException]) AS RecurrenceException
		--,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
		,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
		,CAST(0 AS BIT) AS AllowAddEdit
		,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
		,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
		,ISNULL(E.IsPrivate, 1) AS IsPrivate
		,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
		,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
		,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
		,ISNULL(OST.SeasonTeamName,'') AS SeasonTeamName
		,(CASE WHEN ISNULL(E.EventImage,'') <>  '' THEN @RootUrl + E.EventImage WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN  @RootUrl + OI.ProfilePhoto
			ELSE '' END) AS EventImage
		,CASE WHEN (E.MaxMemberAllowed - (SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL))<0 THEN 
			 0 ELSE (E.MaxMemberAllowed - (SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL)) END
			 AS SeatsAvailable
		,VL.LocationName
		,VL.LocationName1 AS Location
		,VL.LocationForMap AS LocationForMap
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
		, E.EventTimeZone As EventTimeZone
		,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
		,(SELECT ShortName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneShortName
		,ET.EventTypeName AS EventType,
		ES.EventStatusName,
		ET.Color AS Color, 
		E.EventMetaGuid AS EventMetaGuid,
		E.FeeAmount AS FeeAmount ,
		E.IsSignUpRequired as IsSignUpRequired,
		ET.LookUpName as EventTypeLookUpName,
		E.Opponent as Opponent,	
		(SELECT COUNT(*) FROM Tryouts TR WHERE  TR.EventMetaId = E.EventMetaId AND TR.InviteStatus = 'J' AND TR.DeletedDate IS NULL) AS JoinedCount,		
		(CASE WHEN VW.InviteesCount > 0 THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS HasInvitees
		
	FROM 
		[dbo].[EventMeta] E  WITH(NOLOCK)
	INNER JOIN 
		#Tmp_EventType T
		ON E.EventTypeId = T.EventTypeId
	INNER JOIN
		EventType ET 
		ON ET.EventTypeId = E.EventTypeId
	INNER JOIN
		EventStatus ES 
		ON ES.EventStatusId = E.EventStatusId
	INNER JOIN 
		[VW_EventInviteesCount] VW 
		ON E.EventMetaId = VW.EventMetaId
	LEFT JOIN
		[dbo].[VWEventLocation] VL 
		ON E.EventMetaId = VL.EventMetaId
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
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON E.OwnerOrganizationId = OI.OrganizationId
	LEFT JOIN
		[dbo].[EventMetaLocation] EL WITH (NOLOCK)
		ON E.EventMetaId = EL.EventMetaId
	WHERE
		E.OwnerOrganizationId = @OwnerOrganizationId
		AND  (E.IsPublicEvent = 1 AND ET.IsAlwaysVisible = 1)
		AND ((ISNULL(@ProgramType,'') = '') OR (E.ProgramTypeCode = @ProgramType))
		AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
		AND( E.EventTitle LIKE '%'+ ISNULL(@EventTitle,'') +'%' OR VL.LocationName LIKE '%'+ ISNULL(@EventTitle,'') +'%')
		AND (ISNULL(@SelectedTeam,0) = 0 OR E.SeasonTeamId = @SelectedTeam)
		AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
		AND (ISNULL(PT.IsEvaluationRequired,0) = (CASE WHEN @IsEvaluation IS NULL THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END))
		AND (ISNULL(@LocationId, 0) = 0 OR (ISNULL(@LocationId, 0) > 0 AND EL.LocationId = @LocationId))
		AND (E.DeletedDate IS NULL)
		AND (ES.EventStatusName <> 'Cancelled')
	-- Code Block End -  Fetching Services and Products event types without considering their start/end dates i.e they are always fetched



	SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
		
					
	
	--Select 
	-- SELECTING DATA FROM TEMP TABLE 
	SELECT 
		T.*
	FROM #TBL_EventMeta T	
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	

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
		 
END