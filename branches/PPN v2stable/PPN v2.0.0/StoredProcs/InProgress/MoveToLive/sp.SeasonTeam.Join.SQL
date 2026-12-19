/* join user to organization as player and make season player
Created by:      Manoj Kumar Shrestha
Created Date:   15-May-2017
Desc:            Update Data to [dbo].[OrgPlayer], SeasonPlayer 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.SeasonTeam.Join]
	@TeamCode  = ''
	,@SeasonTeamId  = 0
	,@RequestingUserId  = 0
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SeasonTeam.Join]
(
	@TeamCode VARCHAR(20) = ''
	,@SeasonTeamId INT = 0
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @OrganizationId INT, @SeasonId INT, @CurDate DATETIME = GETUTCDATE(), @SportsId INT
		, @PlayerId INT, @TeamRosterId INT, @PositionId INT, @PositionPriority INT ;
	DECLARE @PlayerOutput TABLE (Id INT);
	DECLARE @TeamRosterOutput TABLE (Id INT);
	
	IF ISNULL(@TeamCode,'') = '' AND ISNULL(@SeasonTeamId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please choose the season team'
		RETURN;
	END;
	
	IF ISNULL(@SeasonTeamId,0) = 0
	BEGIN
		SELECT @SeasonTeamId = SeasonTeamId 
		FROM
			OrgSeasonTeam WITH (NOLOCK)
		WHERE
			TeamCode = @TeamCode;
	END;
	
	-- IF USER CHOOSE EDITION CATEGORY OTHER THAN PLAYER THEN CAN'T JOIN AS PLAYER
	IF NOT EXISTS (SELECT * FROM [dbo].[UserInfo] UI WITH (NOLOCK)
				INNER JOIN [dbo].[EditionCategory] EC WITH (NOLOCK)
					ON UI.EditionCategoryId = EC.EditionCategoryId
				WHERE
					UI.UserId = @RequestingUserId
					AND EC.ShortName = 'PL'
					AND UI.DeletedDate IS NULL)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='user is not a player.'
		RETURN;			
	END;
	
	-- GET THE OrganizationId, SportsId and seasonId
	SELECT @OrganizationId = OST.OrganizationId, @SeasonId = OST.SeasonId, @SportsId = OI.DefaultSportsId
	FROM
		OrgSeasonTeam OST WITH (NOLOCK)
	INNER JOIN
		OrganizationInfo OI WITH (NOLOCK)
		ON OI.OrganizationId = OST.OrganizationId
	WHERE 
		SeasonTeamId = @SeasonTeamId;
		
	
	
	BEGIN TRANSACTION TeamPlayer
	--=== IF USER IS NOT JOINED TO THE GIVEN ORGANIZATION 
	IF NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayer] WITH (NOLOCK)
				WHERE UserId = @RequestingUserId
				AND OrganizationId = @OrganizationId
				AND DeletedDate IS NULL)
	BEGIN
		BEGIN TRY
			INSERT INTO [dbo].[OrgPlayer]
				(
					[UserId]
					,[OrganizationId]
					,[SportsId]
					,[JoinDate]
					,[JoinStatus]
					,[LastStatus]
					,[MemberTypeId]
					,[IsActive]
					,[CreatedBy]
					,[CreatedDate]
				)
				OUTPUT inserted.Playerid INTO @PlayerOutput
				VALUES
				(
					@RequestingUserId
					,@OrganizationId
					,@SportsId
					,@CurDate
					,'M'
					,'M'
					,(SELECT MemberTypeId FROM MemberType WHERE ShortName = 'PL')
					,1
					,@RequestingUserId
					,@CurDate
				);
				
				SELECT @PlayerId = Id FROM @PlayerOutput;
				
			-- userStatus Active to all new player
			INSERT INTO  [dbo].[OrgUserStatus]
			(OrganizationId, UserId, UserStatusId, EffectiveDate, CreatedBy, CreatedDate)
			VALUES
			(@OrganizationId, @RequestingUserId, (SELECT StatusId FROM [dbo].[ContractStatus] WITH (NOLOCK) WHERE LookUpName = 'activeUserstatus')
			,@CurDate, @RequestingUserId, @CurDate);
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION TeamPlayer;
			SET @MsgType='ERROR'
			SET @MsgText='Error in joining as player'
			RETURN;
		END CATCH
		
		IF NOT EXISTS (SELECT 1 FROM [dbo].[PlayerDraft] WITH (NOLOCK)
					WHERE UserId = @RequestingUserId
					AND SportsId = @SportsId
					AND DeletedDate IS NULL)
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[PlayerDraft]
				(UserId, SportsId, IsActive, CreatedBy, CreatedDate)
				VALUES
				(@RequestingUserId, @SportsId, 1, NULL,  @CurDate);
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION TeamPlayer;
				SET @MsgType='ERROR'
				SET @MsgText='Error in inserting player draft'
				RETURN;
			END CATCH
		END;
	END;
	ELSE
	BEGIN
		SELECT @PlayerId = PlayerId 
		FROM
			OrgPlayer WITH (NOLOCK)
		WHERE
			UserId = @RequestingUserId
			AND OrganizationId = @OrganizationId
			AND DeletedDate IS NULL
	END;
	
	--====== INSERT INTO SEASON PLAYER
	IF NOT EXISTS (SELECT 1 FROM SeasonPlayer 
					WHERE 
						SeasonId = @SeasonId
						AND PlayerId = @PlayerId)
	BEGIN
		BEGIN TRY
			INSERT INTO [dbo].[SeasonPlayer]
			(SeasonId, PlayerId, CreatedBy, CreatedDate, IsActive)
			VALUES
			(@SeasonId, @PlayerId, @RequestingUserId, @Curdate, 1 );
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION TeamPlayer;
			SET @MsgType='ERROR'
			SET @MsgText='Error in joingin as season player'
			RETURN;
		END CATCH
	END;
	
	-- INSERT INTO SEASON TEAM ROSTER
	IF NOT EXISTS (SELECT 1 FROM OrgSeasonTeamRoster
					WHERE
						SeasonTeamId = @SeasonTeamId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL)
	BEGIN
		BEGIN TRY
			INSERT INTO [dbo].[OrgSeasonTeamRoster]
			(
				[SeasonTeamId]
				,[PlayerId]
				,[AccountStatus]
				,[AvailableNextSeason]
				,[IsActive]
				,[CreatedBy]
				,[CreatedDate]
				
			)
			OUTPUT inserted.TeamRosterId INTO @TeamRosterOutput
			VALUES
			(
				@SeasonTeamId
				,@PlayerId
				,'BL'
				,1
				,1
				,@RequestingUserId
				,@CurDate					
			);
		
			SELECT @TeamRosterId = Id FROM @TeamRosterOutput;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION TeamPlayer;
			SET @MsgType='ERROR'
			SET @MsgText='Error in joining team'
			RETURN;
		END CATCH
		
		-- SELECT ANY DEFAULT POSITION OF THE SPORTS
		SET @PositionId = (SELECT TOP 1 P.PositionId
							FROM
								Position p
							LEFT JOIN
								(SELECT OSTP.PositionId FROM 
									OrgSeasonTeamRosterPlayerPosition OSTP
								INNER JOIN 
									OrgSeasonTeamRoster OST
									ON OST.TeamRosterId = OSTP.TeamRosterId 
								WHERE
									OST.SeasonTeamId = @SeasonTeamId
									AND OSTP.DeletedDate IS NULL) A
								ON A.PositionId = P.PositionId
							WHERE
								P.SportsId = @SportsId
								AND P.IsUsedInDepthChart = 1
							GROUP BY P.PositionId
							HAVING COUNT(*) < ISNULL((SELECT DepthChartPlayerNo FROM SportsType WHERE SportsId = @SportsId),4));
							
							
							
		IF ISNULL(@PositionId,0) = 0
		BEGIN
			ROLLBACK TRANSACTION TeamPlayer;
			SET @MsgType='ERROR'
			SET @MsgText='Position for the team is full.'
			RETURN;	
		END;
		--======
		CREATE TABLE #Tmp_PP(Id INT);
		INSERT INTO #Tmp_PP (Id) VALUES (0), (1), (2), (3);
		-- GET ANY DEFAULT PLAYER POSITION 
		SET @PositionPriority = (SELECT TOP 1 A.ID
								FROM
									#Tmp_PP A 
								LEFT JOIN
									(SELECT OSTP.TeamPlayerPositionId, OSTP.PositionPriority FROM 
										OrgSeasonTeamRosterPlayerPosition OSTP
									INNER JOIN 
										OrgSeasonTeamRoster OST
										ON OST.TeamRosterId = OSTP.TeamRosterId 
									WHERE
										OST.SeasonTeamId = @SeasonTeamId
										AND OSTP.PositionId = @PositionId
										AND OSTP.DeletedDate IS NULL) B
									ON A.ID = B.PositionPriority
								WHERE
								 B.TeamPlayerPositionId IS NULL);
	
		-- INSERT INTO ROSTER PLAYER POSITION
		BEGIN TRY
			INSERT INTO [dbo].[OrgSeasonTeamRosterPlayerPosition]
			(
				[TeamRosterId]
				,[PlayerId]
				,[PositionId]
				,[PositionPriority]
				,[PositionColor]
				,[PositionScore]
				,[IsActive]
				,[CreatedBy]
				,[CreatedDate]
			)
			VALUES
			(
				@TeamRosterId
				,@PlayerId
				,@PositionId
				,@PositionPriority
				,NULL
				,null
				,1
				,@RequestingUserId
				,@CurDate	
			)
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION TeamPlayer;
			SET @MsgType='ERROR'
			SET @MsgText='Error in joining team default position'
			RETURN;
		END CATCH;
	END;

	COMMIT TRANSACTION TeamPlayer;
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
END;