

ALTER VIEW [dbo].[VWPlayerJersey]
AS
SELECT OP.PlayerId, ISNULL(LV.JerSeyNumber, PD.PreferredJerseyNumber) AS JerseyNumber
FROM 
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
INNER JOIN
	[dbo].[OrganizationInfo] OI WITH (NOLOCK)
	ON OP.OrganizationId = OI.OrganizationId
LEFT JOIN
	(SELECT 
		OP1.PlayerId
		,LastTeam.JerseyNumber
	FROM 
		[dbo].[OrgPlayer] OP1 WITH (NOLOCK)
	CROSS APPLY
		(SELECT
			TOP 1 ISNULL(LOST.[SeasonTeamName],'') AS SeasonTeamName
				, (CASE WHEN LSTR.JerseyNumber = '0' THEN NULL ELSE LSTR.JerseyNumber END ) AS JerSeyNumber
		FROM 
			[dbo].[OrgSeasonTeamRoster] LSTR WITH(NOLOCK) 

		INNER JOIN 
			[dbo].[OrgSeasonTeam] LOST WITH(NOLOCk) ON LSTR.SeasonTeamId = LOST.SeasonTeamId
		INNER JOIN 
			[dbo].[OrgSeason] LOS WITH(NOLOCK) ON LOS.SeasonId = LOST.SeasonId
		WHERE LSTR.PlayerId = OP1.PlayerId
		AND LSTR.JerseyNumber IS NOT NULL
		AND LOST.DeletedDate IS NULL
		AND LOS.DeletedDate IS NULL
		AND LSTR.DeletedDate IS NULL
		ORDER BY LOS.[SeasonStartDate] DESC
		) AS LastTeam
	) LV
	ON OP.PlayerId = LV.PlayerId
LEFT JOIN
	[dbo].[PlayerDraft] PD WITH (NOLOCK)
	ON OP.UserId = PD.UserId
	AND OI.DefaultSportsId = PD.SportsId
	AND PD.DeletedDate IS NULL
WHERE
	OP.DeletedDate IS NULL
	AND OI.DeletedDate IS NULL

GO


