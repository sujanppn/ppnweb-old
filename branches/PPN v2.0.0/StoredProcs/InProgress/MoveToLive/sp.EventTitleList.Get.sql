/*
Create:sundar neupane
crated date :09-25-2015
 //Get Event Title List from dbo.EventMeta filter by Event Title
*/

/* 
EXEC [dbo].[sp.EventTitleList.Get]   
	 @OwnerOrganizationId  = 2
	,@UserID  = 3
	,@EventTitle  = ''
	,@EventTypeName  = 'Program'
	,@ProgramTypeName  = 'Tryout'
	,@EventStatusId = NULL
	,@IsFeeRequired  = NULL
	,@IsPersonalEvent  = NULL
	,@IsSignUpRequired  = NULL	
	,@SelectedTeam  = NULL
	,@TimeZoneIdentifier  = 'Central Standard Time'
	--,@IsEvaluation  = NULL
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 1
	,@ShowAll  = 1
*/

ALTER PROCEDURE [dbo].[sp.EventTitleList.Get]
(
	 @EventMetaId BIGINT = 0
	,@OwnerOrganizationId INT = NULL
	,@UserID INT = NULL
	,@EventTypeId INT = NULL
	,@EventTitle VARCHAR(100) = ''
	,@EventTypeName VARCHAR(100) = ''
	,@ProgramTypeName VARCHAR(100) = ''
	,@SeasonId INT = NULL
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


	/*IF NOT EXISTS(SELECT 1 FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WHERE Identifier = @TimeZoneIdentifier)
		BEGIN
			SET @TimeZoneIdentifier = 'Central Standard Time'
		END*/
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);

	DECLARE @TotalRecords INT = 0;
	DECLARE @MaxNumber INT = 0;	
	DECLARE @CoachId INT;
	
	Set @StartDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @StartDate )
	Set @EndDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @EndDate )
	
	--DECLARE @EventTypeIdFilter INT 
	DECLARE @ProgramTypeCodeFilter VARCHAR(30) = (SELECT TOP 1 ProgramTypeCode FROM ProgramType WHERE ProgramTypeName = @ProgramTypeName)
	
	IF ISNULL(@EventTypeId,0) = 0 
	BEGIN
		SET @EventTypeId = (SELECT TOP 1 EventTypeId FROM EventType WHERE EventTypeName = @EventTypeName);
	END;

	-- Override the value of EventTypeId by EventTypeName param if EventTypeName filter is passed
	/*IF (@EventTypeName IS NOT NULL AND @EventTypeName <> '')
		SELECT @EventTypeId = ISNULL(EventTypeId,0) from EventType where LookUpName = @EventTypeName AND DeletedDate IS NULL*/
	
	-- If @StartDate and @EndDate is null, then select @EndDate as current date and start date as 7 days before @EndDate
	IF @EndDate IS NULL
		Set @EndDate = DATEADD(SS,-1,GETUTCDATE() + 1) --GETUTCDATE() + 1 - (1/(3600*24) )
	IF @StartDate IS NULL	
		Set @StartDate = DATEADD(DY,-7,@EndDate)

	IF ISNULL(@EventMetaId,0) = 0
	BEGIN
		CREATE TABLE #TBL_EventMeta
		(RowNumber1 INT, RowNumber INT, EventMetaId BIGINT,OwnerOrganizationId INT , OwnerUserID INT 
		,EventStatusId INT, EventTypeId INT, EventTitle VARCHAR(100), StartDate DATETIME, EndDate DATETIME
		,Location VARCHAR(600), AllDayFlag BIT, RecurrenceRule VARCHAR(2000), RecurrenceID BIGINT, RecurrenceException VARCHAR(MAX)
		,IsActive BIT, AllowAddEdit BIT, ProgramTemplateId INT, ProgramTypeName VARCHAR(100));
		-- IF COACH IS SELECTING OwnerOrganizationId should not be null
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
			
			-- Checked Organization admin in parent organization also
			IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OwnerOrganizationId)) = 1 OR 
				([dbo].[Fn.AdminUserRole.check] (@UserId,@OwnerOrganizationId,'NAME')) = 'Org_Admin'
			-- organization admin and organization Executive Role
			BEGIN			
				IF ISNULL(@SelectedTeam,0) = 0
				BEGIN				 
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
					SELECT
						(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
						,ISNULL(E.[EventTitle],'') AS EventTitle
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
						,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
						,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
						,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
						,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
						,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
						,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
						,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
						, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
						,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
						,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						AND (ISNULL(PT.IsEvaluationRequired,0) = (CASE WHEN @IsEvaluation IS NULL 
														THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END))
					WHERE 
						(E.EventMetaId = @EventMetaId OR ISNULL(@EventMetaId,0) = 0 )
						AND  E.OwnerOrganizationId = @OwnerOrganizationId
						AND (E.EventTypeId = @EventTypeId OR ISNULL(@EventTypeId,0) = 0)
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
							--	AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (E.EventStatusId = @EventStatusId OR ISNULL(@EventStatusId,0) = 0)
						AND (E.SeasonTeamId = @SelectedTeam OR ISNULL(@SelectedTeam,0) = 0)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND (E.DeletedDate IS NULL)									
						
				--	select * from #TBL_EventMeta;
					
				END;
					-- END OF SEASONTEAMID = 0
				ELSE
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
						,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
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
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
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
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
							--	AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND  E.SeasonTeamId = @SelectedTeam
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND (E.DeletedDate IS NULL)
				
				
					
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;	
					
					-- SELECTING EVENT OF SELECTED SEASONS COACH CREATED EVENTS
					INSERT INTO #TBL_EventMeta
					( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
					SELECT 
						(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
						, 0 AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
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
					FROM 
						[dbo].[EventMeta] E  WITH (NOLOCK)
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
					INNER JOIN
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON E.OwnerUserId = OC.UserId
						AND E.OwnerOrganizationId = OC.OrganizationId
					INNER JOIN
						dbo.SeasonTeamCoach SC
						ON SC.CoachId = OC.CoachId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH (NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
														THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
					WHERE 
						E.OwnerOrganizationId = @OwnerOrganizationId
						AND SC.SeasonTeamId = @SelectedTeam
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND (E.DeletedDate IS NULL)
						AND OC.DeletedDate IS NULL
						AND SC.DeletedDate 	IS NULL
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
				
					
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = @MaxNumber + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
					
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;							
					
					-- Insert event of User
					INSERT INTO #TBL_EventMeta
					( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
					SELECT 
						(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
						, 0 AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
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
				
					FROM 
						[dbo].[EventMeta] E WITH (NOLOCK)
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
					INNER JOIN
						(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
							WHERE  InviteeCode = @SelectedTeam
							AND InviteeType = 'T'
							AND DeletedDate IS NULL
						)  EI
						ON E.EventMetaId = EI.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
														THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
					WHERE 
						(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
						AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
						AND (E.DeletedDate IS NULL)									
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
						
						
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
					
					
				END;	
				-- END OF SEASON TEAM SELECTED 
			
			END;-- END FOR Org ADMIN and Executive Role	
			ELSE -- COACH DO NOT HAVE ADMIN ROLE				
			BEGIN
				IF ISNULL(@SelectedTeam,0) = 0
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
						,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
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
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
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
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND (E.OwnerUserId = @UserId
							OR E.SeasonTeamId IN (SELECT OST.SeasonTeamId 
													FROM [dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
													INNER JOIN [dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
														ON OST.SeasonTeamId = STC.SeasonTeamId
													WHERE OrganizationId = @OwnerOrganizationId
													AND STC.CoachId = @CoachId
													--AND OST.RosterStatus ='A'
													AND STC.DeletedDate IS NULL
													AND OST.DeletedDate IS NULL))
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND (E.DeletedDate IS NULL)
						
			
			
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
											
					-- Insert event of User
					INSERT INTO #TBL_EventMeta
					( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
					SELECT 
						(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
						, 0 AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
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
				
					FROM 
						[dbo].[EventMeta] E WITH (NOLOCK)
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
					INNER JOIN
						(SELECT EventMetaId FROM [dbo].[EventInvitees]  WITH (NOLOCK)
							WHERE ((InviteeCode = @CoachId AND InviteeType = 'C') 
										OR (InviteeCode IN (SELECT OST.SeasonTeamId 
													FROM [dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
													INNER JOIN [dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
														ON OST.SeasonTeamId = STC.SeasonTeamId
													WHERE OrganizationId = @OwnerOrganizationId
													AND STC.CoachId = @CoachId
													--AND OST.RosterStatus = 'A'
													AND STC.DeletedDate IS NULL
													AND OST.DeletedDate IS NULL) AND InviteeType = 'T') )
							AND DeletedDate IS NULL
							GROUP BY EventMetaId
						) EI
						ON E.EventMetaId = EI.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
														THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
					WHERE 
						(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
						AND (E.OwnerOrganizationId = @OwnerOrganizationId OR ISNULL(@OwnerOrganizationId,0) = 0)
						AND (E.EventTypeId = @EventTypeId OR ISNULL(@EventTypeId,0) = 0)
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
						AND (E.DeletedDate IS NULL)
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
						

					UPDATE 
						#TBL_EventMeta
					SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
					
					-- Insert event INVITED AS COACH
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					INSERT INTO #TBL_EventMeta
					( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
					SELECT 
						(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
						, 0 AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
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
						
					FROM 
						[dbo].[EventMeta] E WITH (NOLOCK)
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId					
					INNER JOIN
						[dbo].[EventCoach] EC WITH (NOLOCK)
						ON E.EventMetaId = EC.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
														THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
					WHERE 
						EC.CoachId = @CoachId
						AND (E.EventMetaId = @EventMetaId OR ISNULL(@EventMetaId,0) = 0)
						AND (E.OwnerOrganizationId = @OwnerOrganizationId OR ISNULL(@OwnerOrganizationId,0) = 0)
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
						AND (E.DeletedDate IS NULL)
						AND EC.DeletedDate IS NULL
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
						
						
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
					
				END; -- END OF SEASONTEAMID = 0
				ELSE -- CASE OF SEASON TEAM SELECTED
				BEGIN
					-- SELECTING TEAM EVENT ONLY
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
						,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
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
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
														THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
					WHERE 
						E.OwnerOrganizationId = @OwnerOrganizationId
						AND  E.SeasonTeamId = @SelectedTeam
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND (E.DeletedDate IS NULL)
					
					
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;							
					
					-- Insert event Invited for User
					INSERT INTO #TBL_EventMeta
					( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
					SELECT 
						(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
						, 0 AS RowNumber
						,ISNULL(E.[EventMetaId],0) AS EventMetaId
						,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
						,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
						,ISNULL(E.[EventStatusId],0) AS EventStatusId
						,ISNULL(E.[EventTypeId],0) AS EventTypeId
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
				
					FROM 
						[dbo].[EventMeta] E WITH (NOLOCK)
					INNER JOIN
						EventType ET 
						ON ET.EventTypeId = E.EventTypeId
					INNER JOIN
						(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
							WHERE InviteeCode = @SelectedTeam
							AND InviteeType = 'T'
							AND DeletedDate IS NULL
						) EI
						ON E.EventMetaId = EI.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
														THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
					WHERE 
						(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
						AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND E.EventTitle LIKE '%'+@EventTitle+'%'
						--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
						AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
						AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
						--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
						AND (E.DeletedDate IS NULL)
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
						

					UPDATE 
						#TBL_EventMeta
					SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
				END;	
					-- END OF SEASON TEAM SELECTED

				-- SELECT ORGANIZATION EVENTS FOR COACH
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
					,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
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
				INNER JOIN
					EventType ET 
					ON ET.EventTypeId = E.EventTypeId
				LEFT JOIN
					[dbo].[ProgramType] PT WITH(NOLOCK) 
					ON E.EventTypeId = PT.EventTypeId 
					AND E.ProgramTypeCode = PT.ProgramTypeCode
					AND PT.DeletedDate IS NULL
					AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
																	THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
				WHERE 
					(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
					AND E.EventTitle LIKE '%'+@EventTitle+'%'
					--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
					AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
					AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
					--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						--	AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
					AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
					AND (E.OwnerUserId = @UserId 
						 OR (E.OwnerOrganizationId = @OwnerOrganizationId AND E.IsOrganizationEvent = 1))
					AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
					AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
					AND (E.DeletedDate IS NULL)
					AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)

					UPDATE #TBL_EventMeta
					SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
			END;
					
		END;	-- END OF COACH SECTION
		
		-- IF PLAYER IS SELECTING ownerOrganizationid will be null
		ELSE IF ISNULL(@OwnerOrganizationId,0) = 0  AND ISNULL(@UserId,0) <> 0 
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
					,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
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
				INNER JOIN
					EventType ET 
					ON ET.EventTypeId = E.EventTypeId
				LEFT JOIN
					[dbo].[ProgramType] PT WITH(NOLOCK) 
					ON E.EventTypeId = PT.EventTypeId 
					AND E.ProgramTypeCode = PT.ProgramTypeCode
					AND PT.DeletedDate IS NULL
					--AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
																	--THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
				WHERE 
					(E.OwnerUserId = @UserId 
						OR E.SeasonTeamId IN (SELECT SeasonTeamId 
												FROM [dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
												INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
													ON OSTR.PlayerId = OP.PlayerId
												WHERE OP.UserId = @UserId
												AND OP.DeletedDate IS NULL
												AND OSTR.DeletedDate IS NULL))
					AND (E.EventTypeId = @EventTypeId OR @EventTypeId = 0 OR @EventTypeId IS NULL)
					AND E.EventTitle LIKE '%'+@EventTitle+'%'
					--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
					AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
					AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
					--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						--	AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
					AND (E.EventStatusId = @EventStatusId OR ISNULL(@EventStatusId,0) = 0 )
					AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
					AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
					AND (E.DeletedDate IS NULL)
					
				SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
				
				-- Insert event of User
				INSERT INTO #TBL_EventMeta
				( RowNumber1, RowNumber, EventMetaId, OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
				,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
				SELECT 
					(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
					, 0 AS RowNumber
					,ISNULL(E.[EventMetaId],0) AS EventMetaId
					,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
					,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
					,ISNULL(E.[EventStatusId],0) AS EventStatusId
					,ISNULL(E.[EventTypeId],0) AS EventTypeId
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
			
				FROM 
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					EventType ET 
					ON ET.EventTypeId = E.EventTypeId
				LEFT JOIN
					[VW_EventInvitees] AS [ei] 
					ON E.[EventMetaId] = [ei].[EventMetaId]
					AND EI.UserId = @UserId
				LEFT JOIN
					[InviteesAttendance] AS [ia] 
					ON [e].[EventMetaId] = [ia].[EventMetaId]
					AND ([ia].[UserID] = @UserId)
					AND ([IA].[IsSignUped] = 1
						OR [IA].[AcceptEvent] = 1)				
				LEFT JOIN
					[dbo].[ProgramType] PT WITH(NOLOCK) 
					ON E.EventTypeId = PT.EventTypeId 
					AND E.ProgramTypeCode = PT.ProgramTypeCode
					AND PT.DeletedDate IS NULL
					AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
																	THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)				
				WHERE 
					E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
					AND (EI.[EventMetaId] IS NOT NULL
						OR [IA].[InviteesAttendanceId] IS NOT NULL)
					AND (E.EventTypeId = @EventTypeId OR ISNULL(@EventTypeId,0) = 0)
					AND E.EventTitle LIKE '%'+@EventTitle+'%'
					--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
					AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
					AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )
					--AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
					--AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
					AND (E.EventStatusId = @EventStatusId OR ISNULL(@EventStatusId,0) = 0)
					AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
					AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
					AND (E.DeletedDate IS NULL)					
					AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
					
				UPDATE 
					#TBL_EventMeta
				SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
				WHERE ISNULL(RowNumber,0) = 0;
				
				-- Insert event INVITED AS COACH
				SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
				
				-- SELECT EVENTS OF THE PLAYER ORGANIZATIONS WHERE ISORGANIZATIONEVENT IS TRUE
				INSERT INTO #TBL_EventMeta
				( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
				,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName)
				SELECT 
					(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId]))  AS RowNumber1
					, 0 AS RowNumber
					,ISNULL(E.[EventMetaId],0) AS EventMetaId
					,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
					,ISNULL(E.[OwnerUserID],0) AS OwnerUserId
					,ISNULL(E.[EventStatusId],0) AS EventStatusId
					,ISNULL(E.[EventTypeId],0) AS EventTypeId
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
				FROM 
					[dbo].[EventMeta] E  WITH(NOLOCK)
				INNER JOIN
					EventType ET 
					ON ET.EventTypeId = E.EventTypeId
				LEFT JOIN
					[dbo].[ProgramType] PT WITH(NOLOCK) 
					ON E.EventTypeId = PT.EventTypeId 
					AND E.ProgramTypeCode = PT.ProgramTypeCode
					AND PT.DeletedDate IS NULL
					AND PT.IsEvaluationRequired = (CASE WHEN @IsEvaluation IS NULL 
																	THEN PT.IsEvaluationRequired ELSE @IsEvaluation END)
				WHERE 
					E.IsOrganizationEvent = 1
					AND E.OwnerOrganizationId IN (SELECT OrganizationId from [dbo].[OrgPlayer] OP WITH (NOLOCK)
												WHERE OP.UserId = @UserId
												AND OP.DeletedDate IS NULL)													
					AND E.EventTitle LIKE '%'+@EventTitle+'%'
					AND (E.EventTypeId = @EventTypeId OR ISNULL(@EventTypeId,0) = 0)
					--AND (ET.EventTypeId = @EventTypeIdFilter OR ISNULL(@EventTypeIdFilter,0) = 0 )
					AND (E.ProgramTypeCode = @ProgramTypeCodeFilter OR ISNULL(@ProgramTypeCodeFilter,'') = '')
					AND (E.SeasonId = @SeasonId OR ISNULL(@SeasonId,0) = 0 )					
					AND (E.DeletedDate IS NULL)
					AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
					
				UPDATE 
					#TBL_EventMeta
				SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
				WHERE ISNULL(RowNumber,0) = 0;
			
			END;

			--DECLARE @EventTypeIdFilter INT = (SELECT TOP 1 EventTypeId FROM EventType WHERE EventTypeName = @EventTypeName)
			--DECLARE @ProgramTypeCodeFilter VARCHAR(30) = (SELECT TOP 1 ProgramTypeCode FROM ProgramType WHERE ProgramTypeName = @ProgramTypeName)
			-- END OF PLAYER SECTION
			SELECT 
				T.*, 
				ET.Color AS Color, 
				EM.EventMetaGuid AS EventMetaGuid,
				OS.SeasonName AS SeasonName,
				EM.SeasonTeamId AS SeasonTeamId,
				(SELECT COUNT(1) FROM Tryouts TR WITH(NOLOCK)
					WHERE TR.EventMetaId = EM.EventMetaId
					AND TR.InviteStatus = 'J'
					AND TR.DeletedDate IS NULL) AS JoinedCount
			FROM #TBL_EventMeta T
			JOIN
				EventMeta EM WITH (NOLOCK) ON T.EventMetaId = EM.EventMetaId
			JOIN
				EventType ET ON ET.EventTypeId = T.EventTypeId
			LEFT JOIN
				OrgSeason OS
				ON OS.SeasonId = EM.SeasonId
			WHERE 
				 EM.DeletedDate IS NULL
				 --AND EM.EventTitle LIKE '%'+@EventTitle+'%'
				-- AND (ISNULL(@EventTypeIdFilter,0) = 0 OR ET.EventTypeId = @EventTypeIdFilter)
				-- AND (ISNULL(@ProgramTypeCodeFilter,'') = '' OR EM.ProgramTypeCode = @ProgramTypeCodeFilter)
				-- AND (ISNULL(@SeasonId,0) = 0 OR EM.SeasonId = @SeasonId)
				AND (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
				AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) + @PageSize))
			--GROUP BY 
				--T.RowNumber1, T.RowNumber, T.EventMetaId,T.OwnerOrganizationId, T.OwnerUserID, T.EventStatusId, T.EventTypeId, T.EventTitle, T.StartDate, T.EndDate, T.Location
			--	,T.AllDayFlag, T.RecurrenceRule, T.RecurrenceID, T.RecurrenceException, T.IsActive, T.AllowAddEdit, T.ProgramTemplateId, ProgramTypeName, ET.COlor, EM.EventMetaGuid, EM.SeasonTeamId,OS.SeasonName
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
		 
END;
