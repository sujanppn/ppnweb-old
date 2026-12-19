
/* This procedure is used to List all individual invitees of the Event with Attendance Flag
Created by:     Anjana Tripathee
Created Date:    08/25/2015

TEST:
DECLARE @AllowEdit BIT
Exec [dbo].[sp.EventMeta.InviteesList]
@EventMetaId = 1697
,@RequestingUserId = 435
,@IncludeAllInvitees = 1
,@RootURL	 = ''
,@AllowEdit = @AllowEdit OUTPUT

SELECT @AllowEdit
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 26-Aug-2015
Desc: AllowEdit output parameter added
*/
--SELECT * FROM  EventInvitees WHERE EventMetaID = 776


ALTER Procedure [dbo].[sp.EventMeta.InviteesList]
(
	@EventMetaId INT
	,@RequestingUserId INT
	,@IncludeAllInvitees BIT = 0
	,@RootURL	VARCHAR(200) = ''
	,@AllowEdit BIT OUTPUT
)
AS
BEGIN
	--SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	Declare @organizationId INT, @userId INT, @EndDate DATE, @RecurrenceRule VARCHAR(300);
	DECLARE @CurrentDate DATE = CAST(GETUTCDATE() AS DATE);
	DECLARE @HasAccess BIT = NULL
	DECLARE @IsTeamEvent BIT, @IsOrganizationEvent BIT;

	-- SELECTING TeamEvent OR NOT
	SELECT @IsTeamEvent = IsTeamEvent , @IsOrganizationEvent = IsOrganizationEvent
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
	
	SELECT @OrganizationId= OwnerOrganizationId, @EndDate = CAST(EndDate AS DATE), @RecurrenceRule = RecurrenceRule
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId;
	
	-- FOR PAST EVENT DO NOT ALLOW TO EDIT (TAKE ATTENDACE OF INVITEES)
	/*IF @CurrentDate > @EndDate AND ISNULL(@RecurrenceRule,'') = ''
	BEGIN
		SET @AllowEdit = 0;
	END;
	ELSE
	BEGIN
		SET @AllowEdit = 1;
	END;*/
	
	SET @AllowEdit = 1
			
	
	-- CHECKING FOR USER PERMISSION
	EXEC [dbo].[sp.EventMeta.CheckPermission]
		@EventMetaId = @eventMetaId
		,@UserID = @RequestingUserId
		,@OwnerOrganizationId = @organizationId
		,@HasPermission  = @HasAccess OUTPUT
		
	CREATE TABLE #Tmp_InviteesList
	(
		UserId INT
		, EventInviteesId INT
		, FullName 	VARCHAR(200)
		, UserProfileImage VARCHAR(3000)
		, AttendanceFlag BIT
	);

	-- ONLY AUTHORIZED USER CAN GET THE LIST OF INVITEES
	IF (@HasAccess = 1)
	BEGIN
		IF (@IncludeAllInvitees = 1)
		BEGIN
			--SELECT UserId,EventInviteesId ,FullName, UserProfileImage, AttendanceFlag FROM (
			-- SELECTING PLAYER TYPE INVITEES ONLY
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' 
					THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				CAST(ISNULL(IA.AttendanceFlag,0) AS BIT) AS AttendanceFlag			
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON EI.InviteeCode = OP.PlayerId
				INNER JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				INNER JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId		
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND  EI.InviteeType = 'P' 
					AND VTU.OrgUserStatusId IS NULL
					AND EI.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
					
				--UNION 
				-- SELECTING PLAYER FROM TEAM INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
				SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag			
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrgSeasonTeamRoster] OT WITH (NOLOCK)
					ON EI.InviteeCode = OT.SeasonTeamId					
				JOIN 
					[dbo].[OrgPlayer] OP WITH(NOLOCK)
					ON OT.PlayerId = OP.PlayerId
				JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType = 'T'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					AND OT.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
					
				-- SELECTING PLAYER FROM Group INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
				SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag			
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrgGroup] OG WITH (NOLOCK)
					ON EI.InviteeCode = OG.OrgGroupId	
				INNER JOIN
					[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
					ON OG.OrgGroupId = OGM.OrgGroupId
				JOIN 
					[dbo].[OrgPlayer] OP WITH(NOLOCK)
					ON OP.OrganizationId = OG.OrganizationId
					AND OP.UserId = OGM.UserId
				JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType = 'G'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					--AND OT.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
					 
				--UNION 
				-- SELECTIN COACH TYPE INVITEES ONLY
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
				SELECT
					UI.UserId AS UserId,
					EI.EventInviteesId AS EventInviteesId,
					ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
					(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
					ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON EI.InviteeCode = OC.CoachId
				JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OC.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId		
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType ='C'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					AND OC.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
					 
				--UNION 
				-- SELECTING COACH FROM TEAM INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
				SELECT
					UI.UserId AS UserId,
					EI.EventInviteesId AS EventInviteesId,
					ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
					(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
					ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[SeasonTeamCoach] SC WITH (NOLOCK)
					ON EI.InviteeCode = SC.SeasonTeamId
				JOIN 
					[dbo].[OrganizationCoach] OC WITH(NOLOCK)
					ON sc.CoachId =OC.CoachId
				JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OC.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE
					EI.eventmetaid = @EventMetaId
					and  EI.InviteeType ='T'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					and EI.DeletedDate is NULL
					AND SC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
				
				-- SELECTING Coach FROM Group INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
				SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag			
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrgGroup] OG WITH (NOLOCK)
					ON EI.InviteeCode = OG.OrgGroupId	
				INNER JOIN
					[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
					ON OG.OrgGroupId = OGM.OrgGroupId
				JOIN 
					[dbo].[OrganizationCoach] OC WITH(NOLOCK)
					ON OC.OrganizationId = OG.OrganizationId
					AND OC.UserId = OGM.UserId
				JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OC.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType = 'G'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					--AND OT.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
				
				-- User joined from Public URL	 
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
				SELECT 
					UI.UserId AS UserId
					, Null As EventInviteesId
					,ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName
					,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
					,ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
				FROM 
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				INNER JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON IA.UserId= UI.UserId
				INNER JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				WHERE
					IA.EventMetaId = @EventMetaId
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND IA.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL;
				
				
				-- IF EVENT IS TEAM EVENT
				IF @IsTeamEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN
						[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
						ON EM.SeasonTeamId = STR.SeasonTeamId
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON STR.PlayerId = OP.PlayerId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OP.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND EM .DeletedDate IS NULL
						AND STR.DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL ;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN
						[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
						ON EM.SeasonTeamId = STC.SeasonTeamId
					INNER JOIN 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON STC.CoachId = OC.CoachId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OC.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON UI.UserId = IA.UserId
						AND EM.EventMetaId = IA.EventMetaId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND STC.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
					
					
				END;
					
				-- IF EVENT IS ORGANIZATION EVENT
				IF @IsOrganizationEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON EM.OwnerOrganizationId  = OP.OrganizationId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OP.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
						AND EM .DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON EM.OwnerOrganizationId = OC.OrganizationId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OC.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
				END;
				--	) A
				
			
			END
		ELSE
		BEGIN
			--SELECT UserId,EventInviteesId ,FullName, UserProfileImage, AttendanceFlag FROM (
			-- SELECTING PLAYER TYPE INVITEES ONLY
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' 
					THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag			
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON EI.InviteeCode = OP.PlayerId
				JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId		
				JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND (IA.IsSignuped = 1 OR AcceptEvent = 1)
					AND  EI.InviteeType = 'P' 	
					AND VTU.OrgUserStatusId IS NULL
					AND EI.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UI.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
			--UNION 
			-- SELECTING PLAYER FROM TEAM INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT
			UI.UserId AS UserId,
			EI.EventInviteesId AS EventInviteesId,
			ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
			(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
			ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag			
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[OrgSeasonTeamRoster] OT WITH (NOLOCK)
				ON EI.InviteeCode = OT.SeasonTeamId
			JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
				ON OT.PlayerId =OP.PlayerId
			JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON OP.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				EI.eventmetaid = @EventMetaId
				AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND EI.InviteeType = 'T'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
				AND EI.DeletedDate is NULL
				AND OT.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
			
			-- SELECTING PLAYER FROM Group INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT
			UI.UserId AS UserId,
			EI.EventInviteesId AS EventInviteesId,
			ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
			(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
			ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag			
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[OrgGroup] OG WITH (NOLOCK)
				ON EI.InviteeCode = OG.OrgGroupId	
			INNER JOIN
				[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
				ON OG.OrgGroupId = OGM.OrgGroupId
			JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
				ON OP.OrganizationId = OG.OrganizationId
				AND OP.UserId = OGM.UserId
			JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON OP.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				EI.eventmetaid = @EventMetaId
				AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND EI.InviteeType = 'G'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND EI.DeletedDate is NULL
				--AND OT.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				
			--UNION 
			-- SELECTIN COACH TYPE INVITEES ONLY
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON EI.InviteeCode = OC.CoachId
				AND OC.DeletedDate IS NULL
			JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON OC.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId		
			JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN	
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			WHERE 
				EI.eventmetaid = @EventMetaId
				AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND  EI.InviteeType ='C'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND EI.DeletedDate is NULL
				AND OC.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				 
			--UNION  
			-- SELECTING COACH FROM TEAM INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[SeasonTeamCoach] SC WITH (NOLOCK)
				ON EI.InviteeCode = SC.SeasonTeamId
				AND SC.DeletedDate IS NULL
			JOIN 
				[dbo].[OrganizationCoach] OC WITH(NOLOCK)
				ON sc.CoachId =OC.CoachId
				AND OC.DeletedDate IS NULL
			JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON OC.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			WHERE
				EI.eventmetaid = @EventMetaId
				AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND  EI.InviteeType ='T'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
				AND EI.DeletedDate is NULL
				AND SC.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				--) A
			-- SELECTING Coach FROM Group INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT
			UI.UserId AS UserId,
			EI.EventInviteesId AS EventInviteesId,
			ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
			(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
			ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag			
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[OrgGroup] OG WITH (NOLOCK)
				ON EI.InviteeCode = OG.OrgGroupId	
			INNER JOIN
				[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
				ON OG.OrgGroupId = OGM.OrgGroupId
			JOIN 
				[dbo].[OrganizationCoach] OC WITH(NOLOCK)
				ON OC.OrganizationId = OG.OrganizationId
				AND OC.UserId = OGM.UserId
			JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON OC.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			WHERE 
				EI.eventmetaid = @EventMetaId
				AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND EI.InviteeType = 'G'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND EI.DeletedDate is NULL
				--AND OT.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				
			-- User joined from Public URL	 
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
			SELECT 
				UI.UserId AS UserId
				, Null As EventInviteesId
				,ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
				,ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
			FROM 
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			INNER JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON IA.UserId= UI.UserId
			INNER JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			WHERE
				IA.EventMetaId = @EventMetaId
				AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND IA.DeletedDate IS NULL
				AND UI.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL;
			
			-- IF EVENT IS TEAM EVENT
				IF @IsTeamEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN
						[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
						ON EM.SeasonTeamId = STR.SeasonTeamId
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON STR.PlayerId = OP.PlayerId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OP.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON  EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND EM .DeletedDate IS NULL
						AND STR.DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL ;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN
						[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
						ON EM.SeasonTeamId = STC.SeasonTeamId
					INNER JOIN 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON STC.CoachId = OC.CoachId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OC.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON UI.UserId = IA.UserId
						AND EM.EventMetaId = IA.EventMetaId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND STC.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
					
					
				END;
					
				-- IF EVENT IS ORGANIZATION EVENT
				IF @IsOrganizationEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON EM.OwnerOrganizationId  = OP.OrganizationId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OP.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON  EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
						AND EM .DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'') AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON EM.OwnerOrganizationId = OC.OrganizationId
					INNER JOIN
						[dbo].[UserInfo] UI WITH (NOLOCK)
						ON OC.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					WHERE 
						EM.EventMetaId = @EventMetaId
						AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UI.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
				END;
		END
		END	
		
	;WITH TBL AS
	( SELECT ROW_NUMBER() OVER (PARTITION BY UserId ORDER BY EventInviteesId ) AS RowNumber
		,UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
	FROM 
		#Tmp_InviteesList)
	SELECT
		UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
	FROM 
		TBL
	WHERE
		RowNumber = 1
	ORDER BY FullName
		
	
	
	DROP TABLE #Tmp_InviteesList;
END

