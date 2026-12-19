
-- Have to work to list waiting only, interested only and signuped only
/* This procedure is used to List all individual invitees of the Event with Attendance Flag
Created by:     Anjana Tripathee
Created Date:    08/25/2015

TEST:
DECLARE @AllowEdit BIT
Exec [dbo].[sp.EventMeta.InviteesList_v2]
@EventMetaId = 13370
,@RequestingUserId = 3
,@IncludeAllInvitees = 1
,@AcceptType = ''
,@RootURL	 = ''
,@AllowEdit = @AllowEdit OUTPUT

SELECT @AllowEdit
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 26-Aug-2015
Desc: AllowEdit output parameter added
*/
--SELECT * FROM  EventInvitees WHERE EventMetaID = 776


ALTER Procedure [dbo].[sp.EventMeta.InviteesList_v2]
(
	@EventMetaId INT
	,@RequestingUserId INT
	,@AcceptType VARCHAR(10) = 'S'     --'S SIGNUP,W Waiting,I Interested'
	,@IncludeAllInvitees BIT = 0
	,@RootURL	VARCHAR(200) = ''
	,@AllowEdit BIT OUTPUT
)
AS
BEGIN
	--SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	Declare @organizationId INT, @userId INT, @EndDate DATE, @RecurrenceRule VARCHAR(300);
	DECLARE @CurrentDate DATE = CAST(GETUTCDATE() AS DATE);
	DECLARE @HasAccess BIT = NULL
	DECLARE @IsTeamEvent BIT, @IsOrganizationEvent BIT;
	DECLARE @CurDate DATETIME = GETUTCDATE()
	DECLARE @SingleFeeForGroupEvent BIT,@ParentEventId  BIGINT, @IsIndividualSeries BIT = 0;

	-- SELECTING TeamEvent OR NOT
	SELECT @IsTeamEvent = IsTeamEvent , @IsOrganizationEvent = IsOrganizationEvent
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND DeletedDate IS NULL;
	
	SELECT @OrganizationId= OwnerOrganizationId, @EndDate = CAST(EndDate AS DATE), @RecurrenceRule = RecurrenceRule
	FROM 
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId;
	
	IF ISNULL(@AcceptType,'') = ''
		SET @AcceptType = 'S,W,I';
	
	-- FOR PAST EVENT DO NOT ALLOW TO EDIT (TAKE ATTENDACE OF INVITEES)
	/*IF @CurrentDate > @EndDate AND ISNULL(@RecurrenceRule,'') = ''
	BEGIN
		SET @AllowEdit = 0;
	END;
	ELSE
	BEGIN
		SET @AllowEdit = 1;
	END;*/
	
	SET @AllowEdit = 1
			
	
	-- CHECKING FOR USER PERMISSION
	EXEC [dbo].[sp.EventMeta.CheckPermission]
		@EventMetaId = @eventMetaId
		,@UserID = @RequestingUserId
		,@OwnerOrganizationId = @organizationId
		,@HasPermission  = @HasAccess OUTPUT
		
	CREATE TABLE #Tmp_InviteesList
	(
		UserId INT
		, EventInviteesId INT
		, FullName 	VARCHAR(200)
		, UserProfileImage VARCHAR(3000)
		, AttendanceFlag BIT
		, AcceptType VARCHAR(3)
		,PaidDate	DATETIME
		,PaidAmount	MONEY
		,AcceptTypeOrder INT
		,EventPaymentStatusLookUp VARCHAR(50)
		,EventPaymentStatusName VARCHAR(50)
	);
	
	
	---*****************
	SELECT  @SingleFeeForGroupEvent = ISNULL(SingleFeeForGroupEvent,0)
		,@ParentEventId = ParentEventId
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
		
	IF @ParentEventId IS NULL	
		SET @ParentEventId = @EventMetaId;
		
	IF EXISTS (SELECT 1 FROM EventMeta WHERE ParentEventId= @ParentEventId)
		SET @IsIndividualSeries = 1
		
	-- ONLY AUTHORIZED USER CAN GET THE LIST OF INVITEES
	IF (@HasAccess = 1)
	BEGIN
		IF (@IncludeAllInvitees = 1)
		BEGIN
			--SELECT UserId,EventInviteesId ,FullName, UserProfileImage, AttendanceFlag FROM (
			-- SELECTING PLAYER TYPE INVITEES ONLY
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' 
					THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				CAST(ISNULL(IA.AttendanceFlag,0) AS BIT) AS AttendanceFlag	
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				/*,ISNULL(EP.PaidDate,EP1.PaidDate) AS PaidDate
				,ISNULL(CAST(ISNULL(EP.CheckOutPrice,EP1.CheckOutPrice) AS NUMERIC(16,2)),0.00) AS PaidAmount*/
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON EI.InviteeCode = OP.PlayerId
				INNER JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				INNER JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId		
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON EI.EventMetaId = EP.EventMetaId
					AND UI.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON EI.EventMetaId = EP1.EventMetaId
					AND UI.UserId = EP1.PaidBy*/
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND  EI.InviteeType = 'P' 
					AND VTU.OrgUserStatusId IS NULL
					AND EI.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
					
				--UNION 
				-- SELECTING PLAYER FROM TEAM INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
				, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
				SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrgSeasonTeamRoster] OT WITH (NOLOCK)
					ON EI.InviteeCode = OT.SeasonTeamId					
				JOIN 
					[dbo].[OrgPlayer] OP WITH(NOLOCK)
					ON OT.PlayerId = OP.PlayerId
				JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
					
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON EI.EventMetaId = EP.EventMetaId
					AND UI.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON EI.EventMetaId = EP1.EventMetaId
					AND UI.UserId = EP1.PaidBy*/
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType = 'T'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					AND OT.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
					
				-- SELECTING PLAYER FROM Group INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
				, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
				SELECT 
				UI.UserId AS UserId,
				MIN(EI.EventInviteesId) AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgGroup] OG WITH (NOLOCK)
					ON EI.InviteeCode = OG.OrgGroupId
				INNER JOIN
					[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
					ON EI.InviteeCode = OGM.OrgGroupId				
				JOIN 
					[dbo].[OrgPlayer] OP WITH(NOLOCK)
					ON OP.UserId=OGM.UserId 
					AND OP.OrganizationId=OG.OrganizationId
				JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON EI.EventMetaId = EP.EventMetaId
					AND UI.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON EI.EventMetaId = EP1.EventMetaId
					AND UI.UserId = EP1.PaidBy*/
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType = 'G'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					--AND OT.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
				GROUP BY UI.UserId,UI.FullName,UP.[UserProfileImage],IA.AttendanceFlag,IA.IsSignUped
				,IA.AcceptEvent,IA.IsInWaitingList,IA.IsInterested
				,EP2.PaidDate,EP1.PaidDate,EP3.PaidDate,EP2.CheckOutPrice,EP1.CheckOutPrice,EP3.CheckOutPrice
				,EP1.LookupName,EP2.LookupName,EP3.LookupName
				,EP1.PaymentStatusName,EP2.PaymentStatusName,EP3.PaymentStatusName 
				--UNION 
				-- SELECTIN COACH TYPE INVITEES ONLY
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
				, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
				SELECT
					UI.UserId AS UserId,
					EI.EventInviteesId AS EventInviteesId,
					UI.FullName AS FullName,
					(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
					ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
					,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
					, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
						WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
					,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrganizationCoach] OC WITH (NOLOCK)
					ON EI.InviteeCode = OC.CoachId
				JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON OC.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId		
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
				
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON EI.EventMetaId = EP.EventMetaId
					AND UI.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON EI.EventMetaId = EP1.EventMetaId
					AND UI.UserId = EP1.PaidBy*/
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType ='C'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					AND OC.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
					 
				--UNION 
				-- SELECTING COACH FROM TEAM INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
				, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
				SELECT
					UI.UserId AS UserId,
					EI.EventInviteesId AS EventInviteesId,
					UI.FullName AS FullName,
					(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
					ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
					, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
					,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
					, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
						WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
					,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[SeasonTeamCoach] SC WITH (NOLOCK)
					ON EI.InviteeCode = SC.SeasonTeamId
				JOIN 
					[dbo].[OrganizationCoach] OC WITH(NOLOCK)
					ON sc.CoachId =OC.CoachId
				JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON OC.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
				
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON EI.EventMetaId = EP.EventMetaId
					AND UI.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON EI.EventMetaId = EP1.EventMetaId
					AND UI.UserId = EP1.PaidBy*/
				WHERE
					EI.eventmetaid = @EventMetaId
					and  EI.InviteeType ='T'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					and EI.DeletedDate is NULL
					AND SC.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
				
				-- SELECTING Coach FROM Group INVITEES
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
				, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
				SELECT 
				UI.UserId AS UserId,
				MIN(EI.EventInviteesId) AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				INNER JOIN
					[dbo].[OrgGroup] OG WITH (NOLOCK)
					ON EI.InviteeCode = OG.OrgGroupId
				INNER JOIN
					[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
					ON EI.InviteeCode = OGM.OrgGroupId				
				JOIN 
					[dbo].[OrganizationCoach] OC WITH(NOLOCK)
					ON OC.UserId=OGM.UserId 
					AND OC.OrganizationId=OG.OrganizationId
				JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON OC.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				LEFT JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OC.OrganizationId = VTU.OrganizationId
					AND OC.UserId = VTU.UserId
				
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
				
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON EI.EventMetaId = EP.EventMetaId
					AND UI.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON EI.EventMetaId = EP1.EventMetaId
					AND UI.UserId = EP1.PaidBy*/
				WHERE 
					EI.eventmetaid = @EventMetaId
					AND EI.InviteeType = 'G'
					AND VTU.OrgUserStatusId IS NULL
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND EI.DeletedDate is NULL
					--AND OT.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
				GROUP BY UI.UserId,UI.FullName,UP.[UserProfileImage],IA.AttendanceFlag,IA.IsSignUped
				,IA.AcceptEvent,IA.IsInWaitingList,IA.IsInterested
				,EP2.PaidDate,EP1.PaidDate,EP3.PaidDate,EP2.CheckOutPrice,EP1.CheckOutPrice,EP3.CheckOutPrice
				,EP1.LookupName,EP2.LookupName,EP3.LookupName
				,EP1.PaymentStatusName,EP2.PaymentStatusName,EP3.PaymentStatusName 
				
				-- User joined from Public URL	 
				INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
				, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
				SELECT 
					UI.UserId AS UserId
					, Null As EventInviteesId
					,UI.FullName AS FullName
					,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
					,ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
					, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
					,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
					, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
						WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
					,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM 
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				INNER JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON IA.UserId= UI.UserId
				INNER JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId
				
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
				
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON IA.EventMetaId = EP.EventMetaId
					AND IA.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON IA.EventMetaId = EP1.EventMetaId
					AND IA.UserId = EP1.PaidBy*/
				WHERE
					IA.EventMetaId = @EventMetaId
					AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
					AND IA.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL;
				
				
				-- IF EVENT IS TEAM EVENT
				IF @IsTeamEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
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
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND EM .DeletedDate IS NULL
						AND STR.DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL ;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName	
						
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
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON UI.UserId = IA.UserId
						AND EM.EventMetaId = IA.EventMetaId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
						
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND STC.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
					
					
				END;
					
				-- IF EVENT IS ORGANIZATION EVENT
				IF @IsOrganizationEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON EM.OwnerOrganizationId  = OP.OrganizationId
					INNER JOIN
						[dbo].[VW_UserProfile] UI WITH (NOLOCK)
						ON OP.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
						AND EM .DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON EM.OwnerOrganizationId = OC.OrganizationId
					INNER JOIN
						[dbo].[VW_UserProfile] UI WITH (NOLOCK)
						ON OC.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					LEFT JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
				END;
				--	) A
				
			
			END
		ELSE
		BEGIN
			SELECT 
				items
			INTO #AcceptType
			FROM [dbo].[SplitBy](@AcceptType,',');
		
			--SELECT UserId,EventInviteesId ,FullName, UserProfileImage, AttendanceFlag FROM (
			-- SELECTING PLAYER TYPE INVITEES ONLY
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' 
					THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
				WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
				FROM
					[dbo].[EventInvitees] EI WITH (NOLOCK)
				JOIN
					[dbo].[OrgPlayer] OP WITH (NOLOCK)
					ON EI.InviteeCode = OP.PlayerId
				JOIN
					[dbo].[VW_UserProfile] UI WITH (NOLOCK)
					ON OP.UserId= UI.UserId
				JOIN
					[dbo].[UserProfile] UP WITH (NOLOCK)
					ON UI.UserId = UP.UserId		
				JOIN
					[dbo].[InviteesAttendance] IA WITH (NOLOCK)
					ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
					AND UI.UserId = IA.UserId
					AND IA.DeletedDate IS NULL
				LEFT JOIN 
					VWTerminatedUser VTU
					ON OP.OrganizationId = VTU.OrganizationId
					AND OP.UserId = VTU.UserId
				
				LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
				
				/*LEFT JOIN
					(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
					FROM
						[dbo].[EventPayment] EP WITH (NOLOCK)
					INNER JOIN
						[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EPD.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP
					ON EI.EventMetaId = EP.EventMetaId
					AND UI.UserId = EP.PaidBy
				LEFT JOIN
					(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
					FROM
						[dbo].[EventPayment] EP2  WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS.PaymentStatusId
					WHERE
						EP2.EventMetaId = @EventMetaId
						AND PS.LookupName = 'paid') EP1
					ON EI.EventMetaId = EP1.EventMetaId
					AND UI.UserId = EP1.PaidBy*/
				WHERE 
					EI.eventmetaid = @EventMetaId
					--AND (IA.IsSignuped = 1 OR AcceptEvent = 1)
					AND  EI.InviteeType = 'P' 	
					AND VTU.OrgUserStatusId IS NULL
					AND (CASE WHEN (IA.IsSignUped = 1 OR IA.AcceptEvent = 1) THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
					AND EI.DeletedDate IS NULL
					AND OP.DeletedDate IS NULL
					AND UP.DeletedDate IS NULL
			--UNION 
			-- SELECTING PLAYER FROM TEAM INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
				WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[OrgSeasonTeamRoster] OT WITH (NOLOCK)
				ON EI.InviteeCode = OT.SeasonTeamId
			JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
				ON OT.PlayerId =OP.PlayerId
			JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON OP.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			
			LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
			
			/*LEFT JOIN
				(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EPD.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP
				ON EI.EventMetaId = EP.EventMetaId
				AND UI.UserId = EP.PaidBy
			LEFT JOIN
				(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
				FROM
					[dbo].[EventPayment] EP2  WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP2.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP2.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP1
				ON EI.EventMetaId = EP1.EventMetaId
				AND UI.UserId = EP1.PaidBy*/
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			WHERE 
				EI.eventmetaid = @EventMetaId
				--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
				AND EI.InviteeType = 'T'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
				AND EI.DeletedDate is NULL
				AND OT.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				
			-- SELECTING PLAYER FROM Group INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT 
			UI.UserId AS UserId,
			MIN(EI.EventInviteesId) AS EventInviteesId,
			UI.FullName AS FullName,
			(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
			ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
			, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
				WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
			,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
			, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
				WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
			,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusNameC
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrgGroup] OG WITH (NOLOCK)
				ON EI.InviteeCode = OG.OrgGroupId
			INNER JOIN
				[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
				ON EI.InviteeCode = OGM.OrgGroupId				
			JOIN 
				[dbo].[OrgPlayer] OP WITH(NOLOCK)
				ON OP.UserId=OGM.UserId 
				AND OP.OrganizationId=OG.OrganizationId
			JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON OP.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OP.OrganizationId = VTU.OrganizationId
				AND OP.UserId = VTU.UserId
			
			LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
			
			/*LEFT JOIN
				(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EPD.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP
				ON EI.EventMetaId = EP.EventMetaId
				AND UI.UserId = EP.PaidBy
			LEFT JOIN
				(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
				FROM
					[dbo].[EventPayment] EP2  WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP2.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP2.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP1
				ON EI.EventMetaId = EP1.EventMetaId
				AND UI.UserId = EP1.PaidBy*/
			WHERE 
				EI.eventmetaid = @EventMetaId
				AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
				AND EI.InviteeType = 'G'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND EI.DeletedDate is NULL
				--AND OT.DeletedDate IS NULL
				AND OP.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
			GROUP BY UI.UserId,UI.FullName,UP.[UserProfileImage],IA.AttendanceFlag,IA.IsSignUped
				,IA.AcceptEvent,IA.IsInWaitingList,IA.IsInterested
				,EP2.PaidDate,EP1.PaidDate,EP3.PaidDate,EP2.CheckOutPrice,EP1.CheckOutPrice,EP3.CheckOutPrice
				,EP1.LookupName,EP2.LookupName,EP3.LookupName
				,EP1.PaymentStatusName,EP2.PaymentStatusName,EP3.PaymentStatusName 
				
			--UNION 
			-- SELECTIN COACH TYPE INVITEES ONLY
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
				WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[OrganizationCoach] OC WITH (NOLOCK)
				ON EI.InviteeCode = OC.CoachId
				AND OC.DeletedDate IS NULL
			JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON OC.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId		
			JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN	
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			
			LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
			
			/*LEFT JOIN
				(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EPD.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP
				ON EI.EventMetaId = EP.EventMetaId
				AND UI.UserId = EP.PaidBy
			LEFT JOIN
				(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
				FROM
					[dbo].[EventPayment] EP2  WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP2.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP2.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP1
				ON EI.EventMetaId = EP1.EventMetaId
				AND UI.UserId = EP1.PaidBy*/
			WHERE 
				EI.eventmetaid = @EventMetaId
				--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
				AND  EI.InviteeType ='C'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND EI.DeletedDate is NULL
				AND OC.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				 
			--UNION  
			-- SELECTING COACH FROM TEAM INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT
				UI.UserId AS UserId,
				EI.EventInviteesId AS EventInviteesId,
				UI.FullName AS FullName,
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
				ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
				WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			JOIN
				[dbo].[SeasonTeamCoach] SC WITH (NOLOCK)
				ON EI.InviteeCode = SC.SeasonTeamId
				AND SC.DeletedDate IS NULL
			JOIN 
				[dbo].[OrganizationCoach] OC WITH(NOLOCK)
				ON sc.CoachId =OC.CoachId
				AND OC.DeletedDate IS NULL
			JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON OC.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			
			LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
			
			/*LEFT JOIN
				(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EPD.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP
				ON EI.EventMetaId = EP.EventMetaId
				AND UI.UserId = EP.PaidBy
			LEFT JOIN
				(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
				FROM
					[dbo].[EventPayment] EP2  WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP2.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP2.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP1
				ON EI.EventMetaId = EP1.EventMetaId
				AND UI.UserId = EP1.PaidBy*/
			WHERE
				EI.eventmetaid = @EventMetaId
				--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
				AND  EI.InviteeType ='T'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
				AND EI.DeletedDate is NULL
				AND SC.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
				--) A
				
			-- SELECTING Coach FROM Group INVITEES
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT 
			UI.UserId AS UserId,
			MIN(EI.EventInviteesId) AS EventInviteesId,
			UI.FullName AS FullName,
			(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
			ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag	
			, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
				WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
			,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
			, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
				WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
			,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN
				[dbo].[OrgGroup] OG WITH (NOLOCK)
				ON EI.InviteeCode = OG.OrgGroupId
			INNER JOIN
				[dbo].[OrgGroupMember] OGM WITH (NOLOCK)
				ON EI.InviteeCode = OGM.OrgGroupId				
			JOIN 
				[dbo].[OrganizationCoach] OC WITH(NOLOCK)
				ON OC.UserId=OGM.UserId 
				AND OC.OrganizationId=OG.OrganizationId
			JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON OC.UserId= UI.UserId
			JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON (EI.EventInviteesId = IA.EventInviteesId OR EI.EventMetaId = IA.EventMetaId)
				AND UI.UserId = IA.UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN 
				VWTerminatedUser VTU
				ON OC.OrganizationId = VTU.OrganizationId
				AND OC.UserId = VTU.UserId
			
			LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
			
			/*LEFT JOIN
				(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EPD.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP
				ON EI.EventMetaId = EP.EventMetaId
				AND UI.UserId = EP.PaidBy
			LEFT JOIN
				(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
				FROM
					[dbo].[EventPayment] EP2  WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP2.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP2.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP1
				ON EI.EventMetaId = EP1.EventMetaId
				AND UI.UserId = EP1.PaidBy*/
			WHERE 
				EI.eventmetaid = @EventMetaId
				AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
				AND EI.InviteeType = 'G'
				AND VTU.OrgUserStatusId IS NULL
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND EI.DeletedDate is NULL
				--AND OT.DeletedDate IS NULL
				AND OC.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL
			GROUP BY UI.UserId,UI.FullName,UP.[UserProfileImage],IA.AttendanceFlag,IA.IsSignUped
				,IA.AcceptEvent,IA.IsInWaitingList,IA.IsInterested
				,EP2.PaidDate,EP1.PaidDate,EP3.PaidDate,EP2.CheckOutPrice,EP1.CheckOutPrice,EP3.CheckOutPrice
				,EP1.LookupName,EP2.LookupName,EP3.LookupName
				,EP1.PaymentStatusName,EP2.PaymentStatusName,EP3.PaymentStatusName 
				
			-- User joined from Public URL	 
			INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
			, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
			SELECT 
				UI.UserId AS UserId
				, Null As EventInviteesId
				,UI.FullName AS FullName
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
				,ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
				WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
				, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
					WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
			FROM 
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			INNER JOIN
				[dbo].[VW_UserProfile] UI WITH (NOLOCK)
				ON IA.UserId= UI.UserId
			INNER JOIN
				[dbo].[UserProfile] UP WITH (NOLOCK)
				ON UI.UserId = UP.UserId
			
			LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
			
			/*LEFT JOIN
				(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
					ON EP.EventPaymentId = EPD.EventPaymentId
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EPD.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP
				ON IA.EventMetaId = EP.EventMetaId
				AND IA.UserId = EP.PaidBy
			LEFT JOIN
				(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
				FROM
					[dbo].[EventPayment] EP2  WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP2.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP2.EventMetaId = @EventMetaId
					AND PS.LookupName = 'paid') EP1
				ON IA.EventMetaId = EP1.EventMetaId
				AND IA.UserId = EP1.PaidBy*/
			WHERE
				IA.EventMetaId = @EventMetaId
				--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
				AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
					WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
				AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
				AND IA.DeletedDate IS NULL
				AND UP.DeletedDate IS NULL;
			
			-- IF EVENT IS TEAM EVENT
				IF @IsTeamEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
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
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON  EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND EM .DeletedDate IS NULL
						AND STR.DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL ;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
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
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON UI.UserId = IA.UserId
						AND EM.EventMetaId = IA.EventMetaId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND STC.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
					
					
				END;
					
				-- IF EVENT IS ORGANIZATION EVENT
				IF @IsOrganizationEvent = 1
				BEGIN
					-- SELECTING TeamEventPlayer
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
					WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
					WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrgPlayer] OP WITH (NOLOCK)
						ON EM.OwnerOrganizationId  = OP.OrganizationId
					INNER JOIN
						[dbo].[VW_UserProfile] UI WITH (NOLOCK)
						ON OP.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON  EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN 
						VWTerminatedUser VTU
						ON OP.OrganizationId = VTU.OrganizationId
						AND OP.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
						AND VTU.OrgUserStatusId IS NULL
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList) 
						AND EM .DeletedDate IS NULL
						AND OP.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
						
					-- Season Team Coach
					INSERT INTO #Tmp_InviteesList (UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
					, AcceptType,PaidDate, PaidAmount,AcceptTypeOrder,EventPaymentStatusLookUp,EventPaymentStatusName)
					SELECT
						UI.UserId AS UserId,
						NULL AS EventInviteesId,
						UI.FullName AS FullName,
						(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage,
						ISNULL(IA.AttendanceFlag,0) AS AttendanceFlag
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I' ELSE '' END) AS AcceptType
						
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaidDate
							WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaidDate
							WHEN @IsIndividualSeries = 0 THEN EP3.PaidDate END) AS PaidDate
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.CheckOutPrice
							WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.CheckOutPrice
							WHEN @IsIndividualSeries = 0 THEN EP3.CheckOutPrice END) AS PaidAmount
						, (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 1 WHEN IA.IsInWaitingList = 1 THEN 2
							WHEN IA.IsInterested = 1 THEN 3 ELSE 4 END) AS AcceptTypeOrder
						,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.LookupName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.LookupName
					WHEN @IsIndividualSeries = 0 THEN EP3.LookupName END) AS EventPaymentStatusLookUp
				,(CASE WHEN @SingleFeeForGroupEvent = 1 THEN EP1.PaymentStatusName
					WHEN @IsIndividualSeries = 1 AND @SingleFeeForGroupEvent = 0 THEN EP2.PaymentStatusName
					WHEN @IsIndividualSeries = 0 THEN EP3.PaymentStatusName END) AS EventPaymentStatusName
					FROM
						[dbo].[EventMeta] EM WITH (NOLOCK)
					INNER JOIN 
						[dbo].[OrganizationCoach] OC WITH (NOLOCK)
						ON EM.OwnerOrganizationId = OC.OrganizationId
					INNER JOIN
						[dbo].[VW_UserProfile] UI WITH (NOLOCK)
						ON OC.UserId = UI.UserId
					INNER JOIN
						[dbo].[UserProfile] UP WITH (NOLOCK)
						ON UI.UserId = UP.UserId
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EM.EventMetaId = IA.EventMetaId
						AND UI.UserId = IA.UserId
						AND IA.DeletedDate IS NULL
					LEFT JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					
					LEFT JOIN  -- case for single event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @EventMetaId
						) EP3
					ON EP3.PaidBy = UI.UserId	
				LEFT JOIN  -- case for single payment for group event
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EP.EventMetaId = @ParentEventId
						) EP1
					ON EP1.PaidBy = UI.UserId
				LEFT JOIN -- case for individual series with no singlePayment for groupEvent
					(SELECT EP.PaidBy, PS.LookUpName,PS.PaymentStatusName, EP.CheckOutPrice, EP.PaidDate
					FROM
						EventPayment EP
					INNER JOIN	EventPaymentDtl EPD
						ON EPD.EventPaymentId = EP.EventPaymentId
					INNER JOIN	
						PaymentStatus PS 
						ON EP.PaymentStatusId = PS.PaymentStatusId
					WHERE 
						EPD.EventMetaId = @EventMetaId
						) EP2
					ON EP2.PaidBy = UI.UserId
					
					/*LEFT JOIN
						(SELECT EPD.EventMetaId, EP.CheckOutPrice, EP.PaidDate, EP.PaidBy
						FROM
							[dbo].[EventPayment] EP WITH (NOLOCK)
						INNER JOIN
							[dbo].[EventPaymentDtl] EPD WITH (NOLOCK)
							ON EP.EventPaymentId = EPD.EventPaymentId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EPD.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP
						ON EM.EventMetaId = EP.EventMetaId
						AND UI.UserId = EP.PaidBy
					LEFT JOIN
						(SELECT EP2.EventMetaId, EP2.CheckOutPrice, EP2.PaidDate, EP2.PaidBy
						FROM
							[dbo].[EventPayment] EP2  WITH (NOLOCK)
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON EP2.PaymentStatusId = PS.PaymentStatusId
						WHERE
							EP2.EventMetaId = @EventMetaId
							AND PS.LookupName = 'paid') EP1
						ON EM.EventMetaId = EP1.EventMetaId
						AND UI.UserId = EP1.PaidBy*/
					WHERE 
						EM.EventMetaId = @EventMetaId
						--AND (IA.IsSignuped = 1 OR IA.AcceptEvent = 1)
						AND (CASE WHEN IA.IsSignUped = 1 OR IA.AcceptEvent = 1 THEN 'S' WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I'  END) IN (SELECT items FROM #AcceptType)
						AND UI.UserId NOT IN (SELECT UserId FROM #Tmp_InviteesList)
						AND VTU.OrgUserStatusId IS NULL
						AND EM.DeletedDate IS NULL
						AND OC.DeletedDate IS NULL
						AND UP.DeletedDate IS NULL;
				END;
		END
		END	
		
	;WITH CTE AS 
	(	
	SELECT 
		ROW_NUMBER() OVER (PARTITION BY T.UserId ORDER BY T.AcceptTypeOrder) AS RowNumber
		, T.UserId, T.EventInviteesId, T.FullName, T.UserProfileImage, T.AttendanceFlag
		, T.AcceptType,T.PaidDate, ISNULL(T.PaidAmount,0.00) AS PaidAmount, EC.ShortName AS UserType
		, EC.EditionCategoryName AS UserTypeName, T.AcceptTypeOrder
		,UP.HighSchoolGraduation AS GraduationYear ,(YEAR(@CurDate) - Year(UP.BirthDate)) AS Age
		,T.EventPaymentStatusLookUp,T.EventPaymentStatusName
	FROM #Tmp_InviteesList T
	INNER JOIN
		UserInfo UI WITH (NOLOCK)
		ON UI.UserId = T.UserId
	INNER JOIN
		VW_UserProfile UP
		ON UI.UserId = UP.UserId
	INNER JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON EC.EditionCategoryId = UI.EditionCategoryId )
	SELECT UserId, EventInviteesId, FullName, UserProfileImage, AttendanceFlag
	, AcceptType,PaidDate, PaidAmount,UserType, UserTypeName, GraduationYear, Age
	,EventPaymentStatusLookUp,EventPaymentStatusName
	FROM
		CTE
	WHERE
		RowNumber = 1
	ORDER BY AcceptTypeOrder, FullName;
	
	DROP TABLE #Tmp_InviteesList;
END

