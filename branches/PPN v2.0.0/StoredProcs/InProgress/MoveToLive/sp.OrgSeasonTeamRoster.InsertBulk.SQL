
/*
Created by:      Prashant
Created Date:    3/10/2015
Desc:            Bulk Insert Data to [dbo].[OrgSeasonTeamRoster] & [dbo].[OrgSeasonTeamRosterPlayerPosition]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.OrgSeasonTeamRoster.InsertBulk]
@SeasonTeamId  = 10
,@DefaultFormation = ''
,@LineUpCardXML = '
<LINEUP>
	<PLAYER>
		<PLAYERID>1</PLAYERID>
		<LINEUPNUMBER>1</LINEUPNUMBER>
		<HITERID>4</HITERID>
		<ISHITTER>0</ISHITTER>
		<POSITIONID>1</POSITIONID>
		<ISSUBSTITUTE>0</ISSUBSTITUTE>
	</PLAYER>
	<PLAYER>
		<PLAYERID>4</PLAYERID>
		<LINEUPNUMBER>1</LINEUPNUMBER>
		<HITERID>0</HITERID>
		<ISHITTER>1</ISHITTER>
		<ISSUBSTITUTE>0</ISSUBSTITUTE>
	</PLAYER>
</LINEUP>
'
,@RosterXml = '
				<Rosters>
					
					<Roster>
		<Player>1</Player>
		<Position>18</Position>
		<Priority>0</Priority>
	</Roster>
	<Roster>
		<Player>4</Player>
		<Position>18</Position>
		<Priority>1</Priority>
	</Roster>
	<Roster>
		<Player>3</Player>
		<Position>19</Position>
		<Priority>0</Priority>
	</Roster>
				</Rosters>'

--,@RosterXml = '
--				<Rosters>
					
					
--				</Rosters>'
,@RosterStatusType = 'SAVE'
,@UserId = 18
,@CreatedBy = 18
,@CreatedDate = ''
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgSeasonTeamRoster.InsertBulk]
(
	@SeasonTeamId INT
	,@DefaultFormation VARCHAR(50) = NULL
	,@RosterXml xml
	,@LineUpCardXML xml --VARCHAR(MAX) = ''
	,@UserId INT
	,@CreatedBy INT = NULL
	,@CreatedDate DATETIME = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(200) =	NULL OUTPUT
	,@RosterStatusType VARCHAR(10)
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE()	
	
	/*INSERT INTO RosterInsert_log
	(SeasonTeamId, DefaultFormation, RosterXml, LineUpCardXML, UserId,RosterStatusType,CreatedDate )
	VALUES
	(@SeasonTeamId, @DefaultFormation, @RosterXml, @LineUpCardXML, @UserId, @RosterStatusType, @CurrentDate);*/
	
	--====== Insert Into Parameter Log Table
	/*INSERT INTO SPParameterLog
	(SPName, ParameterName, CreatedDate)
	SELECT O.Name, P.Name, @CurrentDate 
	FROM SYS.Objects o
	INNER JOIN SYS.Parameters p
	on o.object_id = p.object_id
	WHERE O.object_id = OBJECT_ID('[dbo].[sp.OrgSeasonTeamRoster.InsertBulk]')*/
	/*INSERT INTO SPParameterLog
	(SPName, ParameterName, ParameterValue,CreatedDate)
	values
	('sp.OrgSeasonTeamRoster.InsertBulk', 'SeasonTeamId',CAST(@SeasonTeamId AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRoster.InsertBulk', 'DefaultFormation',CAST(@DefaultFormation AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRoster.InsertBulk', 'RosterXml',CAST(@RosterXml AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRoster.InsertBulk', 'LineUpCardXML',CAST(@LineUpCardXML AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRoster.InsertBulk', 'UserId',CAST(@UserId AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRoster.InsertBulk', 'CreatedBy',CAST(@CreatedBy AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRoster.InsertBulk', 'CreatedDate',CAST(@CreatedDate AS VARCHAR(MAX)),@CurrentDate),
	('sp.OrgSeasonTeamRoster.InsertBulk', 'RosterStatusType',CAST(@RosterStatusType AS VARCHAR(MAX)),@CurrentDate);
	*/

	
	DECLARE @OrganizationId INT, @UserRoleId INT;
	DECLARE @RosterStatus VARCHAR(1);
	-- Validations
	-- Check if SeasonTeam Exists
	
	--========== ADDED ON 29-MAR-2015 BY MANOJ KUMAR SHRESTHA =======BEGIN
	IF @RosterStatusType = 'CANCEL'
	BEGIN
		SET @MsgType='NOTIFICATION'
		SET @MsgText='NOT VALID OPERATION'
		RETURN -1;
	END;
	
	--======= SELECTING ORGANIZATION AND  ROSTER STATUS OF SEASON TEAM =====
	SELECT @OrganizationId = OrganizationId, @RosterStatus = ISNULL(RosterStatus,'N') 
	FROM [dbo].[OrgSeasonTeam] WITH (NOLOCK)
	WHERE SeasonTeamId = @SeasonTeamId
	AND DeletedDate IS NULL;
		
	--========== SELECTING USER ROLE OF GIVEN USER =======
	SELECT @UserRoleId = UserRoleId 
	FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
	WHERE OrganizationId = @OrganizationId
	AND UserId = @UserId;	
	
	BEGIN TRANSACTION  INSERT_SEASON_TEAM
	
	--====== IN THE CASE OF SAVE =======
	IF @RosterStatusType = 'SAVE' 
	BEGIN
		-- ONLY WHEN STATUS IS NEW WE CAN CHANGE THE ROSTER STATUS TO SAVE
		--	IF @RosterStatus IN ('N', 'S')
			UPDATE OrgSeasonTeam SET RosterStatus = 'S', DefaultFormation = @DefaultFormation
				WHERE SeasonTeamId = @SeasonTeamId;
		--ELSE
		--	BEGIN
		--		SET @MsgType='NOTIFICATION'
		--		SET @MsgText='PLEASE CHOOSE THE ''SUBMIT'' INSTEAD OF ''SAVE'''
		--		ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
		--		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		--		Values(NULL,NULL,'sp.OrgSeasonTeamRoster.InsertBulk','Error while Saving Roster.', NULL, GetUtcDate(),@UserId);
		--		RETURN ;
		--	END;
	END;
	
	--=========== IN THE CASE OF SUBMIT ==========
	IF @RosterStatusType = 'SUBMIT'
	BEGIN
		/*IF @RosterStatus IN ('R')  -- STATUS IS REJECTED
			BEGIN
				SET @MsgType='NOTIFICATION'
				SET @MsgText='ROSTER IS ALREADY REJECTED'
				RETURN -1;
			END;*/
		
		--IF @RosterStatus = 'A'						-- STATUS IS APPROVED
		--	AND ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) <> 1 
		--	AND	([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) <> 'Org_Admin'   
		--	BEGIN
		--		SET @MsgType='NOTIFICATION'
		--		SET @MsgText='You do not have permission to Change.'
		--		ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
		--		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		--		Values(NULL,NULL,'sp.OrgSeasonTeamRoster.InsertBulk','User do not have permission', NULL, GetUtcDate(),@UserId);
		--		RETURN ;
		--	END;
		
		IF @RosterStatus <> 'A' 
			--AND (([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
			--([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin' )
			BEGIN
				UPDATE [dbo].[OrgSeasonTeam] SET RosterStatus = 'A', DefaultFormation = @DefaultFormation
				WHERE SeasonTeamId = @SeasonTeamId;
			END;

			IF EXISTS(SELECT 1 FROM GameRoster WHERE SeasonTeamId = @SeasonTeamId AND DeletedDate IS NULL)
			BEGIN
				UPDATE GameRoster SET GameRosterStatus = 'A' WHERE SeasonTeamId = @SeasonTeamId
			END
		
		IF @RosterStatus = 'A' 
			--AND (([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
			--([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin' )
			BEGIN
				UPDATE [dbo].[OrgSeasonTeam] SET DefaultFormation = @DefaultFormation
				WHERE SeasonTeamId = @SeasonTeamId;
			END;

			IF EXISTS(SELECT 1 FROM GameRoster WHERE SeasonTeamId = @SeasonTeamId AND DeletedDate IS NULL)
			BEGIN
				UPDATE GameRoster SET GameRosterStatus = 'A' WHERE SeasonTeamId = @SeasonTeamId
			END

		--IF @RosterStatus <> 'A' 
		--	AND ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) <> 1 
		--	AND	([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) <> 'Org_Admin'
		--BEGIN
		--	-- PENDING FOR APPROVAL
		--	UPDATE [dbo].[OrgSeasonTeam] SET RosterStatus = 'P', DefaultFormation = @DefaultFormation
		--	WHERE SeasonTeamId = @SeasonTeamId;
		--END;
		
	END;
	--========== ADDED ON 29-MAR-2015 BY MANOJ KUMAR SHRESTHA ======= END

	IF NOT EXIsTS(SELECT 1 FROM [dbo].[OrgSeasonTeam] WITH(NOLOCK) WHERE SeasonTeamId = @SeasonTeamId AND DeletedDate Is NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Record does not exist.'
			ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
			RETURN;
		END

	-- Currently no roles are enable and to insert season teams, 
	-- the current user must match with the UserId from OrganiztionInfo table
	-- Roles needed to be enabled later.

	--IF (@CurrentUserId <> @UserId)
	--	BEGIN
	--		SET @MsgType='ERROR'
	--		SET @MsgText='Permission denied: User not allowed to perform current transaction.'
	--		RETURN;
	--	END

	--Initialize XML Pointer
	BEGIN TRY
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('Player[1]', 'int')) AS ID
		,doc.col.value('Player[1]', 'int') Player
		,doc.col.value('Position[1]', 'int') Position 
		,doc.col.value('Priority[1]', 'varchar(50)') [Priority]
		,CAST('' AS VARCHAR(3)) JerseyNumber
	INTO #tmpPlayerList
	FROM @RosterXml.nodes('/Rosters/Roster') doc(col)
	END TRY
	BEGIN CATCH
		ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_Number(),Error_Message(),'sp.OrgSeasonTeamRoster.InsertBulk','@RosterXml data error', Error_line(), GetUtcDate(),@UserId);
		RETURN;
	END CATCH

	--- TO PRESERVE JERSEY NUMBER OF PLAYER BEFORE DELETE AND INSERT OPERATION
	UPDATE T
		SET T.JerseyNumber = OST.JerseyNumber
	FROM 
		#tmpPlayerList T
	LEFT JOIN
		[dbo].[OrgSeasonTeamRoster] OST WITH (NOLOCK)
		ON T.Player = OST.PlayerId
		AND OST.SeasonTeamId = @SeasonTeamId
		AND OST.DeletedDate IS NULL
		
	-- Lineup card 
	--IF (ISNULL(@LineUpCardXML,'') <> '')
	
	IF @LineUpCardXML IS NOT NULL
	BEGIN
		BEGIN TRY
			SELECT
				ROW_NUMBER() OVER(ORDER BY doc.col.value('PLAYERID[1]', 'int')) AS Id
				,doc.col.value('PLAYERID[1]', 'int') PlayerId
				,doc.col.value('LINEUPNUMBER[1]', 'int') LineUpNumber 
				,doc.col.value('HITERID[1]', 'int') HitterPlayerId 
				,doc.col.value('POSITIONID[1]', 'int') PositionId 
				,doc.col.value('ISHITTER[1]', 'bit') IsDesignatedHitter 
				,doc.col.value('ISSUBSTITUTE[1]', 'bit') IsSubstitute
			INTO #tmpLineUpCardList 
			FROM  @LineUpCardXML.nodes('/LINEUP/PLAYER') doc(col)
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_Number(),Error_Message(),'sp.OrgSeasonTeamRoster.InsertBulk','@LineUpCardXML data error', Error_line(), GetUtcDate(),@UserId);
			RETURN;
		END CATCH
	
		
		--==== ADDED BY MANOJ ===== 05-APR-2015 ======= BEGIN
		-- CHECKING FOR DUPLICATE PLAYER
		IF EXISTS (SELECT PlayerId 
					FROM 
						#tmpLineUpCardList
					GROUP BY PlayerId
					HAVING COUNT(*) > 1)
			BEGIN
				SET @MsgType = 'ERROR';
				SET @MsgText = 'Duplicate Player Exists in LineUpCard';	
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Duplicate Player Exists in LineUpCard', null, GetUtcDate(),@UserId);
				RETURN;
			END;
		
		-- CHECKING FOR ONLY ONE DESIGNATED HITTER
		IF (SELECT COUNT(*)
					FROM
						#tmpLineUpCardList
					WHERE IsDesignatedHitter = 1
					) > 1
			BEGIN
				SET @MsgType = 'ERROR';
				SET @MsgText = 'More than One Designated Hitter Exist in LineUpCard';	
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Multiple Designated Hitter', null, GetUtcDate(),@UserId);
				RETURN;
			END;
		
		--========DESIGNATED HITTER MUST BE USED BY PLAYER =======
		IF (SELECT COUNT(*)
					FROM
						#tmpLineUpCardList
					WHERE IsDesignatedHitter = 1
					) = 1 AND ( SELECT COUNT(*) 
								FROM 
									#tmpLineUpCardList
								WHERE HitterPlayerId <> 0)<> 1
			BEGIN
				SET @MsgType = 'ERROR';
				SET @MsgText = 'Player Not assigned for the Designated Hitter/ More Player assigned';
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Designated Hitter not assigned', null, GetUtcDate(),@UserId);
				RETURN;
			END;
		
		-- SUBSTITUTE PLAYER CAN NOT USE DESIGNATED HITTER
		IF EXISTS(SELECT 1 
				FROM 
					#tmpLineUpCardList
				WHERE IsSubstitute = 1 
				AND IsDesignatedHitter = 1)
			BEGIN
				SET @MsgType = 'ERROR';
				SET @MsgText = 'Designated Hitter should not be assigned in Substitute Lineup';
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Designated Hitter in Substitute', null, GetUtcDate(),@UserId);
				RETURN;
			END;
		
		-- DESIGNATED HITTER SHOULD NOT BE IN SUBSTITUTE
		IF EXISTS(SELECT 1 
				FROM 
					#tmpLineUpCardList
				WHERE IsSubstitute = 1 
				AND HitterPlayerId <> 0)
			BEGIN
				SET @MsgType = 'ERROR';
				SET @MsgText = 'Substitute Player Can not use Designated Hitter';
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Substitute palyer in designated hitter', null, GetUtcDate(),@UserId);
				RETURN;
			END;
			
		--==== ADDED BY MANOJ ===== 05-APR-2015 ======= END

		-- Delete all the previous records from given season team.
		EXEC [dbo].[sp.LineUpCard.Update]
			@ActionType = 'DELETE'
			,@LineUpCardId = 0
			,@SeasonTeamId = @SeasonTeamId
			,@DeletedBy = @UserId
			,@DeletedDate = @CurrentDate
			,@MsgType = @MsgType OUTPUT
			,@MsgText = @MsgText OUTPUT
			,@ReturnPrimaryId = ''
		IF (IsNULL(@MsgType,'') = 'ERROR')
		BEGIN
			ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Error in sp.LineUpCard.Update Delete Action', null, GetUtcDate(),@UserId);
			RETURN ;
		END;
	END;

	/*
	DECLARE @XmlPtr AS INT
	EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @RosterXml


	SELECT ROW_NUMBER() OVER(ORDER BY Player) AS ID, * INTO #tmpPlayerList FROM
	OPENXML (@XmlPtr, '/Rosters/Roster', 2) WITH
	(
		Player INT,
		Position INT,
		[Priority] VARCHAR(50)
	)

	EXECUTE sp_xml_removedocument @XmlPtr*/

	-- DELETE FROM [dbo].[OrgSeasonTeamRosterPlayerPosition]
	BEGIN TRY
		DELETE  PP
		FROM 
			[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeasonTeamRoster] TR WITH(NOLOCK) ON TR.TeamRosterId = PP.TeamRosterId	
		WHERE 
			TR.SeasonTeamId = @SeasonTeamId
			AND TR.DeletedDate IS NULL
			AND PP.DeletedDate Is NULL
		
		/*UPDATE PP
		SET
			PP.DeletedDate = @CurrentDate
			,PP.DeletedBy =  @UserId
		FROM 
			[dbo].[OrgSeasonTeamRosterPlayerPosition] PP WITH(NOLOCK)
		INNER JOIN 
			[dbo].[OrgSeasonTeamRoster] TR WITH(NOLOCK) ON TR.TeamRosterId = PP.TeamRosterId	
		WHERE 
			TR.SeasonTeamId = @SeasonTeamId
			AND TR.DeletedDate IS NULL
			AND PP.DeletedDate Is NULL*/
	END TRY
	BEGIN CATCH
		SET @MsgType='ERROR'
		SET @MsgText='Can''t delete SeasonTeamRosterPlayerPosition Table'
		ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_Number(),Error_Message(),'sp.OrgSeasonTeamRoster.InsertBulk','Error while deleting rosterPlayerposition.', Error_Line(), GetUtcDate(),@UserId);
		RETURN ;
	END CATCH

	-- FINALLY DELETE DATE FROM [dbo].[OrgSeasonTeamRoster]
	BEGIN TRY
		DELETE 
		FROM 
			[dbo].[OrgSeasonTeamRoster] 
		WHERE 
			SeasonTeamId = @SeasonTeamId
			AND DeletedDate Is NULL
	END TRY
	BEGIN CATCH
		SET @MsgType='ERROR'
		SET @MsgText='Can''t delete SeasonTeamRoster Table'
		ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_Number(),Error_Message(),'sp.OrgSeasonTeamRoster.InsertBulk','Error while deleting TeamRoster.', Error_line(), GetUtcDate(),@UserId);		
		RETURN ;
	END CATCH


	--BEGIN TRANSACTION  INSERT_SEASON_TEAM

	-- Start Insert Process for season Team
	DECLARE @Row_Index  INT = 0
	DECLARE @Row_PlayerId	INT = 0
	DECLARE @Row_PositionId	INT = 0
	DECLARE @Row_Priority	INT = 0
	DECLARE @ReturnPrimaryId VARCHAR(25) =  ''
	DECLARE @Row_TeamRosterId INT  = 0
	DECLARE @Row_TeamPlayerPositionId INT = 0
	DECLARE @JerseyNumber VARCHAR(3);
	
	
	
	

	WHILE EXISTS(SELECT 1 FROM #tmpPlayerList WHERE ID > @Row_Index)
	BEGIN
		SELECT TOP 1
			@Row_Index = ID
			,@Row_PlayerId = Player
			,@Row_PositionId = Position
			,@Row_Priority = [Priority]
			,@ReturnPrimaryId = ''
			,@Row_TeamRosterId = 0
			,@Row_TeamPlayerPositionId = 0
			,@JerseyNumber = JerseyNumber
		FROM #tmpPlayerList
		WHERE ID > @Row_Index
		ORDER BY ID
			
		IF 	@JerseyNumber IS NULL OR @JerseyNumber = ''
			SELECT @JerseyNumber= JerseyNumber FROM VWPlayerJersey WHERE PlayerId = @Row_PlayerId;
		
		
			
		-- Validate IF Player/Position Exists Or NOt if not. go to NeXT
		IF EXISTS (
				SELECT 1
				FROM [dbo].[OrgPlayer] OP
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS WITH (NOLOCK) 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				WHERE OP.PlayerId = @Row_PlayerId
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
				AND OP.DeletedDate IS NULL
		)
		AND EXISTS (
			SELECT 1
			FROM  [dbo].[Position]
			WHERE PositionId = @Row_PositionId
			AND DeletedDate IS NULL
		)
		BEGIN
			SELECT 
				@Row_TeamRosterId  = TeamRosterId
			FROM 
				[dbo].[OrgSeasonTeamRoster]
			WHERE 
				SeasonTeamId = @SeasonTeamId
				AND PlayerId = @Row_PlayerId
				AND DeletedDate IS NULL

			SET @Row_TeamRosterId = ISNULL(@Row_TeamRosterId,0)

			IF (@Row_TeamRosterId = 0)
				BEGIN
					EXEC [dbo].[sp.SeasonTeamRoster.Update]
						@ActionType = 'ADD'
						,@TeamRosterId = 0
						,@SeasonTeamId = @SeasonTeamId
						,@PlayerId = @Row_PlayerId
						,@JerseyNumber = @JerseyNumber
						,@PlayerStatus = 1
						,@AccountStatus = 'BL'
						,@AvailableNextSeason = 1
						,@AvailableId = 1
						,@IsActive= 1
						,@CreatedBy = @CreatedBy
						,@CreatedDate = @CurrentDate
						,@MsgType = @MsgType OUTPUT
						,@MsgText = @MsgText OUtPUT
						,@ReturnPrimaryId = @ReturnPrimaryId OUTPUT

					IF (IsNULL(@MsgType,'') = 'ERROR')
					BEGIN
						ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
						INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
						Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Error in sp.SeasonTeamRoster.Update.', null, GetUtcDate(),@UserId);
						RETURN ;
					END;

					SET @Row_TeamRosterId = CAST(@ReturnPrimaryId AS INT)
				END
			IF (IsNULL(@MsgType,'') <> 'ERROR')
				BEGIN
					SELECT
						@Row_TeamPlayerPositionId = [TeamPlayerPositionId] 
					FROM [dbo].[OrgSeasonTeamRosterPlayerPosition]
					WHERE 
						TeamRosterId =  @Row_TeamRosterId
						AND PlayerId = @Row_PlayerId
						AND PositionId = @Row_PositionId
						AND DeletedDate IS NULL

					SET @Row_TeamPlayerPositionId = ISNULL(@Row_TeamPlayerPositionId,0)

					IF(@Row_TeamPlayerPositionId = 0)
						BEGIN

							EXEC [dbo].[sp.OrgSeasonTeamRosterPlayerPosition.Update]
								@ActionType = 'ADD'
								,@TeamPlayerPositionId = @Row_TeamPlayerPositionId
								,@TeamRosterId = @Row_TeamRosterId
								,@PlayerId = @Row_PlayerId
								,@PositionId = @Row_PositionId
								,@PositionPriority = @Row_Priority
								,@PositionColor = NULL
								,@PositionScore = NULL
								,@IsActive = 1
								,@CreatedBy = @CreatedBy
								,@CreatedDate = @CurrentDate
								,@MsgType = @MsgType OUTPUT
								,@MsgText = @MsgText OUTPUT
								,@ReturnPrimaryId = ''

							IF (IsNULL(@MsgType,'') = 'ERROR')
							BEGIN
								ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
								INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
								Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Error in sp.OrgSeasonTeamRosterPlayerPosition.Update', null, GetUtcDate(),@UserId);
								RETURN ;
							END;
						END

				END
			IF (IsNULL(@MsgType,'') = 'ERROR') BREAK;
		END
		ELSE 
			CONTINUE;
	END

	-- INSERTING LINEUP CARD
	--IF (ISNULL(@LineUpCardXML,'') <> '')
	IF @LineUpCardXML IS NOT NULL
	BEGIN
		SET @Row_Index   = 0
		SET @Row_PlayerId	 = 0
		SET @Row_TeamRosterId = 0

		DECLARE @Row_LineUpNumber INT = 0
		DECLARE @Row_IsHitter BIT = 0
		DEClare @Row_IsSubstitute BIT = 0
		DECLARE @Row_ReturnLineUpCardId VARCHAR(10) = '',
		@Row_LineUpPositionId INT = 0

		-- Loop starts
		WHILE EXISTS( SELECT 1 FROM #tmpLineUpCardList WHERE Id > @Row_Index) AND (ISNULL(@MsgType,'') <> 'ERROR')
			BEGIN
				SELECT TOP 1
					@Row_Index = Id
					,@Row_LineUpNumber = LineUpNumber
					,@Row_PlayerId = PlayerId
					,@Row_LineUpPositionId = PositionId
					,@Row_TeamRosterId  = 0
					,@Row_IsHitter = IsDesignatedHitter
					,@Row_IsSubstitute = IsSubstitute
					,@Row_ReturnLineUpCardId = ''

				FROM #tmpLineUpCardList
				WHERE Id > @Row_Index
				ORDER BY Id

				SELECT TOP 1
					@Row_TeamRosterId = TeamRosterId
				FROM 
					[dbo].[OrgSeasonTeamRoster] WITH(NOLOCK)
				WHERE 
					DeletedDate IS NULL
					AND PlayerId = @Row_PlayerId
					AND SeasonTeamId = @SeasonTeamId

				-- Don't Go in the loop if You can't save TeamRosterId for given LineUp
				IF (ISNULL(@Row_TeamRosterId,0) = 0) CONTINUE;

				--SELECT
				--	@Row_Index
				--	,@Row_LineUpNumber
				--	,@Row_PlayerId
				--	,@Row_TeamRosterId 
				--	,@Row_IsHitter
				--	,@Row_IsSubstitute
				--	,@Row_ReturnLineUpCardId 

				EXEC [dbo].[sp.LineUpCard.Update]
					@ActionType = 'ADD'
					,@LineUpCardId = 0
					,@PositionId = @Row_LineUpPositionId
					,@LineUpNumber = @Row_LineUpNumber
					,@PlayerId = @Row_PlayerId
					,@TeamRosterId = @Row_TeamRosterId
					,@SeasonTeamId = @SeasonTeamId
					,@DesignatedHitterId  = NULL -- NULL until next pass
					,@IsDesignatedHitter  = @Row_IsHitter
					,@IsSubstitute = @Row_IsSubstitute
					,@CreatedDate = @CurrentDate
					,@CreatedBy  = @UserId
					,@ReturnPrimaryId = @Row_ReturnLineUpCardId OUTPUT
					,@MsgType = @MsgType OUTPUT
					,@MsgText = @MsgText OUTPUT
				
				IF (IsNULL(@MsgType,'') = 'ERROR')
				BEGIN
					ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(null,null,'sp.OrgSeasonTeamRoster.InsertBulk','Error in sp.LineUpCard.Update Add Action', null, GetUtcDate(),@UserId);
					RETURN ;
				END;

			END

		IF (ISNULL(@MsgType,'') <> 'ERROR')
			BEGIN

				-- Although the loop ends here.
				-- we need to update the DesignatedHitter Id value based on value from #tmp Lineup CartList
				BEGIN TRY
					UPDATE LUC
					SET 
						LUC.DesignatedHitterId = LUC1.LineUpCardId
					FROM  [dbo].[LineUpCard] LUC
					INNER JOIN 
						#tmpLineUpCardList TU ON (TU.PlayerId  = LUC.PlayerId AND TU.HitterPlayerId <> 0)
					INNER JOIN 
						[dbo].[LineUpCard] LUC1 ON (LUC1.PlayerId = TU.HitterPlayerId AND LUC1.SeasonTeamId = @SeasonTeamId)
					 WHERE 
						LUC.DeletedDate IS NULL
						AND LUC.SeasonTeamId = @SeasonTeamId
						AND LUC1.DeletedDate IS NULL
				END TRY
				BEGIN CATCH
					SET @MsgType = 'ERROR';
					SET @MsgText = 'Error in updating LineupCard';
					ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'sp.OrgSeasonTeamRoster.InsertBulk','Error in sp.LineUpCard.Update Add Action', Error_Line(), GetUtcDate(),@UserId);
					RETURN;
				END CATCH
			END
		END;
	
		
	


	IF (ISNULL(@MsgType,'') = 'ERROR')
		BEGIN
			ROLLBACK TRANSACTION INSERT_SEASON_TEAM
			SET @MsgText = 'An error occured while processing. ' + @MsgText 
			RETURN;
		END

	
	COMMIT TRANSACTION INSERT_SEASON_TEAM

	SET @MsgType = 'OK'
	SET @MsgText = 'OK'


END



