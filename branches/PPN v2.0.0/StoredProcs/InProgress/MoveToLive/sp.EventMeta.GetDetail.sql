
/*
Created by:      Vivek Shrestha
Created Date:    6/30/2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test:
EXEC [dbo].[sp.EventMeta.GetDetail]
@EventMetaId = 817804
,@UserID = 0
,@RequestingUserId = 1517
,@OwnerOrganizationId = 2
,@TimeZoneIdentifier  = '345'


Select * from EventMeta Where EventMetaId = 3293
EXEC [dbo].[sp.EventMeta.GetDetailForDevice]
@EventMetaId = 817804
,@UserID = 0
,@OwnerOrganizationId = 2
,@TimeZoneIdentifier  = '-300'

*/

/*
Updated By:Deepshikha Khadgi
Change Log Date: 24th May, 2016
Desc: added to get Locations

Updated By: Manoj Kumar Shrestha
Change Log Date: 21-Dec-2018
Desc: OpponentTeamId added

Updated By: Manoj Kumar Shrestha
Change Log Date: 06-Mar-2019
Desc: Hitter Handicap can execute case added
*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetDetail]
(
	@EventMetaId INT = NULL
	,@EventGuid VARCHAR(60) = NULL
	,@UserID INT
	,@RequestingUserId INT = NULL
	,@OwnerOrganizationId INT = NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@OverrideByEventTimeZone BIT = 0
	,@RootURL VARCHAR(100) = 'https://api.ppnsports.com'
	,@MsgType		VARCHAR(20) = NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	Declare @HasAccess BIT = NULL, @HasReadAccess BIT = NULL, @EventCoach BIT, @SportsId INT, @SportsName VARCHAR(100);
	DECLARE @AcceptEvent BIT, @IsSignuped BIT, @SignupCnt INT, @IsInWaitingList BIT, @IsInterested BIT,@IsSystemRequest BIT; 
	DECLARE @IsValid BIT, @ParentEventId  BIGINT,@IsSurveySkipped BIT;
	DECLARE @DiscountAmount NUMERIC(14,4), @CouponCode VARCHAR(20) = NULL;
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
	IF ISNULL(@RequestingUserId,0) = 0
		SET @RequestingUserId  = @UserId;
	
	IF (ISNULL(@EventMetaId, 0) = 0)
	BEGIN
		SELECT @EventMetaId= EventMetaId FROM EventMeta WHERE EventMetaGuid = @EventGuid AND DeletedDate IS NULL
	END
	
	IF NOT EXISTS (SELECT 1 FROM EventMeta WHERE @EventMetaId= EventMetaId AND DeletedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'This event no longer exists';
		RETURN;
	END;
	
	/*--get the discount coupon code
	SELECT @CouponCode = D.CouponCode 
	FROM
		DiscountAppliedToEvents DE
	INNER JOIN
		Discount D
		ON D.DiscountId = DE.DiscountId
	WHERE
		EventMetaId = @EventMetaId;*/
		
	
		
	--getting discount Amount
	--SET  @DiscountAmount =  [dbo].[Fn.EventDiscountAmt.Get] (@EventMetaId,@CouponCode);

	IF (ISNULL(@OwnerOrganizationId,0) = 0)
	BEGIN
		SELECT @OwnerOrganizationId = OwnerOrganizationId FROM EventMeta WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL
	END
	IF (ISNULL(@TimeZoneIdentifier,'') = '')
	BEGIN
		SELECT @TimeZoneIdentifier = EventTimeZone FROM EventMeta WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL
	END
	
		
	SELECT @SportsId = OI.DefaultSportsId , @SportsName = ST.SportsName
	FROM 
		[dbo].[OrganizationInfo] OI WITH (NOLOCK) 
	LEFT JOIN
		[dbo].[SportsType] ST WITH (NOLOCK)
		ON OI.DefaultSportsId = ST.SportsId
	WHERE 
		OI.OrganizationId = @OwnerOrganizationId;

	-- checking for Event Edit permission
	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @RequestingUserId
	,@OwnerOrganizationId = @OwnerOrganizationId
	,@HasPermission  = @HasAccess OUTPUT
	,@HasReadPermission = @HasReadAccess OUTPUT
	
	-- checking for program execute permission
	declare @CanExecute BIT
	
	IF EXISTS (SELECT 1 FROM EventMeta E
				INNER JOIN
					EventType ET
					ON ET.EventTypeId = E.EventTypeId
				WHERE
					E.EventMetaId = @EventMetaId
					AND  ET.LookupName = 'program')
	BEGIN
		EXEC [dbo].[sp.ProgramCanExecute.get]
		@EventMetaId = @EventMetaId
		,@RequestingUserId = @RequestingUserId
		,@CanExecute = @CanExecute OUTPUT
	END;
	ELSE IF EXISTS (SELECT 1 FROM EventMeta E
				INNER JOIN
					EventType ET
					ON ET.EventTypeId = E.EventTypeId
				WHERE
					E.EventMetaId = @EventMetaId
					AND  ET.LookupName = 'hitterhandicap')
	BEGIN
		EXEC [dbo].[sp.HHCanExecute.get]
		@EventMetaId = @EventMetaId
		,@RequestingUserId = @RequestingUserId
		,@CanExecute = @CanExecute OUTPUT
	END;
	
	
	--=== CHECK IF COACH IS EVENT COACH OR NOT
	SET @EventCoach = ISNULL((select 1 FROM [dbo].[EventCoach] EC WITH (NOLOCK)
						INNER JOIN
							[dbo].[OrganizationCoach] OC WITH (NOLOCK)
							ON EC.CoachId = OC.CoachId
						WHERE
							EC.EventMetaId = @EventMetaId
							AND OC.OrganizationId = @OwnerOrganizationId
							AND OC.UserId = @RequestingUserId
							AND OC.DeletedDate IS NULL
							AND EC.DeletedDate IS NULL),0);

	print ISNULL(@HasAccess, 0)
	print ISNULL(@HasReadAccess,0)
	
	IF @HasAccess = 0 AND @HasReadAccess = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'You do not have sufficient permission';
		RETURN;
	END;

	--Select @HasAccess AS HasPermission
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	IF (@HasAccess = 1 Or @HasReadAccess = 1)
	BEGIN
		
		IF EXISTS (SELECT 1 FROM [InviteesAttendance] WITH (NOLOCK)
					WHERE EventMetaId = @EventMetaId
					AND UserId = @UserId
					AND DeletedDate IS NULL)
		BEGIN

			SELECT @AcceptEvent = AcceptEvent, @IsSignuped = IsSignuped, @IsInWaitingList = IsInWaitingList
				,@IsInterested = IsInterested, @IsSurveySkipped = IsSurveySkipped
			FROM 
				[InviteesAttendance] WITH (NOLOCK)
			WHERE EventMetaId = @EventMetaId
				AND UserId = @UserId
				AND DeletedDate IS NULL;
		END;
		ELSE
		BEGIN

			SELECT  @AcceptEvent =IA.AcceptEvent, @IsSignuped = IA.IsSignUped 
			FROM
				[dbo].[EventInvitees] EI WITH (NOLOCK)
			INNER JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON EI.EventInviteesId = IA.EventInviteesId
			WHERE EI.EventMetaId = @EventMetaId
				AND IA.UserId =@UserId
				AND IA.DeletedDate IS NULL
				AND EI.DeletedDate IS NULL;
		END;

		SELECT @SignupCnt = COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
			INNER JOIN
				UserInfo UI
				ON UI.UserId = IA.UserId
			 LEFT JOIN
				VWTerminatedUser VTU
				ON IA.UserId = VTU.UserId
				AND VTU.OrganizationId = @OwnerOrganizationId
		WHERE 
		( IA.EventMetaId = @EventMetaId 
			OR IA.EventInviteesId IN (SELECT EventInviteesId FROM [dbo].[EventInvitees]  WITH (NOLOCK)
									WHERE EventMetaId = @EventMetaId AND DeletedDate IS NULL))
		AND (IA.IsSignuped = 1  OR IA.AcceptEvent = 1 )
		AND VTU.OrgUserStatusId IS NULL
		AND UI.DeletedDate IS NULL
		AND IA.DeletedDate IS NULL;
		
		
		
		-- only one payment is required for series Individual Events
		IF EXISTS(SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId and SingleFeeForGroupEvent = 1)
		BEGIN
			--Payment record check using parent eventid
			SELECT @ParentEventId = ParentEventId FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId;
			IF @ParentEventId IS NULL
				SET @ParentEventId = @EventMetaId;
			
			--select @ParentEventId
				
			SELECT
				(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
				,E.EventMetaGuid AS EventMetaGuid
				,E.ProductShortName AS ProductShortName
				,E.ProductShortDescription AS ProductShortDescription
				,E.CoachPaysForEvent AS CoachPaysForEvent
				,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
				,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
				,(SELECT UserName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerUserName
				,(SELECT FirstName +'  '+LastName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerFullName
				,ISNULL(E.[EventTypeId],0) AS EventTypeId
				,ISNULL(ET.[IsAlwaysVisible],0) AS IsAlwaysVisible
				,ISNULL(ET.[EventTypeName],'') AS EventType
				,ISNULL(E.[EventTitle],'') AS EventTitle
				,(CASE WHEN (@HasAccess = 1 AND @OverrideByEventTimeZone = 1) THEN 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate] )
					ELSE 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] )  END) AS StartDate
				,(CASE WHEN (@HasAccess = 1 AND @OverrideByEventTimeZone = 1) THEN 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] )
					ELSE
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) END) AS EndDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
				,ISNULL(E.[AllDayFlag],0) AS AllDayFlag
				,ISNULL(E.DisableCashCheck,0) AS DisableCashCheck
				--,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
				,(CASE WHEN (@OverrideByEventTimeZone = 1) THEN [dbo].[Fn.RecurrenceRule.GetinLocalTime] (E.EventTimeZone,@TimeZoneIdentifier, E.[RecurrenceRule]) 
					ELSE
					ISNULL(E.[RecurrenceRule],'') END)	AS RecurrenceRule
				--,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
				,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
				,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
				,ISNULL(E.[Description],'') AS [Description]
				,ISNULL(E.[Remarks],'') AS Remarks
				,[dbo].[fn.EventLocation.Get](E.EventMetaId) as Location
				,[dbo].[fn.EventLocationForMap.Get](E.EventMetaId) as LocationForMap
				,ISNULL(E.[IsTeamEvent],0) AS IsTeamEvent
				,ISNULL(E.[EventStatusId],0) AS EventStatusId
				, (Select EventStatusName FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE EventStatusId = E.EventStatusId AND DeletedDate IS NULL) AS EventStatusName
				,ISNULL(E.[CheckAttendance],0) AS CheckAttendance
				,ISNULL(E.[IsActive],1) AS IsActive
				--,ISNULL(E.[IsPublicEvent],1) AS IsPublicEvent
				,ISNULL(E.[IsFeeRequired],0) AS IsFeeRequired
				,ISNULL(E.[IsSignUpRequired],0) AS IsSignUpRequired
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[SignUpDueDate]) AS SignUpDueDate
				,ISNULL(E.[IsPublished],0) AS IsPublished
				--,ISNULL(CONVERT(VARCHAR(10),E.[PublishedDate],1),'') AS PublishedDate
				,ISNULL(E.[FeeAmount],0.0) AS FeeAmount
				
				,ISNULL(E.[MaxMemberAllowed],0) AS MaxMemberAllowed
				,ISNULL(E.[ReminderTime],'') AS ReminderTime
				,ISNULL(E.[IsOrganizationEvent],0) AS IsOrganizationEvent
				,ISNULL(E.[WaitingListAllowed],0) AS WaitingListAllowed
				,ISNULL(E.[VisibilityFlag],0) AS VisibilityFlag
				,ISNULL(E.[ReminderFlag],0) AS ReminderFlag
				--, (SELECT  [dbo].[Fn.EventInvitee.Get] (E.EventMetaId)) AS EventAttendees 
				,(select  [dbo].[Fn.EventCoach.Get] (E.EventMetaId)) AS Coaches
				,[dbo].[Fn.EventCoachJson.Get] (E.EventMetaId) AS EventCoachJson
				, CAST((CASE WHEN @UserId = E.OwnerUserID THEN 1 ELSE 0 END) AS BIT) AS AllowAddEdit
				, (CASE WHEN ISNULL(@AcceptEvent,0) > 0 THEN @AcceptEvent ELSE  ISNULL(@IsSignUped,0) END)   AS EventAcceptedFlag
				,ISNULL(E.[OpponentTeamId],'') AS OpponentTeamId
				,(CASE WHEN E.OpponentTeamId IS NOT NULL THEN OST.SeasonTeamName ELSE
									ISNULL(E.[Opponent],'')  END ) AS Opponent
				,ISNULL(E.[SeasonTeamId],0) AS SeasonTeamId
				,(SELECT OST.SeasonTeamName FROM  OrgSeasonTeam OST WHERE OST.SeasonTeamId = E.SeasonTeamId) AS SeasonTeamName
				--,(CASE WHEN @HasAccess = 1 THEN ISNULL([dbo].[Fn.EventInvitees] (@EventMetaId, NULL),'[]') ELSE '[]' END ) AS Invitees
				,(CASE WHEN @HasAccess = 1 THEN ISNULL([dbo].[Fn.EventEmailInvitee.Get] (@EventMetaId, NULL), '') ELSE '' END) AS InviteesByEmail
				,[dbo].[Fn.Event.CanJoin] (E.EventMetaId, @UserId) AS IsInvited
				,@SignupCnt AS SignupCount
				, ISNULL(PT.ProgramTypeId,0) AS ProgramTypeId
				,ISNULL(E.ProgramTypeCode,'') AS ProgramTypeCode
				,E.ProgramTemplateId AS ProgramTemplateId
				,PTM.PBTemplateName AS ProgramTemplateName
				,ISNULL(PTM.UseScore,0) AS UseScore
				,E.AgeGroupId AS AgeGroupId
				, (SELECT GroupName FROM [dbo].[AgeGroup] WHERE GroupId = E.AgeGroupId) AS AgeGroupName
				, E.EventTimeZone As EventTimeZone
				,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
					WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
				,(SELECT ShortName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
					WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneShortName
				,ISNULL(E.IsPrivate, 0) AS IsPrivate
				,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
				,(Select TOP 1 ISNULL(EI.AllPlayerFlag, 0) FROM [dbo].[EventInvitees] EI Where EI.EventMetaId = E.EventMetaId AND EI.DeletedDate IS NULL AND EI.AllPlayerFlag = 1) AS AllPlayerFlag
				,CAST((CASE WHEN (SELECT GameRosterId FROM [dbo].[GameRoster] WITH (NOLOCK)
							WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsGameRoster
				,CAST((CASE WHEN (SELECT GameRosterStatus FROM [dbo].[GameRoster] WITH (NOLOCK)
							WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) = 'A' THEN 1 ELSE 0 END) AS BIT) AS ISRosterApproved
				/*,(CASE WHEN ISNULL(PT.ProgramTypeName,'') NOT IN ('','TRYOUT') AND ISNULL(E.RecurrenceRule, '') = '' AND ( EXISTS( SELECT 1 FROM Tryouts TR WHERE TR.EventMetaId = E.EventMetaId AND TR.UserId = @UserID) OR E.OwnerUserID = @UserID OR @HasAccess = 1) THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS CanExecute*/
				, @CanExecute AS CanExecute
				,(CASE WHEN ISNULL(T.IsComplete,0) = 1 THEN 'C' 
					ELSE (CASE WHEN (SELECT COUNT(*) FROM [dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK) 
									WHERE PAM.TryoutId = T.TryoutId AND PAM.DeletedDate IS NULL) > 0 THEN 'S' 
					ELSE 'N' END) END) AS ProgramStatus
				,CR.FirstName + ' ' + CR.LastName AS CreatedBy
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.CreatedDate ) AS CreatedOn
				,U.FirstName + ' ' + U.LastName AS LastUpdatedBy
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.UpdatedDate ) AS LastUpdatedOn
				,@EventCoach AS IsEventCoach
				,ISNULL(E.HasSurvey,0) AS HasSurvey
				,ISNULL(E.SurveyId,0) AS SurveyId
				,ISNULL(@IsSurveySkipped,0) AS IsSurveySkipped
				,CAST(ISNULL(US.IsSubmitted,0) AS BIT) AS SurveyStatus
				, ISNULL(ETO.TournamentUrl,'') AS TournamentUrl
				, (CASE WHEN PT.ProgramTypeCode = 'TRYOUT' THEN  ISNULL(TE.OfferedSeasonId,0) ELSE 0 END ) AS OfferedSeasonId
				, (CASE WHEN PT.ProgramTypeCode = 'TRYOUT' THEN ISNULL(TE.OfferedSeasonTeamId,0) ELSE 0 END) AS OfferedSeasonTeamId
				,EML.LocationId as LocationId
				,E.IsPublicEvent 
				,CAST((CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END) AS BIT) AS PaidForEvent
				,PS.LookUpName AS PaymentStatusLookupName
				,PS.PaymentStatusName AS PaymentStatusName
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
				,@SportsId AS EventSportsId
				, @SportsName AS SportsName
				,(CASE WHEN @IsSignuped = 1 OR @AcceptEvent = 1 THEN 'S'
						WHEN @IsInWaitingList = 1 THEN 'W'
						WHEN @IsInterested = 1 THEN 'I'
						ELSE '' END) AS AcceptType
				, ISNULL(E.CreditCardFeesByInvitee,1) AS CreditCardFeesByInvitee
				, ISNULL(E.TransactionFeesByInvitee,1) AS TransactionFeesByInvitee
				, (CASE WHEN ISNULL(E.TransactionFeesByInvitee,1) = 1 THEN 
					ISNULL(EP.TransactionFee, [dbo].[fn.EventfeeForPPN.Get] (E.FeeAmount ))
					ELSE 0 END)AS TransactionFee
				, ISNULL(EP.CreditCardFee, [dbo].[Fn.CreditCardFee.Get] (E.EventMetaId, EP.DiscountAmount )) AS CreditCardFee
				, ISNULL(EP.CheckOutPrice, [dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,DEFAULT)) AS CheckOutPrice
				--,[dbo].[Fn.EventPayPrice.Get](E.EventMetaId,'CP', DEFAULT,@CouponCode) AS CheckOutPricewithoutDiscount
				,(CASE WHEN EP.EventPaymentId IS NOT NULL THEN (EP.CheckOutPrice + isnull(EP.DiscountAmount,0)) ELSE
					[dbo].[Fn.EventBillAmount.Get](E.EventMetaId, DEFAULT, DEFAULT) END) AS CheckOutPricewithoutDiscount
				, ISNULL(EP.NetPayAmt, [dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'NP', DEFAULT,DEFAULT)) AS NetPay
				, OI.OrganizationName AS OwnerOrganizationName
				, ISNULL(OPSP.EnableEventFee,0) AS EnablePaymentSystem
				, ISNULL(OPSP.EnableCashNCheque,1) AS EnableCashNCheque
				,(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) AS OrganizationLogo
				, ISNULL(EP.DiscountAmount, @DiscountAmount) AS DiscountAmount
				, (CASE WHEN ISNULL(E.EventImage,'') <> '' THEN @RootURL + E.EventImage ELSE '' END) AS EventImage
				, (CASE WHEN ISNULL(E.EventDocument,'') <> '' THEN @RootURL + E.EventDocument ELSE '' END) AS EventDocument
				,E.PlayerCanExecute AS PlayerCanExecute
				,(CASE WHEN ISNULL(OI.BrandImage,'') <> '' THEN @RootURL + OI.BrandImage ELSE '' END)  AS OrgBrandImage
				, E.ParentEventId AS ParentEventId
				, CAST(1 AS BIT) AS IsSeriesIndividual
				,E.SeasonId AS SeasonId
				,OS.SeasonName As SeasonName
				,E.EventDocumentName AS EventDocumentName
				,E.SingleFeeForGroupEvent AS SingleFeeForGroupEvent
				,E.ReservationId AS ReservationId
				,RV.Title AS ReservationTitle
				,RV.StationId AS StationId
				,ST.StationName AS StationName
			INTO
				#TmpEventMeta2
			FROM 
				[dbo].[EventMeta] E  WITH(NOLOCK) 
			INNER JOIN
				[dbo].[EventType] ET WITH (NOLOCK) ON E.EventTypeId = ET.EventTypeId AND ET.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON E.SeasonId = OS.SeasonId
			LEFT JOIN
				dbo.OrgSeasonTeam OST
				ON OST.SeasonTeamId = E.OpponentTeamId
			LEFT JOIN
				[dbo].[EventTournament] ETO WITH (NOLOCK)
				ON E.EventMetaId = ETO.EventMetaId
			LEFT JOIN
				[dbo].[EventMetaLocation] EML WITH (NOLOCK)
				ON E.EventMetaId = EML.EventMetaId
				AND EML.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[TryoutEvent] TE WITH (NOLOCK)
				ON E.EventMetaId = TE.TryoutEventId
			LEFT JOIN
				[dbo].[ProgramType] PT WITH(NOLOCK) 
				ON E.EventTypeId = PT.EventTypeId 
				AND E.ProgramTypeCode = PT.ProgramTypeCode
				AND PT.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON E.OwnerOrganizationId = OI.OrganizationId
			LEFT JOIN
				[dbo].[OrgPaymentSettingByPPN] OPSP WITH (NOLOCK)
				ON OPSP.OrganizationId = OI.OrganizationId
			LEFT JOIN
				[dbo].[Tryouts] T WITH (NOLOCK)
				ON E.EventMetaId = T.EventMetaId
				AND T.UserId = @UserId
				AND T.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[PBTemplate] PTM WITH(NOLOCK) 
				ON PTM.PBTemplateId = E.ProgramTemplateId 
				AND PTM.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[UserSurvey] US WITH (NOLOCK)
				ON US.SurveyId = E.SurveyId
				AND US.EventMetaId = E.EventMetaId
				AND US.UserId = @UserId
				AND US.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrgPlayer] OP ON OP.UserId = @UserId AND OP.OrganizationId = @OwnerOrganizationId AND OP.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrgPaymentSetting] OPS
				ON OPS.OrganizationId = OI.OrganizationId
			LEFT JOIN
				UserInfo CR ON CR.UserId = E.CreatedBy AND CR.DeletedDate IS NULL
			LEFT JOIN
				UserInfo U ON U.UserId = E.UpdatedBy AND U.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[EventPayment] EP WITH (NOLOCK)
				ON EP.EventMetaId = @ParentEventId
				AND EP.PaidBy=@UserID
				AND ISNULL(IsReversed,0) = 0
				
			LEFT JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId
				--AND PS.LookUpName = 'paid'
			LEFT JOIN
				[dbo].[Reservation] RV WITH (NOLOCK)
				ON RV.ReservationId = E.ReservationId
			LEFT JOIN
				[dbo].[Station] ST
				ON ST.StationId = RV.StationId
				/*(SELECT EP.*
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					PS.LookUpName = 'paid'
					AND EP.PaidBy=@UserID
					) EP
				ON E.EventMetaId = EP.EventMetaId*/
			WHERE 
				E.EventMetaId = @EventMetaId
				AND E.DeletedDate IS NULL;
				
							
			SELECT T.*, L.LocationName, L.Notes, L.Url, L.Street1, L.Street2, L.City, SP.StateName AS State
				, C.CountryName AS Country, L.ZipCode
				, CAST((CASE WHEN T.IsTeamEvent = 1 AND EXISTS (SELECT 1 FROM OrgSeasonTeamRoster OSR INNER JOIN OrgPlayer OP ON OSR.PlayerId = OP.PlayerId WHERE OSR.SeasonTeamId = T.SeasonTeamId AND OP.UserId = @UserId) THEN 1 ELSE 0 END) AS BIT) AS IsMyTeamEvent
			FROM #TmpEventMeta2 T
			LEFT JOIN 
				[Location] L WITH (NOLOCK)
				ON L.LocationId = T.LocationId
				AND L.DeletedDate IS NULL
			LEFT JOIN 
				[dbo].[Country] C 
				ON L.CountryId = C.CountryId
			LEFT JOIN 
				[dbo].[StateProvince] SP 
				ON L.StateId = SP.StateId
				AND L.CountryId = SP.CountryId 
				AND C.CountryId = SP.CountryId	
			
			

			DROP TABLE #TmpEventMeta2
		END;
		ELSE
		BEGIN		
		--======== IF Event is from series individual group ============
		IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId AND ParentEventId IS NOT NULL)
		 OR EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE ParentEventId = @EventMetaId)
		BEGIN 
			SELECT
				(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
				,E.EventMetaGuid AS EventMetaGuid
				,E.ProductShortName AS ProductShortName
				,E.ProductShortDescription AS ProductShortDescription
				,E.CoachPaysForEvent AS CoachPaysForEvent
				,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
				,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
				,(SELECT UserName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerUserName
				,(SELECT FirstName +'  '+LastName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerFullName
				,ISNULL(E.[EventTypeId],0) AS EventTypeId
				,ISNULL(ET.[IsAlwaysVisible],0) AS IsAlwaysVisible
				,ISNULL(ET.[EventTypeName],'') AS EventType
				,ISNULL(E.[EventTitle],'') AS EventTitle
				,(CASE WHEN (@HasAccess = 1 AND @OverrideByEventTimeZone = 1) THEN 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate] )
					ELSE 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] )  END) AS StartDate
				,(CASE WHEN (@HasAccess = 1 AND @OverrideByEventTimeZone = 1) THEN 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] )
					ELSE
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) END) AS EndDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
				,E.[StartDate] AS StartDateUTC
				,E.[EndDate] AS EndDateUTC
				,ISNULL(E.[AllDayFlag],0) AS AllDayFlag
				,ISNULL(E.DisableCashCheck,0) AS DisableCashCheck
				--,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
				,(CASE WHEN (@OverrideByEventTimeZone = 1) THEN [dbo].[Fn.RecurrenceRule.GetinLocalTime] (E.EventTimeZone,@TimeZoneIdentifier, E.[RecurrenceRule]) 
					ELSE
					ISNULL(E.[RecurrenceRule],'') END)	AS RecurrenceRule
				--,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
				,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
				,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
				,ISNULL(E.[Description],'') AS [Description]
				,ISNULL(E.[Remarks],'') AS Remarks
				,[dbo].[fn.EventLocation.Get](E.EventMetaId) as Location
				,[dbo].[fn.EventLocationForMap.Get](E.EventMetaId) as LocationForMap
				,ISNULL(E.[IsTeamEvent],0) AS IsTeamEvent
				,ISNULL(E.[EventStatusId],0) AS EventStatusId
				, (Select EventStatusName FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE EventStatusId = E.EventStatusId AND DeletedDate IS NULL) AS EventStatusName
				,ISNULL(E.[CheckAttendance],0) AS CheckAttendance
				,ISNULL(E.[IsActive],1) AS IsActive
				--,ISNULL(E.[IsPublicEvent],1) AS IsPublicEvent
				,ISNULL(E.[IsFeeRequired],0) AS IsFeeRequired
				,ISNULL(E.[IsSignUpRequired],0) AS IsSignUpRequired
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[SignUpDueDate]) AS SignUpDueDate
				,ISNULL(E.[IsPublished],0) AS IsPublished
				--,ISNULL(CONVERT(VARCHAR(10),E.[PublishedDate],1),'') AS PublishedDate
				,ISNULL(E.[FeeAmount],0.0) AS FeeAmount
				
				,ISNULL(E.[MaxMemberAllowed],0) AS MaxMemberAllowed
				,ISNULL(E.[ReminderTime],'') AS ReminderTime
				,ISNULL(E.[IsOrganizationEvent],0) AS IsOrganizationEvent
				,ISNULL(E.[WaitingListAllowed],0) AS WaitingListAllowed
				,ISNULL(E.[VisibilityFlag],0) AS VisibilityFlag
				,ISNULL(E.[ReminderFlag],0) AS ReminderFlag
				--, (SELECT  [dbo].[Fn.EventInvitee.Get] (E.EventMetaId)) AS EventAttendees 
				,(select  [dbo].[Fn.EventCoach.Get] (E.EventMetaId)) AS Coaches
				,[dbo].[Fn.EventCoachJson.Get] (E.EventMetaId) AS EventCoachJson
				, CAST((CASE WHEN @UserId = E.OwnerUserID THEN 1 ELSE 0 END) AS BIT) AS AllowAddEdit
				, (CASE WHEN ISNULL(@AcceptEvent,0) > 0 THEN @AcceptEvent ELSE  ISNULL(@IsSignUped,0) END)   AS EventAcceptedFlag
				,ISNULL(E.[OpponentTeamId],'') AS OpponentTeamId
				,(CASE WHEN E.OpponentTeamId IS NOT NULL THEN OST.SeasonTeamName ELSE
									ISNULL(E.[Opponent],'')  END ) AS Opponent
				,ISNULL(E.[SeasonTeamId],0) AS SeasonTeamId
				,(SELECT OST.SeasonTeamName FROM  OrgSeasonTeam OST WHERE OST.SeasonTeamId = E.SeasonTeamId) AS SeasonTeamName
				--,(CASE WHEN @HasAccess = 1 THEN ISNULL([dbo].[Fn.EventInvitees] (@EventMetaId, NULL),'[]') ELSE '[]' END ) AS Invitees
				,(CASE WHEN @HasAccess = 1 THEN ISNULL([dbo].[Fn.EventEmailInvitee.Get] (@EventMetaId, NULL), '') ELSE '' END) AS InviteesByEmail
				,[dbo].[Fn.Event.CanJoin] (E.EventMetaId, @UserId) AS IsInvited
				,@SignupCnt AS SignupCount
				, ISNULL(PT.ProgramTypeId,0) AS ProgramTypeId
				,ISNULL(E.ProgramTypeCode,'') AS ProgramTypeCode
				,E.ProgramTemplateId AS ProgramTemplateId
				,PTM.PBTemplateName AS ProgramTemplateName
				,ISNULL(PTM.UseScore,0) AS UseScore
				,E.AgeGroupId AS AgeGroupId
				, (SELECT GroupName FROM [dbo].[AgeGroup] WHERE GroupId = E.AgeGroupId) AS AgeGroupName
				, E.EventTimeZone As EventTimeZone
				,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
					WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
				,(SELECT ShortName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
					WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneShortName
				,ISNULL(E.IsPrivate, 0) AS IsPrivate
				,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
				,(Select TOP 1 ISNULL(EI.AllPlayerFlag, 0) FROM [dbo].[EventInvitees] EI Where EI.EventMetaId = E.EventMetaId AND EI.DeletedDate IS NULL AND EI.AllPlayerFlag = 1) AS AllPlayerFlag
				,CAST((CASE WHEN (SELECT GameRosterId FROM [dbo].[GameRoster] WITH (NOLOCK)
							WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsGameRoster
				,CAST((CASE WHEN (SELECT GameRosterStatus FROM [dbo].[GameRoster] WITH (NOLOCK)
							WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) = 'A' THEN 1 ELSE 0 END) AS BIT) AS ISRosterApproved
				/*,(CASE WHEN ISNULL(PT.ProgramTypeName,'') NOT IN ('','TRYOUT') AND ISNULL(E.RecurrenceRule, '') = '' AND ( EXISTS( SELECT 1 FROM Tryouts TR WHERE TR.EventMetaId = E.EventMetaId AND TR.UserId = @UserID) OR E.OwnerUserID = @UserID OR @HasAccess = 1) THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS CanExecute*/
				, @CanExecute AS CanExecute
				,(CASE WHEN ISNULL(T.IsComplete,0) = 1 THEN 'C' 
					ELSE (CASE WHEN (SELECT COUNT(*) FROM [dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK) 
									WHERE PAM.TryoutId = T.TryoutId AND PAM.DeletedDate IS NULL) > 0 THEN 'S' 
					ELSE 'N' END) END) AS ProgramStatus
				,CR.FirstName + ' ' + CR.LastName AS CreatedBy
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.CreatedDate ) AS CreatedOn
				,U.FirstName + ' ' + U.LastName AS LastUpdatedBy
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.UpdatedDate ) AS LastUpdatedOn
				,@EventCoach AS IsEventCoach
				,ISNULL(E.HasSurvey,0) AS HasSurvey
				,ISNULL(E.SurveyId,0) AS SurveyId
				,ISNULL(@IsSurveySkipped,0) AS IsSurveySkipped
				,CAST(ISNULL(US.IsSubmitted,0) AS BIT) AS SurveyStatus
				, ISNULL(ETO.TournamentUrl,'') AS TournamentUrl
				, (CASE WHEN PT.ProgramTypeCode = 'TRYOUT' THEN  ISNULL(TE.OfferedSeasonId,0) ELSE 0 END ) AS OfferedSeasonId
				, (CASE WHEN PT.ProgramTypeCode = 'TRYOUT' THEN ISNULL(TE.OfferedSeasonTeamId,0) ELSE 0 END) AS OfferedSeasonTeamId
				,EML.LocationId as LocationId
				,E.IsPublicEvent 
				,CAST((CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END) AS BIT) AS PaidForEvent
				,PS.LookUpName AS PaymentStatusLookupName
				,PS.PaymentStatusName AS PaymentStatusName
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
				,@SportsId AS EventSportsId
				, @SportsName AS SportsName
				,(CASE WHEN @IsSignuped = 1 OR @AcceptEvent = 1 THEN 'S'
						WHEN @IsInWaitingList = 1 THEN 'W'
						WHEN @IsInterested = 1 THEN 'I'
						ELSE '' END) AS AcceptType
				, ISNULL(E.CreditCardFeesByInvitee,1) AS CreditCardFeesByInvitee
				, ISNULL(E.TransactionFeesByInvitee,1) AS TransactionFeesByInvitee
				, (CASE WHEN ISNULL(E.TransactionFeesByInvitee,1) = 1 THEN 
					ISNULL(EP.TransactionFee, [dbo].[fn.EventfeeForPPN.Get] (E.FeeAmount ))
					ELSE 0 END)AS TransactionFee
				, ISNULL(EP.CreditCardFee, [dbo].[Fn.CreditCardFee.Get] (E.EventMetaId, EP.DiscountAmount )) AS CreditCardFee
				, ISNULL(EP.CheckOutPrice, [dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,DEFAULT)) AS CheckOutPrice
				--,[dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,DEFAULT) AS CheckOutPricewithoutDiscount
				,(CASE WHEN EP.EventPaymentId IS NOT NULL THEN (EP.CheckOutPrice + isnull(EP.DiscountAmount,0)) ELSE
					[dbo].[Fn.EventBillAmount.Get](E.EventMetaId, DEFAULT, DEFAULT) END) AS CheckOutPricewithoutDiscount
				, ISNULL(EP.NetPayAmt, [dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'NP', DEFAULT,DEFAULT)) AS NetPay
				, OI.OrganizationName AS OwnerOrganizationName
				, ISNULL(OPSP.EnableEventFee,0) AS EnablePaymentSystem
				, ISNULL(OPSP.EnableCashNCheque,1) AS EnableCashNCheque
				,(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) AS OrganizationLogo
				, ISNULL(EP.DiscountAmount, @DiscountAmount) AS DiscountAmount
				, (CASE WHEN ISNULL(E.EventImage,'') <> '' THEN @RootURL + E.EventImage ELSE '' END) AS EventImage
				, (CASE WHEN ISNULL(E.EventDocument,'') <> '' THEN @RootURL + E.EventDocument ELSE '' END) AS EventDocument
				,E.PlayerCanExecute AS PlayerCanExecute
				,(CASE WHEN ISNULL(OI.BrandImage,'') <> '' THEN @RootURL + OI.BrandImage ELSE '' END)  AS OrgBrandImage
				, E.ParentEventId AS ParentEventId
				, CAST(1 AS BIT) AS IsSeriesIndividual
				,E.SeasonId AS SeasonId
				,OS.SeasonName As SeasonName
				,ISNULL((SELECT SUM(EP2.CheckOutPrice) 
					FROM 
						EventPayment EP2 WITH (NOLOCK)
					INNER JOIN
						[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
						ON EP2.PaymentStatusId = PS1.PaymentStatusId
					WHERE
						EP2.EventMetaId = ISNULL(E.ParentEventId, E.EventMetaId)
						AND EP2.PaidBy = @UserId
						AND ISNULL(EP2.IsReversed,0) = 0
						AND PS1.LookUpName = 'paid'),0) AS TotalPaidAmount
				,E.EventDocumentName AS EventDocumentName
				,E.SingleFeeForGroupEvent AS SingleFeeForGroupEvent
				,E.ReservationId AS ReservationId
				,RV.Title AS ReservationTitle
				,RV.StationId AS StationId
				,ST.StationName AS StationName
				
			INTO
				#TmpEventMeta1
			FROM 
				[dbo].[EventMeta] E  WITH(NOLOCK) 
			INNER JOIN
				[dbo].[EventType] ET WITH (NOLOCK) ON E.EventTypeId = ET.EventTypeId AND ET.DeletedDate IS NULL
			/*LEFT JOIN
					(SELECT EI.EventMetaId, IA.AcceptEvent, IA.IsSignUped 
					FROM
						[dbo].[EventInvitees] EI WITH (NOLOCK)
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EI.EventInviteesId = IA.EventInviteesId
					WHERE EI.EventMetaId = @EventMetaId
						AND IA.UserId = @UserId
						AND IA.DeletedDate IS NULL
						AND EI.DeletedDate IS NULL
					) IA
					ON E.EventMetaId = IA.EventMetaId*/
			LEFT JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON E.SeasonId = OS.SeasonId
			LEFT JOIN
				dbo.OrgSeasonTeam OST
				ON OST.SeasonTeamId = E.OpponentTeamId
			LEFT JOIN
				[dbo].[EventTournament] ETO WITH (NOLOCK)
				ON E.EventMetaId = ETO.EventMetaId
			LEFT JOIN
				[dbo].[EventMetaLocation] EML WITH (NOLOCK)
				ON E.EventMetaId = EML.EventMetaId
				AND EML.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[TryoutEvent] TE WITH (NOLOCK)
				ON E.EventMetaId = TE.TryoutEventId
			LEFT JOIN
				[dbo].[ProgramType] PT WITH(NOLOCK) 
				ON E.EventTypeId = PT.EventTypeId 
				AND E.ProgramTypeCode = PT.ProgramTypeCode
				AND PT.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON E.OwnerOrganizationId = OI.OrganizationId
			LEFT JOIN
				[dbo].[OrgPaymentSettingByPPN] OPSP WITH (NOLOCK)
				ON OPSP.OrganizationId = OI.OrganizationId
			LEFT JOIN
				[dbo].[Tryouts] T WITH (NOLOCK)
				ON E.EventMetaId = T.EventMetaId
				AND T.UserId = @UserId
				AND T.DeletedDate IS NULL
			/*LEFT JOIN
				[dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
				ON T.TryoutId = PAM.TryoutId
				AND PAM.DeletedDate IS NULL*/
			LEFT JOIN
				[dbo].[PBTemplate] PTM WITH(NOLOCK) 
				ON PTM.PBTemplateId = E.ProgramTemplateId 
				AND PTM.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[UserSurvey] US WITH (NOLOCK)
				ON US.SurveyId = E.SurveyId
				AND US.EventMetaId = E.EventMetaId
				AND US.UserId = @UserId
				AND US.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrgPlayer] OP ON OP.UserId = @UserId AND OP.OrganizationId = @OwnerOrganizationId AND OP.DeletedDate IS NULL
			LEFT JOIN
				UserInfo CR ON CR.UserId = E.CreatedBy AND CR.DeletedDate IS NULL
			LEFT JOIN
				UserInfo U ON U.UserId = E.UpdatedBy AND U.DeletedDate IS NULL
			LEFT JOIN
				(SELECT EP1.EventPaymentId, EPD.EventMetaId, EP1.PaymentMethodSystemName, EP1.PaymentStatusId, EP1.EventMetaId AS ParentEventId
					,EP1.TransactionFee, EP1.CreditCardFee, EP1.CheckOutPrice, EP1.NetPayAmt, EP1.DiscountAmount
				FROM
					EventPayment EP1
				INNER JOIN
					EventPaymentDtl EPD
					ON EP1.EventPaymentId = EPD.EventPaymentId
				WHERE
					 EP1.PaidBy = @UserId
					 AND ISNULL(EP1.IsReversed,0) = 0) EP
				ON EP.EventMetaId = E.EventMetaId
			LEFT JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId
			LEFT JOIN
				[dbo].[Reservation] RV WITH (NOLOCK)
				ON RV.ReservationId = E.ReservationId
			LEFT JOIN
				[dbo].[Station] ST
				ON ST.StationId = RV.StationId
				
					
				--AND PS.LookUpName = 'paid'
				
				/*(SELECT EP.*
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					PS.LookUpName = 'paid'
					AND EP.PaidBy=@UserID
					) EP
				ON E.EventMetaId = EP.EventMetaId*/
			WHERE 
				E.EventMetaId = @EventMetaId
				AND E.DeletedDate IS NULL;
				
			SELECT T.*, L.LocationName, L.Notes, L.Url, L.Street1, L.Street2, L.City, SP.StateName AS State
				, C.CountryName AS Country, L.ZipCode
			FROM #TmpEventMeta1 T
			LEFT JOIN 
				[Location] L WITH (NOLOCK)
				ON L.LocationId = T.LocationId
				AND L.DeletedDate IS NULL
			LEFT JOIN 
				[dbo].[Country] C 
				ON L.CountryId = C.CountryId
			LEFT JOIN 
				[dbo].[StateProvince] SP 
				ON L.StateId = SP.StateId
				AND L.CountryId = SP.CountryId 
				AND C.CountryId = SP.CountryId	

			DROP TABLE #TmpEventMeta1
		END;
		ELSE  -- SINGLE EVENT (NOT PART OF SERIES GROUP)
		BEGIN
			SELECT
				(ROW_NUMBER() OVER(ORDER BY E.[EventMetaId])) AS RowNumber
				,ISNULL(E.[EventMetaId],0) AS EventMetaId
				,E.EventMetaGuid AS EventMetaGuid
				,E.ProductShortName AS ProductShortName
				,E.ProductShortDescription AS ProductShortDescription
				,E.CoachPaysForEvent AS CoachPaysForEvent
				,ISNULL(E.[OwnerOrganizationId],0) AS OwnerOrganizationId
				,ISNULL(E.[OwnerUserID],0) AS OwnerUserID
				,(SELECT UserName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerUserName
				,(SELECT FirstName +'  '+LastName FROM UserInfo WITH (NOLOCK) WHERE UserId = E.OwnerUserId) AS OwnerFullName
				,ISNULL(E.[EventTypeId],0) AS EventTypeId
				,ISNULL(ET.[IsAlwaysVisible],0) AS IsAlwaysVisible
				,ISNULL(ET.[EventTypeName],'') AS EventType
				,ISNULL(E.[EventTitle],'') AS EventTitle
				,(CASE WHEN (@HasAccess = 1 AND @OverrideByEventTimeZone = 1) THEN 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate] )
					ELSE 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] )  END) AS StartDate
				,(CASE WHEN (@HasAccess = 1 AND @OverrideByEventTimeZone = 1) THEN 
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] )
					ELSE
				[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) END) AS EndDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
				,E.[StartDate] AS StartDateUTC
				,E.[EndDate] AS EndDateUTC
				,ISNULL(E.[AllDayFlag],0) AS AllDayFlag
				,ISNULL(E.DisableCashCheck,0) AS DisableCashCheck
				--,[dbo].[fn.RecurrenceRule.DateconvertToLocal] (E.EndDate,@TimeZoneIdentifier, E.[RecurrenceRule])  AS RecurrenceRule
				,(CASE WHEN (@OverrideByEventTimeZone = 1) THEN [dbo].[Fn.RecurrenceRule.GetinLocalTime] (E.EventTimeZone,@TimeZoneIdentifier, E.[RecurrenceRule]) 
					ELSE
					ISNULL(E.[RecurrenceRule],'') END)	AS RecurrenceRule
				--,ISNULL(E.[RecurrenceRule],'') AS RecurrenceRule
				,ISNULL(E.[RecurrenceID],0) AS RecurrenceID
				,ISNULL(E.[RecurrenceException],'') AS RecurrenceException
				,ISNULL(E.[Description],'') AS [Description]
				,ISNULL(E.[Remarks],'') AS Remarks
				,[dbo].[fn.EventLocation.Get](E.EventMetaId) as Location
				,[dbo].[fn.EventLocationForMap.Get](E.EventMetaId) as LocationForMap
				,ISNULL(E.[IsTeamEvent],0) AS IsTeamEvent
				,ISNULL(E.[EventStatusId],0) AS EventStatusId
				, (Select EventStatusName FROM [dbo].[EventStatus] WITH (NOLOCK) WHERE EventStatusId = E.EventStatusId AND DeletedDate IS NULL) AS EventStatusName
				,ISNULL(E.[CheckAttendance],0) AS CheckAttendance
				,ISNULL(E.[IsActive],1) AS IsActive
				--,ISNULL(E.[IsPublicEvent],1) AS IsPublicEvent
				,ISNULL(E.[IsFeeRequired],0) AS IsFeeRequired
				,ISNULL(E.[IsSignUpRequired],0) AS IsSignUpRequired
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[SignUpDueDate]) AS SignUpDueDate
				,ISNULL(E.[IsPublished],0) AS IsPublished
				--,ISNULL(CONVERT(VARCHAR(10),E.[PublishedDate],1),'') AS PublishedDate
				,ISNULL(E.[FeeAmount],0.0) AS FeeAmount
				
				,ISNULL(E.[MaxMemberAllowed],0) AS MaxMemberAllowed
				,ISNULL(E.[ReminderTime],'') AS ReminderTime
				,ISNULL(E.[IsOrganizationEvent],0) AS IsOrganizationEvent
				,ISNULL(E.[WaitingListAllowed],0) AS WaitingListAllowed
				,ISNULL(E.[VisibilityFlag],0) AS VisibilityFlag
				,ISNULL(E.[ReminderFlag],0) AS ReminderFlag
				--, (SELECT  [dbo].[Fn.EventInvitee.Get] (E.EventMetaId)) AS EventAttendees 
				,(select  [dbo].[Fn.EventCoach.Get] (E.EventMetaId)) AS Coaches
				,[dbo].[Fn.EventCoachJson.Get] (E.EventMetaId) AS EventCoachJson
				, CAST((CASE WHEN @UserId = E.OwnerUserID THEN 1 ELSE 0 END) AS BIT) AS AllowAddEdit
				, (CASE WHEN ISNULL(@AcceptEvent,0) > 0 THEN @AcceptEvent ELSE  ISNULL(@IsSignUped,0) END)   AS EventAcceptedFlag
				,ISNULL(E.[OpponentTeamId],'') AS OpponentTeamId
				,(CASE WHEN E.OpponentTeamId IS NOT NULL THEN OST.SeasonTeamName ELSE
									ISNULL(E.[Opponent],'')  END ) AS Opponent
				,ISNULL(E.[SeasonTeamId],0) AS SeasonTeamId
				,(SELECT OST.SeasonTeamName FROM  OrgSeasonTeam OST WHERE OST.SeasonTeamId = E.SeasonTeamId) AS SeasonTeamName
				--,(CASE WHEN @HasAccess = 1 THEN ISNULL([dbo].[Fn.EventInvitees] (@EventMetaId, NULL),'[]') ELSE '[]' END ) AS Invitees
				,(CASE WHEN @HasAccess = 1 THEN ISNULL([dbo].[Fn.EventEmailInvitee.Get] (@EventMetaId, NULL), '') ELSE '' END) AS InviteesByEmail
				,[dbo].[Fn.Event.CanJoin] (E.EventMetaId, @UserId) AS IsInvited
				,@SignupCnt AS SignupCount
				, ISNULL(PT.ProgramTypeId,0) AS ProgramTypeId
				,ISNULL(E.ProgramTypeCode,'') AS ProgramTypeCode
				,E.ProgramTemplateId AS ProgramTemplateId
				,PTM.PBTemplateName AS ProgramTemplateName
				,ISNULL(PTM.UseScore,0) AS UseScore
				,E.AgeGroupId AS AgeGroupId
				, (SELECT GroupName FROM [dbo].[AgeGroup] WHERE GroupId = E.AgeGroupId) AS AgeGroupName
				, E.EventTimeZone As EventTimeZone
				,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
					WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
				,(SELECT ShortName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
					WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneShortName
				,ISNULL(E.IsPrivate, 0) AS IsPrivate
				,ISNULL(E.ImportanceLevel,'L') AS ImportanceLevel
				,(Select TOP 1 ISNULL(EI.AllPlayerFlag, 0) FROM [dbo].[EventInvitees] EI Where EI.EventMetaId = E.EventMetaId AND EI.DeletedDate IS NULL AND EI.AllPlayerFlag = 1) AS AllPlayerFlag
				,CAST((CASE WHEN (SELECT GameRosterId FROM [dbo].[GameRoster] WITH (NOLOCK)
							WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) IS NULL THEN 0 ELSE 1 END) AS BIT) AS IsGameRoster
				,CAST((CASE WHEN (SELECT GameRosterStatus FROM [dbo].[GameRoster] WITH (NOLOCK)
							WHERE GameRosterId = E.EventMetaId AND DeletedDate IS NULL) = 'A' THEN 1 ELSE 0 END) AS BIT) AS ISRosterApproved
				/*,(CASE WHEN ISNULL(PT.ProgramTypeName,'') NOT IN ('','TRYOUT') AND ISNULL(E.RecurrenceRule, '') = '' AND ( EXISTS( SELECT 1 FROM Tryouts TR WHERE TR.EventMetaId = E.EventMetaId AND TR.UserId = @UserID) OR E.OwnerUserID = @UserID OR @HasAccess = 1) THEN CAST(1 AS BIT) ELSE CAST(0 AS BIT) END) AS CanExecute*/
				, @CanExecute AS CanExecute
				,(CASE WHEN ISNULL(T.IsComplete,0) = 1 THEN 'C' 
					ELSE (CASE WHEN (SELECT COUNT(*) FROM [dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK) 
									WHERE PAM.TryoutId = T.TryoutId AND PAM.DeletedDate IS NULL) > 0 THEN 'S' 
					ELSE 'N' END) END) AS ProgramStatus
				,CR.FirstName + ' ' + CR.LastName AS CreatedBy
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.CreatedDate ) AS CreatedOn
				,U.FirstName + ' ' + U.LastName AS LastUpdatedBy
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.UpdatedDate ) AS LastUpdatedOn
				,@EventCoach AS IsEventCoach
				,ISNULL(E.HasSurvey,0) AS HasSurvey
				,ISNULL(E.SurveyId,0) AS SurveyId
				,ISNULL(@IsSurveySkipped,0) AS IsSurveySkipped
				,CAST(ISNULL(US.IsSubmitted,0) AS BIT) AS SurveyStatus
				, ISNULL(ETO.TournamentUrl,'') AS TournamentUrl
				, (CASE WHEN PT.ProgramTypeCode = 'TRYOUT' THEN  ISNULL(TE.OfferedSeasonId,0) ELSE 0 END ) AS OfferedSeasonId
				, (CASE WHEN PT.ProgramTypeCode = 'TRYOUT' THEN ISNULL(TE.OfferedSeasonTeamId,0) ELSE 0 END) AS OfferedSeasonTeamId
				,EML.LocationId as LocationId
				,E.IsPublicEvent 
				,CAST((CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END) AS BIT) AS PaidForEvent
				,PS.LookUpName AS PaymentStatusLookupName
				,PS.PaymentStatusName AS PaymentStatusName
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
				,@SportsId AS EventSportsId
				, @SportsName AS SportsName
				,(CASE WHEN @IsSignuped = 1 OR @AcceptEvent = 1 THEN 'S'
						WHEN @IsInWaitingList = 1 THEN 'W'
						WHEN @IsInterested = 1 THEN 'I'
						ELSE '' END) AS AcceptType
				, ISNULL(E.CreditCardFeesByInvitee,1) AS CreditCardFeesByInvitee
				, ISNULL(E.TransactionFeesByInvitee,1) AS TransactionFeesByInvitee
				, (CASE WHEN ISNULL(E.TransactionFeesByInvitee,1) = 1 THEN 
					ISNULL(EP.TransactionFee, [dbo].[fn.EventfeeForPPN.Get] (E.FeeAmount ))
					ELSE 0 END)AS TransactionFee
				, ISNULL(EP.CreditCardFee, [dbo].[Fn.CreditCardFee.Get] (E.EventMetaId, EP.DiscountAmount )) AS CreditCardFee
				, ISNULL(EP.CheckOutPrice, [dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,DEFAULT)) AS CheckOutPrice
				--,[dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,DEFAULT) AS CheckOutPricewithoutDiscount
				,(CASE WHEN EP.EventPaymentId IS NOT NULL THEN (EP.CheckOutPrice + isnull(EP.DiscountAmount,0)) ELSE
					[dbo].[Fn.EventBillAmount.Get](E.EventMetaId, DEFAULT, DEFAULT) END) AS CheckOutPricewithoutDiscount
				, ISNULL(EP.NetPayAmt, [dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'NP', DEFAULT,DEFAULT)) AS NetPay
				, OI.OrganizationName AS OwnerOrganizationName
				, ISNULL(OPSP.EnableEventFee,0) AS EnablePaymentSystem
				, ISNULL(OPSP.EnableCashNCheque,1) AS EnableCashNCheque
				,(CASE WHEN ISNULL(OI.ProfilePhoto,'') <> '' THEN @RootURL + OI.ProfilePhoto ELSE '' END) AS OrganizationLogo
				, ISNULL(EP.DiscountAmount, @DiscountAmount) AS DiscountAmount
				, (CASE WHEN ISNULL(E.EventImage,'') <> '' THEN @RootURL + E.EventImage ELSE '' END) AS EventImage
				, (CASE WHEN ISNULL(E.EventDocument,'') <> '' THEN @RootURL + E.EventDocument ELSE '' END) AS EventDocument
				,E.PlayerCanExecute AS PlayerCanExecute
				,(CASE WHEN ISNULL(OI.BrandImage,'') <> '' THEN @RootURL + OI.BrandImage ELSE '' END)  AS OrgBrandImage
				, E.ParentEventId AS ParentEventId
				, CAST(0 AS BIT) AS IsSeriesIndividual
				,E.SeasonId AS SeasonId
				,OS.SeasonName As SeasonName
				,E.EventDocumentName AS EventDocumentName
				,E.SingleFeeForGroupEvent AS SingleFeeForGroupEvent
				,E.ReservationId AS ReservationId
				,RV.Title AS ReservationTitle
				,RV.StationId AS StationId
				,ST.StationName AS StationName
			INTO
				#TmpEventMeta
			FROM 
				[dbo].[EventMeta] E  WITH(NOLOCK) 
			INNER JOIN
				[dbo].[EventType] ET WITH (NOLOCK) ON E.EventTypeId = ET.EventTypeId AND ET.DeletedDate IS NULL
			/*LEFT JOIN
					(SELECT EI.EventMetaId, IA.AcceptEvent, IA.IsSignUped 
					FROM
						[dbo].[EventInvitees] EI WITH (NOLOCK)
					INNER JOIN
						[dbo].[InviteesAttendance] IA WITH (NOLOCK)
						ON EI.EventInviteesId = IA.EventInviteesId
					WHERE EI.EventMetaId = @EventMetaId
						AND IA.UserId = @UserId
						AND IA.DeletedDate IS NULL
						AND EI.DeletedDate IS NULL
					) IA
					ON E.EventMetaId = IA.EventMetaId*/
			LEFT JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON E.SeasonId = OS.SeasonId
			LEFT JOIN
				dbo.OrgSeasonTeam OST
				ON OST.SeasonTeamId = E.OpponentTeamId
			LEFT JOIN
				[dbo].[EventTournament] ETO WITH (NOLOCK)
				ON E.EventMetaId = ETO.EventMetaId
			LEFT JOIN
				[dbo].[EventMetaLocation] EML WITH (NOLOCK)
				ON E.EventMetaId = EML.EventMetaId
				AND EML.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[TryoutEvent] TE WITH (NOLOCK)
				ON E.EventMetaId = TE.TryoutEventId
			LEFT JOIN
				[dbo].[ProgramType] PT WITH(NOLOCK) 
				ON E.EventTypeId = PT.EventTypeId 
				AND E.ProgramTypeCode = PT.ProgramTypeCode
				AND PT.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrganizationInfo] OI WITH (NOLOCK)
				ON E.OwnerOrganizationId = OI.OrganizationId
			LEFT JOIN
				[dbo].[OrgPaymentSettingByPPN] OPSP WITH (NOLOCK)
				ON OPSP.OrganizationId = OI.OrganizationId
			LEFT JOIN
				[dbo].[Tryouts] T WITH (NOLOCK)
				ON E.EventMetaId = T.EventMetaId
				AND T.UserId = @UserId
				AND T.DeletedDate IS NULL
			/*LEFT JOIN
				[dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
				ON T.TryoutId = PAM.TryoutId
				AND PAM.DeletedDate IS NULL*/
			LEFT JOIN
				[dbo].[PBTemplate] PTM WITH(NOLOCK) 
				ON PTM.PBTemplateId = E.ProgramTemplateId 
				AND PTM.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[UserSurvey] US WITH (NOLOCK)
				ON US.SurveyId = E.SurveyId
				AND US.EventMetaId = E.EventMetaId
				AND US.UserId = @UserId
				AND US.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[OrgPlayer] OP 
				ON OP.UserId = @UserId 
				AND OP.OrganizationId = @OwnerOrganizationId 
				AND OP.DeletedDate IS NULL
			LEFT JOIN
				UserInfo CR ON CR.UserId = E.CreatedBy AND CR.DeletedDate IS NULL
			LEFT JOIN
				UserInfo U ON U.UserId = E.UpdatedBy AND U.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[EventPayment] EP WITH (NOLOCK)
				ON E.EventMetaId = EP.EventMetaId
				AND EP.PaidBy=@UserID
				AND ISNULL(EP.IsReversed,0) = 0
			LEFT JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId
				--AND PS.LookUpName = 'paid'
			LEFT JOIN
				[dbo].[Reservation] RV WITH (NOLOCK)
				ON RV.ReservationId = E.ReservationId
			LEFT JOIN
				[dbo].[Station] ST
				ON ST.StationId = RV.StationId	
				/*(SELECT EP.*
				FROM
					[dbo].[EventPayment] EP WITH (NOLOCK)
				INNER JOIN
					[dbo].[PaymentStatus] PS WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					PS.LookUpName = 'paid'
					AND EP.PaidBy=@UserID
					) EP
				ON E.EventMetaId = EP.EventMetaId*/
			WHERE 
				E.EventMetaId = @EventMetaId
				AND E.DeletedDate IS NULL;
				
			SELECT T.*, L.LocationName, L.Notes, L.Url, L.Street1, L.Street2, L.City, SP.StateName AS State
				, C.CountryName AS Country, L.ZipCode
				, CAST((CASE WHEN T.IsTeamEvent = 1 AND EXISTS (SELECT 1 FROM OrgSeasonTeamRoster OSR INNER JOIN OrgPlayer OP ON OSR.PlayerId = OP.PlayerId WHERE OSR.SeasonTeamId = T.SeasonTeamId AND OP.UserId = @UserId) THEN 1 ELSE 0 END) AS BIT) AS IsMyTeamEvent
			FROM #TmpEventMeta T
			LEFT JOIN 
				[Location] L WITH (NOLOCK)
				ON L.LocationId = T.LocationId
				AND L.DeletedDate IS NULL
			LEFT JOIN 
				[dbo].[Country] C 
				ON L.CountryId = C.CountryId
			LEFT JOIN 
				[dbo].[StateProvince] SP 
				ON L.StateId = SP.StateId
				AND L.CountryId = SP.CountryId 
				AND C.CountryId = SP.CountryId	

			DROP TABLE #TmpEventMeta
			
		END;
		END;
		
		
		
		
		/*-- if event is from series individual event group
		IF (SELECT IsSeriesIndividual FROM #TmpEventMeta) = 1
		BEGIN
			UPDATE 
				T
			SET
				T.PaidForEvent = 1
			FROM
				#TmpEventMeta T
			INNER JOIN
				EventPaymentDtl EPD
				ON EPD.EventMetaId = T.EventMetaId
			INNER JOIN
				EventPayment EP
				ON EP.EventPaymentId = EPD.EventPaymentId
			INNER JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId
			WHERE
				EP.PaidBy = @UserId
				AND PS.LookupName = 'paid';			
		END;*/
		
		EXEC [dbo].[sp.EventMeta.GetChildList]
		@EventMetaId  = @EventMetaId
		,@UserId = @UserId
		,@TimeZoneIdentifier = @TimeZoneIdentifier
		,@ShowAll  = 1
		,@PageSize = 1
		,@PageNumber = 1
		
		-- getting invitees
		EXEC [dbo].[sp.EventInvitees.Get]
		@EventMetaId = @EventMetaId
		,@RequestingUserId = @UserId
		,@HasAccess = @HasAccess
		
		
		
		IF @HasAccess = 1 
			SET @IsSystemRequest = 1
		ELSE
			SET @IsSystemRequest = 0
		
		EXEC [dbo].[sp.DiscountAppliedToEvents.Get]
		@EventMetaId = @EventMetaId 
		,@RequestingUserId = @UserId
		,@IsSystemRequest  = @IsSystemRequest
		,@ShowAll = 1
		
	END
END
