

/*THIS PROCEDURE IS USED FOR BULK INSERT EVENT INVITEES
@Created By: Manoj Kumar Shrestha
Created Date: 11-Mar-20015
Test: 




DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100), @DeletedPlayerNames VARCHAR(1000)
EXEC [dbo].[sp.EventInvitees.BulkInsert]
	@EventMetaId  = 2550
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
Updated By: Manoj	
Change Log Date: 15-Jul-2015
Desc: 

Updated By: Manoj Kumar Shrestha
Change Log Date: 19-May-2016, 12-Sep-2017
Desc: inserting invited users(non member) in EventInvitees

Updated By: Manoj	
Change Log Date: 11-Dec-2017
Desc: Signed up user are inserted into Tryout table (when eventType changed to 'Program' with Evaluation required from another Event Type)

*/

ALTER PROCEDURE [dbo].[sp.EventInvitees.BulkInsert]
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
	DECLARE @checkAttendance BIT;
	
	CREATE TABLE #TMPEventInvitees(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	CREATE TABLE #TMPAllPlayer(ID INT IDENTITY(1,1), InviteeType CHAR(1), InviteeCode INT);
	
	--======== FIND OUT TEAMEVENT OR ORGANIZATION EVENT ======
	-- ADDED ON 20-NOV-2015 =============
	SELECT @IsTeamEvent = IsTeamEvent, @IsOrganizationEvent = IsOrganizationEvent
	, @OrganizationId = OwnerOrganizationId, @SeasonTeamId = SeasonTeamId, @checkAttendance = CheckAttendance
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
			SELECT @EventMetaId, 'P',OP.PlayerId, 1,@CreatedBy,@CurrentDate, 1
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
			SELECT @EventMetaId, 'P',OP.PlayerId, 1,@CreatedBy,@CurrentDate, 1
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
		END;

		-- Delete all duplicate playerType invitees from EventInvitees temp table
		----Select * from #TMP_DuplicatePlayers
		--Delete from #TMPEventInvitees Where InviteeType = 'P' and InviteeCode in (Select PlayerId from #TMP_DuplicatePlayers)

		--Set @DeletedPlayerNames = (SELECT STUFF((Select ',' + FullName from #TMP_DuplicatePlayers FOR XML PATH('')),1,1,''))
		Set @DeletedPlayerNames = ''
		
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

			DECLARE @UserEditionCategory VARCHAR(30) = ''
			SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
				JOIN
			EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
			WHERE 
				UI.UserId = @CreatedBy 
				AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
			-- IF REQUESTING USER IS PLAYER, INSERT HIM IN TRYOUTS FOR SELF EXECUTION OF PROGRAM BY PLAYER
			IF (@UserEditionCategory = 'Player') 
			BEGIN
				IF NOT EXISTS (SELECT 1 FROM Tryouts WITH (NOLOCK)
								WHERE EventMetaId = @EventMetaId AND UserId = @CreatedBy)
				BEGIN
					INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
					OUTPUT Inserted.TryoutId INTO @TryoutPlayer
					SELECT @eventMetaId, @CreatedBy, NULL, 'J', @CurrentDate, @CreatedBy, 0
					-- InsertAttendance

					INSERT INTO [dbo].[TryoutContract] (TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
					SELECT Id, NULL --(SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE UseFor = 'evaluation' AND StatusName = 'NEW')
							,@CurrentDate, @CreatedBy, @CurrentDate
						FROM @TryoutPlayer
				END;
			END
			ELSE
			BEGIN
				-- INSERT INTO TRYOUT (ALL PLAYER OF ORGANIZATION)
				INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
				OUTPUT Inserted.TryoutId INTO @TryoutPlayer
				SELECT @eventMetaId, OP.UserId, NULL,
				(CASE WHEN IA.UserId IS NOT NULL THEN 'J' ELSE 'P' END)
				, @CurrentDate, @CreatedBy, 0
				FROM
					#TMP_PlayerOnly T
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON T.PlayerId = OP.PlayerId	
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON OP.UserId = IA.UserId
					AND IA.EventMetaId = @EventMetaId
					AND IA.IsSignUped = 1
					AND IA.DeletedDate IS NULL
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				LEFT JOIN
					[dbo].[Tryouts] TOU WITH (NOLOCK)
					ON OP.UserId = TOU.UserId
					AND TOU.EventMetaId = @EventMetaId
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
				SELECT @eventMetaId, UI.UserId, NULL, 
				(CASE WHEN IA.UserId IS NOT NULL THEN 'J' ELSE 'P' END)
				, @CurrentDate, @CreatedBy, 0
				FROM
					#TMPEventInvitees T
				INNER JOIN
					[dbo].[UserInfo] UI WITH (NOLOCK)
					ON T.InviteeCode = UI.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON UI.UserId = IA.UserId
					AND IA.EventMetaId = @EventMetaId
					AND IA.IsSignUped = 1
					AND IA.DeletedDate IS NULL
				LEFT JOIN
					[dbo].[Tryouts] TOU WITH (NOLOCK)
					ON UI.UserId = TOU.UserId
					AND TOU.EventMetaId = @EventMetaId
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
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON IA.UserId = UI.UserId
				LEFT JOIN
					dbo.Tryouts T
					ON IA.EventMetaId = T.EventMetaId
					AND IA.UserId = T.UserId
					AND T.DeletedDate IS NULL
				WHERE
					IA.EventMetaId = @EventMetaId
					AND IA.IsSignuped = 1 
					AND UI.EditionCategoryShortName = 'PL'
					AND T.TryoutId IS NULL
					AND IA.DeletedDate IS NULL;
					
				-- update user who had signed up but is in pending state in tryout table
				UPDATE 
					T
				SET 
					T.InviteStatus = 'J'
				FROM
					dbo.InviteesAttendance IA
				INNER JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON IA.UserId = UI.UserId
				INNER JOIN
					dbo.Tryouts T
					ON IA.EventMetaId = T.EventMetaId
					AND IA.UserId = T.UserId
					AND T.DeletedDate IS NULL
				WHERE
					IA.EventMetaId = @EventMetaId
					AND IA.IsSignuped = 1 
					AND UI.EditionCategoryShortName = 'PL'
					AND IA.DeletedDate IS NULL;
				
				
				INSERT INTO [dbo].[TryoutContract]
				(TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
				SELECT Id, NULL /*(SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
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
					
				
				--Create Table #Tmp_AllInvitees
				--(
				--		UserId INT,
				--		EventInviteesId INT, 
				--		FullName VARCHAR(200), 
				--		UserProfileImage VARCHAR(400), 
				--		AttendanceFlag BIT
				--	)

				--DECLARE @AllowEdit BIT
				--Insert into #Tmp_AllInvitees
				--Exec [dbo].[sp.EventMeta.InviteesList]
				--@EventMetaId = @EventMetaId
				--,@RequestingUserId = @CreatedBy
				--,@IncludeAllInvitees = 1
				--,@RootURL	 = ''
				--,@AllowEdit = @AllowEdit OUTPUT

				--IF (@isTryoutOrTest != 1 AND @isTryoutOrTest IS NOT NULL)
				--BEGIN
					--INSERT INTO InviteesAttendance (EventInviteesId, UserID, IsSignUped, AcceptEvent, AttendanceFlag, SignUpDate)
					--SELECT AI.EventInviteesId, AI.UserId, ISNULL(EM.IsSignUpRequired,0),(CASE WHEN ISNULL(EM.IsSignUpRequired,0) = 0 THEN 1 ELSE 0 END), 0, @CurrentDate
					--	FROM #Tmp_AllInvitees AI WITH (NOLOCK)
					--	JOIN
					--	EventInvitees EI ON AI.EventInviteesId = EI.EventInviteesId
					--	JOIN
					--	EventMeta EM WITH (NOLOCK) ON EI.EventMetaId = EM.EventMetaId
					--	JOIN
					--	OrgPlayer OP ON AI.UserId = OP.UserId AND op.OrganizationId = em.OwnerOrganizationId
					--	LEFT JOIN
					--	InviteesAttendance IA ON EI.EventInviteesId = IA.EventInviteesId OR EM.EventMetaId = IA.EventMetaId
					--	WHERE EI.EventMetaId = @EventMetaId 
					--	AND OP.DeletedDate IS NULL
					--	AND EI.DeletedDate IS NULL
					--	AND EM.DeletedDate IS NULL
					--	AND IA.InviteesAttendanceId IS NULL
				--END
			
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
					SELECT @EventMetaId, TTM.UserId, NULL,'J', @CurrentDate, @CreatedBy, NULL
						From #TMP_TeamMembers TTM
						LEFT JOIN 
						Tryouts T ON TTM.UserId = T.UserId AND T.EventMetaId = @EventMetaId AND T.DeletedDate IS NULL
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
					Select @EventMetaId, TTM.UserId, CASE WHEN @isTryoutOrTest = 1 THEN 0 ELSE ISNULL(EM.IsSignUpRequired,0) END,(CASE WHEN ISNULL(EM.IsSignUpRequired,0) = 0 THEN 1 ELSE 0 END), (CASE WHEN (@isTryoutOrTest != 1 AND @checkAttendance = 1) THEN 1 ELSE 0 END), @CurrentDate 
					,@SeasonTeamId
						From #TMP_TeamMembers TTM
						JOIN
						EventMeta EM WITH (NOLOCK) ON EM.EventMetaId = @EventMetaId
						LEFT JOIN
						InviteesAttendance IA ON (IA.UserID = TTM.UserId AND (IA.EventMetaId = EM.EventMetaId OR IA.EventInviteesId IN (Select EventInviteesId from EventInvitees Where EventMetaId = @EventMetaId))) AND IA.DeletedDate IS NULL
						Where
						TTM.UserType = 'P'
						AND IA.InviteesAttendanceId IS NULL
				END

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
					--AND EI.InviteeType <> 'U'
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
			--AND EI.InviteeType <> 'U'
		
	END;

	drop table #Tmp_PlayerUser;
END;