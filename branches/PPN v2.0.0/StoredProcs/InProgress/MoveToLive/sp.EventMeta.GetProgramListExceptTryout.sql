


/* THIS PROCEDURE IS USED TO LIST THE PROGRAM TYPE EVENTS OF USER EXCEPT TRYOUT
Created by:      Vivek Shrestha
Created Date:    1/25/2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 
Select * from EventType
Select * from EventMeta where ProgramTypeCode='benchmark' order by 1 desc

EXEC [dbo].[sp.EventMeta.GetProgramListExceptTryout]
@UserID  = 3
,@OwnerOrganizationId = 2
,@StartDate = '7/30/2015 12:00:00 AM'
,@EndDate = '8/02/2015 12:00:00 AM'
,@ShowAll  = 1
,@SelectedTeam = 0
,@IsEvaluation = 1

EXEC [dbo].[sp.EventMeta.GetProgramListExceptTryout]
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



EXEC [dbo].[sp.EventMeta.GetProgramListExceptTryout]
@SeasonIds = '51',
@OwnerOrganizationId = 2,
@SportsId = 1,
@TimeZoneIdentifier=345,
@UserId = 3
*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetProgramListExceptTryout]
(
	@EventMetaId BIGINT = 0
	,@OwnerOrganizationId INT = NULL
	,@SeasonIds	VARCHAR(100)				-- COMMA SEPERATED VALUE
	,@UserID INT = NULL
	,@SportsId INT = NULL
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
	,@IsMyAgenda BIT = 0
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

	-- inserting comma seperated value into temp table 
	SELECT 
	items
	INTO #Tmp_Seasons
	FROM [dbo].[SplitBy](@SeasonIds,',');
	
	Set @StartDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @StartDate )
	Set @EndDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier, @EndDate )

	-- Only Select Events of Type Program
	DECLARE @EventTypeId INT
	SELECT @EventTypeId = ISNULL(EventTypeId,0) from EventType where LookUpName = 'Program' AND DeletedDate IS NULL
	
	-- If @StartDate and @EndDate is null, then select @EndDate as current date and start date as 7 days before @EndDate
	IF @EndDate IS NULL
		Set @EndDate = DATEADD(SS,-1,GETUTCDATE() + 1) --GETUTCDATE() + 1 - (1/(3600*24) )
	IF @StartDate IS NULL	
		Set @StartDate = DATEADD(DY,-7,@EndDate)
		
	-- CREATING Temporary Table
	CREATE TABLE #TBL_EventMeta
			(RowNumber1 INT, RowNumber INT, EventMetaId BIGINT,OwnerOrganizationId INT , OwnerUserID INT 
			,EventStatusId INT, EventTypeId INT, EventTitle VARCHAR(100), StartDate DATETIME, EndDate DATETIME
			,Location VARCHAR(600), AllDayFlag BIT, RecurrenceRule VARCHAR(2000), RecurrenceID BIGINT, RecurrenceException VARCHAR(MAX)
			,IsActive BIT, AllowAddEdit BIT, ProgramTemplateId INT, ProgramTypeName VARCHAR(100), IsPrivate BIT, ImportanceLevel Char(1));

	IF @IsMyAgenda = 0
	BEGIN
		IF ISNULL(@EventMetaId,0) = 0
		BEGIN
			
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
				
				-- COACH IS RELEASED FROM ORGANIZTION S/HE CAN'T VIEW ANY EVENT
				IF EXISTS (SELECT 1 FROM [dbo].[OrganizationCoach] OC WITH (NOLOCK)
							INNER JOIN 
								VWTerminatedUser VTU
								ON OC.OrganizationId = VTU.OrganizationId
								AND OC.UserId = VTU.UserId
							WHERE	OC.OrganizationId = @OwnerOrganizationId
							AND OC.UserId = @UserId
							AND OC.DeletedDate IS NULL)
				BEGIN
					SELECT * FROM #TBL_EventMeta
					RETURN;
				END;
							
				
				-- IF COACH IS NOT OF THE ORGANIZATION S/HE CAN NOT VIEW ANY EVENT RELATED TO ORGANIZATION
				IF @CoachId IS NULL
				BEGIN
					SELECT * FROM #TBL_EventMeta
					RETURN;
				END;
				
				-- Checked Organization admin in parent organization also
				IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OwnerOrganizationId)) = 1 OR 
					([dbo].[Fn.AdminUserRole.check] (@UserId,@OwnerOrganizationId,'NAME')) = 'Org_Admin'
				-- organization admin and organization Executive Role
				BEGIN
				
					IF ISNULL(@SelectedTeam,0) = 0
					BEGIN
					 print 'org coach'
						INSERT INTO #TBL_EventMeta
						( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
						,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
							--,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
							,dbo.[Fn.EventLocation.Get] (E.EventMetaId) AS Location
							,cast(ISNULL(E.[AllDayFlag],1) as BIT) AS AllDayFlag
							,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
							,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
							,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
							,CAST(ISNULL(E.[IsActive],1) AS BIT) AS IsActive
							, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
							,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
							,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
							,ISNULL(E.IsPrivate, 1) AS IsPrivate
							,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
						FROM 
							[dbo].[EventMeta] E  WITH(NOLOCK)
						LEFT JOIN
							[dbo].[ProgramType] PT WITH(NOLOCK) 
							ON E.EventTypeId = PT.EventTypeId 
							AND E.ProgramTypeCode = PT.ProgramTypeCode
							AND PT.DeletedDate IS NULL
							
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND  E.OwnerOrganizationId = @OwnerOrganizationId
							AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND (ISNULL(@SelectedTeam,0) = 0 OR E.SeasonTeamId = @SelectedTeam)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND (ISNULL(PT.IsEvaluationRequired,0) = (CASE WHEN @IsEvaluation IS NULL 
															THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END))
							AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
							AND (E.DeletedDate IS NULL)									
							
				
					--	select * from #TBL_EventMeta;
						

						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
		
						/*-- SELECTING USER INVOLVED SEASON TEAM
						-- IF USER IS COACH
						INSERT INTO #TMP_UserTeam (SeasonTeamId)
						SELECT SeasonTeamId 
						FROM 
							[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrganizationCoach] OC WITH (NOLOCK)
							ON STC.CoachId = OC.CoachId			
						WHERE 
							STC.DeletedDate IS NULL
							AND OC.UserId = @UserId
							AND OC.OrganizationId = @OwnerOrganizationId;*/
						
						-- Insert event of User
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate,Location
						,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
							,(dbo.[Fn.EventLocation.Get] (E.EventMetaId)) AS Location
							,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
							,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
							,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
							,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
							,ISNULL(E.[IsActive],1) AS IsActive
							, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
							,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
							,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
							,E.IsPrivate AS IsPrivate
							,E.ImportanceLevel AS ImportanceLevel
						FROM 
							[dbo].[EventMeta] E WITH (NOLOCK)
						INNER JOIN
							(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
								WHERE ((InviteeCode = @CoachId AND InviteeType = 'C') 
								OR (InviteeCode IN (SELECT SeasonTeamId 
														FROM [dbo].[OrgSeasonTeam]
														WHERE OrganizationId = @OwnerOrganizationId
														--AND RosterStatus ='A'
														AND DeletedDate IS NULL) AND InviteeType = 'T') )
								AND DeletedDate IS NULL
								GROUP BY EventMetaId) EI 
							ON E.EventMetaId = EI.EventMetaId
						LEFT JOIN
							[dbo].[ProgramType] PT WITH(NOLOCK) 
							ON E.EventTypeId = PT.EventTypeId 
							AND E.ProgramTypeCode = PT.ProgramTypeCode
							AND PT.DeletedDate IS NULL
							
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
							AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
															THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
							AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
							AND (E.DeletedDate IS NULL)
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							
							
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
						
						-- Insert event INVITED AS COACH
						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate
						,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
							,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
							,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
							,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
							,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
							,ISNULL(E.[IsActive],1) AS IsActive
							, [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId) AS AllowAddEdit
							,ISNULL(E.[ProgramTemplateId], 0) AS ProgramTemplateId
							,ISNULL(PT.[ProgramTypeName],'') AS ProgramTypeName
							,E.IsPrivate AS IsPrivate
							,E.ImportanceLevel AS ImportanceLevel
						FROM 
							[dbo].[EventMeta] E WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventCoach] EC WITH (NOLOCK)
							ON E.EventMetaId = EC.EventMetaId
						LEFT JOIN
							[dbo].[ProgramType] PT WITH(NOLOCK) 
							ON E.EventTypeId = PT.EventTypeId 
							AND E.ProgramTypeCode = PT.ProgramTypeCode
							AND PT.DeletedDate IS NULL
							
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
							AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
															THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
							AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
							AND EC.CoachId = @CoachId
							AND (E.DeletedDate IS NULL)
							AND EC.DeletedDate IS NULL
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							

						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
					END;
						-- END OF SEASONTEAMID = 0
					ELSE
						BEGIN 
							-- SELECTING TEAM EVENT ONLY
							INSERT INTO #TBL_EventMeta
							( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
							,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
								,(dbo.[Fn.EventLocation.Get] (E.EventMetaId)) AS Location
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
							FROM 
								[dbo].[EventMeta] E  WITH(NOLOCK)
							LEFT JOIN
								[dbo].[ProgramType] PT WITH(NOLOCK) 
								ON E.EventTypeId = PT.EventTypeId 
								AND E.ProgramTypeCode = PT.ProgramTypeCode
								AND PT.DeletedDate IS NULL
								
							WHERE 
								E.OwnerOrganizationId = @OwnerOrganizationId
								AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
								AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
										AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
								AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
								AND  E.SeasonTeamId = @SelectedTeam
								AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
								AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
								AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
								AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
								AND (E.DeletedDate IS NULL)
						
						
							
							SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;	
							
							/*
							-- SELECTING EVENT OF SELECTED SEASONS COACH CREATED EVENTS
							INSERT INTO #TBL_EventMeta
							( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
							,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
								,E.IsPrivate AS IsPrivate
								,E.ImportanceLevel AS ImportanceLevel
							FROM 
								[dbo].[EventMeta] E  WITH (NOLOCK) 
							INNER JOIN
								[dbo].[OrganizationCoach] OC WITH (NOLOCK)
								ON E.OwnerUserId = OC.UserId
								AND E.OwnerOrganizationId = OC.OrganizationId
							LEFT JOIN
								[dbo].[ProgramType] PT WITH (NOLOCK) 
								ON E.EventTypeId = PT.EventTypeId 
								AND E.ProgramTypeCode = PT.ProgramTypeCode
								AND PT.DeletedDate IS NULL
								
							WHERE 
								E.OwnerOrganizationId = @OwnerOrganizationId
								AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
								AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
										AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
								AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
								AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
								AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
								AND E.SeasonTeamId = @SelectedTeam
								AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
								AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
								AND (E.DeletedDate IS NULL)
								AND OC.DeletedDate IS NULL
								AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
						
							
							UPDATE 
								#TBL_EventMeta
							SET RowNumber = @MaxNumber + RowNumber1
							WHERE ISNULL(RowNumber,0) = 0;
							
							SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta; */							
							
							-- Insert event of User
							INSERT INTO #TBL_EventMeta
							( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
							,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
								,E.IsPrivate AS IsPrivate
								,E.ImportanceLevel AS ImportanceLevel
							FROM 
								[dbo].[EventMeta] E WITH (NOLOCK)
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
								
							WHERE 
								(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
								AND (E.OwnerOrganizationId = @OwnerOrganizationId)
								AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
								AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
								AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
								AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
								AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
								AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
								AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
								AND (E.DeletedDate IS NULL)									
								AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
								
								
							UPDATE 
								#TBL_EventMeta
							SET RowNumber = @MaxNumber + RowNumber1
							WHERE ISNULL(RowNumber,0) = 0;
							
							
						END;	
						-- END OF SEASON TEAM SELECTED 
				
				END;
					-- END FOR Org ADMIN and Executive Role	
				ELSE -- COACH DO NOT HAVE ADMIN ROLE
					
					BEGIN
						print 'reached1'
						IF ISNULL(@SelectedTeam,0) = 0
							BEGIN
								INSERT INTO #TBL_EventMeta
								( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel	
								FROM 
									[dbo].[EventMeta] E  WITH(NOLOCK)
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL
									
								WHERE 
									E.OwnerOrganizationId = @OwnerOrganizationId
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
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
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
									AND (E.DeletedDate IS NULL)
									
						
						
								SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
				
								/*-- SELECTING USER INVOLVED SEASON TEAM
								-- IF USER IS COACH
								INSERT INTO #TMP_UserTeam (SeasonTeamId)
								SELECT SeasonTeamId 
								FROM 
									[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
								INNER JOIN
									[dbo].[OrganizationCoach] OC WITH (NOLOCK)
									ON STC.CoachId = OC.CoachId			
								WHERE 
									STC.DeletedDate IS NULL
									AND OC.UserId = @UserId
									AND OC.OrganizationId = @OwnerOrganizationId;*/
								
								-- Insert event of User
								INSERT INTO #TBL_EventMeta
								( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel
								FROM 
									[dbo].[EventMeta] E WITH (NOLOCK)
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
									
								WHERE 
									(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
									AND (E.OwnerOrganizationId = @OwnerOrganizationId)
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END )
									AND (E.DeletedDate IS NULL)
									AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
									

								UPDATE 
									#TBL_EventMeta
								SET RowNumber = @MaxNumber + RowNumber1
								WHERE ISNULL(RowNumber,0) = 0;
								
								-- SELECT ORGANIZATION EVENTS FOR COACH
								SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
								INSERT INTO #TBL_EventMeta
								( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel
								FROM 
									[dbo].[EventMeta] E  WITH(NOLOCK)
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL
									
								WHERE 
									(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
									AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND (E.OwnerOrganizationId = @OwnerOrganizationId)
									AND (E.OwnerUserId = @UserId 
										OR (E.OwnerOrganizationId IN (SELECT OC.OrganizationId FROM 
															[dbo].[OrganizationCoach] OC WITH (NOLOCK)
														--INNER JOIN
														--	VWOrgUserLatestStatus VUL
														--	ON OC.OrganizationId = VUL.OrganizationId
														--	AND OC.UserId = VUL.UserId
														--WHERE OC.UserId = @UserID AND VUL.UserStatusId NOT IN (Select StatusId FROM
														--ContractStatus WHERE UseFor ='userstatus' AND LookupName ='releasedUserstatus')
														Where OC.DeletedDate IS NULL)))
									AND E.IsOrganizationEvent = 1
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																					THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
									AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
									AND (E.DeletedDate IS NULL)
									AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)

									UPDATE #TBL_EventMeta
									SET RowNumber = @MaxNumber + RowNumber1
									WHERE ISNULL(RowNumber,0) = 0;
								
								-- Insert event INVITED AS COACH
								SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
								INSERT INTO #TBL_EventMeta
								( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel
								FROM 
									[dbo].[EventMeta] E WITH (NOLOCK)
								INNER JOIN
									[dbo].[EventCoach] EC WITH (NOLOCK)
									ON E.EventMetaId = EC.EventMetaId
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL
									
								WHERE 
									(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
									AND (E.OwnerOrganizationId = @OwnerOrganizationId)
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END )
									AND EC.CoachId = @CoachId
									AND (E.DeletedDate IS NULL)
									AND EC.DeletedDate IS NULL
									AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
									
									
								UPDATE 
									#TBL_EventMeta
								SET RowNumber = @MaxNumber + RowNumber1
								WHERE ISNULL(RowNumber,0) = 0;
								
							END;
							-- END OF SEASONTEAMID = 0
						ELSE -- CASE OF SEASON TEAM SELECTED
							BEGIN
								-- SELECTING TEAM EVENT ONLY
								INSERT INTO #TBL_EventMeta
								( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel
								FROM 
									[dbo].[EventMeta] E  WITH(NOLOCK)
								LEFT JOIN
									[dbo].[ProgramType] PT WITH(NOLOCK) 
									ON E.EventTypeId = PT.EventTypeId 
									AND E.ProgramTypeCode = PT.ProgramTypeCode
									AND PT.DeletedDate IS NULL
									
								WHERE 
									E.OwnerOrganizationId = @OwnerOrganizationId
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND  E.SeasonTeamId = @SelectedTeam
									AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
									AND (E.DeletedDate IS NULL)
									
								
								/*SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;	
								
								-- SELECTING EVENT OF SELECTED SEASONS COACH CREATED EVENTS
								SELECT
									(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
									,ISNULL(E.[EventMetaId],0) AS EventMetaId
									,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
									,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
									,(SELECT UserName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerUserName
									,(SELECT FirstName +'  '+LastName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerFullName
									,ISNULL(E.[EventTypeId],0) AS EventTypeId
									,ISNULL(E.[EventTitle],'') AS EventTitle
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
									,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
									--,ISNULL(E.[EventTimeZone],'') AS EventTimeZone
									,ISNULL(E.[AllDayFlag],1) AS AllDayFlag
									,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
									,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
									,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
									,ISNULL(E.[Description],'') AS [Description]
									,ISNULL(E.[Remarks],'') AS Remarks
									,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
									,ISNULL(E.[IsTeamEvent],1) AS IsTeamEvent
									,ISNULL(E.[EventStatusId],0) AS EventStatusId
									,ISNULL(E.[CheckAttendance],1) AS CheckAttendance
									,ISNULL(E.[IsActive],1) AS IsActive
									,ISNULL(E.[CreatedBy],0) AS CreatedBy
									,ISNULL(E.[DeletedBy],0) AS DeletedBy
									,ISNULL(CONVERT(VARCHAR(10),E.[DeletedDate],1),'') AS DeletedDate
									--,ISNULL(E.[IsPublicEvent],1) AS IsPublicEvent
									,ISNULL(E.[IsFeeRequired],1) AS IsFeeRequired
									,ISNULL(E.[IsSignUpRequired],1) AS IsSignUpRequired
									,ISNULL(E.[SignUpDueDate],'') AS SignUpDueDate
									,ISNULL(E.[IsPublished],1) AS IsPublished
									--,ISNULL(CONVERT(VARCHAR(10),E.[PublishedDate],1),'') AS PublishedDate
									,ISNULL(E.[FeeAmount],0.0) AS FeeAmount
									,ISNULL(E.[MaxMemberAllowed],0) AS MaxMemberAllowed
									,ISNULL(E.[ReminderTime],'') AS ReminderTime
									--,ISNULL(E.[IsOrganizationEvent],1) AS IsOrganizationEvent
									,ISNULL(E.[WaitingListAllowed],1) AS WaitingListAllowed
									,ISNULL(E.[VisibilityFlag],1) AS VisibilityFlag
									,ISNULL(E.[ReminderFlag],1) AS ReminderFlag
									, (SELECT  [dbo].[Fn.EventInvitee.Get] (E.EventMetaId)) AS EventAttendees 
									,(select  [dbo].[Fn.EventCoach.Get] (E.EventMetaId)) AS Coaches
									, CAST((CASE WHEN @UserId = E.OwnerUserID THEN 1 ELSE 0 END) AS BIT) AS AllowAddEdit
									,ISNULL(E.[Opponent],'') AS Opponent
									,ISNULL(E.[SeasonTeamId],0) AS Team				
								FROM 
									[dbo].[EventMeta] E  WITH (NOLOCK) 
								INNER JOIN
									[dbo].[OrganizationCoach] OC WITH (NOLOCK)
									ON E.OwnerUserId = OC.UserId
								INNER JOIN
									[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
									ON OC.CoachId = STC.CoachId
								WHERE 
									E.OwnerOrganizationId = @OwnerOrganizationId
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate)
											AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
									AND (E.DeletedDate IS NULL)
									AND STC.DeletedDate IS NULL;
								
								UPDATE 
									#TBL_EventMeta
								SET RowNumber = @MaxNumber + RowNumber1
								WHERE ISNULL(RowNumber,0) = 0;
								*/
								SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;							
								
								-- Insert event Invited for User
								INSERT INTO #TBL_EventMeta
								( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
								,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
									,E.IsPrivate AS IsPrivate
									,E.ImportanceLevel AS ImportanceLevel
								FROM 
									[dbo].[EventMeta] E WITH (NOLOCK)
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
									
								WHERE 
									(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
									AND (E.OwnerOrganizationId = @OwnerOrganizationId)
									AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
									AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
									AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
									AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
									AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
									AND E.IsSignUpRequired = (CASE WHEN ISNULL(@IsSignUpRequired,0) = 0 THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
									AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
									AND (E.DeletedDate IS NULL)
									AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
									

								UPDATE 
									#TBL_EventMeta
								SET RowNumber = @MaxNumber + RowNumber1
								WHERE ISNULL(RowNumber,0) = 0;
							END;	
							-- END OF SEASON TEAM SELECTED

						-- SELECT ORGANIZATION EVENTS FOR COACH
						/*INSERT INTO #TBL_EventMeta
						( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
						,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
							,E.IsPrivate AS IsPrivate
							,E.ImportanceLevel AS ImportanceLevel
						FROM 
							[dbo].[EventMeta] E  WITH(NOLOCK)
						LEFT JOIN
							[dbo].[ProgramType] PT WITH(NOLOCK) 
							ON E.EventTypeId = PT.EventTypeId 
							AND E.ProgramTypeCode = PT.ProgramTypeCode
							AND PT.DeletedDate IS NULL
							
						WHERE 
							(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (E.OwnerUserId = @UserId */
								/*OR (E.OwnerOrganizationId IN (SELECT OrganizationId from [dbo].[OrganizationCoach] OC WITH (NOLOCK)
															WHERE OC.UserId = @UserId
															AND OC.DeletedDate IS NULL
															))*/ 
															/*AND E.IsOrganizationEvent = 1)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																			THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
							AND (E.DeletedDate IS NULL)
							AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)

							UPDATE #TBL_EventMeta
							SET RowNumber = @MaxNumber + RowNumber1
							WHERE ISNULL(RowNumber,0) = 0;*/
					END;
						
			END;
			-- END OF COACH SECTION
			-- IF PLAYER IS SELECTING ownerOrganizationid will be null
			ELSE IF ISNULL(@OwnerOrganizationId,0) = 0  AND ISNULL(@UserId,0) <> 0 
			BEGIN
			-- Sports Id Should not be null for player (have to check)
				IF ISNULL(@SelectedTeam,0) = 0
				BEGIN
				
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						
					WHERE 
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND (E.OwnerUserId = @UserId 
							OR E.SeasonTeamID IN (SELECT SeasonTeamId 
													FROM VWUserCurrentSeason WHERE UserId = @UserId))
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
							
											
					/*-- SELECTING USER INVOLVED SEASON TEAM
					-- IF USER IS PLAYER
					SELECT SeasonTeamId 
					INTO #TMP_UserTeam
					FROM 
						[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
					INNER JOIN
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON OSTR.PlayerId = OP.PlayerId			
					WHERE 
						OSTR.DeletedDate IS NULL
						AND OP.UserId = @UserId;*/
						
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					
					SELECT EventMetaId into #Tmp_InvitedEventsPlayer FROM [dbo].[EventInvitees]  WITH (NOLOCK)
					WHERE ((InviteeCode IN (SELECT PlayerId FROM [dbo].[OrgPlayer] WITH (NOLOCK)
												WHERE UserId = @UserId) AND InviteeType = 'P') 
						OR (InviteeCode IN (SELECT SeasonTeamId 
												FROM VWUserCurrentSeason WHERE UserId = @UserId) AND InviteeType = 'T') ) 
					AND DeletedDate IS NULL
					GROUP BY EventMetaId
					
					-- Insert event of User
					INSERT INTO #TBL_EventMeta
					( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E WITH (NOLOCK)
					INNER JOIN
						#Tmp_InvitedEventsPlayer T ON E.EventMetaId = T.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
					WHERE 
						E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
						AND (ISNULL(E.SeasonId,0) = 0 OR E.SeasonId IN (SELECT SeasonId FROM VWCurrentSeason)) /*TO CHECK ACTIVE/CURRENT ALL SEASON */
						AND (ISNULL(E.OwnerOrganizationId,0) = 0
							OR E.OwnerOrganizationId IN (SELECT OrganizationId  FROM VWUserActiveOrg WHERE UserId = @UserId) )
												/*TO CHECK ACTIVE ORG OF USER (NOT RELEASED)*/
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)					
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = @MaxNumber + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
					
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					
					-- SELECT EVENTS OF THE PLAYER ORGANIZATIONS WHERE ISORGANIZATIONEVENT IS TRUE
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						
					WHERE 
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) = 0 OR E.SeasonId IN (SELECT SeasonId FROM VWCurrentSeason)) /*TO CHECK ACTIVE/CURRENT ALL SEASON */
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND (E.OwnerUserId = @UserId 
							OR (E.OwnerOrganizationId IN (SELECT OrganizationId from VWUserActiveOrg 
														WHERE UserId = @UserId)) AND E.IsOrganizationEvent = 1)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
						AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
							
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = @MaxNumber + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
					
					-- FOR USER JOINED FROM PUBLIC URL
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					
					-- FOR USER JOINED FROM PUBLIC URL
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					INNER JOIN
						[dbo].[EventSubscribe] ES WITH (NOLOCK)
						ON E.EventMetaId = ES.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						
					WHERE 
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) = 0
							OR E.SeasonId IN (SELECT SeasonId FROM VWCurrentSeason) )
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND ES.UserId = @UserId 
						AND ES.DeletedDate IS NULL	
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
						AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
							
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = @MaxNumber + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
				END;
				ELSE -- SEASON TEAM IS SELECTED
				BEGIN
					-- CASE OF TEAM EVETN
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						
					WHERE 
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) = 0
							OR E.SeasonId IN (SELECT SeasonId FROM VWUserCurrentSeason WHERE UserId = @UserId) )
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND E.SeasonTeamId = @SelectedTeam						
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
							
											
					/*-- SELECTING USER INVOLVED SEASON TEAM
					-- IF USER IS PLAYER
					SELECT SeasonTeamId 
					INTO #TMP_UserTeam
					FROM 
						[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
					INNER JOIN
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON OSTR.PlayerId = OP.PlayerId			
					WHERE 
						OSTR.DeletedDate IS NULL
						AND OP.UserId = @UserId;*/
						
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					
					-- IF IS INVITED
					INSERT INTO #TBL_EventMeta
					( RowNumber1, RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E WITH (NOLOCK)
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						
					INNER JOIN
						(SELECT EventMetaId FROM [dbo].[EventInvitees]  WITH (NOLOCK)
						WHERE InviteeCode = @SelectedTeam
						AND InviteeType = 'T'  
						AND DeletedDate IS NULL) EI
						ON E.EventMetaId = EI.EventMetaId
					WHERE 
						E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
						AND (ISNULL(E.SeasonId,0) = 0
							OR E.SeasonId IN (SELECT SeasonId FROM VWCurrentSeason) )
						AND (ISNULL(E.OwnerOrganizationId,0)= 0
							OR E.OwnerOrganizationId IN (SELECT OrganizationId  FROM VWUserActiveOrg WHERE UserId = @UserId) )
														/*TO CHECK ACTIVE ORG OF USER (NOT RELEASED)*/
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
						AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)					
						AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = @MaxNumber + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
					
					-- FOR USER JOINED FROM PUBLIC URL
					SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
					
					-- FOR USER JOINED FROM PUBLIC URL
					INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					INNER JOIN
						[dbo].[EventSubscribe] ES WITH (NOLOCK)
						ON E.EventMetaId = ES.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL
						
					WHERE 
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) = 0
							OR E.SeasonId IN (SELECT SeasonId FROM VWCurrentSeason) )
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
						AND ES.UserId = @UserId 
						AND ES.DeletedDate IS NULL	
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																		THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
						AND E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
							
					UPDATE 
						#TBL_EventMeta
					SET RowNumber = @MaxNumber + RowNumber1
					WHERE ISNULL(RowNumber,0) = 0;
											
					
				END;
				
			END;			
			-- END OF PLAYER SECTION	
			
		END;
	END;
		
		IF @IsMyAgenda = 1
		-- to list event that shows in myagenda
		BEGIN
			-- FOR COACH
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
				
				-- IF COACH IS EXPIRED OR RELEASED S/HE CAN NOT VIEW ANY EVENT RELATED TO ORGANIZATION
				IF @CoachId IS NULL
				BEGIN
					RETURN;
				END;
					
					
				INSERT INTO #TBL_EventMeta
				( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
				,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
					,E.IsPrivate AS IsPrivate
					,E.ImportanceLevel AS ImportanceLevel
				FROM 
					[dbo].[EventMeta] E  WITH(NOLOCK)
				LEFT JOIN
					[dbo].[ProgramType] PT WITH(NOLOCK) 
					ON E.EventTypeId = PT.EventTypeId 
					AND E.ProgramTypeCode = PT.ProgramTypeCode
					AND PT.DeletedDate IS NULL
					
				WHERE 
					(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
					AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
					AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
							AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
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
					AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
																	THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
					AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
					AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
					AND (E.DeletedDate IS NULL)
				
				-- ONLY ACCEPTED/SIGNUPED EVENT	
				INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					INNER JOIN
						(SELECT ISNULL(IA.EventMetaId, EI.EventMetaId) AS EventMetaId
						FROM 
							[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						LEFT JOIN
							[dbo].[EventInvitees] EI WITH (NOLOCK)
							ON IA.EventInviteesId = EI.EventInviteesId
							AND EI.DeletedDate IS NULL
						WHERE
							IA.UserId = @UserId
							AND (IsSignUped = 1 OR AcceptEvent = 1)
							AND IA.DeletedDate IS NULL) IA
						ON E.EventMetaId = IA.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL	
					WHERE
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND ISNULL(E.SeasonId,0) IN (CASE WHEN ISNULL(@SeasonIds,'') = '' THEN 0 ELSE (SELECT items FROM #Tmp_Seasons) END)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)	
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
														THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
			END;		
			
			-- FOR PLAYER
			IF ISNULL(@OwnerOrganizationId,0) = 0  AND ISNULL(@UserId,0) <> 0
			BEGIN					
				INSERT INTO #TBL_EventMeta
				( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
				,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName, IsPrivate, ImportanceLevel)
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
					,E.IsPrivate AS IsPrivate
					,E.ImportanceLevel AS ImportanceLevel
				FROM 
					[dbo].[EventMeta] E  WITH(NOLOCK)
				LEFT JOIN
					[dbo].[ProgramType] PT WITH(NOLOCK) 
					ON E.EventTypeId = PT.EventTypeId 
					AND E.ProgramTypeCode = PT.ProgramTypeCode
					AND PT.DeletedDate IS NULL
					
				WHERE 
					(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
					AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
							AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
					AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
					AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
					AND (E.OwnerUserId = @UserId 
						OR E.SeasonTeamID IN (SELECT SeasonTeamId 
												FROM VWUserCurrentSeason WHERE UserId = @UserId))
					AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
					AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
													THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
					AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
					AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
							AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
					AND (E.DeletedDate IS NULL)
				
				-- ONLY ACCEPTED/SIGNUPED EVENT	
				INSERT INTO #TBL_EventMeta
					( RowNumber, EventMetaId,OwnerOrganizationId, OwnerUserID, EventStatusId, EventTypeId, EventTitle, StartDate, EndDate, Location
					,AllDayFlag, RecurrenceRule, RecurrenceID, RecurrenceException, IsActive, AllowAddEdit, ProgramTemplateId, ProgramTypeName,IsPrivate, ImportanceLevel)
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
						,E.IsPrivate AS IsPrivate
						,E.ImportanceLevel AS ImportanceLevel
					FROM 
						[dbo].[EventMeta] E  WITH(NOLOCK)
					INNER JOIN
						(SELECT ISNULL(IA.EventMetaId, EI.EventMetaId) AS EventMetaId
						FROM 
							[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						LEFT JOIN
							[dbo].[EventInvitees] EI WITH (NOLOCK)
							ON IA.EventInviteesId = EI.EventInviteesId
							AND EI.DeletedDate IS NULL
						WHERE
							IA.UserId = @UserId
							AND (IsSignUped = 1 OR AcceptEvent = 1)
							AND IA.DeletedDate IS NULL) IA
						ON E.EventMetaId = IA.EventMetaId
					LEFT JOIN
						[dbo].[ProgramType] PT WITH(NOLOCK) 
						ON E.EventTypeId = PT.EventTypeId 
						AND E.ProgramTypeCode = PT.ProgramTypeCode
						AND PT.DeletedDate IS NULL	
					WHERE
						(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
						AND (ISNULL(E.SeasonId,0) = 0
							OR E.SeasonId IN (SELECT SeasonId FROM VWCurrentSeason) )
						AND (ISNULL(E.OwnerOrganizationId,0) = 0
							OR E.OwnerOrganizationId IN (SELECT OrganizationId  FROM VWUserActiveOrg WHERE UserId = @UserId) )
														/*TO CHECK ACTIVE ORG OF USER (NOT RELEASED)*/
						AND (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) = (CASE WHEN ISNULL(@SportsId,0) = 0 THEN (CASE WHEN E.OwnerOrganizationId IS NOT NULL THEN (SELECT DefaultSportsId 
							FROM [dbo].[OrganizationInfo] WITH (NOLOCK) WHERE OrganizationId = E.OwnerOrganizationId)
							ELSE ISNULL(@SportsId,0) END) ELSE @SportsId END)
						AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate)
								AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate OR @EndDate BETWEEN E.StartDate AND E.EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )
						AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)	
						AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0) = 0 THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
						AND (ISNULL(PT.IsEvaluationRequired,0)) = (CASE WHEN @IsEvaluation IS NULL 
														THEN (ISNULL(PT.IsEvaluationRequired,0)) ELSE @IsEvaluation END)
						AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
						AND E.IsPrivate = (CASE WHEN ISNULL(@IsPrivate,0) = 0 THEN E.IsPrivate ELSE @IsPrivate END) 
								AND E.OwnerUserId = (CASE WHEN @IsPrivate = 1 THEN @UserId ELSE E.OwnerUserId END)
						AND (E.DeletedDate IS NULL)
			END;
			
		END;
		
	SELECT * INTO #Tbl_EventMeta1 FROM  #Tbl_EventMeta where 1 = 0;
		
	IF @IsEvaluation = 1
	BEGIN
		insert into #Tbl_EventMeta1 
		select * from #Tbl_EventMeta where ProgramTypeName <> '';
		
			
	END;
	ELSE
	BEGIN
		INSERT into #Tbl_EventMeta1 
		select * from #Tbl_EventMeta;
	END;
		
	-- SELECTING DATA FROM TEMP TABLE 
	SELECT 
		T.*, 
		ET.EventTypeName AS EventType,
		ET.Color AS Color, 
		EM.EventMetaGuid AS EventMetaGuid,
		OS.SeasonName AS SeasonName,
		--EM.SeasonTeamId AS SeasonTeamId,
		COUNT(TR.UserId) AS JoinedCount
	FROM #TBL_EventMeta1 T
	JOIN
		EventMeta EM WITH (NOLOCK) ON T.EventMetaId = EM.EventMetaId
	JOIN
		EventType ET ON ET.EventTypeId = T.EventTypeId
	LEFT JOIN
		[dbo].[EventUnSubscribe] EU WITH (NOLOCK)
		ON EM.EventMetaId = EU.EventMetaId
		AND EU.UserId = @UserId
		AND EU.IsUnSubscribed = 1
		AND EU.DeletedDate IS NULL
	LEFT JOIN
		Tryouts TR WITH(NOLOCK) ON TR.EventMetaId = EM.EventMetaId
		AND TR.DeletedDate IS NULL
		AND TR.InviteStatus = 'J'
	LEFT JOIN
		[dbo].[OrgSeason] OS WITH (NOLOCK)
		ON OS.SeasonId = EM.SeasonId
	WHERE 
		ET.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND EU.EventUnSubscribeId IS NULL
		AND ((ISNULL(@ProgramType,'') = '') OR (EM.ProgramTypeCode = @ProgramType))
		AND EM.ProgramTypeCode <> 'TRYOUT'
		AND
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	GROUP BY 
		T.RowNumber1, T.RowNumber, T.EventMetaId,T.OwnerOrganizationId, T.OwnerUserID, T.EventStatusId, T.EventTypeId, T.EventTitle, T.StartDate, T.EndDate, T.Location
		,T.AllDayFlag, T.RecurrenceRule, T.RecurrenceID, T.RecurrenceException, T.IsActive, T.AllowAddEdit, T.ProgramTemplateId, ProgramTypeName, ET.COlor, EM.EventMetaGuid, EM.SeasonTeamId, T.IsPrivate, T.ImportanceLevel, ET.EventTypeName, OS.SeasonName
	 -- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_EventMeta1

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

	DROP TABLE #TBL_EventMeta1;
		 
END
