
/*THIS FUNCTION IS USED TO CHECK IF USER CAN JOIN THE EVENT
@Created By: Vivek Shrestha
Created Date: 11-FEB-2016
Test:

	
	SELECT [dbo].[Fn.Event.CanJoin] 
	(
		1989
		,318	
	) CanJoin;
	
*/

/*
Updated By:  Manoj Kumar Shrestha
Change Log Date: 19-Jul-2015
Desc: GET ANY OF EventInvitees ID For the TRYOUT Event (because tryout event can join from public link)
*/


ALTER FUNCTION [dbo].[Fn.Event.CanJoin]
(
	@EventMetaId	INT
	,@UserId	INT
)
RETURNS BIT
AS

BEGIN
	DECLARE @EventInviteesId INT = NULL;
	DECLARE @canJoin BIT = 0
	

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
		AND (OP.UserId = @UserId OR OC.UserId = @UserId OR EI.InviteeCode = @UserId)
		AND EI.InviteeType IN ('P','C','U')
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
	
	-- IF EVENT IS INVITED FOR Group
	IF @EventInviteesId IS NULL
	BEGIN
		SELECT @EventInviteesId = EI.EventInviteesId 
		FROM 
			[dbo].[EventInvitees] EI WITH (NOLOCK)
		INNER JOIN
			[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
			ON EI.InviteeCode = OGM.OrgGroupId
		WHERE EI.EventMetaId = @EventMetaId
		AND OGM.UserId = @UserId
		AND EI.InviteeType = 'G'
		AND EI.DeletedDate IS NULL
	END;
	
	--- NOT AS TEAM AND NOT AS PLAYER BUT JOINED FROM PUBLIC LINK
	IF @EventInviteesId IS NULL
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN [dbo].[ProgramType] PT WITH (NOLOCK)
					ON EM.EventTypeId = PT.EventTypeId
					WHERE
						EM.EventMetaId = @EventMetaId
						AND PT.IsEvaluationRequired = 1
						AND PT.DeletedDate IS NULL
						AND EM.DeletedDate IS NULL)
		BEGIN
			SET @EventInviteesId  = (SELECT TOP 1 EventInviteesId 
									FROM 
										[dbo].[EventInvitees] WITH (NOLOCK)
									WHERE 
										EventMetaId = @EventMetaId
										AND DeletedDate IS NULL);
		END;
	END;
	
	IF (ISNULL(@EventInviteesId,0) <> 0)
	BEGIN
		SET @canJoin = 1
	END
	ELSE
	BEGIN
		
		--- IF IT IS ORGANIZATION EVENT AND PLAYER IS VALID ORG SEASON PLAYER
		DECLARE @isOrgEvent BIT = 0, @seasonId INT = NULL, @organizationId INT = NULL
		SELECT @isOrgEvent = IsOrganizationEvent, @seasonId = SeasonId, @organizationId = OwnerOrganizationId FROM [dbo].[EventMeta] EM WITH (NOLOCK) WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL
	
		IF (@isOrgEvent = 1)
		BEGIN
			IF EXISTS(SELECT 1 FROM OrgPlayer OP
					JOIN
					VWOrgUserLatestStatus V ON V.OrganizationId = OP.OrganizationId AND V.UserId = OP.UserId
					JOIN
					SeasonPlayer SP ON OP.PlayerId = SP.PlayerId
					LEFT JOIN 
					ContractStatus CS ON V.UserStatusId = CS.StatusId AND (CS.LookupName NOT IN ('inactiveUserstatus','releasedUserstatus'))
					WHERE
					OP.UserId= @UserId
					AND OP.OrganizationId = @organizationId
					AND SP.SeasonId = @seasonId
					AND OP.DeletedDate IS NULL
					AND SP.DeletedDate IS NULL)
			BEGIN
				SET @canJoin = 1
			END
		END
	END

	RETURN (@canJoin)
END;
