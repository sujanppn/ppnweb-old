/* THIS PROCEDURE IS USED TO GET List of Survey Events
Created by:      Manoj Kumar Shrestha
Created Date:    22-Mar-2017
Desc:            To Get Data From [dbo].[UserSurvey] 
Test: 

EXEC [dbo].[rep.SurveyReport_v2]
	@OrganizationId = 2
	,@FromDate	= '2016-12-24 12:07:53.010'
	,@ToDate	= '2017-07-01 12:07:53.010'
	,@TimeZoneIdentifier = 'Central Standard Time'
	,@SeasonId		= 0
	,@SearchText		 = ''
	,@RequestingUserId  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[rep.SurveyReport_v2]
(
	@OrganizationId 		INT
	,@FromDate				DATETIME
	,@ToDate				DATETIME
	,@TimeZoneIdentifier 	NVARCHAR(100) = 'Central Standard Time'
	,@ParentEventId			BIGINT = 0
	,@SeasonId				INT	= 0
	,@SearchText			VARCHAR(512) = ''
	,@RequestingUserId 		INT = 0
	,@Field				VARCHAR(50) = NULL
	,@Dir		VARCHAR(6) = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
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
	
	-- Convert Time zone identifier if offset time is sent
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	-- convert date into UTC time zone
	SET @FromDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@FromDate )
	SET @ToDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@ToDate )
	
	-- GET Data according to filter Condition
	SELECT ROW_NUMBER() OVER (PARTITION BY ISNULL(E.ParentEventId,E.EventMetaId) ORDER BY E.StartDate) AS RowNumber1	
		,E.EventMetaId, dbo.[Fn.EventLocation.Get] (E.EventMetaId) AS Location
		, (E.EventTitle + ' (' + Convert(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate),101)+')-' + ET.EventTypeName) AS EventName
		/*,E.EventTitle AS EventName*/
		,ISNULL(E.ParentEventId,E.EventMetaId) AS ParentEventId
		,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS EventTimeZoneDisplayName
		,(SELECT ShortName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS EventTimeZoneShortName
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.StartDate ) AS EventDate, E.SurveyId, S.SurveyName
		--, PT.PBTemplateId AS PBTemplateId
		--, PT.PBTemplateName AS	PBTemplateName
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate ) AS StartDate
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.EndDate ) AS EndDate
		,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
		,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
		,E.RecurrenceId	AS RecurrenceId
		, ISNULL((UI.FullName),'') AS CreatedByName
		,CAST((SELECT ROUND((Count(DISTINCT US.UserId) * 100.0/
			(CASE WHEN (SELECT COUNT(*) FROM InviteesAttendance IA 
				INNER JOIN
					UserInfo UI
					ON UI.UserId = IA.UserId
				INNER JOIN
					EditionCategory EC
					ON EC.EditionCategoryid = UI.EditionCategoryId
				WHERE
					IA.EventMetaId = E.EventMetaId
					AND EC.ShortName = 'PL'
					AND IA.DeletedDate IS NULL
				) = 0 THEN 1 ELSE
				(SELECT COUNT(*) FROM InviteesAttendance IA 
				INNER JOIN
					UserInfo UI
					ON UI.UserId = IA.UserId
				INNER JOIN
					EditionCategory EC
					ON EC.EditionCategoryid = UI.EditionCategoryId
				WHERE
					IA.EventMetaId = E.EventMetaId
					AND EC.ShortName = 'PL'
					AND IA.DeletedDate IS NULL
				) END)), 2) 
			FROM 
				EventMeta EM
			INNER JOIN
				UserSurvey US
				ON EM.SurveyId = US.SurveyId
				AND EM.EventMetaId = US.EventMetaId
			INNER JOIN
				UserSurveyAns UA
				ON UA.UserSurveyId = US.UserSurveyId
				AND UA.DeletedDate IS NULL
			WHERE EM.EventMetaId = E.EventMetaId
			--AND US.UserSurveyId IN (SELECT DISTINCT UA.UserSurveyId FROM UserSurveyAns UA where UA.UserSurveyId = US.UserSurveyId)
			AND EM.DeletedDate IS NULL
			AND US.DeletedDate IS NULL) AS NUMERIC(5,2)) AS Compliance
			,(SELECT COUNT(DISTINCT US.UserId) from UserSurveyAnsBodyparts SBP
				INNER JOIN
					BodyParts BP ON SBP.BodyPartId = BP.BodyPartId
				INNER JOIN
					UserSurveyAns A ON a.UserSurveyAnsId = SBP.UserSurveyAnsId
				INNER JOIN
					UserSurvey US ON US.UserSurveyId = A.UserSurveyId
				INNER JOIN 
					EventMeta EM ON EM.SurveyId = US.SurveyId AND EM.EventMetaId = US.EventMetaId
				WHERE EM.EventMetaId = E.EventMetaId
				AND BP.BodyPartType = 'muscle'
				AND EM.DeletedDate IS NULL
				AND SBP.DeletedDate IS NULL
				AND BP.DeletedDate IS NULL
				AND A.DeletedDate IS NULL
				AND US.DeletedDate IS NULL) AS MuscleInjuries
			,(SELECT COUNT(DISTINCT US.UserId) from UserSurveyAnsBodyparts SBP
				INNER JOIN
					BodyParts BP ON SBP.BodyPartId = BP.BodyPartId
				INNER JOIN
					UserSurveyAns A ON a.UserSurveyAnsId = SBP.UserSurveyAnsId
				INNER JOIN
					UserSurvey US ON US.UserSurveyId = A.UserSurveyId
				INNER JOIN 
					EventMeta EM ON EM.SurveyId = US.SurveyId AND EM.EventMetaId = US.EventMetaId
				WHERE EM.EventMetaId = E.EventMetaId
				AND BP.BodyPartType <> 'muscle'
				AND EM.DeletedDate IS NULL
				AND SBP.DeletedDate IS NULL
				AND BP.DeletedDate IS NULL
				AND A.DeletedDate IS NULL
				AND US.DeletedDate IS NULL) AS OtherInjuries
	INTO #Tmp_Event
	FROM
		[dbo].[EventMeta] E WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventType] ET WITH (NOLOCK)
		ON E.EventTypeId = ET.EventTypeId
	INNER JOIN
		[dbo].[Survey] S WITH (NOLOCK)
		ON E.SurveyId = S.SurveyId
	/*LEFT JOIN
		[dbo].[PBTemplate] PT WITH (NOLOCK)
		ON E.ProgramTemplateId = PT.PBTemplateId
		AND PT.DeletedDate IS NULL*/
	LEFT JOIN
		[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
		ON E.SeasonTeamId = OST.SeasonTeamId
		AND OST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON UI.UserId = E.CreatedBy
	WHERE
		E.OwnerOrganizationId = @OrganizationId 
		AND E.StartDate BETWEEN @FromDate AND @ToDate
		AND ISNULL(E.SeasonId,0) = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN ISNULL(E.SeasonId,0) ELSE @SeasonId END)		
		AND ISNULL(E.EventStatusId,0) <> (ISNULL((SELECT EventStatusId FROM [dbo].[EventStatus] WHERE LookupName ='cancelled'),0))
		AND ISNULL(E.ParentEventId,E.EventMetaId) = (CASE WHEN ISNULL(@ParentEventId,0) = 0 THEN ISNULL(E.ParentEventId,E.EventMetaId) ELSE @ParentEventId END)
		AND E.EventTitle LIKE '%'+ ISNULL(@SearchText,'') +'%'
		AND E.DeletedDate IS NULL
		AND ET.DeletedDate IS NULL
		
	IF ISNULL(@ParentEventId,0) = 0
	BEGIN		
		-- On Same date range Multiple Event of same group exist then 
		SELECT ParentEventId, COUNT(*) AS Cnt, Avg(Compliance) As Compliance
			, SUM(MuscleInjuries) AS MuscleInjuries, SUM(OtherInjuries) AS OtherInjuries
		INTO #Tmp_Survey
		FROM #Tmp_Event
		GROUP BY ParentEventId;
		
		SELECT TE.EventMetaId, TE.Location, TE.EventName,TE.ParentEventId, TE.EventTimeZoneDisplayName, TE.EventTimeZoneShortName,TE.EventDate, TE.SurveyId, TE.SurveyName, TE.StartDate, TE.EndDate,
			TE.TeamRosterStatus, TE.SeasonTeamId, TE.RecurrenceId,CreatedByName, CAST(ROUND(TS.Compliance,2) AS NUMERIC(12,2)) AS Compliance
			, TS.MuscleInjuries
			, TS.OtherInjuries, TS.CNT AS RecurrenceCount
		INTO #Tmp_Event2
		FROM 
			#Tmp_Survey	 TS
		INNER JOIN
			#Tmp_Event TE
			ON TE.ParentEventId = TS.ParentEventId
		WHERE
			TE.RowNumber1 = 1
	
		
		-- ADDED FOR SORTING PURPOSE ONLY ======
		SELECT * INTO #Tmp_Event1 FROM #Tmp_Event2 WHERE 1 = 0;
		
		ALTER TABLE #Tmp_Event1 ADD RowNumber INT IDENTITY;	
		
		DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Event1
										SELECT * FROM #Tmp_Event2 ORDER BY  '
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
		DROP TABLE #Tmp_Event2;
	END;
	ELSE
	BEGIN
		SELECT * FROM #Tmp_Event
	END;
	
	DROP TABLE #Tmp_Event;
		
END;