/*THIS PROCEDURE IS USED FOR BULK INSERT EVENT NEW INVITEES
@Created By: Manoj Kumar Shrestha
Created Date: 13-Sep-2017
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.EventInvitees.BulkInsert]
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

ALTER PROCEDURE [dbo].[sp.MultiEventNewInvitees.BulkInsert]
(
	@EventMeta	UT_EventMetaId READONLY
	,@ParentEventId BIGINT
	, @NewInviteeXML xml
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
	WHERE EventMetaId = @ParentEventId
	AND DeletedDate IS NULL;
	
	

	IF @NewInviteeXML IS NOT NULL
	BEGIN
		
		-- SELECTING Player only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
		FROM @NewInviteeXML.nodes('/INVITEES/INVITE') doc(col)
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
		FROM @NewInviteeXML.nodes('/INVITEES/INVITE') doc(col)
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
		FROM @NewInviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[OrgGroup] OG WITH(NOLOCK) 
			ON (OG.[OrgGroupId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')='G')
			
		-- Selecting Coach only
		INSERT INTO #TMPEventInvitees(InviteeType,InviteeCode)
		SELECT
			doc.col.value('@TYPE', 'char(1)') InviteeType
			,doc.col.value('.', 'int') InviteeCode 
			FROM @NewInviteeXML.nodes('/INVITEES/INVITE') doc(col)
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
		FROM @NewInviteeXML.nodes('/INVITEES/INVITE') doc(col)
		INNER JOIN 
			[dbo].[UserInfo] UI WITH(NOLOCK) 
			ON (UI.[UserId] = doc.col.value('.', 'int') AND doc.col.value('@TYPE', 'nvarchar(1)')= 'N')
		WHERE 
			UI.DeletedDate IS NULL;


		--=============================================== FOR TRYOUT =============
		-- to insert player only in table
		CREATE TABLE #TMP_PlayerOnly (PlayerId INT);
		
		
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
			DISTINCT OP.PlayerId as PlayerId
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
		SELECT EM.EventMetaId, T.InviteeType,T.InviteeCode, 1,@RequestingUserId,@CurrentDate
		FROM 
			#TMPEventInvitees T
		CROSS JOIN
			@EventMeta EM
		LEFT JOIN
			[dbo].[EventInvitees] EI WITH (NOLOCK)
			ON EI.InviteeType = T.InviteeType
			AND EI.EventMetaId = EM.EventMetaId
			 AND EI.InviteeCode = T.InviteeCode
			 AND EI.DeletedDate IS NULL			 
			 AND ISNULL(EI.AllPlayerFlag,0) = 0
		WHERE 
			EI.EventMetaId IS NULL
			
		/*INSERT INTO EventInvitees
		(EventMetaId, InviteeType, InviteeCode, IsActive,CreatedBy,CreatedDate)
		SELECT @EventMetaId, T.InviteeType,T.InviteeCode, 1,@RequestingUserId,@CurrentDate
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
			EI.EventMetaId IS NULL*/
			
		
		SELECT EM.EventMetaId 
		INTO #Tmp_EvaluationEvent
		FROM EventMeta EM WITH (NOLOCK) 
		INNER JOIN
			@EventMeta E
			ON EM.EventMetaId = E.EventMetaId
		INNER JOIN
			ProgramType PT WITH (NOLOCK) 
			ON EM.ProgramTypeCode = PT.ProgramTypeCode
		WHERE PT.IsEvaluationRequired = 1
		AND EM.DeletedDate IS NULL;
		
		--************************
		DECLARE @UserEditionCategory VARCHAR(30) = ''
		SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
			JOIN
		EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
		WHERE 
			UI.UserId = @RequestingUserId 
			AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
			
		-- IF REQUESTING USER IS PLAYER, INSERT HIM IN TRYOUTS FOR SELF EXECUTION OF PROGRAM BY PLAYER
		IF (@UserEditionCategory = 'Player') 
		BEGIN
			INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
				OUTPUT Inserted.TryoutId INTO @TryoutPlayer
			SELECT T.eventMetaId, @RequestingUserId, NULL, 'J', @CurrentDate, @RequestingUserId, 0
			FROM
				#Tmp_EvaluationEvent T
			LEFT JOIN
				Tryouts TS
				ON T.EventMetaId = TS.EventMetaId
				AND TS.UserId = @RequestingUserId
			WHERE
				TS.TryoutId IS NULL;
				
			INSERT INTO [dbo].[TryoutContract] (TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
			SELECT Id, NULL/*(SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE UseFor = 'evaluation' AND StatusName = 'NEW')*/
					,@CurrentDate, @RequestingUserId, @CurrentDate
				FROM @TryoutPlayer
					
		END
		ELSE
		BEGIN
			-- INSERT INTO TRYOUT (ALL PLAYER OF ORGANIZATION)
			INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
			OUTPUT Inserted.TryoutId INTO @TryoutPlayer
			SELECT TE.eventMetaId, OP.UserId, NULL,
			(CASE WHEN IA.UserId IS NOT NULL THEN 'J' ELSE 'P' END)
			, @CurrentDate, @RequestingUserId, 0
			FROM
				#TMP_PlayerOnly T
			CROSS JOIN
				#Tmp_EvaluationEvent TE
			INNER JOIN
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON T.PlayerId = OP.PlayerId	
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON OP.UserId = IA.UserId
				AND IA.EventMetaId = TE.EventMetaId
				AND IA.IsSignUped = 1
			LEFT JOIN
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			LEFT JOIN
				[dbo].[Tryouts] TOU WITH (NOLOCK)
				ON OP.UserId = TOU.UserId
				AND TOU.EventMetaId = TE.EventMetaId
				AND TOU.DeletedDate IS NULL
			WHERE 
				OP.DeletedDate IS NULL
				AND VTU.OrgUserStatusId IS NULL
				AND TOU.TryoutId IS NULL;
			
			
			
			--======= INSERTING NON MEMBER IN TRYOUT
			INSERT INTO Tryouts (EventMetaId, UserId, TryoutNumber, InviteStatus, CreateDate, CreatedBy , IsInWaitingList)
			OUTPUT Inserted.TryoutId INTO @TryoutPlayer
			SELECT TE.eventMetaId, UI.UserId, NULL, 
			(CASE WHEN IA.UserId IS NOT NULL THEN 'J' ELSE 'P' END)
			, @CurrentDate, @RequestingUserId, 0
			FROM
				#TMPEventInvitees T
			CROSS JOIN
				#Tmp_EvaluationEvent TE
			INNER JOIN
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON T.InviteeCode = UI.UserId
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON UI.UserId = IA.UserId
				AND IA.EventMetaId = TE.EventMetaId
				AND IA.IsSignUped = 1
			LEFT JOIN
				[dbo].[Tryouts] TOU WITH (NOLOCK)
				ON UI.UserId = TOU.UserId
				AND TOU.EventMetaId = TE.EventMetaId
				AND TOU.DeletedDate IS NULL
			WHERE 
				UI.DeletedDate IS NULL
				AND T.InviteeType = 'U'
				AND TOU.TryoutId IS NULL;
			
			INSERT INTO [dbo].[TryoutContract]
			(TryoutId, ContractStatusId, ContractChangedDate, CreatedBy, CreateDate)
			SELECT Id, NULL/*(SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK)
						WHERE UseFor = 'evaluation' AND StatusName = 'NEW')*/
					,@CurrentDate, @RequestingUserId, @CurrentDate
			FROM @TryoutPlayer
		
			--==========
			/*INSERT INTO #Tmp_PlayerUser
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
				InviteeType = 'U'*/
				
										
		

			
		END
		--**************

	END;
END;