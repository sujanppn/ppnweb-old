

/* THIS PROCEDURE IS USED TO GET TEAM EVENT ONLY
Created by:      Manoj Kumar Shrestha
Created Date:    18-Sep-2015
Test:

EXEC [dbo].[sp.EventMeta.GetList]
@UserID  = 374
,@StartDate = '2015-06-24 12:07:53.010'
,@EndDate = '2015-07-01 12:07:53.010'
,@OwnerOrganizationId = 8
,@TimeZoneIdentifier = 'Nepal Standard Time'
,@SportsId = 1
,@SelectedTeam = 77
,@IsFeeRequired  = 0
,@EventMetaId  = null
,@EventTypeId  = NULL
,@IsSignUpRequired  = NULL
,@ShowAll  = 1

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetTeamEvents]
(
	@EventMetaId BIGINT = 0
	,@OwnerOrganizationId INT = NULL
	,@UserID INT = NULL
	,@EventTypeId INT = NULL
	,@EventTypeName VARCHAR(100) = ''
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventStatusId INT= NULL
	,@IsFeeRequired BIT = NULL
	,@IsPersonalEvent BIT = NULL
	,@IsSignUpRequired BIT = NULL	
	,@SelectedTeam INT = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@IsEvaluation BIT = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);

	DECLARE @TotalRecords INT = 0;
	DECLARE @MaxNumber INT;	
	DECLARE @CoachId INT;
	
	Set @StartDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @StartDate )
	Set @EndDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @EndDate )

	-- Override the value of EventTypeId by EventTypeName param if EventTypeName filter is passed
	IF (@EventTypeName IS NOT NULL AND @EventTypeName <> '')
		SELECT @EventTypeId = ISNULL(EventTypeId,0) from EventType where LookUpName = @EventTypeName AND DeletedDate IS NULL
	
	-- If @StartDate and @EndDate is null, then select @EndDate as current date and start date as 7 days before @EndDate
	IF @EndDate IS NULL
		Set @EndDate = DATEADD(SS,-1,GETUTCDATE() + 1) --GETUTCDATE() + 1 - (1/(3600*24) )
	IF @StartDate IS NULL	
		Set @StartDate = DATEADD(DY,-7,@EndDate)
		
	
	
	CREATE TABLE #TBL_EventMeta
		(RowNumber1 INT, RowNumber INT, EventMetaId BIGINT,OwnerOrganizationId INT , OwnerUserID INT 
		,EventStatusId INT, EventTypeId INT, EventTitle VARCHAR(100), StartDate DATETIME, EndDate DATETIME
		,Location VARCHAR(600), AllDayFlag BIT, RecurrenceRule VARCHAR(2000), RecurrenceID BIGINT, RecurrenceException VARCHAR(MAX)
		,IsActive BIT, AllowAddEdit BIT, ProgramTemplateId INT, ProgramTypeName VARCHAR(100));

	IF ISNULL(@OwnerOrganizationId,0) <> 0  AND ISNULL(@UserId,0) <> 0 
	BEGIN
		
		-- SELECTING COACHID OF USER
		SELECT @CoachId = CoachId
		FROM
			[dbo].[OrganizationCoach] WITH (NOLOCK)
		WHERE 
			OrganizationId = @OwnerOrganizationId
			AND UserId = @UserId
			AND DeletedDate IS NULL;
		
		IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
						WHERE OrganizationId = @OwnerOrganizationId
						AND UserId = @UserId
						AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
											WHERE CategoryType = 'ORGANIZATION'
											AND ShortName IN ('OA','RC')
											AND DeletedDate IS NULL)
						AND DeletedDate IS NULL)
		-- organization admin and organization Executive Role
		BEGIN
			-- SELECTING TEAM EVENT ONLY
			INSERT INTO #TBL_EventMeta
			( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
			,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
			SELECT
				(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
				,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
				,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
				,ISNULL(E.[EventStatusId],0) AS EventStatusId
				,ISNULL(E.[EventTypeId],0) AS EventTypeId
				,ISNULL(E.[EventTitle],'') AS EventTitle
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
				,ISNULL(E.[Location],'') AS Location
				,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
				,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
				,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
				,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
				,ISNULL(E.[IsActive],1) AS IsActive
				,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
				,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
				,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName		
			FROM 
				[dbo].[EventMeta] E  WITH(NOLOCK)
			LEFT JOIN
				[dbo].[ProgramType] PT WITH(NOLOCK) 
				ON E.EventTypeId = PT.EventTypeId 
				AND E.ProgramTypeCode = PT.ProgramTypeCode
				AND PT.DeletedDate IS NULL
				AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
												THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
			WHERE 
				E.OwnerOrganizationId = @OwnerOrganizationId
				AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
				AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
				AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
				AND  E.SeasonTeamId = @SelectedTeam
				AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
				AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
				AND (E.DeletedDate IS NULL)
		END;
		ELSE
		-- FOR NORMAL COACH
		BEGIN
			IF EXISTS (SELECT * FROM [dbo].[SeasonTeamCoach] WITH (NOLOCK)
						WHERE 
							SeasonTeamId = @SelectedTeam
							AND CoachId = @CoachId
							AND DeletedDate IS NULL)
			BEGIN
				INSERT INTO #TBL_EventMeta
				( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
				,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
				SELECT 
					(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
					,ISNULL(E.[EventMetaId],0) AS EventMetaId
					,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
					,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
					,ISNULL(E.[EventStatusId],0) AS EventStatusId
					,ISNULL(E.[EventTypeId],0) AS EventTypeId
					,ISNULL(E.[EventTitle],'') AS EventTitle
					,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
					,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
					,ISNULL(E.[Location],'') AS Location
					,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
					,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
					,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
					,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
					,ISNULL(E.[IsActive],1) AS IsActive
					,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit		
					,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
					,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName	
				FROM 
					[dbo].[EventMeta] E  WITH(NOLOCK)
				LEFT JOIN
					[dbo].[ProgramType] PT WITH(NOLOCK) 
					ON E.EventTypeId = PT.EventTypeId 
					AND E.ProgramTypeCode = PT.ProgramTypeCode
					AND PT.DeletedDate IS NULL
					AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
													THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
				WHERE 
					E.OwnerOrganizationId = @OwnerOrganizationId
					AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
					AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
							AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
					AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
					AND  E.SeasonTeamId = @SelectedTeam
					AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
					AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
					AND (E.DeletedDate IS NULL)
			END;
		END;
		
	END;
	-- IF PLAYER IS SELECTING ownerOrganizationid will be null
	ELSE IF ISNULL(@OwnerOrganizationId,0) = 0  AND ISNULL(@UserId,0) <> 0 
	-- PLAYER
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[OrgSeasonTeamRoster] WITH (NOLOCK)
					WHERE
						SeasonTeamId = @SelectedTeam
						AND DeletedDate IS NULL
						AND PlayerId IN (SELECT PlayerId FROM [dbo].[ORgPlayer] WITH (NOLOCK)
											WHERE UserId = @UserId
											AND DeletedDate IS NULL))
		BEGIN
			INSERT INTO #TBL_EventMeta
			( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
			,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
			SELECT 
				(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
				,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
				,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
				,ISNULL(E.[EventStatusId],0) AS EventStatusId
				,ISNULL(E.[EventTypeId],0) AS EventTypeId
				,ISNULL(E.[EventTitle],'') AS EventTitle
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
				,ISNULL(E.[Location],'') AS Location
				,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
				,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
				,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
				,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
				,ISNULL(E.[IsActive],1) AS IsActive
				,[dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
				,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
				,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
			FROM 
				[dbo].[EventMeta] E  WITH(NOLOCK)
			LEFT JOIN
				[dbo].[ProgramType] PT WITH(NOLOCK) 
				ON E.EventTypeId = PT.EventTypeId 
				AND E.ProgramTypeCode = PT.ProgramTypeCode
				AND PT.DeletedDate IS NULL
				AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
																THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
			WHERE 
				(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
				AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
				AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
				AND E.SeasonTeamId = @SelectedTeam
				/*AND (E.OwnerUserId = @UserId 
					OR E.SeasonTeamID IN (SELECT SeasonTeamId 
											FROM [dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
											INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
												ON OSTR.PlayerId = OP.PlayerId
											WHERE OP.UserId = @UserId
											AND OP.DeletedDate IS NULL
											AND OSTR.DeletedDate IS NULL))*/
				AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
				AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
				AND (E.DeletedDate IS NULL)
				
		END;
	END;
	
	SELECT 
		T.*, 
		ET.Color AS Color, 
		EM.EventMetaGuid AS EventMetaGuid,
		EM.SeasonTeamId AS SeasonTeamId,
		COUNT(TR.UserId) AS JoinedCount
	FROM #TBL_EventMeta T
	JOIN
		EventMeta EM WITH (NOLOCK) ON T.EventMetaId = EM.EventMetaId
	JOIN
		EventType ET ON ET.EventTypeId = T.EventTypeId
	LEFT JOIN
		Tryouts TR WITH(NOLOCK) ON TR.EventMetaId = EM.EventMetaId
		AND TR.DeletedDate IS NULL
		AND TR.InviteStatus = 'J'			
	WHERE 
		ET.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	GROUP BY 
		T.RowNumber1, T.RowNumber, T.EventMetaId,T.OwnerOrganizationId, T.OwnerUserID, T.EventStatusId, T.EventTypeId, T.EventTitle, T.StartDate, T.EndDate, T.Location
		,T.AllDayFlag, T.RecurrenceRule, T.RecurrenceID, T.RecurrenceException, T.IsActive, T.AllowAddEdit, T.ProgramTemplateId, ProgramTypeName, ET.COlor, EM.EventMetaGuid, EM.SeasonTeamId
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

END;