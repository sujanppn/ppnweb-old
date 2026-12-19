
/*THIS PROCEDURE IS USED TO GET TRYOUT PLAYER DETAIL FOR SENDING MAIL NOTIFICATION
@Created By: Vivek Shrestha
Created Date: 22-JUL-2015
Test: 

	EXEC [dbo].[sp.TryoutPlayer.GetDataForNotification]
	@TryoutId	= 51047
	,@RequestingUserId = 335
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.TryoutPlayer.GetDataForNotification]
(
	@TryoutId INT
	,@RequestingUserId INT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sportsId INT = NULL
	DECLARE @eventMetaId INT
	DECLARE @organizationId INT, @userId INT, @tryoutNumber INT
	DECLARE @programTypeCode VARCHAR(50) = ''
	Select @eventMetaId = T.EventMetaId, @userId = T.UserId, @tryoutNumber = T.TryoutNumber, @programTypeCode = ISNULL(EM.ProgramTypeCode,'')
		FROM Tryouts T 
			JOIN 
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId 
		where T.TryoutId = @TryoutId AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL

	IF @EventMetaId IS NULL
	BEGIN
		RETURN;
	END;

	-- IF SPORTS ID IS NOT SENT, TAKE SPORTS ID FROM EVENT TYPE OF THE TRYOUT
	Select @OrganizationId = EM.OwnerOrganizationId , @SportsId = OI.DefaultSportsId
	FROM
		[dbo].[EventMeta] EM WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = EM.OwnerOrganizationId		
	WHERE 
		EM.EventMetaId = @eventMetaId
		AND EM.DeletedDate IS NULL
		AND OI.DeletedDate IS NULL

	Declare @HasAccess BIT = 1

	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @eventMetaId
	,@UserID = @RequestingUserId
	,@OwnerOrganizationId = @organizationId
	,@HasPermission  = @HasAccess OUTPUT

	print @HasAccess
	IF(@HasAccess != 1 OR @HasAccess IS NULL) -- GIVE ACCESS TO REQUESTING PLAYER'S OWN EVALUATION
	BEGIN
		IF (@programTypeCode NOT IN ('','TRYOUT'))
			BEGIN
			IF ((Select UserId from Tryouts Where TryoutId = @TryoutId) = @RequestingUserId)
			BEGIN
				Set @HasAccess = 1
			END
		END
	END

	IF (@HasAccess = 1)
	BEGIN
		SELECT 
			UI.FirstName + ' '+ UI.LastName As FullName
			,T.TryoutId AS TryoutId
			,UI.UserId AS UserId
			,T.TryoutNumber AS TryOutNumber
			,[dbo].[Fn.UserAge] (UI.UserId,@sportsId) AS Age
			,ISNULL(UP.PhoneNumber,'') AS PhoneNumber
			,UI.UserEmail AS Email
			,TC.OfferedPositionId AS OfferedPositionId
			,P.PositionName AS OfferedPositionName
			,ISNULL(IA.AttendanceFlag, 0) AS HasAttended
			,ISNULL(TC.Paid,0) AS Paid
			,TC.Amount AS Amount
			,TC.ContractStatusId AS ContractStatusId
			,ISNULL(CS.StatusName,'') AS ContractStatusName
			,TC.ContractChangedDate AS ContractChangedDate
			,EM.EventMetaId AS EventMetaId
			,EM.EventTitle AS EventTitle
			,EM.StartDate AS StartDate
			,EM.EndDate AS EndDate
			,EM.OwnerUserId AS EventOwnerId
			,ISNULL(OI.OrganizationName,'') AS OrganizationName
		FROM 
			[dbo].[TryOuts] T WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON T.EventMetaId = EM.EventMetaId
		INNER JOIN
			[dbo].[UserInfo] UI WITH (NOLOCK)
			ON T.UserId = UI.UserId
		LEFT JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OI.OrganizationId
		LEFT JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON T.UserId = UP.UserId AND UP.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[TryoutContract] TC WITH (NOLOCK)
			ON T.TryoutId = TC.TryoutId
		LEFT JOIN
			[dbo].[ContractStatus] CS WITH (NOLOCK)
			ON TC.ContractStatusId = CS.StatusId
		LEFT JOIN
			[dbo].[Position] P WITH (NOLOCK)
			ON P.PositionId = TC.OfferedPositionId
		LEFT JOIN
			InviteesAttendance IA 
			ON T.UserId = IA.UserID AND T.EventMetaId = IA.EventMetaId AND IA.DeletedDate IS NULL
		WHERE 
			T.EventMetaId = @EventMetaId
			AND T.TryoutId = @TryoutId
			AND T.DeletedDate IS NULL;
	END
END;

