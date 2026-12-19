
/*THIS PROCEDURE IS USED Remove Invitees in bulk 
@Created By: Manoj Kumar Shrestha
Created Date: 19-Dec-2016
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.EventInvitees.BulkRemove]
	@EventMetaId  = 2550
	, @NewInviteeXml = '<INVITEES>
							<INVITE TYPE="S">52</INVITE>  -- Season Id
							</INVITEES>'
	, @RequestingUserId  = 3
	, @MsgType	 =	@MsgType OUTPUT
	, @MsgText	 =	@MsgText OUTPUT
	
SELECT @MsgType, @MsgText

*/

/*
Updated By: 	
Change Log Date: 
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.EventInvitees.BulkRemove]
(
	@EventMetaId	INT = 0
	, @TobeRemovedInviteeXML xml = ''
	, @RequestingUserId INT = 0
	, @MsgType	VARCHAR(10) =	NULL OUTPUT
	, @MsgText	VARCHAR(200) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	--Initialize XML Pointer
	DECLARE @MaxTryOutNumber INT
	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	DECLARE @Tryoutplayer TABLE (ID INT);
	DECLARE @IsTeamEvent BIT, @IsOrganizationEvent BIT, @OrganizationId INT, @SeasonTeamId INT;
	DECLARE @checkAttendance BIT;
	
	CREATE TABLE #TMPEventInvitees(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	CREATE TABLE #TMPAllPlayer(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	
	--======== FIND OUT TEAMEVENT OR ORGANIZATION EVENT ======
	SELECT @IsTeamEvent = IsTeamEvent, @IsOrganizationEvent = IsOrganizationEvent
	, @OrganizationId = OwnerOrganizationId, @SeasonTeamId = SeasonTeamId, @checkAttendance = CheckAttendance
	FROM [dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId
	AND DeletedDate IS NULL;
	
	/*CREATE TABLE #Tmp_PlayerUser (UserId INT);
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
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE 
			OSTR.SeasonTeamId = @SeasonTeamId
			AND VTU.OrgUserStatusId IS NULL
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
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE 
			OP.OrganizationId = @OrganizationId
			AND VTU.OrgUserStatusId IS NULL
			AND OP.DeletedDate IS NULL;
			
	END;
	*/

	IF @TobeRemovedInviteeXML IS NOT NULL
	BEGIN
		
		-- SELECTING Player only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @TobeRemovedInviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
		[dbo].[OrgPlayer] OP WITH(NOLOCK) ON (OP.PlayerId =doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'char(1)') = 'P')
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE
		OP.DeletedDate IS NULL
		AND VTU.OrgUserStatusId IS NULL

		-- selecting Team only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'nvarchar(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @TobeRemovedInviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) 
			ON (OST.[SeasonTeamId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')='T')
		WHERE 
			OST.DeletedDate IS NULL
			AND OST.RosterStatus ='A'
		
		-- selecting Group only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'nvarchar(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @TobeRemovedInviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[OrgGroup] OG WITH(NOLOCK) 
			ON (OG.[OrgGroupId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')='G')
			
		-- Selecting Coach only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
			FROM @TobeRemovedInviteeXML.nodes('/INVITEES/INVITE') doc(col)
			INNER JOIN
				[dbo].[OrganizationCoach] OC WITH(NOLOCK) 
				ON (OC.CoachId = doc.col.value('.', 'int')
				AND doc.col.value('@TYPE', 'char(1)')  = 'C')
			LEFT  JOIN
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			WHERE 
			OC.DeletedDate IS NULL
			AND VTU.OrgUserStatusId IS NULL
		
		-- SELECTING NON MEMBER OF THE ORGANIZATION
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'nvarchar(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @TobeRemovedInviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[UserInfo] UI WITH(NOLOCK) 
			ON (UI.[UserId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')= 'N')
		WHERE 
			UI.DeletedDate IS NULL;

		/*INSERT INTO #TMPAllPlayer(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
			FROM @NewInviteeXML.nodes('/INVITEES/INVITE') doc(col)
			INNER JOIN 
			[dbo].[OrgSeason] OS WITH(NOLOCK) 
			ON (OS.SeasonId = doc.col.value('.', 'int')AND doc.col.value('@TYPE', 'char(1)') = 'S')
		WHERE 
			OS.DeletedDate IS NULL
			AND OS.IsActive = 1*/

		--=============================================== FOR TRYOUT =============
		-- to insert player only in table
		CREATE TABLE #TMP_PlayerOnly (PlayerId INT);
		
		/*
		-- Season all player invited
		IF EXISTS (SELECT 1 FROM #TMPAllPlayer)
		BEGIN
			INSERT INTO #TMP_PlayerOnly
			SELECT OP.PlayerId
			FROM 
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
			INNER JOIN
				[dbo].[SeasonPlayer] SP WITH (NOLOCK)
				ON OP.PlayerId = SP.PlayerId
			INNER JOIN
				#TMPAllPlayer T
				ON SP.SeasonId = T.InviteeCode
				AND T.InviteeType = 'S'
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				OP.DeletedDate IS NULL
				AND SP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL;

		END;*/
		IF EXISTS (SELECT 1 FROM #TMPEventInvitees)
		BEGIN
			--get player only from the team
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
			LEFT JOIN
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				T.InviteeType = 'T'
				AND OST.DeletedDate IS NULL
				AND OST.RosterStatus ='A'
				AND OSTR.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
				AND OP.PlayerId NOT IN (SELECT PlayerId FROM #TMP_PlayerOnly) ;
				
			-- GET Player Only from Group
			INSERT INTO #TMP_PlayerOnly
			SELECT OP.PlayerId
			FROM 
				#TMPEventInvitees T					
			INNER JOIN
				[dbo].[OrgGroup] OG WITH (NOLOCK)
				ON OG.OrgGroupId = T.InviteeCode
			INNER JOIN
				[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
				ON OGM.OrgGroupId = OG.OrgGroupId
			INNER JOIN	
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OG.OrganizationId = OP.OrganizationId
				ANd OGM.UserId = OP.UserId
			LEFT JOIN
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				T.InviteeType = 'G'
				AND OP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
				AND OP.PlayerId NOT IN (SELECT PlayerId FROM #TMP_PlayerOnly) ;
			
			--== get the invitees player
			INSERT INTO #TMP_PlayerOnly
			SELECT OP.PlayerId
			FROM 
				#TMPEventInvitees T					
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON T.InviteeCode = OP.PlayerId
			LEFT JOIN
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId	
			WHERE
				T.InviteeType = 'P'
				AND OP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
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
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE
			T.InviteeType = 'P'
			AND VTU.OrgUserStatusId IS NULL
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
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN 
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE 
			T.InviteeType = 'T'
			AND OST.DeletedDate IS NULL
			AND OST.RosterStatus ='A'
			AND OSTR.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND VTU.OrgUserStatusId IS NULL
			AND OP.PlayerId IN (Select PlayerId from #TMP_PlayerTypeInvitees);
			
		--Select all player type invitees that are already in any Group. i.e InviteeType = 'G'
		INSERT INTO #TMP_DuplicatePlayers (PlayerId, FullName)
		SELECT
			OP.PlayerId as PlayerId
			,UI.FirstName + ' ' + UI.LastName AS FullName
		FROM 
			#TMPEventInvitees T					
		INNER JOIN
			[dbo].[OrgGroup] OG WITH (NOLOCK)
			ON OG.OrgGroupId = T.InviteeCode
		INNER JOIN
			[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
			ON OGM.OrgGroupId = OG.OrgGroupId
		INNER JOIN	
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON OP.OrganizationId = OG.OrganizationId
			AND OP.UserId = OGM.UserId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN 
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE 
			T.InviteeType = 'G'
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND VTU.OrgUserStatusId IS NULL
			AND OP.PlayerId IN (Select PlayerId from #TMP_PlayerTypeInvitees);
			
		--======== First delete invitees from Attendance if any
		UPDATE 
			IA
		SET
			IA.DeletedBy = @RequestingUserId,
			IA.DeletedDate = @CurrentDate
		FROM
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventInvitees] EI WITH (NOLOCK)
			ON EI.EventInviteesId = IA.EventInviteesId
		INNER JOIN
			#TMPEventInvitees T
			ON EI.InviteeType = T.InviteeType
			AND EI.InviteeCode = T.InviteeCode			
		WHERE
			EI.EventMetaId = @EventMetaId
			AND ISNULL(EI.AllPlayerFlag,0) = 0
			AND EI.DeletedDate IS NULL 
			AND IA.DeletedDate IS NULL;
			
		
		-- delete the invitees
		UPDATE
			EI
		SET
			EI.DeletedBy = @RequestingUserId
			,EI.DeletedDate = @CurrentDate
		FROM
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN
			#TMPEventInvitees T
			ON EI.InviteeType = T.InviteeType
			AND EI.InviteeCode = T.InviteeCode			
		WHERE
			EI.EventMetaId = @EventMetaId
			AND ISNULL(EI.AllPlayerFlag,0) = 0
			AND EI.DeletedDate IS NULL 
			
		
		/*IF EXISTS (SELECT 1 FROM #TMPAllPlayer)
		BEGIN
			SELECT @EventMetaId, 'P',OP.PlayerId, 1,@RequestingUserId,@CurrentDate, 1
			FROM 
				#TMPAllPlayer T
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OP.OrganizationId = T.InviteeCode
			LEFT JOIN
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			LEFT JOIN
				[dbo].[EventInvitees] EI WITH (NOLOCK)
				ON OP.PlayerId = EI.InviteeCode
				AND EI.EventMetaId = @EventMetaId
				AND EI.InviteeType = 'P'
				AND EI.DeletedDate IS NULL
				AND EI.AllPlayerFlag = 1
			WHERE 
				EI.EventMetaId IS NULL
				AND OP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL;

			INSERT INTO EventInvitees
			(EventMetaId, InviteeType, InviteeCode, IsActive,CreatedBy,CreatedDate, AllPlayerFlag )
			SELECT @EventMetaId, 'P',OP.PlayerId, 1,@RequestingUserId, @CurrentDate, 1
			FROM 
				#TMPAllPlayer T
			INNER JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OS.SeasonId = T.InviteeCode
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON OP.OrganizationId = OS.OrganizationId
			LEFT JOIN
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			LEFT JOIN
				[dbo].[EventInvitees] EI WITH (NOLOCK)
				ON OP.PlayerId = EI.InviteeCode
				AND EI.EventMetaId = @EventMetaId
				AND EI.InviteeType = 'P'
				AND EI.DeletedDate IS NULL
				--AND EI.AllPlayerFlag = 1
			WHERE 
				EI.EventMetaId IS NULL 
				AND VTU.OrgUserStatusId IS NULL;
			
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
		END;*/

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
			--Declare @inviteStatus VARCHAR(1) = 'J'
			IF EXISTS(SELECT 1 FROM EventMeta Where EventMetaId = @EventMetaId AND DeletedDate IS NULL AND ProgramTypeCode = 'TRYOUT')
			BEGIN
				SET @isTryoutOrTest = 1
				--SET @inviteStatus = 'P'
			END
			ELSE
			BEGIN
				SET @isTryoutOrTest = 0
			END

			
			-- DELETE FROM TryoutContract
			UPDATE
				TC
			SET
				TC.DeletedBy = @RequestingUserId
				,TC.DeletedDate = @CurrentDate
			FROM
				[dbo].[TryoutContract] TC WITH (NOLOCK)
			INNER JOIN
				[dbo].[Tryouts] T WITH (NOLOCK)
				ON TC.TryoutId = T.TryoutId
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON T.UserId = OP.UserId	
			INNER JOIN
				#TMP_PlayerOnly PO
				ON PO.PlayerId = OP.PlayerId
			WHERE
				T.EventMetaId = @EventMetaId 
				AND TC.DeletedDate IS NULL;
			
			-- Delete from Tryouts
			UPDATE
				T
			SET
				T.DeletedBy = @RequestingUserId
				,T.DeletedDate = @CurrentDate
			FROM
				[dbo].[Tryouts] T WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON T.UserId = OP.UserId	
			INNER JOIN
				#TMP_PlayerOnly PO
				ON PO.PlayerId = OP.PlayerId
			WHERE
				T.EventMetaId = @EventMetaId 
				AND T.DeletedDate IS NULL;
			
			
					
											
			/*	IF (@IsTeamEvent = 1)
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

					Delete from @Tryoutplayer
					--Select * from Tryouts
					INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
					OUTPUT Inserted.TryoutId INTO @Tryoutplayer
					SELECT @EventMetaId, TTM.UserId, NULL,'J', @CurrentDate, @CreatedBy, NULL
						From #TMP_TeamMembers TTM
						JOIN
						EventMeta EM WITH (NOLOCK) ON EM.EventMetaId = @EventMetaId
						LEFT JOIN 
						Tryouts T ON TTM.UserId = T.UserId AND EM.EventMetaId = T.EventMetaId AND T.DeletedDate IS NULL
						Where
						TTM.UserType = 'P'
						AND EM.DeletedDate IS NULL
						AND T.TryoutId IS NULL

					INSERT INTO [dbo].[TryoutContract]
					(TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
					SELECT Id, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
								WHERE UseFor = 'evaluation' AND StatusName = 'NEW')
							,@CurrentDate, @CreatedBy, @CurrentDate
					FROM @TryoutPlayer

					
					Insert Into InviteesAttendance(EventMetaId, UserID, IsSignUped, AcceptEvent, AttendanceFlag, SignUpDate)
					Select @EventMetaId, TTM.UserId, CASE WHEN @isTryoutOrTest = 1 THEN 0 ELSE ISNULL(EM.IsSignUpRequired,0) END,(CASE WHEN ISNULL(EM.IsSignUpRequired,0) = 0 THEN 1 ELSE 0 END), (CASE WHEN (@isTryoutOrTest != 1 AND @checkAttendance = 1) THEN 1 ELSE 0 END), @CurrentDate 
						From #TMP_TeamMembers TTM
						JOIN
						EventMeta EM WITH (NOLOCK) ON EM.EventMetaId = @EventMetaId
						LEFT JOIN
						InviteesAttendance IA ON (IA.UserID = TTM.UserId AND (IA.EventMetaId = EM.EventMetaId OR IA.EventInviteesId IN (Select EventInviteesId from EventInvitees Where EventMetaId = @EventMetaId))) AND IA.DeletedDate IS NULL
						Where
						TTM.UserType = 'P'
						AND IA.InviteesAttendanceId IS NULL
				END */

				
			--END
		END;
		
	END;
END;