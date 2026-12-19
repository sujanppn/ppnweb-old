ALTER VIEW [dbo].[VW_EventInviteesCount]
AS
SELECT EM.EventMetaId
		,COUNT(EI.EventMetaId) + COUNT(EC.EventMetaId) + COUNT(EEI.EventMetaId) + COUNT(OSTR.PlayerId) as InviteesCount
		--,(CASE WHEN COUNT(EI.EventMetaId) > 0 OR COUNT(EC.EventMetaId) > 0 OR COUNT(EEI.EventMetaId) > 0 THEN CAST(1 AS BIT) 
		--	ELSE CAST (0 AS BIT) END) AS HasInvitees
	FROM 
		[dbo].[EventMeta] EM WITH (NOLOCK)
	LEFT JOIN
		[dbo].[EventInvitees] EI WITH (NOLOCK)
		ON EM.EventMetaId = EI.EventMetaId
		AND EI.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[EventCoach] EC WITH (NOLOCK)
		ON EM.EventMetaId = EC.EventMetaId
		AND EC.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[EventEmailInvitation] EEI WITH (NOLOCK)
		ON EM.EventMetaId = EEI.EventMetaId
		AND EEI.DeletedDate IS NULL
	LEFT JOIN
		OrgSeasonTeamRoster OSTR ON EM.SeasonTeamId = OSTR.SeasonTeamId AND OSTR.DeletedDate IS NULL
	WHERE
		EM.DeletedDate IS NULL
	GROUP BY EM.EventMetaId

GO


