/*
Created by:      Vivek Shrestha
Created Date:    6/30/2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test:

Declare @HasAccess BIT = NULL
EXEC [dbo].[sp.EventMeta.CheckPermission]
@EventMetaId = 523
,@UserID = 373   --2
,@OwnerOrganizationId = 8
,@HasPermission  = @HasAccess OUTPUT
Select @HasAccess AS HasPermission


*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 31-Aug-2015
Desc: Add the Read Permission Parameter and checked for it

*/

ALTER PROCEDURE [dbo].[sp.EventMeta.CheckPermission]
(
	@EventMetaId INT
	,@UserId INT
	,@OwnerOrganizationId INT = NULL
	,@HasPermission BIT = 0 OUTPUT
	,@HasReadPermission BIT = 0	OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	-- Check if user is event owner
	IF Exists (Select 1 from EventMeta WITH (NOLOCK) Where EventMetaId = @EventMetaId AND DeletedDate IS NULL AND OwnerUserID = @UserId)
	BEGIN
		Set @HasPermission = 1
		Set @HasReadPermission = 1
		RETURN;
	END;
	
	-- Check if user is organization level coach
	IF EXISTS (SELECT 1 FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
				WHERE OrganizationId = @OwnerOrganizationId
				AND UserId = @UserId
				AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
									WHERE CategoryType = 'ORGANIZATION'
									AND ShortName IN ('OA','RC')
									AND DeletedDate IS NULL)
				AND DeletedDate IS NULL)
	BEGIN
		Set @HasPermission = 1
		Set @HasReadPermission = 1
		RETURN;
	END

	--Check if user is event coach
	IF EXISTS (SELECT 1	FROM [dbo].[EventCoach] EC WITH (NOLOCK) 
				JOIN 
					OrganizationCoach OC ON OC.CoachId = EC.CoachId
				WHERE EC.EventMetaId = @EventMetaId
				AND OC.OrganizationId = @OwnerOrganizationId
				AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
				
			
				)
	BEGIN
		Set @HasPermission = 1
		Set @HasReadPermission = 1
		RETURN;
	END;
	
	-- CHECK IF USER IS INVITED FOR EVENT ( COACH INVITED)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON EI.InviteeCode  = OC.CoachId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND OC.UserId = @UserId
					AND EI.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
				
			)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF USER IS INVITED FOR EVENT ( PLAYER INVITED)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON EI.InviteeCode  = OP.PlayerId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND OP.UserId = @UserId
					AND  ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
					ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
					AND EI.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF USER IS INVITED FOR EVENT ( Team INVITED checking for Player)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
					ON EI.InviteeCode  = OSTR.SeasonTeamId
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH(NOLOCK)
					ON OSTR.PlayerId = OP.PlayerId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND OP.UserId = @UserId
					AND EI.DeletedDate IS NULL
					AND OSTR.DeletedDate IS NULL
					AND  ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
					ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
					AND OP.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF USER IS INVITED FOR EVENT ( Team INVITED checking for Coach)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
					ON EI.InviteeCode  = STC.SeasonTeamId
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH(NOLOCK)
					ON STC.CoachId = OC.CoachId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND OC.UserId = @UserId
					AND EI.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
				
			)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF USER IS INVITED FOR TEAM EVENT (checking for Coach)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					[dbo].[SeasonTeamCoach] STC WITH (NOLOCK)
					ON E.SeasonTeamId  = STC.SeasonTeamId
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH(NOLOCK)
					ON STC.CoachId = OC.CoachId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND OC.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
				
			)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF USER IS INVITED FOR TEAM EVENT (checking for Player)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgSeasonTeamRoster] OSTR WITH (NOLOCK)
					ON E.SeasonTeamId  = OSTR.SeasonTeamId
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH(NOLOCK)
					ON OSTR.PlayerId = OP.PlayerId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND OP.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND OSTR.DeletedDate IS NULL
					AND  ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
					ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
					AND OP.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;

	-- CHECK IF EVENT IS ORGANIZATION EVENT OF PLAYER'S ORGANIZATION (checking for Player)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH(NOLOCK)
					ON E.OwnerOrganizationId = OP.OrganizationId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND E.IsOrganizationEvent = 1
					AND OP.UserId = @UserId
					AND  ISNULL(OP.ContractStatusId,0) NOT In (Select StatusId from
					ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
					AND E.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;

	-- CHECK IF EVENT IS ORGANIZATION EVENT OF COACH'S ORGANIZATION (checking for Coach)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH(NOLOCK)
					ON E.OwnerOrganizationId = OC.OrganizationId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND E.IsOrganizationEvent = 1
					AND OC.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND  ISNULL(OC.ContractStatusId,0) NOT In (Select StatusId from
				ContractStatus where UseFor ='Contract' AND StatusName in('Expired','Rejected','Released'))
				
			)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF USER IS JOINED FOR EVENT FROM EXTERNAL
	IF EXISTS (SELECT 1 FROM
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventInvitees] EI WITH (NOLOCK)
					ON E.EventMetaId = EI.EventMetaId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND EI.InviteeType = 'U'
					AND EI.InviteeCode = @UserId
					AND E.DeletedDate IS NULL
					AND EI.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;

	-- CHECK IF USER IS SUBSCRIBED FOR EVENT
	IF EXISTS (SELECT 1 FROM
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventSubscribe] ES WITH (NOLOCK)
					ON E.EventMetaId = ES.EventMetaId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND ES.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND ES.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
		
	IF @HasPermission <> 1 
		Set @HasPermission = 0
		
	IF @HasReadPermission <> 1 
		Set @HasReadPermission = 0 
END
