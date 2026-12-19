
/*THIS PROCEDURE IS USED TO LIST THE Invitees List of GameRoster
@Created By: Deepshikha Khadgi
Created Date: 19-May-2016
Test: 
	EXEC [dbo].[sp.EventInviteesListForGameRoster.Get]
		@EventMetaId = 3007
		,@RequestingUserId = 3


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.EventInviteesListForGameRoster.Get]
(
	@EventMetaId BIGINT
	,@RequestingUserId	INT = NULL
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @IsTeamEvent BIT, @IsOrganizationEvent BIT;

	-- SELECTING TeamEvent OR NOT
	SELECT @IsTeamEvent = IsTeamEvent , @IsOrganizationEvent = IsOrganizationEvent
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
	
	--CREATE TABLE #Tmp_PlayerInvitees (PlayerId INT);
	CREATE TABLE #Tmp_InviteesList_GameRoster
	(
	Id int,
	UserId int,
	FirstName varchar(200),
	LastName varchar(100),
	UserEmail varchar(300),
	InviteeType char(1),
	AssignedCoach bit,
	IsTeam bit,
	IsOrganization bit,
	GameRosterStatus char(1)
	)
	-- SELECTING PLAYER ONLY
	
	SELECT UI.UserId As UserId
		
	INTO #Tmp_InviteesList
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventInvitees] EI WITH (NOLOCK) ON EM.EventMetaId = EI.EventMetaId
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
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'P'
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND VTU.OrgUserStatusId IS NULL
	
	
	-- SELECTING TEAM'S PLAYER
	INSERT INTO #Tmp_InviteesList
	SELECT 		UI.UserId As UserId
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
		ON EI.InviteeCode = STR.SeasonTeamId
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON STR.PlayerId = OP.PlayerId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OP.OrganizationId = VTU.OrganizationId
        AND OP.UserId = VTU.UserId
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND EI.DeletedDate IS NULL
		AND STR.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND VTU.OrgUserStatusId IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;

	-- SELECTING COACH ONLY
	INSERT INTO #Tmp_InviteesList
	SELECT		UI.UserId As UserId
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EI.InviteeCode = OC.CoachId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OC.OrganizationId = VTU.OrganizationId
        AND OC.UserId = VTU.UserId
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'C'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL;
	
	
	-- SELECTING TEAM'S Coach
	INSERT INTO #Tmp_InviteesList
	SELECT 
		UI.UserId As UserId
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN
		[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
		ON EI.InviteeCode = STC.SeasonTeamId
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON STC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OC.OrganizationId = VTU.OrganizationId
        AND OC.UserId = VTU.UserId
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND STC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);
		
	-- SELECTING ASSIGNED COACH
	INSERT INTO #Tmp_InviteesList
	SELECT 
		UI.UserId As UserId
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OC.OrganizationId = VTU.OrganizationId
        AND OC.UserId = VTU.UserId
	WHERE 
		EC.EventMetaId = @EventMetaId
		AND VTU.OrgUserStatusId IS NULL
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);;
		
	-- IF EVENT IS TEAM EVENT AND Game Roster is approved
	IF @IsTeamEvent = 1
	BEGIN
		-- SELECTING TeamEventPlayer
		INSERT INTO #Tmp_InviteesList_GameRoster
		SELECT GRP.PlayerId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.UserEmail AS UserEmail,
			'P' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach,
		@IsTeamEvent As IsTeam,
		0 AS IsOrganization,
		GR.GameRosterStatus
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN 
		[dbo].[GameRoster] GR WITH (NOLOCK)
			ON EM.EventMetaId = GR.GameRosterId
			AND EM.SeasonTeamId = GR.SeasonTeamId
			AND GR.GameRosterStatus = 'A'

		INNER JOIN
			[dbo].[GameRosterPlayer] GRP WITH(NOLOCK)
	on GR.GameRosterId = GRP.GameRosterId
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON GRP.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		
		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId			
			AND EM .DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND GRP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND VTU.OrgUserStatusId IS NULL
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;
			
	

		-- Season Team Coach
		INSERT INTO #Tmp_InviteesList_GameRoster
		
SELECT GRC.CoachId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.UserEmail AS UserEmail,
			'C' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach,
		1 As IsTeam,
		0 AS IsOrganization,
		GR.GameRosterStatus
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN 
		[dbo].[GameRoster] GR WITH (NOLOCK)
			ON EM.EventMetaId = GR.GameRosterId
			AND EM.SeasonTeamId = GR.SeasonTeamId
			AND GR.GameRosterStatus = 'A'

		INNER JOIN
			[dbo].[GameRosterCoach] GRC WITH(NOLOCK)
	on GR.GameRosterId = GRC.GameRosterId
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON GRC.CoachId = OC.CoachId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OC.UserId = UI.UserId
		
		LEFT JOIN
			VWTerminatedUser VTU
			ON OC.OrganizationId = VTU.OrganizationId
			AND OC.UserId = VTU.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId
			AND VTU.OrgUserStatusId IS NULL
			AND EM.DeletedDate IS NULL
			AND GRC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
	END;
		
	--Remove users that are in unsubscribed list
	SELECT * FROM 
		#Tmp_InviteesList_GameRoster T 
	LEFT JOIN
		EventUnSubscribe EUS ON T.UserId = EUS.UserId AND EUS.EventMetaId = @EventMetaId
	WHERE 
		EUS.EventUnSubscribeId IS NULL 
		
	Drop Table #Tmp_InviteesList
	Drop Table #Tmp_InviteesList_GameRoster

END;


