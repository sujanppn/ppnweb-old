/*
Created by:      Manoj
Created Date:    04-JUN-2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 
EXEC [dbo].[sp.EventMetaMobile.Get_V2]
@UserID  = 3
,@EventStatusId = NULL
,@IsFeeRequired  = NULL
,@EventMetaId  = 0
,@OwnerOrganizationId  = null
,@TimeZoneIdentifier = 'Nepal Standard Time'
,@EventTypeId  = NULL
,@IsSignUpRequired  = NULL
,@ShowAll  = 1

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventMetaMobile.Get_v2]
(
	@EventMetaId INT = 0
	,@OwnerOrganizationId INT = NULL
	,@UserID INT = NULL
	,@UserName VARCHAR = NULL
	,@EventTypeId INT = NULL
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@EventStatusId INT= NULL
	,@IsFeeRequired BIT = NULL
	,@IsPersonalEvent BIT = NULL
	,@IsSignUpRequired BIT = NULL	
	,@SelectedTeam INT = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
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
	DECLARE @CoachId INT;
	
	--=== Adding 23Hrs:59Min:59Sec
	Set @EndDate += 1-(1/86400);


	-- converting local Time Zone to the UTC
	SET @StartDate =  [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@StartDate );
	SET @EndDate =  [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (@TimeZoneIdentifier,@EndDate );
	
	BEGIN
		
	-- TEMPORARY TABLE 		
	CREATE TABLE #TBL_EventMeta
	(RowNumber1 INT, RowNumber INT, EventMetaId BIGINT, EventTitle VARCHAR(500), Description VARCHAR(MAX), EventType VARCHAR(500)
	,AllDayFlag BIT, StartDate VARCHAR(12), EndDate VARCHAR(12),StartTime VARCHAR(12), EndTime VARCHAR(12), RepeatFrequency VARCHAR(5000)
	,Location VARCHAR(600), ReminderTime VARCHAR(50),IsActive BIT, AllowAddEdit BIT, IsSignUpRequired BIT
	, EventMetaGUID VARCHAR(50), IsInvited BIT, EventAcceptedFlag BIT, CanExecute BIT, ProgramTypeCode VARCHAR(30));
	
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
				IF ISNULL(@SelectedTeam,0) = 0
					BEGIN
						INSERT INTO #TBL_EventMeta
						( RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E  WITH(NOLOCK) 
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND  E.OwnerOrganizationId = @OwnerOrganizationId
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND (ISNULL(@SelectedTeam,0) = 0 OR E.SeasonTeamId = @SelectedTeam)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND (E.DeletedDate IS NULL);
				
			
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
						( RowNumber1, RowNumber, EventMetaId)
						SELECT	DISTINCT
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,0 AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E WITH (NOLOCK)
						INNER JOIN
							EventInvitees EI 
							ON EI.EventMetaId = E.EventMetaId
							
							/*(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
								WHERE ((InviteeCode = @CoachId AND InviteeType = 'C') 
								OR (InviteeCode IN (SELECT SeasonTeamId 
														FROM [dbo].[OrgSeasonTeam]
														WHERE OrganizationId = @OwnerOrganizationId
														AND DeletedDate IS NULL) AND InviteeType = 'T') )
								AND DeletedDate IS NULL
								GROUP BY EventMetaId) EI 
							ON E.EventMetaId = EI.EventMetaId*/
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND (E.DeletedDate IS NULL)
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							AND ((EI.InviteeCode = @CoachId AND EI.InviteeType = 'C') 
								OR (EI.InviteeCode IN (SELECT SeasonTeamId 
														FROM [dbo].[OrgSeasonTeam]
														WHERE OrganizationId = @OwnerOrganizationId
														--AND OST. RosterStatus ='A'
														AND DeletedDate IS NULL) AND EI.InviteeType = 'T'))
							AND EI.DeletedDate IS NULL
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
						
						-- Insert event INVITED AS COACH
						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,0 AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventCoach] EC WITH (NOLOCK)
							ON E.EventMetaId = EC.EventMetaId
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND EC.CoachId = @CoachId
							AND (E.DeletedDate IS NULL)
							AND EC.DeletedDate IS NULL
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
						
						/*--================
						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
						--===== INSERTING DATA FROM THE USER UNAVAILABLE NOTES ======= '9223372036854775807' is bitInt Max size
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId, EventTitle, Description, EventType, AllDayFlag, StartDate, EndDate, StartTime,
						EndTime, RepeatFrequency, Location, ReminderTime)
						SELECT 
							(ROW_NUMBER() OVER(ORDER BY UU.[UserUnavailableId]))  AS RowNumber1
							,0 AS RowNumber
							, (9223372036854775807 - UU.UserUnavailableId) AS EventMetaId
							, (SELECT AvailState FROM [dbo].[AvailableState] WITH (NOLOCK) WHERE AvailableId = UU.AvailableId) AS EventTitle
							,UU.Remarks AS Description
							, 'Other' AS EventType
							, '' AS AlldayFlag
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),101) AS StartDate
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),101) AS EndDate
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),108) AS StartTime
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),108) AS EndTime
							,'' AS RepeatFrequency
							,'' AS Location
							,'' AS ReminderTime	
						FROM [dbo].[UserUnavailableNote] UU
						WHERE (ISNULL(@UserId,0) = 0 OR UserId = @UserId)
						AND (ISNULL(@StartDate,'') = '' OR FromDate BETWEEN @StartDate AND @EndDate OR ToDate BETWEEN @StartDate AND @EndDate
								OR (FromDate < @StartDate AND ToDate > @EndDate) )
						
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;*/
						
					END;
					-- END OF SEASONTEAMID = 0
				ELSE
					BEGIN
						-- SELECTING TEAM EVENT ONLY
						INSERT INTO #TBL_EventMeta
						( RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E  WITH(NOLOCK) 
						WHERE 
							E.OwnerOrganizationId = @OwnerOrganizationId
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND  E.SeasonTeamId = @SelectedTeam
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND (E.DeletedDate IS NULL);
						
						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;	
						
						-- SELECTING EVENT OF SELECTED SEASONS COACH CREATED EVENTS
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,0 AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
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
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND (E.DeletedDate IS NULL)
							AND STC.DeletedDate IS NULL
							AND OC.DeletedDate IS NULL;
						
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
						
						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;							
						
						-- Insert event of User
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,0 AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventInvitees] EI WITH (NOLOCK)
							ON E.EventMetaId = EI.EventMetaId
							/*(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
								WHERE  InviteeCode = @SelectedTeam
								AND InviteeType = 'T'
								AND DeletedDate IS NULL
							)  EI*/
							
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND (E.DeletedDate IS NULL)									
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							AND EI.InviteeCode = @SelectedTeam
							AND EI.InviteeType = 'T'
							AND EI.DeletedDate IS NULL
							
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
				IF ISNULL(@SelectedTeam,0) = 0
					BEGIN
						INSERT INTO #TBL_EventMeta
						( RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E  WITH(NOLOCK)
						WHERE 
							E.OwnerOrganizationId = @OwnerOrganizationId
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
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
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND (E.DeletedDate IS NULL);
				
				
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
						( RowNumber1, RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,0 AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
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
														--AND OST.RosterStatus ='A'
														AND STC.DeletedDate IS NULL
														AND OST.DeletedDate IS NULL) AND InviteeType = 'T') )
								AND DeletedDate IS NULL
								GROUP BY EventMetaId
							) EI
							ON E.EventMetaId = EI.EventMetaId
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND (E.DeletedDate IS NULL)
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
						
						-- Insert event INVITED AS COACH
						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,0 AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventCoach] EC WITH (NOLOCK)
							ON E.EventMetaId = EC.EventMetaId
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND EC.CoachId = @CoachId
							AND (E.DeletedDate IS NULL)
							AND EC.DeletedDate IS NULL
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
						
						/*--================
						SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
						--===== INSERTING DATA FROM THE USER UNAVAILABLE NOTES ======= '9223372036854775807' is bitInt Max size
						INSERT INTO #TBL_EventMeta
						( RowNumber1, RowNumber, EventMetaId, EventTitle, Description, EventType, AllDayFlag, StartDate, EndDate, StartTime,
						EndTime, RepeatFrequency, Location, ReminderTime)
						SELECT 
							(ROW_NUMBER() OVER(ORDER BY UU.[UserUnavailableId]))  AS RowNumber1
							,0 AS RowNumber
							, (9223372036854775807 - UU.UserUnavailableId) AS EventMetaId
							, (SELECT AvailState FROM [dbo].[AvailableState] WITH (NOLOCK) WHERE AvailableId = UU.AvailableId) AS EventTitle
							,UU.Remarks AS Description
							, 'Other' AS EventType
							, '' AS AlldayFlag
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),101) AS StartDate
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),101) AS EndDate
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),108) AS StartTime
							,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),108) AS EndTime
							,'' AS RepeatFrequency
							,'' AS Location
							,'' AS ReminderTime	
						FROM [dbo].[UserUnavailableNote] UU
						WHERE (ISNULL(@UserId,0) = 0 OR UserId = @UserId)
						AND (ISNULL(@StartDate,'') = '' OR FromDate BETWEEN @StartDate AND @EndDate OR ToDate BETWEEN @StartDate AND @EndDate
								OR (FromDate < @StartDate AND ToDate > @EndDate) )
						
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;*/
						
					END;
					-- END OF SEASONTEAMID = 0
				ELSE -- CASE OF SEASON TEAM SELECTED
					BEGIN
						-- SELECTING TEAM EVENT ONLY
						INSERT INTO #TBL_EventMeta
						( RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E  WITH(NOLOCK)
						WHERE 
							E.OwnerOrganizationId = @OwnerOrganizationId
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND  E.SeasonTeamId = @SelectedTeam
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END) 
							AND (E.DeletedDate IS NULL);
						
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
							,ISNULL(E.[Location],'') AS Location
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
						( RowNumber1, RowNumber, EventMetaId)
						SELECT	
							(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
							,0 AS RowNumber
							,ISNULL(E.[EventMetaId],0) AS EventMetaId
						FROM 
							[dbo].[EventMeta] E WITH (NOLOCK)
						INNER JOIN
							(SELECT EventMetaId FROM [dbo].[EventInvitees] WITH (NOLOCK)
								WHERE InviteeCode = @SelectedTeam
								AND InviteeType = 'T'
								AND DeletedDate IS NULL
							) EI
							ON E.EventMetaId = EI.EventMetaId
						WHERE 
							(ISNULL(@EventMetaId,0) = 0 OR E.EventMetaId = @EventMetaId)
							AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
							AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
							AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
									AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
								OR ISNULL(E.RecurrenceRule,'') <> '' )
							AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
							AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
							AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
							AND (E.DeletedDate IS NULL)
							AND E.EventMetaId NOT IN (Select EventMetaId FROM #TBL_EventMeta)
							
						UPDATE 
							#TBL_EventMeta
						SET RowNumber = @MaxNumber + RowNumber1
						WHERE ISNULL(RowNumber,0) = 0;
					END;	
					-- END OF SEASON TEAM SELECTED  
			END;
				
	END;
		-- END OF COACH SECTION
	-- IF PLAYER IS SELECTING, ownerOrganizationid will be null
	ELSE IF ISNULL(@OwnerOrganizationId,0) = 0  AND ISNULL(@UserId,0) <> 0 
		BEGIN
		
			INSERT INTO #TBL_EventMeta
			( RowNumber, EventMetaId)
			SELECT	
				(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
			FROM 
				[dbo].[EventMeta] E  WITH(NOLOCK)	
			WHERE 
				(ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
				/*AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate  )
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate)) OR ISNULL(E.RecurrenceRule,'') <> '' )*/
				AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
						AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))						
					OR ISNULL(E.RecurrenceRule,'') <> '' )						
				AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
				AND (E.OwnerUserId = @UserId 
					OR E.SeasonTeamID IN (SELECT SeasonTeamId 
											FROM [dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
											INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
												ON OSTR.PlayerId = OP.PlayerId
											WHERE OP.UserId = @UserId
											AND OP.DeletedDate IS NULL
											AND OSTR.DeletedDate IS NULL))
				AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
				AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)
				AND (E.DeletedDate IS NULL);
								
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
			
			-- Insert event of User
			INSERT INTO #TBL_EventMeta
			( RowNumber1, RowNumber, EventMetaId)
			SELECT	
				(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
				,0 AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
			FROM 
				[dbo].[EventMeta] E WITH (NOLOCK)
			INNER JOIN
				(SELECT EventMetaId FROM [dbo].[EventInvitees]  WITH (NOLOCK)
				WHERE ((InviteeCode IN (SELECT PlayerId FROM [dbo].[OrgPlayer] WITH (NOLOCK)
											WHERE UserId = @UserId) AND InviteeType = 'P') 
					OR (InviteeCode IN (SELECT SeasonTeamId 
											FROM [dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
											INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
												ON OSTR.PlayerId = OP.PlayerId
											WHERE OP.UserId = @UserId
											AND OP.DeletedDate IS NULL
											AND OSTR.DeletedDate IS NULL) AND InviteeType = 'T') ) 
				AND DeletedDate IS NULL
				GROUP BY EventMetaId ) EI
				ON E.EventMetaId = EI.EventMetaId
			WHERE 
				E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
				AND (ISNULL(@OwnerOrganizationId,0) = 0 OR E.OwnerOrganizationId = @OwnerOrganizationId)
				AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
				AND (((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
										AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
									OR ISNULL(E.RecurrenceRule,'') <> '' )
				AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
				AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
				AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
				AND (E.DeletedDate IS NULL)	
				
			UPDATE 
				#TBL_EventMeta
			SET RowNumber = @MaxNumber + RowNumber1
			WHERE ISNULL(RowNumber,0) = 0;
			
			
			--================= FOR EXTERNAL USER ============ START ============
			SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
			
			-- Insert event of User
			INSERT INTO #TBL_EventMeta
			( RowNumber1, RowNumber, EventMetaId)
			SELECT	
				(ROW_NUMBER() OVER(ORDER BY E.EventMetaId))  AS RowNumber
				,0 AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
			FROM 
				[dbo].[EventMeta] E WITH (NOLOCK)
			INNER JOIN
				[dbo].[EventSubscribe] ES WITH (NOLOCK)
				ON E.EventMetaId = ES.EventMetaId
			WHERE 
				E.EventMetaId NOT IN (SELECT EventMetaId FROM #TBL_EventMeta)
				AND ES.UserId = @UserId
				AND (ISNULL(@EventTypeId,0) = 0 OR E.EventTypeId = @EventTypeId)
				AND /*(((ISNULL(@StartDate,'') = '' OR E.StartDate >= @StartDate OR @StartDate BETWEEN E.StartDate AND E.EndDate )
										AND (ISNULL(@EndDate,'') = '' OR E.EndDate <= @EndDate  OR @EndDate BETWEEN E.StartDate AND E.EndDate ))
									OR ISNULL(E.RecurrenceRule,'') <> '' )*/
					(ISNULL(@StartDate,'') = '' OR  E.StartDate >= @StartDate)
				AND (ISNULL(@EventStatusId,0) = 0 OR E.EventStatusId = @EventStatusId)
				AND ISNULL(E.FeeAmount,0)  >= (CASE WHEN ISNULL(@IsFeeRequired,0)=0  THEN CAST(0 AS INT) ELSE CAST(1 AS INT) END )
				AND E.IsSignUpRequired = (CASE WHEN @IsSignUpRequired IS NULL THEN E.IsSignUpRequired ELSE @IsSignUpRequired END)  
				AND (E.DeletedDate IS NULL)	
				
			UPDATE 
				#TBL_EventMeta
			SET RowNumber = ISNULL(@MaxNumber,0) + RowNumber1
			WHERE ISNULL(RowNumber,0) = 0;
			--================= FOR EXTERNAL USER ============ END ============
			
			/*--================
			SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
			--===== INSERTING DATA FROM THE USER UNAVAILABLE NOTES ======= '9223372036854775807' is bitInt Max size
			INSERT INTO #TBL_EventMeta
				( RowNumber1, RowNumber, EventMetaId, EventTitle, Description, EventType, AllDayFlag, StartDate, EndDate, StartTime,
				EndTime, RepeatFrequency, Location, ReminderTime ,IsActive, AllowAddEdit,IsSignUpRequired, EventMetaGUID, IsInvited,EventAcceptedFlag)
				SELECT 
					(ROW_NUMBER() OVER(ORDER BY UU.[UserUnavailableId]))  AS RowNumber1
					,0 AS RowNumber
					, (9223372036854775807 - UU.UserUnavailableId) AS EventMetaId
					, (SELECT AvailState FROM [dbo].[AvailableState] WITH (NOLOCK) WHERE AvailableId = UU.AvailableId) AS EventTitle
					,UU.Remarks AS Description
					, 'Other' AS EventType
					, '' AS AlldayFlag
					,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),101) AS StartDate
					,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),101) AS EndDate
					,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),108) AS StartTime
					,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),108) AS EndTime
					,'' AS RepeatFrequency
					,'' AS Location
					,'' AS ReminderTime	
					,1 AS IsActive
					,1 AS AllowAddEdit
					,0 as IsSignUpRequired
					,NULL as EventMetaGUID
					,0 as IsInvited
					,0 as EventAcceptedFlag
			FROM [dbo].[UserUnavailableNote] UU
			WHERE (ISNULL(@UserId,0) = 0 OR UserId = @UserId)
			AND (ISNULL(@StartDate,'') = '' OR FromDate BETWEEN @StartDate AND @EndDate OR ToDate BETWEEN @StartDate AND @EndDate
					OR (FromDate < @StartDate AND ToDate > @EndDate) )
			
			UPDATE 
				#TBL_EventMeta
			SET RowNumber = @MaxNumber + RowNumber1
			WHERE ISNULL(RowNumber,0) = 0;*/
		
		END;
		-- END OF PLAYER SECTION
		
		
		--================
		SELECT @MaxNumber = MAX(RowNumber) FROM #TBL_EventMeta;
		--===== INSERTING DATA FROM THE USER UNAVAILABLE NOTES ======= '9223372036854775807' is bitInt Max size
		INSERT INTO #TBL_EventMeta
			( RowNumber1, RowNumber, EventMetaId, EventTitle, Description, EventType, AllDayFlag, StartDate, EndDate, StartTime,
			EndTime, RepeatFrequency, Location, ReminderTime ,IsActive, AllowAddEdit,IsSignUpRequired, EventMetaGUID, IsInvited,EventAcceptedFlag,CanExecute,ProgramTypeCode)
		SELECT 
			(ROW_NUMBER() OVER(ORDER BY UU.[UserUnavailableId]))  AS RowNumber1
			,0 AS RowNumber
			, (9223372036854775807 - UU.UserUnavailableId) AS EventMetaId
			, (SELECT AvailState FROM [dbo].[AvailableState] WITH (NOLOCK) WHERE AvailableId = UU.AvailableId) AS EventTitle
			,UU.Remarks AS Description
			, 'Other' AS EventType
			, '' AS AlldayFlag
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),101) AS StartDate
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),101) AS EndDate
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[FromDate] ),108) AS StartTime
			,CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,UU.[ToDate] ),108) AS EndTime
			,'' AS RepeatFrequency
			,'' AS Location
			,'' AS ReminderTime	
			,1 AS IsActive
			,1 AS AllowAddEdit
			,0 as IsSignUpRequired
			,NULL as EventMetaGUID
			,0 as IsInvited
			,0 as EventAcceptedFlag
			,0 as CanExecute
			,'' as ProgramTypeCode
		FROM [dbo].[UserUnavailableNote] UU
		WHERE (ISNULL(@UserId,0) = 0 OR UserId = @UserId)
		AND (ISNULL(@StartDate,'') = '' OR FromDate BETWEEN @StartDate AND @EndDate OR ToDate BETWEEN @StartDate AND @EndDate
				OR (FromDate < @StartDate AND ToDate > @EndDate) )
				
		UPDATE 
			#TBL_EventMeta
		SET RowNumber = @MaxNumber + RowNumber1
		WHERE ISNULL(RowNumber,0) = 0;
		
		
		UPDATE T
		SET
			T.EventTitle = ISNULL(E.EventTitle,'')
			,T.Description = ISNULL(E.[Description],'')
			,T.EventType = ISNULL(ET.EventTypeName,'') 
			,T.AllDayFlag = ISNULL(E.[AllDayFlag],1) 
			,T.StartDate = CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ),101)
			,T.EndDate = CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ),101)
			,T.StartTime = CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ),108) 
			,T.EndTime = CONVERT(VARCHAR(12),[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ),108)
			,T.RepeatFrequency =  E.RecurrenceRule 
			,T.Location = ISNULL(E.[Location],'')
			,T.ReminderTime = ISNULL(E.ReminderTime,'') 
			,T.IsActive = ISNULL(E.[IsActive],1)
			,T.AllowAddEdit = [dbo].[Fn.AllowEventEdit](E.EventMetaId, @UserId)
			,T.IsSignUpRequired = ISNULL(E.[IsSignUpRequired],1) 
			,T.EventMetaGUID =  E.EventMetaGUID 
			,T.IsInvited = (CASE WHEN ISNULL([dbo].[Fn.EventInviteesId.Get] (E.EventMetaId, @UserId),0) = 0 THEN 0 ELSE 1 END)
			,T.EventAcceptedFlag = (CASE WHEN ISNULL(IA.AcceptEvent,0) > 0 THEN IA.AcceptEvent ELSE  ISNULL(IA.IsSignUped,0) END)
			,T.CanExecute = (CASE WHEN ISNULL(PT.ProgramTypeName,'') NOT IN ('','TRYOUT') AND ISNULL(E.RecurrenceRule, '') = '' AND ( EXISTS( SELECT 1 FROM Tryouts TR WHERE TR.EventMetaId = T.EventMetaId AND TR.UserId = @UserID) OR E.OwnerUserID = @UserID) THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END)
			,T.ProgramTypeCode = ISNULL(E.ProgramTypeCode,'')
		
		FROM 
			#TBL_EventMeta T
		INNER JOIN 
			[dbo].[EventMeta] E WITH (NOLOCK)
			ON T.EventMetaId = E.EventMetaId
		LEFT JOIN
			[dbo].[ProgramType] PT WITH (NOLOCK)
			ON E.ProgramTypeCode = PT.ProgramTypeCode AND PT.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[EventType] ET WITH (NOLOCK)
			ON E.EventTypeId = ET.EventTypeId
		LEFT JOIN
		(SELECT EI.EventMetaId, IA.AcceptEvent, IA.IsSignUped 
		  FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON EI.EventInviteesId = IA.EventInviteesId
				WHERE IA.UserId = @UserId
				AND IA.DeletedDate IS NULL
				AND EI.DeletedDate IS NULL
			) IA
		ON E.EventMetaId = IA.EventMetaId
		
		
		SELECT * FROM #TBL_EventMeta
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

		DROP TABLE #TBL_EventMeta;
	END;
		 
END

