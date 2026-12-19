
/*THIS PROCEDURE IS USED FOR BULK INSERT EVENT INVITEES
@Created By: Manoj Kumar Shrestha
Created Date: 11-Mar-20015
Test: 




DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @DeletedPlayerNames VARCHAR(1000)
EXEC [dbo].[sp.EventInvitees.BulkInsert_V3]
	@EventMetaId  = 2046
	, @InviteeXml = '<INVITEES>
							<INVITE TYPE="O">2</INVITE>  -- Organization Id
							</INVITEES>'
	, @IsActive  = 1
	, @CreatedBy  = 3
	, @CreatedDate  = ''
	, @MsgType	 =	@MsgType OUTPUT
	, @MsgText	 =	@MsgText OUTPUT
	,@DeletedPlayerNames  = @DeletedPlayerNames OUTPUT
)
*/

/*
Updated By: Manoj	
Change Log Date: 15-Jul-2015
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventInvitees.BulkInsert_v3]
(
	@EventMetaId	INT = 0
	, @InviteeXML xml
	, @IsActive BIT = 1
	, @CreatedBy INT = 0
	, @CreatedDate DATETIME = ''
	, @MsgType	VARCHAR(10) =	NULL OUTPUT
	, @MsgText	VARCHAR(200) =	NULL OUTPUT
	,@DeletedPlayerNames VARCHAR(1000) = '' OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	--Initialize XML Pointer
	DECLARE @XmlPtr AS INT, @MaxTryOutNumber INT
	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	DECLARE @Tryoutplayer TABLE (ID INT);
	DECLARE @IsTeamEvent BIT, @IsOrganizationEvent BIT, @OrganizationId INT, @SeasonTeamId INT;
	
	CREATE TABLE #TMPEventInvitees(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	CREATE TABLE #TMPAllPlayer(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	
	--======== FIND OUT TEAMEVENT OR ORGANIZATION EVENT ======
	-- ADDED ON 20-NOV-2015 =============
	SELECT @IsTeamEvent = IsTeamEvent, @IsOrganizationEvent = IsOrganizationEvent
	, @OrganizationId = OwnerOrganizationId, @SeasonTeamId = SeasonTeamId 
	FROM [dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	CREATE TABLE #Tmp_PlayerUser (UserId INT);
	-- IF TEAMEVENT FIND OUT ALL PLAYER OF TEAM
	IF @IsTeamEvent = 1 
	BEGIN
		INSERT INTO #Tmp_PlayerUser
		SELECT OP.UserId 
		FROM 
			[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OSTR.PlayerId = OP.PlayerId
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		WHERE 
			OSTR.SeasonTeamId = @SeasonTeamId
			AND VUL.UserStatusId NOT IN (Select StatusId FROM
				ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
			AND OSTR.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL;
	END;
	
	-- IF ORGANIZATION EVENT FIND ALL ORGANIZATION USERS
	IF @IsOrganizationEvent = 1 
	BEGIN
		INSERT INTO #Tmp_PlayerUser
		SELECT OP.UserId
		FROM 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		WHERE 
			OP.OrganizationId = @OrganizationId
			AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
			AND OP.DeletedDate IS NULL;
			
	END;
	
	--IF (ISNULL(@InviteeXML,'') <> '')
	--select @InviteeXML
	IF @InviteeXML IS NOT NULL
	BEGIN
		
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
		[dbo].[OrgPlayer] OP WITH(NOLOCK) ON (OP.PlayerId =doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'char(1)') = 'P')
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		WHERE
		OP.DeletedDate IS NULL
		AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))

		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'nvarchar(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) 
			ON (OST.[SeasonTeamId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')='T')
		WHERE 
			OST.DeletedDate IS NULL
			AND OST.RosterStatus ='A'
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
			FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
			INNER JOIN
				[dbo].[OrganizationCoach] OC WITH(NOLOCK) 
				ON (OC.CoachId = doc.col.value('.', 'int')
				AND doc.col.value('@TYPE', 'char(1)')  = 'C')
			WHERE 
			OC.DeletedDate IS NULL
			AND  ISNULL(OC.ContractStatusId,0) NOT IN (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) 
											WHERE UseFor = 'userstatus' AND LookupName in ('inactiveUserstatus','releasedUserstatus'))

		
		INSERT INTO #TMPAllPlayer(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
			FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
			INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH(NOLOCK) 
			ON (OI.OrganizationId = doc.col.value('.', 'int')AND doc.col.value('@TYPE', 'char(1)') = 'O')
		WHERE 
			OI.DeletedDate IS NULL

		--=============================================== FOR TRYOUT =============
		-- to insert player only in table
		CREATE TABLE #TMP_PlayerOnly (PlayerId INT);
		
		-- organization all player invited
		IF EXISTS (SELECT 1 FROM #TMPAllPlayer)
		BEGIN
			INSERT INTO #TMP_PlayerOnly
			SELECT OP.PlayerId
			FROM 
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
			INNER JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
			INNER JOIN
				#TMPAllPlayer T
				ON OP.OrganizationId = T.InviteeCode
				AND T.InviteeType = 'O'
			WHERE 
				OP.DeletedDate IS NULL
				AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'));

		END;
		IF EXISTS (SELECT 1 FROM #TMPEventInvitees)
		BEGIN
			INSERT INTO #TMP_PlayerOnly
			SELECT OP.PlayerId
			FROM 
				#TMPEventInvitees T					
			INNER JOIN
				[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
				ON OST.SeasonTeamId = T.InviteeCode
			INNER JOIN
				[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
				ON OSTR.SeasonTeamId = OST.SeasonTeamId
			INNER JOIN	
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OSTR.PlayerId = OP.PlayerId
			INNER JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
			WHERE 
				T.InviteeType = 'T'
				AND OST.DeletedDate IS NULL
				AND OST.RosterStatus ='A'
				AND OSTR.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
				AND OP.PlayerId NOT IN (SELECT PlayerId FROM #TMP_PlayerOnly) ;
				
			INSERT INTO #TMP_PlayerOnly
			SELECT OP.PlayerId
			FROM 
				#TMPEventInvitees T					
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON T.InviteeCode = OP.PlayerId
			INNER JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId			
			WHERE
				T.InviteeType = 'P'
				AND OP.DeletedDate IS NULL
				AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
				AND OP.PlayerId NOT IN (SELECT PlayerId FROM #TMP_PlayerOnly) ;
		END;	
			
		--====================== REMOVING INVITEETYPE ='P' WHEN PLAYER IS ALREADY INCLUDED IN TEAM =======================--

		--Select all player type invitees from EventInvitees XML into temp table
		SELECT OP.PlayerId
		INTO
		#TMP_PlayerTypeInvitees
		FROM 
			#TMPEventInvitees T					
		INNER JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON T.InviteeCode = OP.PlayerId
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		WHERE
			T.InviteeType = 'P'
			AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
			AND OP.DeletedDate IS NULL;

		--Select all player type invitees that are already in any team. i.e InviteeType = 'T'
		SELECT
			OP.PlayerId as PlayerId
			,UI.FirstName + ' ' + UI.LastName AS FullName
		INTO #TMP_DuplicatePlayers
		FROM 
			#TMPEventInvitees T					
		INNER JOIN
			[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
			ON OST.SeasonTeamId = T.InviteeCode
		INNER JOIN
			[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
			ON OSTR.SeasonTeamId = OST.SeasonTeamId
		INNER JOIN	
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OSTR.PlayerId = OP.PlayerId
		INNER JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE 
			T.InviteeType = 'T'
			AND OST.DeletedDate IS NULL
			AND OST.RosterStatus ='A'
			AND OSTR.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
			AND OP.PlayerId IN (Select PlayerId from #TMP_PlayerTypeInvitees)

		-- Delete all duplicate playerType invitees from EventInvitees temp table
		----Select * from #TMP_DuplicatePlayers
		Delete from #TMPEventInvitees Where InviteeType = 'P' and InviteeCode in (Select PlayerId from #TMP_DuplicatePlayers)

		Set @DeletedPlayerNames = (SELECT STUFF((Select ',' + FullName from #TMP_DuplicatePlayers FOR XML PATH('')),1,1,''))
		
		--SET @MaxTryOutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId) - 1
		
		-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
		DECLARE @isEvaluationTypeEvent BIT = 0, @isTryoutOrTest BIT = NULL
		IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
				JOIN
			ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
			Where EM.EventMetaId = @EventMetaId
			AND PT.IsEvaluationRequired = 1
			AND EM.DeletedDate IS NULL)
		BEGIN
			Set @isEvaluationTypeEvent = 1
			Declare @inviteStatus VARCHAR(1) = 'J'
			IF EXISTS(SELECT 1 FROM EventMeta Where EventMetaId = @EventMetaId AND DeletedDate IS NULL AND ProgramTypeCode = 'TRYOUT')
			BEGIN
				SET @isTryoutOrTest = 1
				SET @inviteStatus = 'P'
			END
			ELSE
			BEGIN
				SET @isTryoutOrTest = 0
			END

			DECLARE @UserEditionCategory VARCHAR(30) = ''
			SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
				JOIN
			EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
			WHERE 
				UI.UserId = @CreatedBy 
				AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
			IF (@UserEditionCategory = 'Player') 
			BEGIN
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, HasAttended, CreateDate, CreatedBy , IsInWaitingList)
				OUTPUT Inserted.TryoutId INTO @TryoutPlayer
				SELECT @eventMetaId, @CreatedBy, NULL, @inviteStatus, 0, @CurrentDate, @CreatedBy, 0

				INSERT INTO [dbo].[TryoutContract] (TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
				SELECT Id, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE UseFor = 'evaluation' AND StatusName = 'NEW')
						,@CurrentDate, @CreatedBy, @CurrentDate
					FROM @TryoutPlayer
			END
			ELSE
			BEGIN
				-- INSERT INTO TRYOUT (ALL PLAYER OF ORGANIZATION)
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, HasAttended, CreateDate, CreatedBy , IsInWaitingList)
				OUTPUT Inserted.TryoutId INTO @TryoutPlayer
				SELECT @eventMetaId, OP.UserId, NULL, @inviteStatus, 0, @CurrentDate, @CreatedBy, 0
				FROM
					#TMP_PlayerOnly T
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON T.PlayerId = OP.PlayerId	
				INNER JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				LEFT JOIN
					[dbo].[Tryouts] TOU WITH (NOLOCK)
					ON OP.UserId = TOU.UserId
					AND TOU.EventMetaId = @EventMetaId
					AND TOU.DeletedDate IS NULL
				WHERE 
					OP.DeletedDate IS NULL
					AND VUL.UserStatusId NOT IN (Select StatusId FROM
				ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
					AND TOU.UserId IS NULL;
				
				INSERT INTO [dbo].[TryoutContract]
				(TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
				SELECT Id, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
							WHERE UseFor = 'evaluation' AND StatusName = 'NEW')
						,@CurrentDate, @CreatedBy, @CurrentDate
				FROM @TryoutPlayer
			
				--==========
				INSERT INTO #Tmp_PlayerUser
				SELECT OP.UserId 
				FROM
					#TMP_PlayerOnly TP
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON TP.PlayerId = OP.PlayerId
				INNER JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				WHERE
				  VUL.UserStatusId NOT IN (Select StatusId FROM
				ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
					AND OP.DeletedDate IS NULL
			
				-- DELETE FROM TRYOUT WHO ARE NOT INVITED (WHEN EDITING INVITEES)
				-- only when in 'pending' state will delete
				UPDATE T
				SET
					T.DeletedDate = @CurrentDate
					,T.DeletedBy = @CreatedBy
				FROM 
					[dbo].[Tryouts] T WITH (NOLOCK)
				WHERE 
					T.EventMetaId = @EventMetaId
					AND T.UserId NOT IN (SELECT UserId 
											FROM #Tmp_PlayerUser)
					AND T.InviteStatus = 'P'
					AND T.DeletedDate IS NULL;
			END
		END;
			
		select * from 	#TMPEventInvitees
		
		--======== inserting into eventinvitees
		INSERT INTO EventInvitees
		(EventMetaId, InviteeType, InviteeCode, IsActive,CreatedBy,CreatedDate)
		SELECT @EventMetaId, T.InviteeType,T.InviteeCode, 1,@CreatedBy,@CurrentDate
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		RIGHT JOIN	
			 #TMPEventInvitees T
			 ON EI.InviteeType = T.InviteeType
			 AND EI.InviteeCode = T.InviteeCode
			 AND EI.DeletedDate IS NULL
			 AND EI.EventMetaId = @EventMetaId
			 AND ISNULL(EI.AllPlayerFlag,0) = 0
		WHERE 
			EI.EventMetaId IS NULL

		
	
		IF EXISTS (SELECT 1 FROM #TMPAllPlayer)
		BEGIN
			INSERT INTO EventInvitees
			(EventMetaId, InviteeType, InviteeCode, IsActive,CreatedBy,CreatedDate, AllPlayerFlag )
			SELECT @EventMetaId, 'P',OP.PlayerId, 1,@CreatedBy,@CurrentDate, 1
			FROM 
				#TMPAllPlayer T
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OP.OrganizationId = T.InviteeCode
			INNER JOIN
				VWOrgUserLatestStatus VUL
				ON OP.OrganizationId = VUL.OrganizationId
				AND OP.UserId = VUL.UserId
			LEFT JOIN
				[dbo].[EventInvitees] EI WITH (NOLOCK)
				ON OP.PlayerId = EI.InviteeCode
				AND EI.InviteeType = 'P'
				AND EI.DeletedDate IS NULL
				AND EI.EventMetaId = @EventMetaId
				AND EI.AllPlayerFlag = 1
			WHERE 
				EI.EventMetaId IS NULL 
				AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'));
			
		END;
		ELSE
		BEGIN
			UPDATE InviteesAttendance
			SET
				DeletedBy = @CreatedBy,
				DeletedDate = @CurrentDate
			WHERE EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees] 
											WHERE AllPlayerFlag = 1
											AND EventMetaId = @EventMetaId
											AND DeletedDate IS NULL)
			AND DeletedDate IS NULL;
		
			UPDATE 
				[dbo].[EventInvitees] 
			SET DeletedBy = @CreatedBy,
				DeletedDate = @CurrentDate
			WHERE
				AllPlayerFlag = 1
				AND EventMetaId = @EventMetaId
				AND DeletedDate IS NULL
		END;

		IF (@isTryoutOrTest != 1 AND @isTryoutOrTest IS NOT NULL)
		BEGIN
			Create Table #Tmp_AllInvitees
			(
				 UserId INT,
				 EventInviteesId INT, 
				 FullName VARCHAR(200), 
				 UserProfileImage VARCHAR(400), 
				 AttendanceFlag BIT
			 )

			DECLARE @AllowEdit BIT
			Insert into #Tmp_AllInvitees
			Exec [dbo].[sp.EventMeta.InviteesList]
			@EventMetaId = @EventMetaId
			,@RequestingUserId = @CreatedBy
			,@IncludeAllInvitees = 1
			,@RootURL	 = ''
			,@AllowEdit = @AllowEdit OUTPUT
			Select * from #Tmp_AllInvitees

			INSERT INTO InviteesAttendance (EventInviteesId, UserID, IsSignUped, AcceptEvent, AttendanceFlag, SignUpDate)
			SELECT AI.EventInviteesId, AI.UserId, ISNULL(EM.IsSignUpRequired,0),(CASE WHEN ISNULL(EM.IsSignUpRequired,0) = 0 THEN 1 ELSE 0 END), 0, @CurrentDate
				FROM #Tmp_AllInvitees AI WITH (NOLOCK)
				JOIN
				EventInvitees EI ON AI.EventInviteesId = EI.EventInviteesId
				JOIN
				EventMeta EM WITH (NOLOCK) ON EI.EventMetaId = EM.EventMetaId
				JOIN
				OrgPlayer OP ON AI.UserId = OP.UserId AND op.OrganizationId = em.OwnerOrganizationId
				LEFT JOIN
				InviteesAttendance IA ON EI.EventInviteesId = IA.EventInviteesId OR EM.EventMetaId = IA.EventMetaId
				WHERE EI.EventMetaId = @EventMetaId 
				AND OP.DeletedDate IS NULL
				AND EI.DeletedDate IS NULL
				AND EM.DeletedDate IS NULL
				AND IA.InviteesAttendanceId IS NULL
				
			
			IF (@IsTeamEvent = 1)
			BEGIN
				CREATE TABLE #TMP_TeamMembers
				(
					CoachPlayerId INT,
					UserId INT,
					FirstName VARCHAR(100),
					LastName VARCHAR(100),
					UserEmail VARCHAR(256),
					UserType VARCHAR(1),
					CoachRole VARCHAR(100)
				)
				INSERT INTO #TMP_TeamMembers
				EXEC [dbo].[sp.TeamMember.Get]
				@SeasonTeamId = @seasonTeamId
				,@RequestingUserId = @CreatedBy

				--Select * from Tryouts
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, HasAttended, CreateDate, CreatedBy , IsInWaitingList)
				SELECT @EventMetaId, TTM.UserId, NULL,'J', 0, @CurrentDate, @CreatedBy, NULL
					From #TMP_TeamMembers TTM
					JOIN
					EventMeta EM WITH (NOLOCK) ON EM.EventMetaId = @EventMetaId
					LEFT JOIN 
					Tryouts T ON TTM.UserId = T.UserId AND EM.EventMetaId = T.EventMetaId AND T.DeletedDate IS NULL
					Where
					TTM.UserType = 'P'
					AND EM.DeletedDate IS NULL
					AND T.TryoutId IS NULL

				Insert Into InviteesAttendance(EventMetaId, UserID, IsSignUped, AcceptEvent, AttendanceFlag, SignUpDate)
				Select @EventMetaId, TTM.UserId, ISNULL(EM.IsSignUpRequired,0),(CASE WHEN ISNULL(EM.IsSignUpRequired,0) = 0 THEN 1 ELSE 0 END), 0, @CurrentDate 
					From #TMP_TeamMembers TTM
					JOIN
					EventMeta EM WITH (NOLOCK) ON EM.EventMetaId = @EventMetaId
					LEFT JOIN
					InviteesAttendance IA ON (IA.UserID = TTM.UserId AND (IA.EventMetaId = EM.EventMetaId OR IA.EventInviteesId IN (Select EventInviteesId from EventInvitees Where EventMetaId = @EventMetaId)))
					Where
					TTM.UserType = 'P'
					AND IA.InviteesAttendanceId IS NULL
			END
		END
		
		--=============

		UPDATE IA
		SET
			IA.DeletedBy = @CreatedBy,
		IA.DeletedDate = @CurrentDate
		FROM 
			InviteesAttendance IA
			WHERE EventInviteesId IN
				(
				SELECT EI.EventInviteesId FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
				LEFT JOIN	
					 #TMPEventInvitees T
					 ON EI.InviteeType = T.InviteeType
					 AND EI.InviteeCode = T.InviteeCode
				WHERE 
					T.InviteeCode IS NULL 
					AND EI.EventMetaId = @EventMetaId 
					AND EI.DeletedDate IS NULL
					AND ISNULL(EI.AllPlayerFlag,0) = 0
					AND EI.InviteeType <> 'U'
				)
			AND IA.DeletedDate IS NULL

		UPDATE EI
		SET EI.DeletedBy = @CreatedBy,
		EI.DeletedDate = @CurrentDate
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		LEFT JOIN	
			 #TMPEventInvitees T
			 ON EI.InviteeType = T.InviteeType
			 AND EI.InviteeCode = T.InviteeCode
		WHERE 
			T.InviteeCode IS NULL 
			AND EI.EventMetaId = @EventMetaId 
			AND EI.DeletedDate IS NULL
			AND ISNULL(EI.AllPlayerFlag,0) = 0
			AND EI.InviteeType <> 'U'
		
	END;
END;