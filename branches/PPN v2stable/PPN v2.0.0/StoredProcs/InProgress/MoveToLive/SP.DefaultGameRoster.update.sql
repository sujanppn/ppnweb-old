/*THIS PROCEDURE IS USED TO copy from seasonteam roster to GameRoster
@Created By: Manoj Kumar Shrestha
Created Date: 27-Apr-2018
Test: 

EXEC [dbo].[SP.DefaultGameRoster.update]
	@GameRosterId  = 12345 ,
	@SeasonTeamId 	= 125,
	@RequestingUserId	= 335,
	@CurDate	= getutcdate()
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[SP.DefaultGameRoster.update]
(
	@GameRosterId 	BIGINT,
	@SeasonTeamId 	INT,
	@RequestingUserId	INT,
	@CurDate	DATETIME
)
AS 
BEGIN
	-- all player from SeasonTeamRoster to GameRosterPlayer
	INSERT INTO GameRosterPlayer
	(GameRosterId, PlayerId, JerseyNumber, CreatedBy, CreatedDate)
	SELECT @GameRosterId, OSTR.PlayerId, OSTR.JerseyNumber, @RequestingUserId, @CurDate
	FROM
		dbo.OrgSeasonTeamRoster OSTR
	WHERE
		OSTR.SeasonTeamId = @SeasonTeamId
		AND OSTR.DeletedDate IS NULL;
		
	-- INSERTING SEASON TEAM PLAYER POSITION INTO GameRosterplayerPosition
	INSERT INTO dbo.GameRosterplayerPosition
	(GameRosterPlayerId, PositionId, PositionPriority, PositionColor, PositionScore, CreatedBy, CreatedDate)
	SELECT GRP.GameRosterPlayerId, OSTRP.PositionId, OSTRP.PositionPriority, OSTRP.PositionColor, OSTRP.PositionScore,@RequestingUserId, @CurDate
	FROM
		dbo.GameRoster GR
	INNER JOIN
		dbo.GameRosterPlayer GRP
		ON GR.GameRosterId = GRP.GameRosterId
	INNER JOIN
		dbo.OrgSeasonTeamRoster OSTR
		ON GR.SeasonTeamId = OSTR.SeasonTeamId
		AND OSTR.PlayerId = GRP.PlayerId
	INNER JOIN	
		dbo.OrgSeasonTeamRosterPlayerPosition OSTRP
		ON OSTR.TeamRosterId = OSTRP.TeamRosterId
	WHERE
		GR.GameRosterId = @GameRosterId
		AND GRP.DeletedDate IS NULL
		AND OSTR.DeletedDate IS NULL
		AND OSTRP.DeletedDate IS NULL;

	-- Inserting Season Team LineupCard into Game roster LineupCard	
	INSERT INTO dbo.GameLineUpCard
	(LineUpNumber, GameRosterId, GameRosterPlayerId, PositionId, DesignatedHitterId, IsDesignatedHitter,IsSubstitute, CreatedBy, CreatedDate)
	SELECT LC.LineUpNumber, GR.GameRosterId, GRP.GameRosterPlayerId, LC.PositionId, LC.DesignatedHitterId
		, LC.IsDesignatedHitter,LC.IsSubstitute,@RequestingUserId, @CurDate	
	FROM 
		dbo.GameRoster GR
	INNER JOIN
		dbo.GameRosterPlayer GRP
		ON GR.GameRosterId = GRP.GameRosterId
	INNER JOIN
		dbo.OrgSeasonTeamRoster OSTR
		ON GR.SeasonTeamId = OSTR.SeasonTeamId
		AND OSTR.PlayerId = GRP.PlayerId
	INNER JOIN
		dbo.LineUpCard LC
		ON OSTR.TeamRosterId = LC.TeamRosterId
	WHERE
		GR.GameRosterId = @GameRosterId
		AND GRP.DeletedDate IS NULL
		AND OSTR.DeletedDate IS NULL
		AND LC.DeletedDate IS NULL	;
		
	--
	INSERT INTO dbo.GameRosterCoach
	(GameRosterId, CoachId, CoachTitle, JerseyNumber, CreatedBy, CreatedDate)
	SELECT @GameRosterId, STC.CoachId, STC.CoachTitle, STC.JerseyNumber,@RequestingUserId, @CurDate	
	FROM
		dbo.SeasonTeamCoach STC	
	WHERE
		STC.SeasonTeamId = @SeasonTeamId
		AND STC.DeletedDate IS NULL;
END;
	
	
