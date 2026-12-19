
/* THIS IS USED TO GET THE Organization Teamwise summary of game stat for soccer

Created by:      Vivek Shrestha
Created Date:    20-May-2016
Desc:            To Get Data From [dbo].[GMSoccerPlayerStat] 
Test: 
EXEC [dbo].[GM.OrganizationSoccerTeamStat.Get]
@SeasonId = 2
,@RequestingUserId = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.OrganizationSoccerTeamStat.Get]
(
	@SeasonId 	INT 
	,@RequestingUserId INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId INT
	/*IF ISNULL(@CurYear,0) = 0
		SET @CurYear = Year(GETUTCDATE());*/
		
	SELECT @OrganizationId = OrganizationId
	FROM 
		[dbo].[OrgSeason] WITH (NOLOCK)
	WHERE
		SeasonId = @SeasonId;
		
		
	-- IF RequestingUser has organization admin or organization Executive Role
	-- Executive of same organization or admin of parent or same organization
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin'
	BEGIN
		-- FIND OUT GAME WIN/LOSS
		SELECT  GS.SeasonTeamId, ISNULL(SUM(GS.OpponentScore), 0) AS GoalsAgainst
			,(CASE WHEN GS.TeamScore IS NULL THEN 'NoResult' 
				WHEN GS.OpponentScore IS NULL THEN 'NoResult'
				WHEN GS.TeamScore = GS.OpponentScore THEN 'Draw'
				WHEN GS.TeamScore > GS.OpponentScore THEN 'Win'
				WHEN GS.TeamScore < GS.OpponentScore THEN 'Loss' END) AS WIN
		INTO #Tmp_Win_Admin			
		FROM
			[dbo].[GMGameStat] GS WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GS.GameRosterId = EM.EventMetaId	
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON GS.SeasonTeamId = ST.SeasonTeamId
		WHERE
			ST.SeasonId = @SeasonId
			AND ST.RosterStatus = 'A'
			AND GS.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
			GROUP BY GS.SeasonTeamId, GS.OpponentScore, GS.TeamScore;
			
			
		-- selecting season team wise game stat summary 
		SELECT  GR.SeasonTeamId
			,ST.SeasonTeamName AS TeamName
			,SUM(Goals) AS GoalsFor
			,(Select Top 1 GoalsAgainst from #Tmp_Win_Admin WHERE SeasonTeamId = GR.SeasonTeamId) AS GoalsAgainst
			,SUM(YellowCards) AS YellowCards
			,SUM(RedCards) AS RedCards
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Win') AS Win
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Loss') AS Loss
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Draw') AS Draw
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'NoResult') AS NoResult
		INTO 
			#Tmp_OrgTeamStat_Admin
		FROM
			[dbo].[GMSoccerPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN	
			[dbo].[GMGameStat] GS WITH (NOLOCK)
			ON BPS.GameRosterId = GS.GameRosterId
		INNER JOIN
			[dbo].[GameRoster] GR WITH (NOLOCK)
			ON BPS.GameRosterId = GR.GameRosterId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GR.GameRosterId = EM.EventMetaId	
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON GR.SeasonTeamId = ST.SeasonTeamId
		WHERE
			ST.SeasonId = @SeasonId
			AND ST.RosterStatus = 'A'
			AND GS.DeletedDate IS NULL
			--AND YEAR(EM.StartDate) = @CurYear
			AND BPS.DeletedDate IS NULL
			AND GR.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
		GROUP BY  GR.SeasonTeamId,ST.SeasonTeamName;
			
		SELECT * FROM #Tmp_OrgTeamStat_Admin;
		
		DROP TABLE #Tmp_OrgTeamStat_Admin;
		
		DROP TABLE #Tmp_Win_Admin;
	
	END;
	ELSE -- FOR NORMAL COACH
	BEGIN
		
		-- FIND OUT GAME WIN/LOSS
		SELECT  GS.SeasonTeamId
			,ISNULL(SUM(GS.OpponentScore), 0) AS GoalsAgainst
			,(CASE WHEN GS.TeamScore IS NULL THEN 'NoResult' 
				WHEN GS.OpponentScore IS NULL THEN 'NoResult'
				WHEN GS.TeamScore = GS.OpponentScore THEN 'Draw'
				WHEN GS.TeamScore > GS.OpponentScore THEN 'Win'
				WHEN GS.TeamScore < GS.OpponentScore THEN 'Loss' END) AS WIN
		INTO #Tmp_Win			
		FROM
			[dbo].[GMGameStat] GS WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GS.GameRosterId = EM.EventMetaId	
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON GS.SeasonTeamId = ST.SeasonTeamId
		INNER JOIN
			[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			ON ST.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON STC.CoachId = OC.CoachId	
		WHERE
			ST.SeasonId = @SeasonId
			AND OC.UserId = @RequestingUserId
			AND ST.RosterStatus = 'A'
			AND STC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			--AND YEAR(EM.StartDate) = @CurYear		
			AND GS.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
		GROUP BY GS.SeasonTeamId, GS.OpponentScore, GS.TeamScore;
			
		-- selecting season team wise game stat summary 
		SELECT  GR.SeasonTeamId
			,ST.SeasonTeamName AS TeamName
			,SUM(Goals) AS GoalsFor
			,(Select Top 1 GoalsAgainst from #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId) AS GoalsAgainst
			,SUM(YellowCards) AS YellowCards
			,SUM(RedCards) AS RedCards
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Win') AS Win
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Loss') AS Loss
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'Draw') AS Draw
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = GR.SeasonTeamId AND Win = 'NoResult') AS NoResult
		INTO 
			#Tmp_OrgTeamStat
		FROM
			[dbo].[GMSoccerPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN	
			[dbo].[GMGameStat] GS WITH (NOLOCK)
			ON BPS.GameRosterId = GS.GameRosterId
		INNER JOIN
			[dbo].[GameRoster] GR WITH (NOLOCK)
			ON BPS.GameRosterId = GR.GameRosterId
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GR.GameRosterId = EM.EventMetaId	
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON GR.SeasonTeamId = ST.SeasonTeamId
		INNER JOIN
			[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			ON ST.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON STC.CoachId = OC.CoachId	
		WHERE
			ST.SeasonId = @SeasonId
			AND OC.UserId = @RequestingUserId
			AND ST.RosterStatus = 'A'
			AND STC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL
			--AND YEAR(EM.StartDate) = @CurYear
			AND BPS.DeletedDate IS NULL
			AND GR.DeletedDate IS NULL
			AND EM.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
		GROUP BY  GR.SeasonTeamId,ST.SeasonTeamName;
		
		SELECT * FROM #Tmp_OrgTeamStat;
		
		DROP TABLE #Tmp_OrgTeamStat;
		
		DROP TABLE #Tmp_Win;
	END;
	
END;