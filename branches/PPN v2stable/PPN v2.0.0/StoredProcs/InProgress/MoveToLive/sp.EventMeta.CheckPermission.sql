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
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OwnerOrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@UserId,@OwnerOrganizationId,'NAME')) = 'Org_Admin'
	BEGIN
		Set @HasPermission = 1
		Set @HasReadPermission = 1
		RETURN;
	END

	--Check if user is event coach
	IF EXISTS (SELECT 1	FROM [dbo].[EventCoach] EC WITH (NOLOCK) 
				JOIN 
					OrganizationCoach OC ON OC.CoachId = EC.CoachId
				LEFT  JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE EC.EventMetaId = @EventMetaId
				AND OC.OrganizationId = @OwnerOrganizationId
				AND OC.UserId = @UserId
				AND VTU.OrgUserStatusId IS NULL
				
			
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
				LEFT  JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND EI.InviteeType = 'C'
					AND OC.UserId = @UserId
					AND EI.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND VTU.OrgUserStatusId IS NULL
				
			)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF USER HAS PAID FOR THE EVENT
	IF EXISTS (SELECT 1 FROM 
					dbo.EventPayment EP
				LEFT JOIN
					dbo.EventpaymentDtl EPD
					ON EP.EventPaymentId = EPD.EventpaymentId
				WHERE
					EP.PaidBy = @UserId
					AND (EP.EventMetaId = @EventMetaId OR EPD.EventMetaId = @EventMetaId))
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
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND OP.UserId = @UserId
					AND EI.InviteeType = 'P'
					AND VTU.OrgUserStatusId IS NULL
					AND EI.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF EVENT IS Invited for group (for Player)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgGroup] OG WITH (NOLOCK)
					 ON EI.InviteeCode  = OG.OrgGroupId
				INNER JOIN
					[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
					ON OG.OrgGroupId  = OGM.OrgGroupId
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON OG.OrganizationId = OP.OrganizationId
					AND OGM.UserId = OP.UserId
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND EI.InviteeType = 'G'
					AND OP.UserId = @UserId
					AND VTU.OrgUserStatusId IS NULL
					AND EI.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;
	
	-- CHECK IF EVENT IS Invited for group (for Coach)
	IF EXISTS (SELECT 1 FROM 
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgGroup] OG WITH (NOLOCK)
					ON EI.InviteeCode  = OG.OrgGroupId
				INNER JOIN
					[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
					ON OG.OrgGroupId  = OGM.OrgGroupId
				INNER JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON OG.OrganizationId = OC.OrganizationId
					AND OGM.UserId = OC.UserId
				LEFT JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND EI.InviteeType = 'G'
					AND OC.UserId = @UserId
					AND VTU.OrgUserStatusId IS NULL
					AND EI.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL)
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
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND OP.UserId = @UserId
					AND EI.DeletedDate IS NULL
					AND OSTR.DeletedDate IS NULL
					AND VTU.OrgUserStatusId IS NULL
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
				LEFT  JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE 
					EI.EventMetaId = @EventMetaId
					AND OC.UserId = @UserId
					AND EI.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND VTU.OrgUserStatusId IS NULL
				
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
				LEFT  JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND OC.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND STC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND VTU.OrgUserStatusId IS NULL
				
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
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND OP.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND OSTR.DeletedDate IS NULL
					AND VTU.OrgUserStatusId IS NULL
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
				LEFT JOIN
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND E.IsOrganizationEvent = 1
					AND OP.UserId = @UserId
					AND VTU.OrgUserStatusId IS NULL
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
				LEFT  JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND E.IsOrganizationEvent = 1
					AND OC.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND VTU.OrgUserStatusId IS NULL
				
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

	-- CHECK IF USER IS TRYOUT FOR EVENT
	IF EXISTS (SELECT 1 FROM
					[dbo].[EventMeta] E WITH (NOLOCK)
				INNER JOIN
					[dbo].[Tryouts] T WITH (NOLOCK)
					ON E.EventMetaId = T.EventMetaId
				WHERE 
					E.EventMetaId = @EventMetaId
					AND T.UserId = @UserId
					AND E.DeletedDate IS NULL
					AND T.DeletedDate IS NULL)
	BEGIN
		SET @HasReadPermission = 1;
		RETURN;
	END;

	-- IF EVENT IS TRYOUT OR IS PUBLIC EVENT, ANY USER CAN VIEW THE EVENT DETAIL
	IF EXISTS (SELECT 1 FROM EventMeta WHERE EventMetaId = @EventMetaId AND (IsPublicEvent = 1 OR ProgramTypeCode = 'TRYOUT'))
	BEGIN
		Set @HasReadPermission = 1
	END
		
	IF @HasPermission <> 1 
		Set @HasPermission = 0
		
	IF @HasReadPermission <> 1 
		Set @HasReadPermission = 0 
END
