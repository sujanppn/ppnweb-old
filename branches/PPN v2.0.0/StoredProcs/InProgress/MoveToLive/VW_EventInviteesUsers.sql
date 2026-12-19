

/****** Object:  View [dbo].[VW_EventInviteesUsers]    Script Date: 2/19/2018 5:55:56 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



ALTER VIEW [dbo].[VW_EventInviteesUsers]
AS
SELECT EI.EventMetaId, UI.UserId AS UserId, UI.UserName AS UserName
	FROM 
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EI.InviteeCode = OP.PlayerId
	INNER JOIN 
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN 
		VWTerminatedUser VTU
		ON OP.OrganizationId = VTU.OrganizationId
		AND OP.UserId = VTU.UserId
	WHERE EI.InviteeType = 'P'			-- SELECTING ONLY PLAYER
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
	--UNION 
	--SELECT EI.EventMetaId, UI.UserId AS UserId, UI.UserName AS UserName
	--FROM 
	--	[dbo].[EventInvitees] EI WITH (NOLOCK)
	--INNER JOIN 
	--	[dbo].[OrganizationCoach] OC WITH (NOLOCK)
	--	ON EI.InviteeCode = OC.CoachId
	--INNER JOIN 
	--	[dbo].[UserInfo] UI WITH (NOLOCK)
	--	ON OC.UserId = UI.UserId
	--LEFT JOIN
	--	VWTerminatedUser VTU
	--	ON OC.OrganizationId = VTU.OrganizationId
	--	AND OC.UserId = VTU.UserId
	--WHERE VTU.OrgUserStatusId IS NULL
	--	AND EI.InviteeType = 'C'			-- SELECTING ONLY COACH	
	--	AND EI.DeletedDate IS NULL
	--	AND OC.DeletedDate IS NULL
	--	AND UI.DeletedDate IS NULL
	UNION  -- SELECTING ONLY PLAYERS FROM TEAM
	SELECT EI.EventMetaId, UI.UserId AS UserId, UI.UserName AS UserName	
	FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN [dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
			ON EI.InviteeCode = ST.SeasonTeamId
		INNER JOIN [dbo].[OrgSeasonTeamRoster] TR WITH (NOLOCK)
			ON ST.SeasonTeamId = TR.SeasonTeamId
		INNER JOIN [dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON TR.PlayerId = OP.PlayerId
		INNER JOIN [dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE EI.InviteeType = 'T'
		AND ST.RosterStatus ='A'
		AND VTU.OrgUserStatusId IS NULL
		AND TR.DeletedDate = NULL		
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND ST.DeletedDate IS NULL
	UNION  -- group invitees case
	SELECT EI.EventMetaId AS EventMetaId, OP.UserId AS UserId, UI.UserName AS UserName
	FROM
		EventInvitees EI WITH (NOLOCK)
	INNER JOIN
		OrgGroup OG WITH (NOLOCK)
		ON OG.OrgGroupId = EI.InviteeCode
	INNER JOIN
		OrgGroupMember OGM WITH (NOLOCK)
		ON OGM.OrgGroupId = OG.OrgGroupId
	INNER JOIN
		OrgPlayer OP WITH (NOLOCK)
		ON OP.OrganizationId = OG.OrganizationId
		AND OP.UserId = OGM.UserId
	INNER JOIN 
		UserInfo UI ON UI.UserId = OP.UserId
	WHERE
		EI.InviteeType = 'G'			
		AND OGM.DeletedDate IS NULL
		AND EI.DeletedDate IS NULL
	UNION -- Team Event Case
	SELECT E.EventMetaId AS EventMetaId, OP.UserId AS UserId, UI.UserName AS UserName
	FROM
		EventMeta E WITH (NOLOCK)
	INNER JOIN
		OrgSeasonTeamRoster OST WITH (NOLOCK)
		ON OST.SeasonTeamId = E.SeasonTeamId
	INNER JOIN
		OrgPlayer OP WITH (NOLOCK)
		ON OP.PlayerId = OST.PlayerId
	INNER JOIN
		UserInfo UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	WHERE
		E.IsTeamEvent = 1			
		AND OST.DeletedDate IS NULL
		AND E.DeletedDate IS NULL
		

GO


