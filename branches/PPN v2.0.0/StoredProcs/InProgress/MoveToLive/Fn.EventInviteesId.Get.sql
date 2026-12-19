/*THIS FUNCTION IS USED TO GET THE EventInviteesId
@Created By: Manoj Kumar Shrestha
Created Date: 03-APR-2015
Test:

	
	SELECT [dbo].[Fn.EventInviteesId.Get] 
	(
		2585
		,335	
	) eventInviteesId;
	
*/

/*
Updated By:  Manoj Kumar Shrestha
Change Log Date: 19-Jul-2015
Desc: GET ANY OF EventInvitees ID For the TRYOUT Event (because tryout event can join from public link)
*/


ALTER FUNCTION [dbo].[Fn.EventInviteesId.Get]
(
	@EventMetaId	INT
	,@UserId	INT
)
RETURNS INT
AS

BEGIN
	DECLARE @EventInviteesId INT = NULL;
	
	

	--SELECTING EventInviteesId
	-- IF EVENT IS INVITED FOR PLAYER OR COACH
	SELECT @EventInviteesId = EI.EventInviteesId 
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		LEFT JOIN
			[dbo].[OrgPlayer] OP WITH (NOLOCK)
			ON  EI.InviteeCode = OP.PlayerId
		LEFT JOIN
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON  EI.InviteeCode = OC.CoachId
		WHERE EI.EventMetaId = @EventMetaId
		AND ((OP.UserId = @UserId AND EI.InviteeType = 'P') OR (OC.UserId = @UserId AND EI.InviteeType = 'C') OR (EI.InviteeCode = @UserId AND EI.InviteeType = 'U'))
		AND EI.DeletedDate IS NULL;
		
	-- IF EVENT IS INVITED FOR TEAM
	IF @EventInviteesId IS NULL
	BEGIN
		SELECT @EventInviteesId = EI.EventInviteesId 
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgSeasonTeam] OST WITH (NOLOCK)
			ON EI.InviteeCode = OST.SeasonTeamId
		INNER JOIN 
			[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
			ON OST.SeasonTeamId = OSTR.SeasonTeamId
		INNER JOIN
			[dbo].[OrgPlayer] OP
			ON OSTR.PlayerId = OP.PlayerId
		WHERE EI.EventMetaId = @EventMetaId
		AND OP.UserId = @UserId
		AND EI.InviteeType = 'T'
		AND EI.DeletedDate IS NULL
	END;
	
	--- NOT AS TEAM AND NOT AS PLAYER BUT JOINED FROM PUBLIC LINK
	--IF @EventInviteesId IS NULL
	--BEGIN
	--	IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] EM WITH (NOLOCK)
	--				INNER JOIN [dbo].[ProgramType] PT WITH (NOLOCK)
	--				ON EM.EventTypeId = PT.EventTypeId
	--				WHERE
	--					EM.EventMetaId = @EventMetaId
	--					AND PT.IsEvaluationRequired = 1
	--					AND PT.DeletedDate IS NULL
	--					AND EM.DeletedDate IS NULL)
	--	BEGIN
	--		SET @EventInviteesId  = (SELECT TOP 1 EventInviteesId 
	--								FROM 
	--									[dbo].[EventInvitees] WITH (NOLOCK)
	--								WHERE 
	--									EventMetaId = @EventMetaId
	--									AND DeletedDate IS NULL);
	--	END;
	--END;
	
	RETURN(@EventInviteesId)
END;


