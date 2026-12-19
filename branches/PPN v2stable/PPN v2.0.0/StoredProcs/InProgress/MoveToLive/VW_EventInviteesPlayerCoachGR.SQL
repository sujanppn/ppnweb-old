CREATE VIEW [dbo].[VW_EventInviteesPlayerCoachGR]
AS
-- SELECTING NON MEMBER OF ORGANIZATION
SELECT EM.EventMetaId,
		IA.InviteesAttendanceId AS Id,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'U' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null AS GameRosterStatus
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		[dbo].[InviteesAttendance] IA WITH (NOLOCK) ON EM.EventMetaId = IA.EventMetaId
	INNER JOIN
		[dbo].[EventSubscribe] ES ON EM.EventMetaId = ES.EventMetaId AND IA.UserID = ES.UserId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON IA.UserID = UI.UserId
	WHERE 
		IA.EventInviteesId IS NULL
		AND ES.DeletedDate IS NULL
		AND IA.DeletedDate IS NULL
UNION
-- SELECTING PLAYER ONLY
SELECT EI.EventMetaId,
		EI.InviteeCode AS Id,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventInvitees] EI WITH (NOLOCK) ON EM.EventMetaId = EI.EventMetaId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EI.InviteeCode = OP.PlayerId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OP.OrganizationId = VTU.OrganizationId
        AND OP.UserId = VTU.UserId
	WHERE 
		EI.InviteeType = 'P'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
UNION
-- SELECTING TEAM'S PLAYER
SELECT EI.EventMetaId,
		STR.PlayerId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
		ON EI.InviteeCode = STR.SeasonTeamId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON STR.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OP.OrganizationId = VTU.OrganizationId
        AND OP.UserId = VTU.UserId
	WHERE 
		EI.InviteeType = 'T'
		AND VTU.OrgUserStatusId IS NULL	
		AND EI.DeletedDate IS NULL
		AND STR.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
UNION
-- SELECTING ASSIGNED COACH
SELECT EC.EventMetaId,
		EC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(1 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OC.OrganizationId = VTU.OrganizationId
        AND OC.UserId = VTU.UserId
	WHERE 
		VTU.OrgUserStatusId IS NULL
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
UNION
SELECT EI.EventMetaId,
		EI.InviteeCode AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EI.InviteeCode = OC.CoachId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OC.OrganizationId = VTU.OrganizationId
        AND OC.UserId = VTU.UserId
	WHERE 
		EI.InviteeType = 'C'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
UNION
-- SELECTING TEAM'S Coach
SELECT EI.EventMetaId,
		STC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName ,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN
		[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
		ON EI.InviteeCode = STC.SeasonTeamId
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON STC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OC.OrganizationId = VTU.OrganizationId
        AND OC.UserId = VTU.UserId
	WHERE 
		EI.InviteeType = 'T'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND STC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL	
UNION
--Select group's Coach
SELECT EI.EventMetaId,
		OC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN
		[dbo].[OrgGroup] OG WITH (NOLOCK)
		ON EI.InviteeCode = OG.OrgGroupId
	INNER JOIN
		[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
		ON EI.InviteeCode = OGM.OrgGroupId
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON OC.UserId=OGM.UserId AND OC.OrganizationId=OG.OrganizationId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OGM.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OC.OrganizationId = VTU.OrganizationId
        AND OC.UserId = VTU.UserId
	WHERE 
		EI.InviteeType = 'G'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
UNION
--Select group's Player
SELECT EI.EventMetaId,
		OP.PlayerId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
		null
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN
		[dbo].[OrgGroup] OG WITH (NOLOCK)
		ON EI.InviteeCode = OG.OrgGroupId
	INNER JOIN
		[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
		ON EI.InviteeCode = OGM.OrgGroupId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON OP.UserId=OGM.UserId AND OP.OrganizationId=OG.OrganizationId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OGM.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OP.OrganizationId = VTU.OrganizationId
        AND OP.UserId = VTU.UserId
	WHERE 
		EI.InviteeType = 'G'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
UNION
-- SELECTING TeamEventPlayer
SELECT EM.EventMetaId,
		GRP.PlayerId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
	    EM.IsTeamEvent As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
	    GR.GameRosterStatus
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON EM.SeasonTeamId = GR.SeasonTeamId
		AND GR.GameRosterId = EM.EventMetaId
	INNER JOIN
		[dbo].[GameRosterPlayer] GRP WITH (NOLOCK)
		ON GR.GameRosterId = GRP.GameRosterId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON GRP.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
		ON OP.OrganizationId = VTU.OrganizationId
		AND OP.UserId = VTU.UserId
	WHERE 
		EM.IsTeamEvent = 1
		AND VTU.OrgUserStatusId IS NULL		
		AND EM .DeletedDate IS NULL
		AND GRP.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
UNION
-- Season Team Coach
SELECT EM.EventMetaId,
		GRC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
	    EM.IsTeamEvent As IsTeam,
		CAST(0 AS BIT) AS IsOrganization,
	    GR.GameRosterStatus
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		[dbo].[GameRoster] GR WITH (NOLOCK)
		ON EM.SeasonTeamId = GR.SeasonTeamId
		AND GR.GameRosterId = EM.EventMetaId
	INNER JOIN
		[dbo].[GameRosterCoach] GRC WITH (NOLOCK)
		ON GR.GameRosterId = GRC.GameRosterId
	/*INNER JOIN
		[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
		ON EM.SeasonTeamId = STC.SeasonTeamId*/
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON GRC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
		ON OC.OrganizationId = VTU.OrganizationId
		AND OC.UserId = VTU.UserId
	WHERE 
		EM.IsTeamEvent = 1
		AND VTU.OrgUserStatusId IS NULL
		AND EM.DeletedDate IS NULL
		AND GRC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL		
UNION
--  Organization Player
SELECT EM.EventMetaId,
		OP.PlayerId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName ,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		EM.IsOrganizationEvent AS IsOrganization,
		null
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EM.OwnerOrganizationId  = OP.OrganizationId	
	INNER JOIN
		[dbo].[SeasonPlayer] SP WITH (NOLOCK)
		ON OP.PlayerId = SP.PlayerId
		AND EM.SeasonId = SP.SeasonId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
		ON OP.OrganizationId = VTU.OrganizationId
		AND OP.UserId = VTU.UserId
	WHERE 
		EM.IsOrganizationEvent = 1
		AND VTU.OrgUserStatusId IS NULL 
		AND EM .DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
UNION	
-- Organization Coach
SELECT EM.EventMetaId,
		OC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		CAST(0 AS BIT) As IsTeam,
		EM.IsOrganizationEvent AS IsOrganization,
		null
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EM.OwnerOrganizationId = OC.OrganizationId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
		ON OC.OrganizationId = VTU.OrganizationId
		AND OC.UserId = VTU.UserId
	WHERE 
		EM.IsOrganizationEvent = 1
		AND VTU.OrgUserStatusId IS NULL
		AND EM.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		
GO


