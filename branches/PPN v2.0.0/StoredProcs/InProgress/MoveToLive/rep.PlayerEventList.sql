
/* This procedure is used to get list of events/reports of particular player between any two events - events containing evaluation data / measurements only of that player
Created by:      Amrit
Created Date:    24-September-2019
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

EXEC [dbo].[rep.PlayerEventList]
	@OrganizationId = 2
	,@UserId	=	1185
	,@FromDate	= '2019-1-1'
	,@ToDate	= '2019-9-25'
	,@TimeZoneIdentifier = 345
	,@SeasonId		= 0
	,@EventTypeLookUpName = 'program'
	,@ProgramType		= ''
	,@SearchText		 = ''
	,@IsSurvey = 0
	,@RequestingUserId  = 1517
	,@PageSize=10
	
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[rep.PlayerEventList]
(
	@OrganizationId 		INT
	,@UserId				INT
	,@FromDate				DATETIME
	,@ToDate				DATETIME
	,@TimeZoneIdentifier 	NVARCHAR(100) = 'Central Standard Time'
	,@SeasonId				INT	= 0
	,@EventTypeLookUpName	VARCHAR(100) = ''
	,@ProgramType			VARCHAR(100)= ''
	,@SearchText			VARCHAR(512) = ''
	,@IsSurvey				BIT = 0
	,@RequestingUserId 		INT = 0
	,@Field				VARCHAR(50) = NULL
	,@Dir		VARCHAR(6) = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 50
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT;
	
	--IF Timezone is null then get Organization default time Zone
	IF ISNULL(@TimeZoneIdentifier,'') = ''
	BEGIN
		SELECT  @TimeZoneIdentifier = Timezone 
		FROM
			[dbo].[OrganizationInfo] WITH (NOLOCK)
		WHERE 
			OrganizationId = @OrganizationId;
	END;

	CREATE TABLE #Tmp_ProgramType (ProgramType VARCHAR(30));
	IF @ProgramType IS NOT NULL
	BEGIN
	INSERT INTO #Tmp_ProgramType (ProgramType)
	SELECT CONVERT(VARCHAR(30), Items) From dbo.SplitBy(@ProgramType,',')
	END;
	
	-- Convert Time zone identifier if offset time is sent
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	-- convert date into UTC time zone
	SET @FromDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@FromDate )
	SET @ToDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@ToDate )
	
	-- GET Data according to filter Condition
	SELECT E.EventMetaId, dbo.[Fn.EventLocation.Get] (E.EventMetaId) AS Location
		, (E.EventTitle + ' (' + Convert(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate),101)+')-' + ET.EventTypeName) AS EventName
		/*,E.EventTitle AS EventName*/
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate ) AS EventDate, E.SurveyId, S.SurveyName
		, PT.PBTemplateId AS PBTemplateId
		, PT.PBTemplateName AS	PBTemplateName
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate ) AS StartDate
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.EndDate ) AS EndDate
		,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
		,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
		,E.RecurrenceId	AS RecurrenceId
		,E.ProgramTypeCode	AS ProgramTypeCode
		,OS.SeasonName AS SeasonName
	INTO #Tmp_Event
	FROM
		UserInfo UI
	INNER JOIN
		Tryouts T 
		ON UI.UserId = T.UserId
	INNER JOIN 
		[dbo].[EventMeta] E WITH (NOLOCK)
		ON E.EventMetaId = T.EventMetaId
	INNER JOIN
		[dbo].[EventType] ET WITH (NOLOCK)
		ON E.EventTypeId = ET.EventTypeId
	INNER JOIN
		(SELECT DISTINCT TryoutId FROM PlayerActivityMeasurement WITH (NOLOCK)
			WHERE DeletedDate IS NULL) PAA 
		ON PAA.TryoutId = T.TryoutId
	LEFT JOIN
		[dbo].[Survey] S WITH (NOLOCK)
		ON E.SurveyId = S.SurveyId
	LEFT JOIN
		[dbo].[PBTemplate] PT WITH (NOLOCK)
		ON E.ProgramTemplateId = PT.PBTemplateId
		AND PT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
		ON E.SeasonTeamId = OST.SeasonTeamId
		AND OST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrgSeason] OS WITH (NOLOCK)
		ON OS.SeasonId = E.SeasonId
	WHERE
		UI.UserId = @UserId AND
		E.OwnerOrganizationId = @OrganizationId 
		AND E.StartDate BETWEEN @FromDate AND @ToDate
		AND ISNULL(E.SurveyId,0) = (CASE WHEN ISNULL(@IsSurvey,0) = 0 THEN  ISNULL(E.SurveyId,0) ELSE E.SurveyId END)
		AND ISNULL(E.SeasonId,0) = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN ISNULL(E.SeasonId,0) ELSE @SeasonId END)		
		AND ISNULL(ET.LookupName,'') = (CASE WHEN ISNULL(@EventTypeLookUpName,'') = '' THEN ISNULL(ET.LookupName,'') ELSE @EventTypeLookUpName END)
		AND ((ISNULL(@ProgramType,'') = '') OR (E.ProgramTypeCode IN (SELECT ProgramType FROM #Tmp_ProgramType)))
			--AND ((ISNULL(@ProgramType,'') = '') OR (E.ProgramTypeCode = @ProgramType))
		AND ISNULL(E.ProgramTemplateId,0) = (CASE WHEN (@EventTypeLookUpName) = 'program'   THEN E.ProgramTemplateId 
											ELSE ISNULL(E.ProgramTemplateId,0) END)
		AND ISNULL(E.EventStatusId,0) <> (ISNULL((SELECT EventStatusId FROM [dbo].[EventStatus] WHERE LookupName ='cancelled'),0))
		AND E.EventTitle LIKE '%'+ ISNULL(@SearchText,'') +'%'
		--AND E.EventTitle LIKE '%-%'
		AND E.DeletedDate IS NULL
		AND ET.DeletedDate IS NULL
		
		-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #Tmp_Event1 FROM #Tmp_Event WHERE 1 = 0;
	
	ALTER TABLE #Tmp_Event1 ADD RowNumber INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Event1
									SELECT * FROM #Tmp_Event ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'EventMetaId' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	
	
	SELECT * FROM #Tmp_Event1
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Event1;

	IF @ShowAll = 0
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;
		
	DROP TABLE #Tmp_Event1;	
	DROP TABLE #Tmp_Event;
		
END;