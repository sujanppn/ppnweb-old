
/* Report for Coach Performance Center
@Created By: Manoj Kumar Shrestha
Created Date: 26-Dec-2017
Test: 


EXEC [dbo].[sp.CoachPerformanceCenterStat.get]
	 @OrganizationId  = 2
	,@SeasonId = 2
	,@RequestingUserId = 323
	


*/

/*
Updated By: 	
Change Log Date: 
Desc: 
*/
ALTER PROCEDURE [dbo].[sp.CoachPerformanceCenterStat.get]
(
	@OrganizationId		INT = NULL
	,@SeasonId 			INT = NULL
	,@RequestingUserId		INT =  NULL

)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE();
	DECLARE @ActiveUserCnt INT, @TeamCnt INT,@EventCompletedCnt INT, @EventCancelledCnt INT, @SurveyCompletedUserCnt INT
		,@ReleasedUserCnt INT,@NewPlayerCnt INT, @TotalSurveyParticipants INT,@TotalAttendees INT, @SurveyCompliance NUMERIC(5,2)
		,@TotalProgramAttendees INT ,@TotalProgramCompleted INT ,@ProgramCompliance  NUMERIC(5,2)
		
	IF @SeasonId = 0
		SET @SeasonId = NULL
		
	-- Active User Count
	SELECT @ActiveUserCnt = COUNT(1) 
	FROM 
		VWOrgUserLatestStatus US
	INNER JOIN
		dbo.ContractStatus CS
		ON CS.StatusId = US.UserStatusId
	INNER JOIN
		[dbo].[OrgPlayer] P	WITH (NOLOCK)
		ON P.OrganizationId = US.OrganizationId
		AND P.UserId = US.UserId
		AND P.DeletedDate IS NULL
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = P.UserId
		AND UI.DeletedDate IS NULL
	WHERE
		US.Organizationid = @OrganizationId
		AND CS.LookUpName = 'ActiveUserStatus'
		AND US.DeletedDate IS NULL;
		
	-- Released User Count
	SELECT @ReleasedUserCnt = COUNT(1)  
	FROM 
		VWOrgUserLatestStatus US
	INNER JOIN
		dbo.ContractStatus CS
		ON CS.StatusId = US.UserStatusId
	INNER JOIN
		[dbo].[OrgPlayer] P	WITH (NOLOCK)
		ON P.OrganizationId = US.OrganizationId
		AND P.UserId = US.UserId
		AND P.DeletedDate IS NULL
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = P.UserId
		AND UI.DeletedDate IS NULL
	WHERE
		US.Organizationid = @OrganizationId
		AND CS.LookUpName = 'releasedUserstatus'
		AND US.DeletedDate IS NULL;
	
	-- New Player Count
	SELECT @NewPlayerCnt = COUNT(1)  
	FROM
		OrgSeason OS
	INNER JOIN
		SeasonPlayer SP
		ON SP.SeasonId = OS.SeasonId
	INNER JOIN
		OrgPlayer OP
		ON OP.PlayerId = SP.PlayerId
	INNER JOIN
		UserInfo UI
		ON UI.UserId = OP.UserId
	WHERE
		OS.SeasonId = @SeasonId
		AND OS.SeasonStartDate <= UI.CreatedDate
		AND UI.DeletedDate IS NULL;
	
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) <> 1 AND 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) <> 'Org_Admin' 
	BEGIN
					
		-- Team Count 
		SELECT @TeamCnt = COUNT(1)  
		FROM
			dbo.OrgSeasonTeam
		WHERE
			SeasonId = @SeasonId
			AND RosterStatus = 'A' -- approved team
			AND DeletedDate IS NULL;
			
		--Event Completed 
		SELECT @EventCompletedCnt = COUNT(1) 
		FROM
			dbo.EventMeta EM
		INNER JOIN
			dbo.EventStatus ES
			ON ES.EventStatusId = EM.EventStatusId
		WHERE 
			EM.SeasonId = @SeasonId
			AND ES.LookUpName = 'completed'
			AND EM.DeletedDate IS NULL;
			
		--Event Cancelled 
		SELECT @EventCancelledCnt = COUNT(1)  
		FROM
			dbo.EventMeta EM
		INNER JOIN
			dbo.EventStatus ES
			ON ES.EventStatusId = EM.EventStatusId
		WHERE 
			EM.SeasonId = @SeasonId
			AND ES.LookUpName = 'cancelled'
			AND EM.DeletedDate IS NULL;
			
		-- Survey Completed
		SELECT @SurveyCompletedUserCnt = COUNT(1)  
		FROM
			dbo.EventMeta EM
		INNER JOIN
			dbo.Survey S
			ON S.SurveyId = EM.SurveyId
		INNER JOIN
			dbo.UserSurvey US
			ON US.EventMetaId = EM.EventMetaId
			AND S.SurveyId = US.SurveyId
		WHERE 
			EM.SeasonId = @SeasonId
			AND US.IsSubmitted = 1
			AND EM.DeletedDate IS NULL;
		
					
		--
		-- COUNTING Total User take part in Survey 
		SELECT
			@TotalSurveyParticipants = COUNT(DISTINCT UserId)  
		FROM 
			EventMeta EM
		INNER JOIN
			UserSurvey US
			ON EM.EventMetaId = US.EventMetaId
		INNER JOIN
			UserSurveyAns UA
			ON UA.UserSurveyId = US.UserSurveyId		
		WHERE 
			EM.SeasonId = @SeasonId
			AND US.DeletedDate IS NULL
			AND UA.DeletedDate IS NULL
			
		--=
		-- COUNTING TOTAL ATTENDEES 
		SELECT  @TotalAttendees = COUNT(*) 
		FROM 
			EventMeta EM
		INNER JOIN
			InviteesAttendance IA 
			ON EM.EventMetaId = IA.EventMetaId
		INNER JOIN
			UserInfo UI
			ON UI.UserId = IA.UserId
		INNER JOIN
			EditionCategory EC
			ON EC.EditionCategoryid = UI.EditionCategoryId
		WHERE
			EM.SeasonId = @SeasonID
			AND EC.ShortName = 'PL'
			AND IA.DeletedDate IS NULL
			
		SET @SurveyCompliance = CAST((ISNULL(@TotalSurveyParticipants,0) * 100.0/ (CASE WHEN ISNULL(@TotalAttendees,0) = 0 THEN 1 ELSE @TotalAttendees END)) AS NUMERIC(5,2)) ;
		
		-- total number of users participated in program
		SELECT @TotalProgramAttendees = COUNT(1)
		FROM
			Tryouts T
		INNER JOIN
			EventMeta EM
			ON EM.EventMetaId = T.EventMetaId
		WHERE
			EM.SeasonId = @SeasonID
			AND T.DeletedDate IS NULL;
		
		-- Total Number of Users completed the Program
		SELECT @TotalProgramCompleted = COUNT(1)
		FROM
			Tryouts T
		INNER JOIN
			EventMeta EM
			ON EM.EventMetaId = T.EventMetaId
		WHERE
			EM.SeasonId = @SeasonID
			AND T.IsComplete = 1
			AND T.DeletedDate IS NULL;
		
		SET @ProgramCompliance = CAST((ISNULL(@TotalProgramCompleted,0) * 100.0/ (CASE WHEN ISNULL(@TotalProgramAttendees,0) = 0 THEN 1 ELSE @TotalProgramAttendees END)) AS NUMERIC(5,2)) ;
		
		SELECT @ActiveUserCnt AS ActiveUserCnt, @TeamCnt AS TeamCnt,@EventCompletedCnt AS EventCompletedCnt, @EventCancelledCnt AS EventCancelledCnt
		, @SurveyCompletedUserCnt AS SurveyCompletedUserCnt	,@ReleasedUserCnt AS ReleasedUserCnt,@NewPlayerCnt AS NewPlayerCnt
		, @SurveyCompliance AS SurveyCompliance
		
	END;
	ELSE IF EXISTS (SELECT 1 FROM dbo.OrganizationCoach
					WHERE
						OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId)
	BEGIN
		-- Coach involved Team Count
		SELECT @TeamCnt = COUNT(1) 
		FROM
			dbo.OrgSeasonTeam OST
		INNER JOIN
			dbo.SeasonTeamCoach STC
			ON OST.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN
			dbo.OrganizationCoach OC
			ON OC.CoachId = STC.CoachId
		WHERE
			OST.SeasonId = @SeasonId
			AND OC.OrganizationId = @OrganizationId
			AND OC.UserId = @RequestingUserId
			AND OST.RosterStatus = 'A' -- approved team
			AND OC.DeletedDate IS NULL
			AND STC.DeletedDate IS NULL;
			
			
		CREATE TABLE #Tmp_EventMeta
		(EventMetaId BIGINT);
		-- ASSIGNED AS EVENT COACH Events
		INSERT INTO #Tmp_EventMeta (EventMetaId)
		SELECT DISTINCT EM.EventMetaId
		FROM
			dbo.EventMeta EM
		INNER JOIN
			dbo.EventCoach EC
			ON EM.EventMetaId = EC.EventMetaId
		INNER JOIN
			dbo.OrganizationCoach OC
			ON OC.CoachId = EC.CoachId
		WHERE 
			EM.SeasonId = @SeasonId
			AND OC.OrganizationId = @OrganizationId
			AND OC.UserId = @RequestingUserId
			AND OC.DeletedDate IS NULL
			AND EC.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL;
		
		-- Season Team Coach involved TeamEvents
		INSERT INTO #Tmp_EventMeta (EventMetaId)
		SELECT EM.EventMetaId
		FROM
			dbo.EventMeta EM
		INNER JOIN
			dbo.SeasonTeamCoach STC
			ON EM.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN
			dbo.OrganizationCoach OC
			ON OC.CoachId = STC.CoachId
		WHERE
			EM.SeasonId = @SeasonId
			AND OC.OrganizationId = @OrganizationId
			AND OC.UserId = @RequestingUserId
			AND OC.DeletedDate IS NULL
			AND STC.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND EM.EventMetaId NOT IN (SELECT EventMetaId FROM #Tmp_EventMeta);
		
		-- self created Events
		INSERT INTO #Tmp_EventMeta (EventMetaId)
		SELECT EM.EventMetaId
		FROM
			dbo.EventMeta EM
		WHERE
			EM.OwnerOrganizationId = @OrganizationId
			AND EM.OwnerUserId = @RequestingUserId
			AND EM.SeasonId = @SeasonId
			AND EM.DeletedDate IS NULL
			AND EM.EventMetaId NOT IN (SELECT EventMetaId FROM #Tmp_EventMeta);
		
		--Event Completed 
		SELECT @EventCompletedCnt = COUNT(1) 
		FROM
			dbo.EventMeta EM
		INNER JOIN
			#Tmp_EventMeta T
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			dbo.EventStatus ES
			ON ES.EventStatusId = EM.EventStatusId
		WHERE 
			EM.SeasonId = @SeasonId
			AND ES.LookUpName = 'completed'
			AND EM.DeletedDate IS NULL;
			
		--Event Cancelled 
		SELECT @EventCancelledCnt = COUNT(1)  
		FROM
			dbo.EventMeta EM
		INNER JOIN
			#Tmp_EventMeta T
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			dbo.EventStatus ES
			ON ES.EventStatusId = EM.EventStatusId
		WHERE 
			EM.SeasonId = @SeasonId
			AND ES.LookUpName = 'cancelled'
			AND EM.DeletedDate IS NULL;
			
		-- Survey Completed
		SELECT @SurveyCompletedUserCnt = COUNT(1)  
		FROM
			dbo.EventMeta EM
		INNER JOIN
			#Tmp_EventMeta T
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			dbo.Survey S
			ON S.SurveyId = EM.SurveyId
		INNER JOIN
			dbo.UserSurvey US
			ON US.EventMetaId = EM.EventMetaId
			AND S.SurveyId = US.SurveyId
		WHERE 
			EM.SeasonId = @SeasonId
			AND US.IsSubmitted = 1
			AND EM.DeletedDate IS NULL;
		
		--=================
		-- COUNTING Total User take part in Survey 
		SELECT
			@TotalSurveyParticipants = COUNT(DISTINCT UserId)  
		FROM 
			EventMeta EM
		INNER JOIN
			#Tmp_EventMeta T
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			UserSurvey US
			ON EM.EventMetaId = US.EventMetaId
		INNER JOIN
			UserSurveyAns UA
			ON UA.UserSurveyId = US.UserSurveyId		
		WHERE 
			EM.SeasonId = @SeasonId
			AND US.DeletedDate IS NULL
			AND UA.DeletedDate IS NULL
			
		--=
		-- COUNTING TOTAL ATTENDEES 
		SELECT  @TotalAttendees = COUNT(*) 
		FROM 
			EventMeta EM
		INNER JOIN
			#Tmp_EventMeta T
			ON EM.EventMetaId = T.EventMetaId
		INNER JOIN
			InviteesAttendance IA 
			ON EM.EventMetaId = IA.EventMetaId
		INNER JOIN
			UserInfo UI
			ON UI.UserId = IA.UserId
		INNER JOIN
			EditionCategory EC
			ON EC.EditionCategoryid = UI.EditionCategoryId
		WHERE
			EM.SeasonId = @SeasonId
			AND EC.ShortName = 'PL'
			AND IA.DeletedDate IS NULL
			
		SET @SurveyCompliance = CAST((ISNULL(@TotalSurveyParticipants,0) * 100.0/ (CASE WHEN ISNULL(@TotalAttendees,0) = 0 THEN 1 ELSE @TotalAttendees END)) AS NUMERIC(5,2)) ;
		
		-- total number of users participated in program
		SELECT @TotalProgramAttendees = COUNT(1)
		FROM
			Tryouts T
		INNER JOIN
			#Tmp_EventMeta TE
			ON TE.EventMetaId = T.EventMetaId
		WHERE
			T.DeletedDate IS NULL;
		
		-- Total Number of Users completed the Program
		SELECT @TotalProgramCompleted = COUNT(1)
		FROM
			Tryouts T
		INNER JOIN
			#Tmp_EventMeta TE
			ON TE.EventMetaId = T.EventMetaId
		WHERE
			T.IsComplete = 1
			AND T.DeletedDate IS NULL;
		
		SET @ProgramCompliance = CAST((ISNULL(@TotalProgramCompleted,0) * 100.0/ (CASE WHEN ISNULL(@TotalProgramAttendees,0) = 0 THEN 1 ELSE @TotalProgramAttendees END)) AS NUMERIC(5,2)) ;
		
		SELECT @ActiveUserCnt AS ActiveUserCnt, @TeamCnt AS TeamCnt,@EventCompletedCnt AS EventCompletedCnt, @EventCancelledCnt AS EventCancelledCnt
		, @SurveyCompletedUserCnt AS SurveyCompletedUserCnt	,@ReleasedUserCnt AS ReleasedUserCnt,@NewPlayerCnt AS NewPlayerCnt
		, @SurveyCompliance AS SurveyCompliance, @ProgramCompliance AS ProgramCompliance 
			
	END;

END;