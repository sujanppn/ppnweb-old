
/*THIS PROCEDURE IS USED TO LIST THE Invitees List
@Created By: Manoj Kumar Shrestha
Created Date: 19-May-20015
Test: 
	EXEC [dbo].[sp.EventInviteesList.Get] 
		@EventMetaId = 8364
		,@RequestingUserId = 43


*/

/*
Updated By: 
Change Log Date:
Desc: 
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
	
	DECLARE @IsTeamEvent BIT, @IsOrganizationEvent BIT;

	-- SELECTING TeamEvent OR NOT
	SELECT @IsTeamEvent = IsTeamEvent , @IsOrganizationEvent = IsOrganizationEvent
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
	
	--CREATE TABLE #Tmp_PlayerInvitees (PlayerId INT);
	
	-- SELECTING PLAYER ONLY
	SELECT EI.InviteeCode AS Id,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach
	INTO #Tmp_InviteesList
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrgPlayer] OP WITH (NOLOCK)
		ON EI.InviteeCode = OP.PlayerId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OP.UserId = UI.UserId
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'P'
		AND EI.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND ISNULL(OP.ContractStatusId,0) NOT IN (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'));
	
	
	-- SELECTING TEAM'S PLAYER
	INSERT INTO #Tmp_InviteesList
	SELECT STR.PlayerId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.UserEmail AS UserEmail,
		'P' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach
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
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND EI.DeletedDate IS NULL
		AND STR.DeletedDate IS NULL
		AND OP.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;

	-- SELECTING COACH ONLY
	INSERT INTO #Tmp_InviteesList
	SELECT EI.InviteeCode AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach
	FROM
		[dbo].[EventInvitees] EI WITH (NOLOCK)
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EI.InviteeCode = OC.CoachId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'C'
		AND EI.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL;
	
	
	-- SELECTING TEAM'S Coach
	INSERT INTO #Tmp_InviteesList
	SELECT STC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(0 AS BIT) AS AssignedCoach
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
	WHERE 
		EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'T'
		AND EI.DeletedDate IS NULL
		AND STC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);
		
	-- SELECTING ASSIGNED COACH
	INSERT INTO #Tmp_InviteesList
	SELECT EC.CoachId AS ID,
		UI.UserId As UserId,
		UI.FirstName AS FirstName,
		UI.LastName AS LastName,
		UI.UserEmail AS UserEmail,
		'C' AS InviteeType,
		CAST(1 AS BIT) AS AssignedCoach
	FROM
		[dbo].[EventCoach] EC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON EC.CoachId = OC.CoachId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON OC.UserId = UI.UserId
	WHERE 
		EC.EventMetaId = @EventMetaId
		AND EC.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL
		AND UI.DeletedDate IS NULL
		AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);;
		
	-- IF EVENT IS TEAM EVENT
	IF @IsTeamEvent = 1
	BEGIN
		-- SELECTING TeamEventPlayer
		INSERT INTO #Tmp_InviteesList
		SELECT STR.PlayerId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.UserEmail AS UserEmail,
			'P' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgSeasonTeamRoster] STR WITH (NOLOCK)
			ON EM.SeasonTeamId = STR.SeasonTeamId
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON STR.PlayerId = OP.PlayerId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId			
			AND EM .DeletedDate IS NULL
			AND STR.DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
					ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;
			
		-- Season Team Coach
		INSERT INTO #Tmp_InviteesList
		SELECT STC.CoachId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.UserEmail AS UserEmail,
			'C' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
			ON EM.SeasonTeamId = STC.SeasonTeamId
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON STC.CoachId = OC.CoachId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OC.UserId = UI.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId
			AND EM.DeletedDate IS NULL
			AND STC.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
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
			UI.UserEmail AS UserEmail,
			'P' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON EM.OwnerOrganizationId  = OP.OrganizationId	
		INNER JOIN
			VWOrgUserLatestStatus VUL
			ON OP.OrganizationId = VUL.OrganizationId
			AND OP.UserId = VUL.UserId
		INNER JOIN
			[dbo].[SeasonPlayer] SP WITH (NOLOCK)
			ON OP.PlayerId = SP.PlayerId
			AND EM.SeasonId = SP.SeasonId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId
			AND EM .DeletedDate IS NULL
			AND OP.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND VUL.UserStatusId NOT IN (Select StatusId FROM
			ContractStatus WHERE UseFor ='userstatus' AND LookupName IN ('inactiveUserstatus','releasedUserstatus'))
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) ;
			
		-- Season Team Coach
		INSERT INTO #Tmp_InviteesList
		SELECT OC.CoachId AS ID,
			UI.UserId As UserId,
			UI.FirstName AS FirstName,
			UI.LastName AS LastName,
			UI.UserEmail AS UserEmail,
			'C' AS InviteeType,
			CAST(0 AS BIT) AS AssignedCoach
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OC.OrganizationId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON OC.UserId = UI.UserId
		WHERE 
			EM.EventMetaId = @EventMetaId
			AND EM.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
			AND UI.DeletedDate IS NULL
			AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList);
	END;
	
	SELECT * FROM #Tmp_InviteesList
		

END;


