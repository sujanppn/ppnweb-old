--=== 08-Feb-2018 ==========
CREATE VIEW VW_SeasonTeamLatestGameStat
AS
WITH CTE AS 
(SELECT 
		ROW_NUMBER() OVER (PARTITION BY OST.SeasonTeamId ORDER BY EM.StartDate DESC) AS RowNumber
		,GR.GameRosterId
		,OST.SeasonTeamId
		,GR.Rostername
		,GS.TeamScore
		,GS.OpponentTeamName
		,GS.OpponentScore
		,GS.IsHomeGame
		,EM.EventTimeZone AS EventTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate] ) AS GameDateEventTimeZone
		, EM.[StartDate] AS GameDateUTC

FROM
		dbo.OrgSeasonTeam AS OST
	INNER JOIN
		dbo.GameRoster AS GR
		ON GR.SeasonTeamid = OST.SeasonTeamId
	INNER JOIN
		dbo.EventMeta EM
		ON EM.EventMetaId = GR.GameRosterId
	INNER JOIN
		dbo.GMGameStat AS GS
		ON GR.GamerosterId = GS.GameRosterId	
WHERE 
   GR.GameRosterStatus = 'A')
SELECT * FROM CTE
WHERE RowNumber = 1