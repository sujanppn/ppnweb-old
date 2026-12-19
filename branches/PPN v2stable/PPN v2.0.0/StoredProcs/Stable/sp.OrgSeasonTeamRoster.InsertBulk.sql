
/*
Created by:      Prashant
Created Date:    3/10/2015
Desc:            Bulk Insert Data to [dbo].[OrgSeasonTeamRoster] & [dbo].[OrgSeasonTeamRosterPlayerPosition]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.OrgSeasonTeamRoster.InsertBulk]
@SeasonTeamId  = 10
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
		IF @RosterStatus IN ('N', 'S')
			UPDATE OrgSeasonTeam SET RosterStatus = 'S' 
				WHERE SeasonTeamId = @SeasonTeamId;
		ELSE
			BEGIN
				SET @MsgType='NOTIFICATION'
				SET @MsgText='PLEASE CHOOSE THE ''SUBMIT'' INSTEAD OF ''SAVE'''
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(NULL,NULL,'sp.OrgSeasonTeamRoster.InsertBulk','Error while Saving Roster.', NULL, GetUtcDate(),@UserId);
				RETURN ;
			END;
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
		
		IF @RosterStatus = 'A'						-- STATUS IS APPROVED
			AND @UserRoleId NOT IN (SELECT UserRoleId FROM [dbo].[Userrole] WITH (NOLOCK) 
								WHERE CategoryType = 'ORGANIZATION' AND ShortName IN ('OA', 'RC')
								AND DeletedDate IS NULL)   
			BEGIN
				SET @MsgType='NOTIFICATION'
				SET @MsgText='You do not have permission to Change.'
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(NULL,NULL,'sp.OrgSeasonTeamRoster.InsertBulk','User do not have permission', NULL, GetUtcDate(),@UserId);
				RETURN ;
			END;
		
		IF @RosterStatus <> 'A' AND @UserRoleId  IN (SELECT UserRoleId FROM [dbo].[Userrole] WITH (NOLOCK) 
								WHERE CategoryType = 'ORGANIZATION' AND ShortName IN ('OA', 'RC')
								AND DeletedDate IS NULL)
			BEGIN
				UPDATE [dbo].[OrgSeasonTeam] SET RosterStatus = 'A'
				WHERE SeasonTeamId = @SeasonTeamId;
			END;

		IF @RosterStatus <> 'A' AND @UserRoleId NOT IN (SELECT UserRoleId FROM [dbo].[Userrole] WITH (NOLOCK) 
								WHERE CategoryType = 'ORGANIZATION' AND ShortName IN ('OA', 'RC')
								AND DeletedDate IS NULL)
			BEGIN
				-- PENDING FOR APPROVAL
				UPDATE [dbo].[OrgSeasonTeam] SET RosterStatus = 'P'
				WHERE SeasonTeamId = @SeasonTeamId;
			END;
		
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
	
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('Player[1]', 'int')) AS ID
		,doc.col.value('Player[1]', 'int') Player
		,doc.col.value('Position[1]', 'int') Position 
		,doc.col.value('Priority[1]', 'varchar(50)') [Priority]
	INTO #tmpPlayerList
	FROM @RosterXml.nodes('/Rosters/Roster') doc(col)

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
		UPDATE PP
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
			AND PP.DeletedDate Is NULL
	END TRY
	BEGIN CATCH
		SET @MsgType='ERROR'
		SET @MsgText='Can''t update SeasonTeamRosterPlayerPosition Table'
		ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_Number(),Error_Message(),'sp.OrgSeasonTeamRoster.InsertBulk','Error while updating rosterPlayerposition.', Error_Line(), GetUtcDate(),@UserId);
		RETURN ;
	END CATCH

	-- FINALLY DELETE DATE FROM [dbo].[OrgSeasonTeamRoster]
	BEGIN TRY
		UPDATE
			[dbo].[OrgSeasonTeamRoster]
		SET
			DeletedDate = @CurrentDate
			,DeletedBy =  @UserId
		FROM 
			[dbo].[OrgSeasonTeamRoster] 
		WHERE 
			SeasonTeamId = @SeasonTeamId
			AND DeletedDate Is NULL
	END TRY
	BEGIN CATCH
		SET @MsgType='ERROR'
		SET @MsgText='Can''t update SeasonTeamRoster Table'
		ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
		INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
		Values(Error_Number(),Error_Message(),'sp.OrgSeasonTeamRoster.InsertBulk','Error while updating TeamRoster.', Error_line(), GetUtcDate(),@UserId);		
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
	DECLARE @JerseyNumber INT;
	
	
	
	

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
			FROM #tmpPlayerList
			WHERE ID > @Row_Index
			ORDER BY ID

		SELECT @JerseyNumber= [dbo].[Fn.JerseyNumber.Get] (@SeasonTeamId,@Row_PlayerId);
			
		-- Validate IF Player/Position Exists Or NOt if not. go to NeXT
		IF EXISTS (
				SELECT 1
				FROM [dbo].[OrgPlayer] OP
				INNER JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				WHERE OP.PlayerId = @Row_PlayerId
				AND OP.DeletedDate IS NULL
				AND VUL.UserStatusId NOT IN (Select StatusId from ContractStatus 
				WHERE UseFor ='userstatus' AND LookupName in('inactiveUserstatus','releasedUserstatus'))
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

	
	IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN

		--IF (ISNULL(@LineUpCardXML,'') <> '')
		if @LineUpCardXML IS NOT NULL
			BEGIN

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


				/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @LineUpCardXML

				SELECT 
					ROW_NUMBER() OVER(ORDER BY T.PlayerId) AS Id
					, T.* 
				INTO #tmpLineUpCardList 
				FROM
					OPENXML (@XmlPtr, '/LINEUP/PLAYER', 2) WITH
					(
						PlayerId  INT 'PLAYERID',
						LineUpNumber INT 'LINEUPNUMBER',
						HitterPlayerId INT 'HITERID',
						PositionId INT 'POSITIONID',
						IsDesignatedHitter BIT 'ISHITTER',
						IsSubstitute BIT 'ISSUBSTITUTE'
					) T
				INNER JOIN 
					[dbo].[OrgPlayer] OP WITH(NOLOCK) ON OP.PlayerId = T.PlayerId
				
				--select * from #tmpLineUpCardList

				EXECUTE sp_xml_removedocument @XmlPtr*/
				SELECT * FROM #tmpLineUpCardList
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

				-- First Save All the Player List values inside table LineUpCard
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

			END

		END
	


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



