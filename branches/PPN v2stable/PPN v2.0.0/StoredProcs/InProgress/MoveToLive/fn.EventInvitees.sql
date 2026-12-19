

/*THIS Function is used to get Invitees list in JSON Format
@Created By: Manoj Kumar Shrestha
Created Date: 25-Jun-2015
Test: 

	select [dbo].[Fn.EventInvitees] (4188, NULL)
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 19-May-2016
Desc: get users (non members) in event invitees list
*/


ALTER FUNCTION [dbo].[Fn.EventInvitees]
(
	@EventMetaId	INT = 0
	,@RequestingUserId	INt = NULL	
)
RETURNS VARCHAR(MAX)
AS
BEGIN
	
	DECLARE @Invitees VARCHAR(MAX) = '[';
		
	SET @Invitees += ISNULL(SUBSTRING((SELECT  ', ' + '{ "ID":' +'"' + ID + '"' +',' 
				+ '"UserId":' + CAST(UserId  AS VARCHAR(100)) +',' 
				+ '"Name":' + '"' + [dbo].[Fn.JSONFormatter](Name) + '" } '
	FROM (
			SELECT (CAST(EI.InviteeCode AS VARCHAR(6)) + ':User') AS ID
			, UI.UserId AS UserId
			, (ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'')) AS Name
			FROM 
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN 
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON EI.InviteeCode = UI.UserId
			WHERE EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'N'			-- SELECTING NON MEMBERS
			AND EI.DeletedDate IS NULL
			--AND UI.DeletedDate IS NULL
			UNION ALL
			SELECT (CAST(EI.InviteeCode AS VARCHAR(6)) + ':Player') AS ID
			, UI.UserId AS UserId
			, (ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'')) AS Name
			FROM 
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN 
				[dbo].[OrgPlayer] OP WITH (NOLOCK)
				ON EI.InviteeCode = OP.PlayerId
			INNER JOIN 
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON OP.UserId = UI.UserId
			WHERE EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'P'			-- SELECTING ONLY PLAYER
			AND EI.DeletedDate IS NULL
			UNION ALL
			SELECT (CAST(EI.InviteeCode AS VARCHAR(6)) + ':Coach') AS ID
			, UI.UserId As UserId
			, (ISNULL(UI.FirstName,'') + ' ' + ISNULL(UI.LastName,'')) AS Name
			FROM 
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN 
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON EI.InviteeCode = OC.CoachId
			INNER JOIN 
				[dbo].[UserInfo] UI WITH (NOLOCK)
				ON OC.UserId = UI.UserId
			WHERE EI.EventMetaId = @EventMetaId
			AND EI.InviteeType = 'C'			-- SELECTING ONLY COACH
			AND EI.DeletedDate IS NULL
			UNION ALL
			SELECT (CAST(EI.InviteeCode AS VARCHAR(6)) + ':Team') AS ID
			, 0 AS UserId, ST.SeasonTeamName AS Name	
			FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN [dbo].[OrgSeasonTeam] ST WITH (NOLOCK)
					ON EI.InviteeCode = ST.SeasonTeamId
				WHERE EI.EventMetaId = @EventMetaId
				AND EI.InviteeType = 'T'
				AND EI.DeletedDate IS NULL
				AND ST.DeletedDate IS NULL
			UNION ALL
			SELECT (CAST(EI.InviteeCode AS VARCHAR(6)) + ':Group') AS ID
			, 0 AS UserId , OG.Name AS Name	
			FROM [dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN [dbo].[OrgGroup] OG WITH (NOLOCK)
					ON EI.InviteeCode = OG.OrgGroupId
				WHERE EI.EventMetaId = @EventMetaId
				AND EI.InviteeType = 'G'
				AND EI.DeletedDate IS NULL
				--AND ST.DeletedDate IS NULL
			) E
	FOR XML PATH ('')),2, 30000),'');
	
	SET @Invitees += ']';
		
	RETURN @Invitees;
END;

