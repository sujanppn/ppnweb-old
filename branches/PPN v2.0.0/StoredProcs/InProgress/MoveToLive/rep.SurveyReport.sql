
/* THIS PROCEDURE IS USED TO GET List of Survey Events
Created by:      Manoj Kumar Shrestha
Created Date:    22-Mar-2017
Desc:            To Get Data From [dbo].[UserSurvey] 
Test: 

EXEC [dbo].[rep.SurveyReport]
	@OrganizationId = 1486
	,@FromDate	= '06/06/2020'
	,@ToDate	= '07/06/2020'
	,@TimeZoneIdentifier = 'Central Standard Time'
	,@SeasonId		= 0
	,@SearchText		 = ''
	,@RequestingUserId  = 13341
	,@SurveyId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/
ALTER PROCEDURE [dbo].[rep.SurveyReport]
(
	@OrganizationId 		INT
	,@FromDate				DATETIME
	,@ToDate				DATETIME
	,@TimeZoneIdentifier 	NVARCHAR(100) = 'Central Standard Time'
	,@SeasonId				INT	= 0
	,@SearchText			VARCHAR(512) = ''
	,@RequestingUserId 		INT = 0
	,@Field				VARCHAR(50) = NULL
	,@Dir		VARCHAR(6) = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
	,@SurveyId INT = NULL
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
	
	--****************************
	--DECLARE @IsSignUpRequired BIT;
	
	--========== SELECTING USERS TO BE INVOLVED IN SURVEY
	/*SELECT @IsSignUpRequired = IsSignUpRequired
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId;*/
		
	SELECT EventMetaId, IsSignUpRequired INTO #Tmp_EventIds
	FROM
	[dbo].[EventMeta] E WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventType] ET WITH (NOLOCK)
		ON E.EventTypeId = ET.EventTypeId
	INNER JOIN
		[dbo].[Survey] S WITH (NOLOCK)
		ON E.SurveyId = S.SurveyId
	LEFT JOIN
		[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
		ON E.SeasonTeamId = OST.SeasonTeamId
		AND OST.DeletedDate IS NULL
	WHERE
		E.OwnerOrganizationId = @OrganizationId 
		AND E.StartDate BETWEEN @FromDate AND @ToDate
		AND ISNULL(E.SeasonId,0) = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN ISNULL(E.SeasonId,0) ELSE @SeasonId END)		
		AND ISNULL(E.EventStatusId,0) <> (ISNULL((SELECT EventStatusId FROM [dbo].[EventStatus] WHERE LookupName ='cancelled'),0))
		AND E.EventTitle LIKE '%'+ ISNULL(@SearchText,'') +'%'
		AND E.DeletedDate IS NULL
		AND ET.DeletedDate IS NULL
		
		
		
	CREATE TABLE #Tmp_Users (Id INT, EventMetaId BIGINT)		
	
	-- FOR IsSignUpRequired TRUE
	INSERT INTO #Tmp_Users (Id, EventMetaId)
	SELECT IA.UserId AS Id, IA.EventMetaId
	FROM
		[dbo].[InviteesAttendance] IA WITH (NOLOCK)
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = IA.UserId
	INNER JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON EC.EditionCategoryid = UI.EditionCategoryId
	INNER JOIN
		#Tmp_EventIds T
		ON IA.EventMetaId = T.EventMetaId
	WHERE
		T.IsSignUpRequired= 1
		AND EC.ShortName = 'PL'
		AND IA.DeletedDate IS NULL;
		
			
	-- NOT REQUIRED SIGNUP CASE
	INSERT INTO #Tmp_Users (Id,EventMetaId)
	SELECT EI.UserId AS Id,EI.EventMetaId
	FROM
		[dbo].[VW_EventInviteesUsers] EI
	INNER JOIN
		EventMeta EM ON EM.EventMetaId = EI.EventMetaId
	WHERE
		EM.IsSignUpRequired = 0
	UNION
	SELECT IA.UserId AS Id, IA.EventMetaId
	FROM
		[dbo].[InviteesAttendance] IA WITH (NOLOCK)
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = IA.UserId
	INNER JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON EC.EditionCategoryid = UI.EditionCategoryId
	INNER JOIN
		#Tmp_EventIds T
		ON IA.EventMetaId = T.EventMetaId
	WHERE
		T.IsSignUpRequired = 0
		AND EC.ShortName = 'PL'
		AND IA.DeletedDate IS NULL;		
	
	--****************************
	
	-- GET Data according to filter Condition
	SELECT E.EventMetaId, dbo.[Fn.EventLocation.Get] (E.EventMetaId) AS Location
		, (E.EventTitle + ' (' + Convert(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate),101)+')-' + ET.EventTypeName) AS EventName
		/*,E.EventTitle AS EventName*/
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate ) AS EventDate, E.SurveyId, S.SurveyName
		--, PT.PBTemplateId AS PBTemplateId
		--, PT.PBTemplateName AS	PBTemplateName
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.StartDate ) AS StartDate
		, [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.EndDate ) AS EndDate
		,ISNULL(OST.RosterStatus,'') AS TeamRosterStatus
		,ISNULL(E.SeasonTeamId,0) AS SeasonTeamId
		,E.RecurrenceId	AS RecurrenceId
		,CAST((SELECT ROUND((Count(DISTINCT US.UserId) * 100.0/
			(CASE WHEN (SELECT COUNT(*) FROM #Tmp_Users T 
					WHERE
						T.EventMetaId = E.EventMetaId) = 0 THEN 1 ELSE
					(SELECT COUNT(*) FROM #Tmp_Users T 
					WHERE
						T.EventMetaId = E.EventMetaId
					) END)
				), 2) 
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
			AND US.DeletedDate IS NULL) AS NUMERIC(8,2)) AS Compliance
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
	WHERE
		E.OwnerOrganizationId = @OrganizationId 
		AND E.StartDate BETWEEN @FromDate AND @ToDate
		AND ISNULL(E.SeasonId,0) = (CASE WHEN ISNULL(@SeasonId,0) = 0 THEN ISNULL(E.SeasonId,0) ELSE @SeasonId END)		
		AND ISNULL(E.EventStatusId,0) <> (ISNULL((SELECT EventStatusId FROM [dbo].[EventStatus] WHERE LookupName ='cancelled'),0))
		AND ISNULL(E.SurveyId,0) = (CASE WHEN ISNULL(@SurveyId,0) = 0 THEN ISNULL(E.SurveyId,0) ELSE @SurveyId END)		
		AND E.EventTitle LIKE '%'+ ISNULL(@SearchText,'') +'%'
		AND E.DeletedDate IS NULL
		AND ET.DeletedDate IS NULL
	
	-- For Survey done by coaches of players directly (without inviting to event), compliance can be over 100 so make it 100 if it is more than 100
	UPDATE #Tmp_Event SET Compliance=100.00 WHERE Compliance > 100.00

	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #Tmp_Event1 FROM #Tmp_Event WHERE 1 = 0;
	
	ALTER TABLE #Tmp_Event1 ADD RowNumber INT IDENTITY;

	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Event1
									SELECT * FROM #Tmp_Event ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'StartDate' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'DESC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	
	
	SELECT * FROM #Tmp_Event1
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber;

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