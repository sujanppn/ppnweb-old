
/*THIS PROCEDURE IS USED FOR BULK INSERT EVENT INVITEES
@Created By: Manoj Kumar Shrestha
Created Date: 11-Sep-2017
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @DeletedPlayerNames VARCHAR(1000)
EXEC [dbo].[sp.MultiEventInvitees.BulkInsert]
	@EventMetaId  =  -- table type
	,@ParentEventId
	, @InviteeXml = '<INVITEES>
							<INVITE TYPE="S">52</INVITE>  -- Season Id
							</INVITEES>'
	, @IsActive  = 1
	, @CreatedBy  = 3
	, @CreatedDate  = ''
	, @MsgType	 =	@MsgType OUTPUT
	, @MsgText	 =	@MsgText OUTPUT
	,@DeletedPlayerNames  = @DeletedPlayerNames OUTPUT

*/

/*
Updated By: 
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.MultiEventInvitees.BulkInsert]
(
	@EventMetaId	UT_EventMetaId READONLY
	,@ParentEventMetaId BIGINT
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
	DECLARE @checkAttendance BIT;
	
	CREATE TABLE #TMPEventInvitees(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	CREATE TABLE #TMPAllPlayer(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	
	--======== FIND OUT TEAMEVENT OR ORGANIZATION EVENT ======
	-- ADDED ON 20-NOV-2015 =============
	SELECT @IsTeamEvent = IsTeamEvent, @IsOrganizationEvent = IsOrganizationEvent
	, @OrganizationId = OwnerOrganizationId, @SeasonTeamId = SeasonTeamId, @checkAttendance = CheckAttendance
	FROM [dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @ParentEventMetaId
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
	
	--IF (ISNULL(@InviteeXML,'') <> '')
	--select @InviteeXML
	IF @InviteeXML IS NOT NULL
	BEGIN
		
		-- SELECTING Player only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT DISTINCT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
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
		SELECT DISTINCT
			doc.col.value('@TYPE', 'nvarchar(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[OrgSeasonTeam] OST WITH(NOLOCK) 
			ON (OST.[SeasonTeamId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')='T')
		WHERE 
			OST.DeletedDate IS NULL
			AND OST.RosterStatus ='A'
		
		-- selecting Group only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT DISTINCT
			doc.col.value('@TYPE', 'nvarchar(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[OrgGroup] OG WITH(NOLOCK) 
			ON (OG.[OrgGroupId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')='G')
			
		-- Selecting Coach only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT DISTINCT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
			FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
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
		SELECT DISTINCT
			doc.col.value('@TYPE', 'nvarchar(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[UserInfo] UI WITH(NOLOCK) 
			ON (UI.[UserId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')= 'N')
		WHERE 
			UI.DeletedDate IS NULL;

		INSERT INTO #TMPAllPlayer(InviteeType,InviteeCode)
		SELECT DISTINCT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
			FROM @InviteeXML.nodes('/INVITEES/INVITE') doc(col)
			INNER JOIN 
			[dbo].[OrgSeason] OS WITH(NOLOCK) 
			ON (OS.SeasonId = doc.col.value('.', 'int')AND doc.col.value('@TYPE', 'char(1)') = 'S')
		WHERE 
			OS.DeletedDate IS NULL
			AND OS.IsActive = 1

		--=============================================== FOR TRYOUT =============
		-- to insert player only in table
		CREATE TABLE #TMP_PlayerOnly (PlayerId INT);
		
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

		END;
		IF EXISTS (SELECT 1 FROM #TMPEventInvitees)
		BEGIN
			--get player only from the team
			INSERT INTO #TMP_PlayerOnly
			SELECT DISTINCT OP.PlayerId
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
			SELECT DISTINCT OP.PlayerId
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
			SELECT DISTINCT OP.PlayerId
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
		SELECT DISTINCT OP.PlayerId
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
			DISTINCT  OP.PlayerId as PlayerId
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
			DISTINCT OP.PlayerId as PlayerId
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

		--======== inserting into eventinvitees
		
		INSERT INTO EventInvitees
		(EventMetaId, InviteeType, InviteeCode, IsActive,CreatedBy,CreatedDate)
		SELECT E.EventMetaId, T.InviteeType,T.InviteeCode, 1,@CreatedBy,@CurrentDate
		FROM 
			#TMPEventInvitees T
		CROSS JOIN
			@EventMetaId E
		
		--Set @DeletedPlayerNames = (SELECT STUFF((Select ',' + FullName from #TMP_DuplicatePlayers FOR XML PATH('')),1,1,''))
		Set @DeletedPlayerNames = ''
		
		--SET @MaxTryOutNumber = [dbo].[Fn.GenerateTryoutNumber]( 0, @EventMetaId) - 1
		
		-- IF EVENT TYPE IS EVALUATION REQUIRED, THEN INSERT USER INTO TRYOUTS WITH JOINED STATUS
		DECLARE @isEvaluationTypeEvent BIT = 0, @isTryoutOrTest BIT = NULL
		IF EXISTS(Select 1 from EventMeta EM WITH (NOLOCK) 
				JOIN
			ProgramType PT WITH (NOLOCK) ON EM.ProgramTypeCode = PT.ProgramTypeCode
			Where EM.EventMetaId = @ParentEventMetaId
			AND PT.IsEvaluationRequired = 1
			AND EM.DeletedDate IS NULL)
		BEGIN
			Set @isEvaluationTypeEvent = 1
			--Declare @inviteStatus VARCHAR(1) = 'J'
			IF EXISTS(SELECT 1 FROM EventMeta Where EventMetaId = @ParentEventMetaId AND DeletedDate IS NULL AND ProgramTypeCode = 'TRYOUT')
			BEGIN
				SET @isTryoutOrTest = 1
				--SET @inviteStatus = 'P'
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
			
			--select * from @EventMetaId
			-- IF REQUESTING USER IS PLAYER, INSERT HIM IN TRYOUTS FOR SELF EXECUTION OF PROGRAM BY PLAYER
			IF (@UserEditionCategory = 'Coach') 
			BEGIN
				-- INSERT INTO TRYOUT (ALL PLAYER OF ORGANIZATION)
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
				OUTPUT Inserted.TryoutId INTO @TryoutPlayer
				SELECT E.EventMetaId, OP.UserId, NULL,
				(CASE WHEN IA.UserId IS NOT NULL THEN 'J' ELSE 'P' END)
				, @CurrentDate, @CreatedBy, 0
				FROM
					#TMP_PlayerOnly T
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON T.PlayerId = OP.PlayerId	
				CROSS JOIN
					@EventMetaId E
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON OP.UserId = IA.UserId
					AND IA.EventMetaId = E.EventMetaId
					AND IA.IsSignUped = 1
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				LEFT JOIN
					[dbo].[Tryouts] TOU WITH (NOLOCK)
					ON OP.UserId = TOU.UserId
					AND TOU.EventMetaId = E.EventMetaId
					AND TOU.DeletedDate IS NULL
				WHERE 
					OP.DeletedDate IS NULL
					AND VTU.OrgUserStatusId IS NULL
					AND TOU.TryoutId IS NULL;
				
				/*INSERT INTO [dbo].[TryoutContract]
				(TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
				SELECT Id, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
							WHERE UseFor = 'evaluation' AND StatusName = 'NEW')
						,@CurrentDate, @CreatedBy, @CurrentDate
				FROM @TryoutPlayer*/
				
				--======= INSERTING NON MEMBER IN TRYOUT
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
				OUTPUT Inserted.TryoutId INTO @TryoutPlayer
				SELECT E.eventMetaId, UI.UserId, NULL, 
				(CASE WHEN IA.UserId IS NOT NULL THEN 'J' ELSE 'P' END)
				, @CurrentDate, @CreatedBy, 0
				FROM
					#TMPEventInvitees T
				INNER JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON T.InviteeCode = UI.UserId
				CROSS JOIN
					@EventMetaId E
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON UI.UserId = IA.UserId
					AND IA.EventMetaId = E.EventMetaId
					AND IA.IsSignUped = 1
				LEFT JOIN
					[dbo].[Tryouts] TOU WITH (NOLOCK)
					ON UI.UserId = TOU.UserId
					AND TOU.EventMetaId = E.EventMetaId
					AND TOU.DeletedDate IS NULL
				WHERE 
					UI.DeletedDate IS NULL
					AND T.InviteeType = 'U'
					AND TOU.TryoutId IS NULL;
					
				-- INSERT USER WHOSE HAD SIGNED UP BUT NOT IN TRYOUT TABLE (User singuped but not in  EventInvitees table)
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
				OUTPUT Inserted.TryoutId INTO @TryoutPlayer
				SELECT IA.EventMetaId, IA.UserId, NULL, 'J', @CurrentDate, @CreatedBy, 0
				FROM
					dbo.InviteesAttendance IA
				INNER JOIN
					dbo.UserInfo UI
					ON IA.UserId = UI.UserId
				INNER JOIN
					dbo.EditionCategory EC
					ON EC.EditionCategoryId = UI.EditionCategoryId
				LEFT JOIN
					dbo.Tryouts T
					ON IA.EventMetaId = T.EventMetaId
					AND IA.UserId = T.UserId
					AND T.DeletedDate IS NULL
				WHERE
					IA.EventMetaId IN (SELECT EventMetaId FROM @EventMetaId)
					AND IA.IsSignuped = 1 
					AND EC.ShortName = 'PL'
					AND T.TryoutId IS NULL
					AND IA.DeletedDate IS NULL;
				
				INSERT INTO [dbo].[TryoutContract]
				(TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
				SELECT Id, NULL/*(SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
							WHERE UseFor = 'evaluation' AND StatusName = 'NEW')*/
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
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE
					 VTU.OrgUserStatusId IS NULL
					AND OP.DeletedDate IS NULL
			
				INSERT INTO #Tmp_PlayerUser
				SELECT InviteeCode 
				FROM 
					#TMPEventInvitees
				WHERE
					InviteeType = 'U'
					
				
			
				IF (@IsTeamEvent = 1)
				BEGIN
					CREATE TABLE #TMP_TeamMembers
					(
						CoachPlayerId INT,
						UserId INT,
						FirstName VARCHAR(100),
						LastName VARCHAR(100),
						FullName VARCHAR(300),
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
					SELECT E.EventMetaId, TTM.UserId, NULL,'J', @CurrentDate, @CreatedBy, NULL
						From #TMP_TeamMembers TTM
						CROSS JOIN
							@EventMetaId E
						LEFT JOIN 
						Tryouts T ON TTM.UserId = T.UserId AND T.EventMetaId = E.EventMetaId AND T.DeletedDate IS NULL
						Where
						TTM.UserType = 'P'
						AND T.TryoutId IS NULL

					INSERT INTO [dbo].[TryoutContract]
					(TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
					SELECT Id, NULL/*(SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
								WHERE UseFor = 'evaluation' AND StatusName = 'NEW')*/
							,@CurrentDate, @CreatedBy, @CurrentDate
					FROM @TryoutPlayer

					
					Insert Into InviteesAttendance(EventMetaId, UserID, IsSignUped, AcceptEvent, AttendanceFlag, SignUpDate, SeasonTeamId)
					Select E.EventMetaId, TTM.UserId, CASE WHEN @isTryoutOrTest = 1 THEN 0 ELSE ISNULL(EM.IsSignUpRequired,0) END,(CASE WHEN ISNULL(EM.IsSignUpRequired,0) = 0 THEN 1 ELSE 0 END), (CASE WHEN (@isTryoutOrTest != 1 AND @checkAttendance = 1) THEN 1 ELSE 0 END), @CurrentDate 
					,@SeasonTeamId
						From #TMP_TeamMembers TTM
						CROSS JOIN
							@EventMetaId E
						JOIN
						EventMeta EM WITH (NOLOCK) ON EM.EventMetaId = E.EventMetaId
						LEFT JOIN
						InviteesAttendance IA ON (IA.UserID = TTM.UserId AND (IA.EventMetaId = EM.EventMetaId )) AND IA.DeletedDate IS NULL
						Where
						TTM.UserType = 'P'
						AND IA.InviteesAttendanceId IS NULL
				END

				
			END
		END;

		
		
	END;
END;