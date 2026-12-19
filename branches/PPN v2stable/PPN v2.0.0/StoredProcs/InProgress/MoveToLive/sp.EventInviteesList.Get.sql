
/*THIS PROCEDURE IS USED TO LIST THE Invitees 
@Created By: Manoj Kumar Shrestha
Created Date: 19-May-20015
Test: 
	EXEC [dbo].[sp.EventInviteesList.Get] 
		@EventMetaId = 72320
		,@RequestingUserId = 3


*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 19-May-2016
Desc: get Users (non Member) in list
in case of team event and program type is game and  Game roster is approved then get the invitees from gameRoster
*/


ALTER PROCEDURE [dbo].[sp.EventInviteesList.Get]
(
	@EventMetaId BIGINT
	,@RequestingUserId	INT = NULL
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	-- TEAM EVENT AND GAME ROSTER IS APPROVED CASE 
	IF EXISTS (SELECT 1 FROM 
				dbo.EventMeta EM 
				INNER JOIN
					dbo.GameRoster GR
					ON EM.EventMetaId = GR.GameRosterId
					AND EM.SeasonTeamId = GR.SeasonTeamId
				WHERE
					EM.EventMetaId = @EventMetaId
					AND GR.GameRosterStatus = 'A'
					AND GR.DeletedDate 	IS NULL)
	BEGIN
		SELECT 
			Id ,
			UserId ,
			FirstName ,
			LastName ,
			FullName,
			UserEmail ,
			InviteeType ,
			AssignedCoach ,
			IsTeam, -- used for skipping Game * tournament event type.
			IsOrganization ,
			GameRosterStatus 
		FROM
			VW_EventInviteesPlayerCoachGR
		WHERE 
			EventMetaId = @EventMetaId
		ORDER BY REPLACE(FullName,' ','');
	
	END;
	ELSE
	BEGIN	
		SELECT 
			Id ,
			UserId ,
			FirstName ,
			LastName ,
			FullName,
			UserEmail ,
			InviteeType ,
			AssignedCoach ,
			IsTeam, -- used for skipping Game * tournament event type.
			IsOrganization ,
			GameRosterStatus 
		FROM
			VW_EventInviteesPlayerCoach
		WHERE 
			EventMetaId = @EventMetaId
		ORDER BY REPLACE(FullName,' ','');
	END;
	
	/*DECLARE @IsTeamEvent BIT, @IsOrganizationEvent BIT;

	-- SELECTING TeamEvent OR NOT
	SELECT @IsTeamEvent = IsTeamEvent , @IsOrganizationEvent = IsOrganizationEvent
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
	
	--CREATE TABLE #Tmp_PlayerInvitees (PlayerId INT);
	CREATE TABLE #Tmp_InviteesList
	(
	Id int,
	UserId int,
	FirstName varchar(200),
	LastName varchar(100),
	FullName VARCHAR(300),
	UserEmail varchar(300),
	InviteeType char(1),
	AssignedCoach bit,
	IsTeam bit,
	IsOrganization bit,
	GameRosterStatus char(1)
	)


	-- SELECTING NON MEMBER OF ORGANIZATION
	INSERT INTO #Tmp_InviteesList
	SELECT IA.InviteesAttendanceId AS Id,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'U' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
	--INNER JOIN
	--	[dbo].[SeasonPlayer] SP WITH (NOLOCK)
	--	ON SP.SeasonId = EM.SeasonId AND SP.PlayerId = OP.PlayerId
	WHERE 
		EM.EventMetaId = @EventMetaId
		AND IA.EventInviteesId IS NULL
		AND ES.DeletedDate IS NULL
		AND IA.DeletedDate IS NULL
		
	INSERT INTO #Tmp_InviteesList
	SELECT EI.InviteeCode AS Id,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
		null
	FROM	
		VW_EventInviteesUsers

	-- SELECTING PLAYER ONLY
	INSERT INTO #Tmp_InviteesList
	SELECT EI.InviteeCode AS Id,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
	--INNER JOIN
	--	[dbo].[SeasonPlayer] SP WITH (NOLOCK)
	--	ON SP.SeasonId = EM.SeasonId AND SP.PlayerId = OP.PlayerId
	LEFT JOIN
		VWTerminatedUser VTU
        ON OP.OrganizationId = VTU.OrganizationId
        AND OP.UserId = VTU.UserId
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'P'
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND VTU.OrgUserStatusId IS NULL
	
	
	-- SELECTING TEAM'S PLAYER
	INSERT INTO #Tmp_InviteesList
	SELECT STR.PlayerId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND EI.DeletedDate IS NULL
		AND STR.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND VTU.OrgUserStatusId IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;

	-- SELECTING ASSIGNED COACH
	INSERT INTO #Tmp_InviteesList
	SELECT EC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(1 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
		EC.EventMetaId = @EventMetaId
		AND VTU.OrgUserStatusId IS NULL
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);


	-- SELECTING COACH ONLY
	INSERT INTO #Tmp_InviteesList
	SELECT EI.InviteeCode AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'C'
		AND VTU.OrgUserStatusId IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
		AND EI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL;
	
	
	-- SELECTING TEAM'S Coach
	INSERT INTO #Tmp_InviteesList
	SELECT STC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName ,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND STC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);
		
	--Select group's Coach
	INSERT INTO #Tmp_InviteesList
	SELECT OC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'G'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);
		
	--Select group's Player
	INSERT INTO #Tmp_InviteesList
	SELECT OP.PlayerId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.FullName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		0 AS IsOrganization,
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
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'G'
		AND VTU.OrgUserStatusId IS NULL
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);

	-- IF EVENT IS TEAM EVENT
	IF @IsTeamEvent = 1
	BEGIN
		-- SELECTING TeamEventPlayer
		INSERT INTO #Tmp_InviteesList
		SELECT STR.PlayerId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.FullName,
			UI.UserEmail AS UserEmail,
			'P' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach,
		@IsTeamEvent As IsTeam,
		0 AS IsOrganization,
		GR.GameRosterStatus
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
			ON EM.SeasonTeamId = STR.SeasonTeamId
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON STR.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		LEFT JOIN 
		[dbo].[GameRoster] GR WITH (NOLOCK)
			ON EM.EventMetaId = GR.GameRosterId
			AND EM.SeasonTeamId = GR.SeasonTeamId

		LEFT JOIN
			VWTerminatedUser VTU
			ON OP.OrganizationId = VTU.OrganizationId
			AND OP.UserId = VTU.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId			
			AND EM .DeletedDate IS NULL
			AND STR.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND VTU.OrgUserStatusId IS NULL
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;
			
		-- Season Team Coach
		INSERT INTO #Tmp_InviteesList
		SELECT STC.CoachId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.FullName,
			UI.UserEmail AS UserEmail,
			'C' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach,
		@IsTeamEvent As IsTeam,
		0 AS IsOrganization,
		GR.GameRosterStatus
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			ON EM.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON STC.CoachId = OC.CoachId
		INNER JOIN
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON OC.UserId = UI.UserId
		LEFT JOIN 
		[dbo].[GameRoster] GR WITH (NOLOCK)
			ON EM.EventMetaId = GR.GameRosterId
			AND EM.SeasonTeamId = GR.SeasonTeamId
		LEFT JOIN
			VWTerminatedUser VTU
			ON OC.OrganizationId = VTU.OrganizationId
			AND OC.UserId = VTU.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId
			AND VTU.OrgUserStatusId IS NULL
			AND EM.DeletedDate IS NULL
			AND STC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);
	END;
		
	-- IF EVENT IS ORGANIZATION EVENT
	IF @IsOrganizationEvent = 1
	BEGIN
		-- SELECTING TeamEventPlayer
		INSERT INTO #Tmp_InviteesList
		SELECT OP.PlayerId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.FullName ,
			UI.UserEmail AS UserEmail,
			'P' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		@IsOrganizationEvent AS IsOrganization,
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
			EM.EventMetaId = @EventMetaId
			AND EM .DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND VTU.OrgUserStatusId IS NULL 
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;
			
		-- Season Team Coach
		INSERT INTO #Tmp_InviteesList
		SELECT OC.CoachId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.FullName,
			UI.UserEmail AS UserEmail,
			'C' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach,
		0 As IsTeam,
		@IsOrganizationEvent AS IsOrganization,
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
			EM.EventMetaId = @EventMetaId
			AND VTU.OrgUserStatusId IS NULL
			AND EM.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);
	END;*/
	
	--Remove users that are in unsubscribed list
	/*SELECT T.* FROM 
		#Tmp_InviteesList T 
	LEFT JOIN
		EventUnSubscribe EUS ON T.UserId = EUS.UserId AND EUS.EventMetaId = @EventMetaId
	WHERE 
		EUS.EventUnSubscribeId IS NULL 
	ORDER BY REPLACE(T.FullName,' ','')*/
		
	/*	
	;WITH CTE AS
	(SELECT
		ROW_NUMBER() OVER(PARTITION BY T.UserId ORDER BY InviteeType ) AS RowNumber,
		T.Id ,
		T.UserId ,
		T.FirstName ,
		T.LastName ,
		T.FullName,
		T.UserEmail ,
		T.InviteeType ,
		T.AssignedCoach ,
		T.IsTeam ,
		T.IsOrganization ,
		T.GameRosterStatus 
	FROM
		#Tmp_InviteesList T 
	LEFT JOIN
		EventUnSubscribe EUS ON T.UserId = EUS.UserId AND EUS.EventMetaId = @EventMetaId
	WHERE 
		EUS.EventUnSubscribeId IS NULL)
	SELECT 
		Id ,
		UserId ,
		FirstName ,
		LastName ,
		FullName,
		UserEmail ,
		InviteeType ,
		AssignedCoach ,
		IsTeam ,
		IsOrganization ,
		GameRosterStatus 
	FROM
		CTE
	WHERE RowNumber = 1
	ORDER BY REPLACE(CTE.FullName,' ','')*/
END;


