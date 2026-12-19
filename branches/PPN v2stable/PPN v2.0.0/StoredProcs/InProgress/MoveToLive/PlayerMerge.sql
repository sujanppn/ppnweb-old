
DisabledStatToPlayer***
PlayerTeamNote***
PlayerSeasonalEligibleTeam**

***: NO DATA IN TABLE
**: NOT USED RIGHT NOW

Done
========
SeasonPlayer
OrgSeasonTeamRoster
OrgSeasonTeamRosterPlayerPosition
LineUpCard
GameRosterPlayer
GMBaseballPlayerStat
GMPlayerGameStatComments
OrgPlayerHitter
OrgPlayerPosition
PlayerEligibleTeam
SeasonHitter
SeasonPosition

CREATE PROCEDURE [dbo].[PlayerMerge]
(
	@FromPlayerId INT = NULL
	,@FromuserId	INT = NULL
	,@ToPlayerId	INT = NULL
	,@ToUserId	INT = NULL
	,@OrganizationId INT = 2
)
AS
BEGIN
	
	-- checking if Player are from same organization or not
	IF  (SELECT COUNT(*) FROM OrgPlayer WHERE PlayerId IN (@FromPlayerId, @ToPlayerId) 
				AND OrganizationId = @OrganizationId AND DeletedDate IS NULL) = 2
	BEGIN
		
		-- UPDATING SeasonPlayer
		UPDATE
			[dbo].[SeasonPlayer]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND SeasonId NOT IN (Select SP.SeasonId FROM [dbo].[SeasonPlayer] SP
								WHERE SP.PlayerId = @ToPlayerId
								AND SP.DeletedDate IS NULL)
	
			
		-- UPDATING OrgSeasonTeamRoster
		UPDATE 
			[dbo].[OrgSeasonTeamRoster]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND SeasonTeamId NOT IN (Select OSTR.SeasonTeamId FROM [dbo].[OrgSeasonTeamRoster] OSTR
								WHERE OSTR.PlayerId = @ToPlayerId
								AND OSTR.DeletedDate IS NULL)
								
		-- UPDATING OrgSeasonTeamRosterPlayerPosition
		UPDATE
			OSTRPP
		SET
			OSTRPP.PlayerId = @ToPlayerId
		FROM
			[dbo].[OrgSeasonTeamRosterPlayerPosition] OSTRPP
		INNER JOIN
			[dbo].[OrgSeasonTeamRoster] OSTR
			ON OSTRPP.TeamRosterId = OSTR.TeamRosterId
		INNER JOIN
			[dbo].[OrgSeasonTeam] OST
			ON OSTR.SeasonTeamId = OST.SeasonTeamId
		WHERE 
			OSTRPP.PlayerId = @FromPlayerId
			AND OST.OrganizationId = @OrganizationId
			AND OSTR.SeasonTeamId NOT IN (Select SeasonTeamId FROM [dbo].[OrgSeasonTeamRoster]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
								
		-- UPDATING LineUpCard
		UPDATE
			[dbo].[LineUpCard]
		SET
			PlayerId = @ToPlayerId
		WHERE 
			PlayerId = @FromPlayerId
			AND SeasonTeamId NOT IN (Select SeasonTeamId FROM [dbo].[OrgSeasonTeamRoster]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
								
		-- UPDATING GameRosterPlayer
		UPDATE
			[dbo].[GameRosterPlayer]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND GameRosterId NOT IN (Select GameRosterId FROM [dbo].[GameRosterPlayer]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
								
		--UPDATING GMBaseballPlayerStat
		UPDATE
			[dbo].[GMBaseballPlayerStat]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND GameRosterId NOT IN (Select GameRosterId FROM [dbo].[GMBaseballPlayerStat]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
		--UPDATING GMPlayerGameStatComments
		UPDATE
			[dbo].[GMPlayerGameStatComments]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND GameRosterId NOT IN (Select GameRosterId FROM [dbo].[GMPlayerGameStatComments]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
								
		--UPDATING OrgPlayerHitter
		UPDATE
			[dbo].[OrgPlayerHitter]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND HitterTypeId NOT IN (Select HitterTypeId FROM [dbo].[OrgPlayerHitter]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
		
		--UPDATING OrgPlayerPosition
		UPDATE
			[dbo].[OrgPlayerPosition]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND PositionId NOT IN (Select PositionId FROM [dbo].[OrgPlayerPosition]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
		
		--UPDATING PlayerEligibleTeam
		UPDATE
			[dbo].[PlayerEligibleTeam]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND SeasonTeamId NOT IN (Select SeasonTeamId FROM [dbo].[PlayerEligibleTeam]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
		
		--UPDATING SeasonHitter
		UPDATE
			[dbo].[SeasonHitter]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND SeasonTeamId NOT IN (Select SeasonTeamId FROM [dbo].[SeasonHitter]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
								
		--UPDATING SeasonPosition
		UPDATE
			[dbo].[SeasonPosition]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND SeasonTeamId NOT IN (Select SeasonTeamId FROM [dbo].[SeasonPosition]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
		
		--UPDATING PlayerSeasonalEligibleTeam
		UPDATE
			[dbo].[PlayerSeasonalEligibleTeam]
		SET
			PlayerId = @ToPlayerId
		WHERE
			PlayerId = @FromPlayerId
			AND EligibleSeasonTeamId NOT IN (Select EligibleSeasonTeamId FROM [dbo].[PlayerSeasonalEligibleTeam]
								WHERE PlayerId = @ToPlayerId
								AND DeletedDate IS NULL)
		
		--UPDATING 
		
	END;

END;