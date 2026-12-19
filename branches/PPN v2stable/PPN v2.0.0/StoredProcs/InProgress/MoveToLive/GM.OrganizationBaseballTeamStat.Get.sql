/*  THIS IS USED TO GET THE Organization Teamwise summary of game stat

Created by:      Manoj Kumar Shrestha
Created Date:    23-Dec-2015
Desc:            To Get Data From [dbo].[GMBaseballPlayerStat] 
Test: 
EXEC [dbo].[GM.OrganizationBaseballTeamStat.Get]
@SeasonId = 122
,@RequestingUserId = 3

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[GM.OrganizationBaseballTeamStat.Get]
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
		SELECT  GS.SeasonTeamId,(CASE WHEN GS.TeamScore IS NULL THEN 'NoResult' 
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
			AND ST.DeletedDate IS NULL;
			
		-- SELECTING PLAYER ALL TEAMS
		SELECT ST.SeasonTeamId,ST.SeasonTeamName
		INTO #TMP_AdminAllTeam
		FROM
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON OC.OrganizationId = ST.OrganizationId
		WHERE
			OC.UserId = @RequestingUserId
			AND ST.SeasonId = @SeasonId
			AND ST.RosterStatus = 'A'
			AND OC.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL;
			
		-- selecting season team wise game stat summary 
		SELECT  T.SeasonTeamId
			,T.SeasonTeamName AS TeamName
			,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
			,CASE WHEN SUM(AtBat) = 0 THEN '' ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND((SUM(BatHits)*1.0/SUM(AtBat)),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,5),'') END AS Average
			,SUM(PitchCount) AS PitchCount, SUM(PitchHits) AS PitchHits, SUM(BB) AS BB, SUM(K) As K, SUM(Runs) AS Runs
			,SUM(Innings) AS Innings, SUM(Errors) AS Errors, SUM(Assists) AS Assists, SUM(TotalChances) AS TotalChances
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Win') AS Win
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Loss') AS Loss
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Draw') AS Draw
			,(SELECT COUNT(*) FROM #Tmp_Win_Admin WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'NoResult') AS NoResult
		INTO 
			#Tmp_OrgTeamStat_Admin
		FROM
			[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN	
			[dbo].[GMGameStat] GS WITH (NOLOCK)
			ON BPS.GameRosterId = GS.GameRosterId
			AND BPS.DeletedDate IS NULL
			AND GS.DeletedDate IS NULL
		INNER JOIN
			[dbo].[GameRoster] GR WITH (NOLOCK)
			ON BPS.GameRosterId = GR.GameRosterId
			AND GR.DeletedDate IS NULL
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GR.GameRosterId = EM.EventMetaId	
			AND EM.DeletedDate IS NULL
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON GR.SeasonTeamId = ST.SeasonTeamId
			AND ST.SeasonId = @SeasonId
			AND ST.RosterStatus = 'A'
			AND ST.DeletedDate IS NULL
		RIGHT JOIN
			#TMP_AdminAllTeam T
			ON T.SeasonTeamId = ST.SeasonTeamId
		GROUP BY  T.SeasonTeamId,T.SeasonTeamName;
		
		SELECT SeasonTeamId, TeamName, AtBat, BatHits, QABs, CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average , PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances, Win, Loss, Draw, NoResult FROM #Tmp_OrgTeamStat_Admin;
		
		DROP TABLE #Tmp_OrgTeamStat_Admin;
		
		DROP TABLE #Tmp_Win_Admin;
		DROP TABLE #TMP_AdminAllTeam
	
	END;
	ELSE -- FOR NORMAL COACH
	BEGIN	
		
		-- FIND OUT GAME WIN/LOSS
		SELECT  GS.SeasonTeamId,(CASE WHEN GS.TeamScore IS NULL THEN 'NoResult' 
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
			AND ST.DeletedDate IS NULL;
		
		-- SELECTING PLAYER ALL TEAMS
		SELECT ST.SeasonTeamId,ST.SeasonTeamName
		INTO #TMP_CoachAllTeam
		FROM
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		INNER JOIN 
			[dbo].[SeasonTeamCoach] SC WITH (NOLOCK)
			ON OC.CoachId = SC.CoachId
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON ST.SeasonTeamId = SC.SeasonTeamId
		WHERE
			OC.UserId = @RequestingUserId
			AND ST.SeasonId = @SeasonId
			AND ST.RosterStatus = 'A'
			AND SC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL;		
			
		-- selecting season team wise game stat summary 
		SELECT  T.SeasonTeamId
			,T.SeasonTeamName AS TeamName
			,SUM(AtBat) AS AtBat, SUM(BatHits) AS BatHits, SUM(QABs) AS QABs
			,CASE WHEN SUM(AtBat) = 0 THEN '' ELSE ISNULL(SUBSTRING(CAST(CAST(ROUND((SUM(BatHits)*1.0/SUM(AtBat)),3) AS NUMERIC(4,3)) AS VARCHAR(5)),1,5),'') END AS Average
			,SUM(PitchCount) AS PitchCount, SUM(PitchHits) AS PitchHits, SUM(BB) AS BB, SUM(K) As K, SUM(Runs) AS Runs
			,SUM(Innings) AS Innings, SUM(Errors) AS Errors, SUM(Assists) AS Assists, SUM(TotalChances) AS TotalChances
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Win') AS Win
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Loss') AS Loss
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'Draw') AS Draw
			,(SELECT COUNT(*) FROM #Tmp_Win WHERE SeasonTeamId = T.SeasonTeamId AND Win = 'NoResult') AS NoResult
		INTO 
			#Tmp_OrgTeamStat
		FROM
			[dbo].[GMBaseballPlayerStat] BPS WITH (NOLOCK)
		INNER JOIN	
			[dbo].[GMGameStat] GS WITH (NOLOCK)
			ON BPS.GameRosterId = GS.GameRosterId
			AND GS.DeletedDate IS NULL
			AND BPS.DeletedDate IS NULL
		INNER JOIN
			[dbo].[GameRoster] GR WITH (NOLOCK)
			ON BPS.GameRosterId = GR.GameRosterId
			AND GR.DeletedDate IS NULL
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON GR.GameRosterId = EM.EventMetaId	
			AND EM.DeletedDate IS NULL
		INNER JOIN
			[dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON GR.SeasonTeamId = ST.SeasonTeamId
			AND ST.SeasonId = @SeasonId
			AND ST.RosterStatus = 'A'
			AND ST.DeletedDate IS NULL
		INNER JOIN
			[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			ON ST.SeasonTeamId = STC.SeasonTeamId
			AND STC.DeletedDate IS NULL
		INNER JOIN
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON STC.CoachId = OC.CoachId	
			AND OC.UserId = @RequestingUserId
			AND OC.DeletedDate IS NULL
		RIGHT JOIN
			#TMP_CoachAllTeam T
			ON T.SeasonTeamId = ST.SeasonTeamId
		GROUP BY  T.SeasonTeamId,T.SeasonTeamName;
		
		
		SELECT SeasonTeamId, TeamName, AtBat, BatHits, QABs, CASE WHEN SUBSTRING(Average, 1, 1) = '0' THEN SUBSTRING(Average, 2, 4) ELSE Average END AS Average , PitchCount, PitchHits, BB, K, Runs, Innings, Errors, Assists, TotalChances, Win, Loss, Draw, NoResult FROM #Tmp_OrgTeamStat;
		
		DROP TABLE #Tmp_OrgTeamStat;
		
		DROP TABLE #Tmp_Win;
	END;
	
	
END;