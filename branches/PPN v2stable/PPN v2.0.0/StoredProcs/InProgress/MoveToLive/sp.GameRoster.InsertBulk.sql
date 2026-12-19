


/*
Created by:      Manoj Kumar Shrestha
Created Date:    21-Aug-2015
Desc:            Bulk Insert Data to [dbo].[OrgSeasonTeamRoster] & [dbo].[OrgSeasonTeamRosterPlayerPosition]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.GameRoster.InsertBulk]
@GameRosterId  = 2590
,@SeasonTeamId = 107
,@GameRosterName ='Soccer Game 1'
,@RosterXml = '<Rosters><Roster><Player>368</Player><Position>15</Position><Priority>0</Priority><PositionSerialNo>4</PositionSerialNo ></Roster></Rosters>'

,@LineUpCardXML='<LINEUP><PLAYER><PLAYERID>368</PLAYERID><LINEUPNUMBER>4</LINEUPNUMBER><HITERID>0</HITERID><ISHITTER>False</ISHITTER><POSITIONID>15</POSITIONID><ISSUBSTITUTE>False</ISSUBSTITUTE><POSITIONSERIALNO>4</POSITIONSERIALNO></PLAYER><PLAYER><PLAYERID>369</PLAYERID><LINEUPNUMBER>1</LINEUPNUMBER><HITERID>0</HITERID><ISHITTER>False</ISHITTER><POSITIONID>16</POSITIONID><ISSUBSTITUTE>True</ISSUBSTITUTE><POSITIONSERIALNO>12</POSITIONSERIALNO></PLAYER></LINEUP>'
,@RosterFormation = '4-4-2'
,@UserId =488
,@RosterStatusType = 'SUBMIT'
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.GameRoster.InsertBulk]
(
	@GameRosterId BIGINT = NULL
	,@SeasonTeamId INT = NULL
	,@GameRosterName VARCHAR(100) = NULL
	,@RosterFormation	VARCHAR(30) = NULL
	--,@RosterStatus CHAR(1) = 'N'
	,@RosterXml XML
	,@LineUpCardXML XML 
	,@UserId INT
	--,@CreatedBy INT = NULL
	--,@CreatedDate DATETIME = NULL
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(200) =	NULL OUTPUT
	,@RosterStatusType VARCHAR(10)
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @CurrentDate DATETIME = GETUTCDATE()
	DECLARE @OrganizationId INT, @UserRoleId INT;
	DECLARE @RosterStatus VARCHAR(1) = 'N';
	DECLARE @ReturnPrimaryID INT;
	-- Validations
	-- Check if SeasonTeam Exists
	
	--========== ADDED ON 29-MAR-2015 BY MANOJ KUMAR SHRESTHA =======BEGIN
	IF @RosterStatusType = 'CANCEL'
	BEGIN
		SET @MsgType='NOTIFICATION'
		SET @MsgText='NOT VALID OPERATION'
		RETURN -1;
	END;
	
	--======= SELECTING ROSTER STATUS OF GAME ROSTER =====
	IF ISNULL(@GameRosterId,0) <> 0
	BEGIN
		SELECT @RosterStatus = ISNULL(GameRosterStatus,'N') 
		FROM [dbo].[GameRoster] WITH (NOLOCK)
		WHERE GameRosterId = @GameRosterId
		AND DeletedDate IS NULL;
	END;
	print @RosterStatus
	--=========
	IF ISNULL(@GameRosterId,0) = 0
	BEGIN
		EXEC [dbo].[sp.GameRoster.Update]
		@ActionType  = 'ADD'
		,@GameRosterId = @GameRosterId 
		,@SeasonTeamId = @SeasonTeamId
		,@RosterName = @GameRosterName
		,@GameRosterStatus = @RosterStatus
		,@RosterFormation = @RosterFormation
		,@CreatedBy = @UserId
		,@CreatedDate = @CurrentDate
		,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
		
	END;
	ELSE
	BEGIN
		EXEC [dbo].[sp.GameRoster.Update]
		@ActionType  = 'UPDATE'
		,@GameRosterId = @GameRosterId
		,@SeasonTeamId = @SeasonTeamId
		,@RosterName = @GameRosterName
		,@GameRosterStatus = @RosterStatus
		,@RosterFormation = @RosterFormation
		,@UpdatedBy = @UserId
		,@UpdatedDate = @CurrentDate
		,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
	END;
	
	--select 'ma1',@RosterStatus, * from gameRoster where GameRosterId = @GameRosterId
	
	--======= SELECTING ORGANIZATION AND  ROSTER STATUS OF SEASON TEAM =====
	IF ISNULL(@SeasonTeamId,0) <> 0
	BEGIN
		SELECT @OrganizationId = ST.OrganizationId
		FROM 
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
		WHERE 
			ST.SeasonTeamId = @SeasonTeamId
			AND ST.DeletedDate IS NULL;
	END;
	ELSE
	BEGIN
		SELECT @OrganizationId = ST.OrganizationId --, @RosterStatus = ISNULL(GR.RosterStatus,'N') 
		, @SeasonTeamId = GR.SeasonTeamId
		FROM 
			[dbo].[GameRoster] GR WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON GR.SeasonTeamId = ST.SeasonTeamId
		WHERE 
			GR.GameRosterId = @GameRosterId
			AND GR.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL;
	END;
		
	--========== SELECTING USER ROLE OF GIVEN USER =======
	/*SELECT @UserRoleId = UserRoleId 
	FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
	WHERE OrganizationId = @OrganizationId
	AND UserId = @UserId;
	
	SET @UserRoleId = ISNULL(@UserRoleId,0)*/
	
	
	BEGIN TRANSACTION  INSERT_SEASON_TEAM
	
	--====== IN THE CASE OF SAVE =======
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin' 
	BEGIN
		UPDATE GameRoster SET GameRosterStatus = 'S' 
			WHERE GameRosterId  = @GameRosterId;
			
		SET @RosterStatus = 'S'
	END;
	ELSE IF @RosterStatusType = 'SAVE' 
	BEGIN
		--print 'manoj1'
		-- ONLY WHEN STATUS IS NEW WE CAN CHANGE THE ROSTER STATUS TO SAVE
		IF @RosterStatus IN ('N', 'S')
			UPDATE GameRoster SET GameRosterStatus = 'S' 
				WHERE GameRosterId  = @GameRosterId;
		ELSE
			BEGIN
				SET @MsgType='NOTIFICATION'
				SET @MsgText='PLEASE CHOOSE THE ''SUBMIT'' INSTEAD OF ''SAVE'''
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
				'PLEASE CHOOSE THE ''SUBMIT'' INSTEAD OF ''SAVE''.',GetutcDate(),@userId)
				RETURN -1;
			END;
	END;
	--select 'ma2',@RosterStatus, * from gameRoster where GameRosterId = @GameRosterId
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
			AND ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) <> 1 AND 
			([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) <> 'Org_Admin'   
			BEGIN
				SET @MsgType='NOTIFICATION'
				SET @MsgText='You do not have permission to Change.'
				ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
				'You do not have permission to Change.',GetutcDate(),@userId)
				RETURN -1;
			END;
	
		IF @RosterStatus <> 'A' AND (([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin')
			BEGIN		
				UPDATE [dbo].[GameRoster] SET GameRosterStatus = 'A'
				WHERE GameRosterId = @GameRosterId;
			END;
	
		IF @RosterStatus <> 'A' AND  ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) <> 1 AND 
			([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) <> 'Org_Admin'  
			BEGIN				
				-- PENDING FOR APPROVAL
				UPDATE [dbo].[GameRoster] SET GameRosterStatus = 'P'
				WHERE GameRosterId = @GameRosterId;
			END;
		
	END;
	--select 'ma3',@RosterStatus * from gameRoster where GameRosterId = @GameRosterId
	--========== ADDED ON 29-MAR-2015 BY MANOJ KUMAR SHRESTHA ======= END

	IF NOT EXIsTS(SELECT 1 FROM [dbo].[GameRoster] WITH(NOLOCK) WHERE GameRosterId = @GameRosterId AND DeletedDate IS NULL)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Record does not exist.'
			ROLLBACK TRANSACTION INSERT_SEASON_TEAM;
			INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
			values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
			'Record does not exist.',GetutcDate(),@userId)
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

		
	SELECT
		ROW_NUMBER() OVER(ORDER BY doc.col.value('Player[1]', 'int')) AS ID
		,doc.col.value('Player[1]', 'int') Player
		,doc.col.value('Position[1]', 'int') Position 
		,doc.col.value('Priority[1]', 'varchar(50)') [Priority]
		,doc.col.value('PositionSerialNo[1]', 'int') PositionSerialNo
		,NULL JerseyNumber
	INTO #tmpPlayerList
	FROM @RosterXml.nodes('/Rosters/Roster') doc(col)
	
	--== PRESERVING PLAYER JERSEY NUMBER BEFORE DELETE
	UPDATE T
		SET T.JerseyNumber = GR.JerseyNumber
	FROM 
		#tmpPlayerList T
	LEFT JOIN
		GameRosterPlayer GR
		ON T.Player = GR.PlayerId
		AND GR.GameRosterId = @GameRosterId
		AND GR.DeletedDate IS NULL
		
	IF @LineUpCardXML IS NOT NULL
	BEGIN
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('@PlayerId', 'int')) AS Id
			,doc.col.value('PLAYERID[1]', 'int') PlayerId
			,doc.col.value('LINEUPNUMBER[1]', 'int') LineUpNumber 
			,doc.col.value('HITERID[1]', 'int') HitterPlayerId 
			,doc.col.value('POSITIONID[1]', 'int') PositionId 
			,doc.col.value('POSITIONSERIALNO[1]', 'int') PositionSerialNo
			,doc.col.value('ISHITTER[1]', 'bit') IsDesignatedHitter 
			,doc.col.value('ISSUBSTITUTE[1]', 'bit') IsSubstitute
		INTO #tmpLineUpCardList 
		FROM  @LineUpCardXML.nodes('/LINEUP/PLAYER') doc(col)
		
						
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
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
				'Duplicate Player Exists in LineUpCard',GetutcDate(),@userId)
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
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
				'More than One Designated Hitter Exist in LineUpCard',GetutcDate(),@userId)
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
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
				'Player Not assigned for the Designated Hitter/ More Player assigned',GetutcDate(),@userId)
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
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
				'Designated Hitter should not be assigned in Substitute Lineup',GetutcDate(),@userId)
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
				INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
				values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
				'Substitute Player Can not use Designated Hitter',GetutcDate(),@userId)
				RETURN;
			END;
			
		--==== ADDED BY MANOJ ===== 05-APR-2015 ======= END
		-- Delete all the previous records from given roster
		EXEC [dbo].[sp.GameLineUpCard.Update]
			@ActionType = 'DELETE'
			,@GameLineUpCardId = 0
			,@GameRosterId= @GameRosterId
			,@DeletedBy = @UserId
			,@DeletedDate = @CurrentDate
			,@MsgType = @MsgType OUTPUT
			,@MsgText = @MsgText OUTPUT
			,@ReturnPrimaryId = ''
		
			
	END;
	
	
	/*--Initialize XML Pointer
	DECLARE @XmlPtr AS INT
	EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @RosterXml


	SELECT ROW_NUMBER() OVER(ORDER BY Player) AS ID, * INTO #tmpPlayerList FROM
	OPENXML (@XmlPtr, '/Rosters/Roster', 2) WITH
	(
		Player INT,
		Position INT,
		[Priority] VARCHAR(50)
	)

	EXECUTE sp_xml_removedocument @XmlPtr
	*/
	
	DELETE FROM [dbo].[GameLineUpCard]
		WHERE GameRosterId = @GameRosterId
			
			
	-- DELETE FROM [dbo].[GameRosterPlayerPosition]
	DELETE PP
	FROM 
		[dbo].[GameRosterPlayerPosition] PP WITH(NOLOCK)
	INNER JOIN 
		[dbo].[GameRosterPlayer] GR WITH(NOLOCK) ON GR.GameRosterPlayerId = PP.GameRosterPlayerId	
	WHERE 
		GR.GameRosterId = @GameRosterId
		AND GR.DeletedDate IS NULL
		AND PP.DeletedDate Is NULL
	/*UPDATE PP
	SET
		PP.DeletedDate = @CurrentDate
		,PP.DeletedBy =  @UserId
	FROM 
		[dbo].[GameRosterPlayerPosition] PP WITH(NOLOCK)
	INNER JOIN 
		[dbo].[GameRosterPlayer] GR WITH(NOLOCK) ON GR.GameRosterPlayerId = PP.GameRosterPlayerId	
	WHERE 
		GR.GameRosterId = @GameRosterId
		AND GR.DeletedDate IS NULL
		AND PP.DeletedDate Is NULL*/

	-- FINALY DELETE DATE FROM [dbo].[GameRosterPlayer]	
	DELETE FROM
		[dbo].[GameRosterPlayer]
	WHERE 
		GameRosterId = @GameRosterId
		AND DeletedDate IS NULL
	/*UPDATE
		[dbo].[GameRosterPlayer]
	SET
		DeletedDate = @CurrentDate
		,DeletedBy =  @UserId
	WHERE 
		GameRosterId = @GameRosterId
		AND DeletedDate Is NULL*/


	--BEGIN TRANSACTION  INSERT_SEASON_TEAM

	-- Start Insert Process for season Team
	DECLARE @Row_Index  INT = 0
	DECLARE @Row_PlayerId	INT = 0
	DECLARE @Row_PositionId	INT = 0, @Row_PositionSerialNo	INT = 0
	DECLARE @Row_Priority	INT = 0
	SET @ReturnPrimaryId =  ''
	DECLARE @Row_GameRosterPlayerId INT  = 0
	DECLARE @Row_GamePlayerPositionId INT = 0
	DECLARE @JerseyNumber VARCHAR(3);
	
	
	
	

	WHILE EXISTS(SELECT 1 FROM #tmpPlayerList WHERE ID > @Row_Index)
		BEGIN
			SELECT TOP 1
				@Row_Index = ID
				,@Row_PlayerId = Player
				,@Row_PositionId = Position
				,@Row_Priority = [Priority]
				,@Row_PositionSerialNo = PositionSerialNo
				,@ReturnPrimaryId = ''
				,@Row_GameRosterPlayerId = 0
				,@Row_GamePlayerPositionId = 0
				,@JerseyNumber = JerseyNumber
			FROM #tmpPlayerList
			WHERE ID > @Row_Index
			ORDER BY ID
		
		IF 	ISNULL(@JerseyNumber,0) = 0 OR @JerseyNumber = ''
			SELECT @JerseyNumber=JerseyNumber
			FROM
				[dbo].[OrgSeasonTeamRoster] WITH (NOLOCK)
			WHERE
				PlayerId = @Row_PlayerId
				AND SeasonTeamId = @SeasonTeamId
				AND DeletedDate IS NULL
				
		IF 	ISNULL(@JerseyNumber,0) = 0 OR @JerseyNumber = ''		
			SELECT @JerseyNumber= JerseyNumber FROM VWPlayerJersey WHERE PlayerId = @Row_PlayerId;
		
		--SELECT @JerseyNumber= [dbo].[Fn.JerseyNumber.Get] (@SeasonTeamId,@Row_PlayerId);
			
		-- Validate IF Player/Position Exists Or NOt if not. go to NeXT
		IF EXISTS (
				SELECT 1
				FROM [dbo].[OrgPlayer] OP
				INNER  JOIN
					VWOrgUserLatestStatus VUL
					ON OP.OrganizationId = VUL.OrganizationId
					AND OP.UserId = VUL.UserId
				INNER JOIN 
					ContractStatus CS 
					ON VUL.UserStatusId = CS.StatusId 
					AND CS.DeletedDate IS NULL
				WHERE OP.PlayerId = @Row_PlayerId
				AND OP.DeletedDate IS NULL
				AND CS.LookupName = 'activeUserstatus'
				--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate		
		)
		AND EXISTS (
			SELECT 1
			FROM  [dbo].[Position]
			WHERE PositionId = @Row_PositionId
			AND DeletedDate IS NULL
		)
		BEGIN
			SELECT 
				@Row_GameRosterPlayerId  = GameRosterPlayerId
			FROM 
				[dbo].[GameRosterPlayer]
			WHERE 
				GameRosterId = @GameRosterId
				AND PlayerId = @Row_PlayerId
				AND DeletedDate IS NULL

			SET @Row_GameRosterPlayerId = ISNULL(@Row_GameRosterPlayerId,0)

			IF (@Row_GameRosterPlayerId = 0)
			BEGIN
				EXEC [dbo].[sp.GameRosterPlayer.Update]
				@ActionType  = 'ADD'
				,@GameRosterPlayerId = 0
				,@GameRosterId = @GameRosterId
				,@PlayerId = @Row_PlayerId
				,@JerseyNumber = @JerseyNumber
				,@RequestingUserId = @UserId
				,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
				,@MsgType =	@MsgType OUTPUT
				,@MsgText =	@MsgText OUTPUT
				
				SET @Row_GameRosterPlayerId = CAST(@ReturnPrimaryId AS INT)
			END
			IF (IsNULL(@MsgType,'') <> 'ERROR')
				BEGIN
					SELECT
						@Row_GamePlayerPositionId = [GamePlayerPositionId] 
					FROM [dbo].[GameRosterPlayerPosition]
					WHERE 
						GameRosterPlayerId =  @Row_GameRosterPlayerId
						AND PositionId = @Row_PositionId
						AND DeletedDate IS NULL

					SET @Row_GamePlayerPositionId = ISNULL(@Row_GamePlayerPositionId,0)

					IF(@Row_GamePlayerPositionId = 0)
						BEGIN

							EXEC [dbo].[sp.GameRosterPlayerPosition.Update]
								@ActionType = 'ADD'
								,@GamePlayerPositionId = @Row_GamePlayerPositionId
								,@GameRosterPlayerId = @Row_GameRosterPlayerId
								,@PositionId = @Row_PositionId
								,@PositionPriority = @Row_Priority
								,@PositionSerialNo = @Row_PositionSerialNo
								,@PositionColor = NULL
								,@PositionScore = NULL
								,@RequestingUserId = @UserId
								,@MsgType = @MsgType OUTPUT
								,@MsgText = @MsgText OUTPUT
								,@ReturnPrimaryId = ''
						END

				END
			IF (IsNULL(@MsgType,'') = 'ERROR') BREAK;
		END
		ELSE 
			CONTINUE;
	END


	IF @LineUpCardXML IS NOT NULL
	BEGIN

-- First Save All the Player List values inside table LineUpCard
SET @Row_Index   = 0
SET @Row_PlayerId	 = 0
SET @Row_GameRosterPlayerId = 0

DECLARE @Row_LineUpNumber INT = 0
DECLARE @Row_IsHitter BIT = 0
DEClare @Row_IsSubstitute BIT = 0
DECLARE @Row_ReturnLineUpCardId VARCHAR(10) = '',
@Row_LineUpPositionId INT = 0, @Row_LineUpPositionSerialNo INT = 0


-- Loop starts
WHILE EXISTS( SELECT 1 FROM #tmpLineUpCardList WHERE Id > @Row_Index) AND (ISNULL(@MsgType,'') <> 'ERROR')
	BEGIN
		SELECT TOP 1
			@Row_Index = Id
			,@Row_LineUpNumber = LineUpNumber
			,@Row_PlayerId = PlayerId
			,@Row_LineUpPositionId = PositionId
			,@Row_LineUpPositionSerialNo = PositionSerialNo
			,@Row_GameRosterPlayerId  = 0
			,@Row_IsHitter = IsDesignatedHitter
			,@Row_IsSubstitute = IsSubstitute
			,@Row_ReturnLineUpCardId = ''

		FROM #tmpLineUpCardList
		WHERE Id > @Row_Index
		ORDER BY Id

		SET @Row_GameRosterPlayerId = (SELECT TOP 1
									 GameRosterPlayerId
								FROM 
									[dbo].[GameRosterPlayer] WITH(NOLOCK)
								WHERE 
									DeletedDate IS NULL
									AND PlayerId = @Row_PlayerId
									AND GameRosterId = @GameRosterId)

		
		-- Don't Go in the loop if You can't save TeamRosterId for given LineUp
		IF (ISNULL(@Row_GameRosterPlayerId,0) = 0) CONTINUE;
		
		--SELECT
		--	@Row_Index
		--	,@Row_LineUpNumber
		--	,@Row_PlayerId
		--	,@Row_TeamRosterId 
		--	,@Row_IsHitter
		--	,@Row_IsSubstitute
		--	,@Row_ReturnLineUpCardId 

		EXEC [dbo].[sp.GameLineUpCard.Update]
			@ActionType = 'ADD'
			,@GameLineUpCardId = 0
			,@PositionId = @Row_LineUpPositionId
			,@PositionSerialNo = @Row_LineUpPositionSerialNo
			,@LineUpNumber = @Row_LineUpNumber
			,@GameRosterId = @GameRosterId
			,@GameRosterPlayerId = @Row_GameRosterPlayerId
			,@DesignatedHitterId  = NULL -- NULL until next pass
			,@IsDesignatedHitter  = @Row_IsHitter
			,@IsSubstitute = @Row_IsSubstitute
			,@CreatedDate = @CurrentDate
			,@CreatedBy  = @UserId
			,@ReturnPrimaryId = @Row_ReturnLineUpCardId OUTPUT
			,@MsgType = @MsgType OUTPUT
			,@MsgText = @MsgText OUTPUT

	END

		IF (ISNULL(@MsgType,'') <> 'ERROR')
		BEGIN

			-- Although the loop ends here.
			-- we need to update the DesignatedHitter Id value based on value from #tmp Lineup CardList

			/*UPDATE LUC
			SET 
				LUC.DesignatedHitterId = LUC1.LineUpCardId
			FROM  [dbo].[GameLineUpCard] LUC
			INNER JOIN 
				#tmpLineUpCardList TU ON (TU.PlayerId  = LUC.PlayerId AND TU.HitterPlayerId <> 0)
			INNER JOIN 
				[dbo].[GameLineUpCard] LUC1 ON (LUC1.PlayerId = TU.HitterPlayerId AND LUC1.SeasonTeamId = @SeasonTeamId)
			 WHERE 
				LUC.DeletedDate IS NULL
				AND LUC.SeasonTeamId = @SeasonTeamId
				AND LUC1.DeletedDate IS NULL*/
				
				
			UPDATE LUC
			SET 
				LUC.DesignatedHitterId = LUC1.GameLineUpCardId
			FROM  [dbo].[GameLineUpCard] LUC WITH (NOLOCK)
			INNER JOIN
				[dbo].[GameRosterPlayer] GRP WITH (NOLOCK)
				ON LUC.GameRosterPlayerId = GRP.GameRosterPlayerId
			INNER JOIN
				[dbo].[GameRoster] GR WITH (NOLOCK)
				ON LUC.GameRosterId = GR.GameRosterId
			INNER JOIN 
				#tmpLineUpCardList TU ON (TU.PlayerId  = GRP.PlayerId AND TU.HitterPlayerId <> 0)
			INNER JOIN 
				[dbo].[GameRosterPlayer] GRP1 WITH (NOLOCK)
				ON (GRP1.PlayerId = TU.HitterPlayerId 
				AND GRP1.GameRosterId = GR.GameRosterId)
			INNER JOIN
				[dbo].[GameLineUpCard] LUC1 WITH (NOLOCK)
				ON GRP1.GameRosterPlayerId =LUC1.GameRosterPlayerId
			WHERE 
				LUC.DeletedDate IS NULL
				AND GR.SeasonTeamId = @SeasonTeamId
				AND GRP1.DeletedDate IS NULL
				AND GRP.DeletedDate IS NULL
				AND GR.DeletedDate IS NULL
				AND LUC1.DeletedDate IS NULL
		END
	END

				
	


	IF (ISNULL(@MsgType,'') = 'ERROR')
		BEGIN 
			ROLLBACK TRANSACTION 
			SET @MsgText = 'An error occured while processing. ' + @MsgText 
			INSERT INTO ErrorLog(ErrorNumber,ErrorMessage,ErrorProc,ErrorLine,ErrorManual,Errordate,ErrorWhenUsedBy)
			values(Error_Number(),Error_Message(),'sp.GameRoster.InsertBulk',Error_Line(),
			'An error occured while processing. ',GetutcDate(),@userId)
			RETURN;
		END 
	
	COMMIT TRANSACTION INSERT_SEASON_TEAM

	SET @MsgType = 'OK'
	SET @MsgText = 'OK'


END



