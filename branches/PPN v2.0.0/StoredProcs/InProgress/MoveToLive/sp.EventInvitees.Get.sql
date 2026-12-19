/*THIS Procedure is used to get Invitees list 
@Created By: Manoj Kumar Shrestha
Created Date: 25-Jun-2015
Test: 

	Exec [dbo].[sp.EventInvitees.Get]
	@EventMetaId = 1232
	,@RequestingUserId = 0
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 19-May-2016
Desc: get users (non members) in event invitees list
*/


ALTER PROCEDURE  [dbo].[sp.EventInvitees.Get]
(
	@EventMetaId	INT = 0
	,@RequestingUserId	INt = NULL	
	,@HasAccess BIT = 0
)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	
	IF @HasAccess = 1
	BEGIN
		SELECT InviteeCode, InviteeType, Name, UserId, ID FROM (
		SELECT EI.InviteeCode AS InviteeCode, 'User' AS InviteeType, ISNULL(UI.FullName,'') AS Name
		, UI.UserId AS UserId, (CAST(EI.InviteeCode AS VARCHAR(100))+ ':' + 'User') AS ID
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN 
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON EI.InviteeCode = UI.UserId
		WHERE EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'N'			-- SELECTING NON MEMBERS
		AND EI.DeletedDate IS NULL
		--AND UI.DeletedDate IS NULL
		UNION ALL
		SELECT EI.InviteeCode AS InviteeCode, 'Player' AS InviteeType, (ISNULL(UI.FullName,'')) AS Name
		, UI.UserId AS UserId, (CAST(EI.InviteeCode AS VARCHAR(100))+ ':' + 'Player') AS ID
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN 
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON EI.InviteeCode = OP.PlayerId
		INNER JOIN 
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON OP.UserId = UI.UserId
		WHERE EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'P'			-- SELECTING ONLY PLAYER
		AND EI.DeletedDate IS NULL
		UNION ALL
		SELECT EI.InviteeCode  AS InviteeCode,  'Coach'  AS InviteeType, (ISNULL(UI.FullName,'') ) AS Name
		, UI.UserId AS UserId, (CAST(EI.InviteeCode AS VARCHAR(100))+ ':' + 'Coach') AS ID
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON EI.InviteeCode = OC.CoachId
		INNER JOIN 
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON OC.UserId = UI.UserId
		WHERE EI.EventMetaId = @EventMetaId
		AND EI.InviteeType = 'C'			-- SELECTING ONLY COACH
		AND EI.DeletedDate IS NULL
		UNION ALL
		SELECT EI.InviteeCode  AS InviteeCode, 'Team'  AS InviteeType, ST.SeasonTeamName AS Name
		, 0 AS UserId, (CAST(EI.InviteeCode AS VARCHAR(100))+ ':' + 'Team') AS ID
		FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN [dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
				ON EI.InviteeCode = ST.SeasonTeamId
			WHERE EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'T'
			AND EI.DeletedDate IS NULL
			AND ST.DeletedDate IS NULL
		UNION ALL
		SELECT EI.InviteeCode  AS InviteeCode,'Group'  AS InviteeType, OG.Name AS Name
		, 0 AS UserId, (CAST(EI.InviteeCode AS VARCHAR(100))+ ':' + 'Group') AS ID		
		FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN [dbo].[OrgGroup] OG WITH (NOLOCK)
				ON EI.InviteeCode = OG.OrgGroupId
			WHERE EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'G'
			AND EI.DeletedDate IS NULL
		) A
		ORDER BY LTRIM(RTRIM(Name))
	END;
	ELSE
	BEGIN
		SELECT EI.InviteeCode AS InviteeCode, 'Player' AS InviteeType, 'Name' AS Name, 0 AS UserId, '' AS ID
		FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
		WHERE 1 = 0
	END;
	
	
END;

