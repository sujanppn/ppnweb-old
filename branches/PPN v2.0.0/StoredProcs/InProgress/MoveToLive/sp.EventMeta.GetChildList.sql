
/* THIS PROCEDURE IS USED TO GET LIST OF CHILD EVENTS
Created by:      Manoj Kumar Shrestha
Created Date:    15-Dec-2016
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

EXEC [dbo].[sp.EventMeta.GetChildList]
@EventMetaId  = 4381
,@UserId = 335
,@TimeZoneIdentifier = '345'
,@ShowAll  = 1

*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.EventMeta.GetChildList]
(
	@EventMetaId BIGINT = 0
	,@UserId 	INT = 0
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@PageNumber INT = 1
	,@PageSize INT = 1
	,@ShowAll INT = 1
	
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @ParentEventId BIGINT
	
	
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	
	-- get the parentEventId of Event
	SELECT @ParentEventId = E.ParentEventId
	FROM
		[dbo].[EventMeta] E WITH (NOLOCK)
	WHERE
		E.EventMetaId = @EventMetaId;
		
	
	-- 
	CREATE TABLE #Tmp_ChildEvent
	(EventMetaId BIGINT, EventTitle VARCHAR(500), StartDate DATETIME, EndDate DATETIME,
	StartDateWithTimeZone DATETIME,EndDateWithTimeZone DATETIME,	EventFee NUMERIC(12,2)
	, PaidForEvent BIT, PaymentStatusLookupName VARCHAR(100), PaymentStatusName VARCHAR(100),
	PaidDate DATETIME, EventAcceptedFlag BIT, SignUpDate DATETIME, AcceptType VARCHAR(2)
	, WillPayByCash INT,QuotaLimitReached BIT,MaxMemberAllowed INT, IsSignUpRequired BIT,SignupCount INT);
	
	-- 
	IF ISNULL(@ParentEventId ,0) = 0
	BEGIN
		SET @ParentEventId  = @EventMetaId;		
	END
	
	/* in case of singlefeeforGroupEvent Every time parentEventId will be inserted into Eventpayment and selected 
		payment is inserted into eventpaymentdtl table*/
	IF EXISTS(SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @ParentEventId and SingleFeeForGroupEvent = 1)
	BEGIN
		-- GET THE MAIN PARENT EVENT.
		INSERT INTO #Tmp_ChildEvent (EventMetaId, EventTitle, StartDate, EndDate,StartDateWithTimeZone
			,EndDateWithTimeZone,EventFee,PaidForEvent,PaymentStatusLookupName, PaymentStatusName
			, PaidDate, EventAcceptedFlag,SignUpDate,AcceptType,WillPayByCash, QuotaLimitReached
			,MaxMemberAllowed,IsSignUpRequired,SignupCount)
		SELECT E.EventMetaId AS EventMetaId
			, E.EventTitle AS EventTitle
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
			
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
			, E.FeeAmount AS EventFee
			,CAST( (CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END)  AS BIT) AS PaidForEvent
			,PS.LookUpName
			,PS.PaymentStatusName
			, EP.PaidDate AS PaidDate
			, (CASE WHEN ISNULL(IA.AcceptEvent,0) > 0 THEN IA.AcceptEvent ELSE  ISNULL(IA.IsSignUped,0) END)   AS EventAcceptedFlag
			, IA.SignUpdate AS SignUpdate
			,(CASE WHEN IA.IsSignuped = 1 OR IA.AcceptEvent = 1 THEN 'S'
						WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I'
						ELSE '' END) AS AcceptType
			,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
			,CAST((CASE WHEN ISNULL(E.WaitingListAllowed,0)= 0 THEN 0 ELSE (CASE WHEN ISNULL(E.MaxMemberAllowed,1000) > (SELECT COUNT(*) FROM InviteesAttendance WITH (NOLOCK) WHERE EventMetaId = E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL) THEN 0 ELSE 1 END)
			END) AS BIT) AS QuotaLimitReached
			,E.MaxMemberAllowed AS MaxMemberAllowed
			,E.IsSignUpRequired AS IsSignUpRequired
			--******
			,ISNULL((SELECT  COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
					INNER JOIN
						UserInfo UI
						ON UI.UserId = IA.UserId
					 LEFT JOIN
						VWTerminatedUser VTU
						ON IA.UserId = VTU.UserId
						AND VTU.OrganizationId = E.OwnerOrganizationId
				WHERE 
				IA.EventMetaId = E.EventMetaId 
				AND (IA.IsSignuped = 1  OR IA.AcceptEvent = 1 )
				AND VTU.OrgUserStatusId IS NULL
				AND UI.DeletedDate IS NULL
				AND IA.DeletedDate IS NULL),0) AS SignupCount
			--*******
		FROM
			[dbo].[EventMeta] E WITH (NOLOCK)
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON IA.EventMetaId = E.EventMetaId
			AND IA.UserId = @UserId
			AND IA.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[EventUnSubscribe] ES WITH (NOLOCK)
			ON ES.EventMetaId = E.EventMetaId
			AND ES.UserId = @UserId
			AND ES.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[EventPayment] EP WITH (NOLOCK)
			ON EP.EventMetaId = E.EventMetaId
			AND EP.PaidBy = @UserId
		LEFT JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE
			E.EventMetaId =  @ParentEventId
			AND ES.EventUnSubscribeId IS NULL;
	END
	ELSE
	BEGIN
		/* in case also Every time parentEventId will be inserted into Eventpayment and selected 
		payment is inserted into eventpaymentdtl table*/
		--======== IF Event is from series individual group ============ BUT NOT CHECK SINGLE PAYMENT FOR GROUP EVENT ====
		IF EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId AND ParentEventId IS NOT NULL)
		 OR EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE ParentEventId = @EventMetaId)
		BEGIN
			-- GET THE MAIN PARENT EVENT.
			INSERT INTO #Tmp_ChildEvent (EventMetaId, EventTitle, StartDate, EndDate,StartDateWithTimeZone
			,EndDateWithTimeZone,EventFee,PaidForEvent,PaymentStatusLookupName, PaymentStatusName
				, PaidDate, EventAcceptedFlag,SignUpDate,AcceptType,WillPayByCash, QuotaLimitReached
				,MaxMemberAllowed,IsSignUpRequired,SignupCount)
			SELECT E.EventMetaId AS EventMetaId
				, E.EventTitle AS EventTitle
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
				
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
				, E.FeeAmount AS EventFee
				,CAST( (CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END)  AS BIT) AS PaidForEvent
				,PS.LookUpName
				,PS.PaymentStatusName
				, EP.PaidDate AS PaidDate
				, (CASE WHEN ISNULL(IA.AcceptEvent,0) > 0 THEN IA.AcceptEvent ELSE  ISNULL(IA.IsSignUped,0) END)   AS EventAcceptedFlag
				, IA.SignUpdate AS SignUpdate
				,(CASE WHEN IA.IsSignuped = 1 OR IA.AcceptEvent = 1 THEN 'S'
							WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I'
							ELSE '' END) AS AcceptType
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
				,CAST((CASE WHEN ISNULL(E.WaitingListAllowed,0)= 0 THEN 0 ELSE (CASE WHEN ISNULL(E.MaxMemberAllowed,1000) > (SELECT COUNT(*) FROM InviteesAttendance WITH (NOLOCK) WHERE EventMetaId = E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL) THEN 0 ELSE 1 END)
				END) AS BIT) AS QuotaLimitReached
				,E.MaxMemberAllowed AS MaxMemberAllowed
				,E.IsSignUpRequired AS IsSignUpRequired
				--******
				,ISNULL((SELECT  COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
						INNER JOIN
							UserInfo UI
							ON UI.UserId = IA.UserId
						 LEFT JOIN
							VWTerminatedUser VTU
							ON IA.UserId = VTU.UserId
							AND VTU.OrganizationId = E.OwnerOrganizationId
					WHERE 
					IA.EventMetaId = E.EventMetaId 
					AND (IA.IsSignuped = 1  OR IA.AcceptEvent = 1 )
					AND VTU.OrgUserStatusId IS NULL
					AND UI.DeletedDate IS NULL
					AND IA.DeletedDate IS NULL),0) AS SignupCount
			FROM
				[dbo].[EventMeta] E WITH (NOLOCK)
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON IA.EventMetaId = E.EventMetaId
				AND IA.UserId = @UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[EventUnSubscribe] ES WITH (NOLOCK)
				ON ES.EventMetaId = E.EventMetaId
				AND ES.UserId = @UserId
				AND ES.DeletedDate IS NULL
			/*LEFT JOIN
				[dbo].[EventPayment] EP WITH (NOLOCK)
				ON EP.EventMetaId = E.EventMetaId
				AND EP.PaidBy = @UserId*/
			LEFT JOIN
				(SELECT EP1.EventPaymentId, EPD.EventMetaId, EP1.PaymentMethodSystemName, EP1.PaymentStatusId, EP1.EventMetaId AS ParentEventId
					,EP1.TransactionFee, EP1.CreditCardFee, EP1.CheckOutPrice, EP1.NetPayAmt, EP1.DiscountAmount
					,EP1.PaidDate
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
			WHERE
				E.EventMetaId =  @ParentEventId
				AND ES.EventUnSubscribeId IS NULL;
		END;
		ELSE -- SINGLE EVENT (NOT PART OF SERIES GROUP)
		BEGIN
			-- GET THE MAIN PARENT EVENT.
			INSERT INTO #Tmp_ChildEvent (EventMetaId, EventTitle, StartDate, EndDate,StartDateWithTimeZone
			,EndDateWithTimeZone,EventFee,PaidForEvent,PaymentStatusLookupName, PaymentStatusName
				, PaidDate, EventAcceptedFlag,SignUpDate,AcceptType,WillPayByCash, QuotaLimitReached
				,MaxMemberAllowed,IsSignUpRequired,SignupCount)
			SELECT E.EventMetaId AS EventMetaId
				, E.EventTitle AS EventTitle
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
				
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
				,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
				, E.FeeAmount AS EventFee
				,CAST( (CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END)  AS BIT) AS PaidForEvent
				/*,CAST( (CASE WHEN EP2.EventMetaId IS NOT NULL THEN (CASE WHEN PS1.LookUpName = 'paid' THEN 1 ELSE 0 END) ELSE		
					(CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END) END) AS BIT) AS PaidForEvent*/
				,PS.LookUpName
				,PS.PaymentStatusName
				, EP.PaidDate AS PaidDate
				, (CASE WHEN ISNULL(IA.AcceptEvent,0) > 0 THEN IA.AcceptEvent ELSE  ISNULL(IA.IsSignUped,0) END)   AS EventAcceptedFlag
				, IA.SignUpdate AS SignUpdate
				,(CASE WHEN IA.IsSignuped = 1 OR IA.AcceptEvent = 1 THEN 'S'
							WHEN IA.IsInWaitingList = 1 THEN 'W'
							WHEN IA.IsInterested = 1 THEN 'I'
							ELSE '' END) AS AcceptType
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
				,CAST((CASE WHEN ISNULL(E.WaitingListAllowed,0)= 0 THEN 0 ELSE (CASE WHEN ISNULL(E.MaxMemberAllowed,1000) > (SELECT COUNT(*) FROM InviteesAttendance WITH (NOLOCK) WHERE EventMetaId = E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL) THEN 0 ELSE 1 END)
				END) AS BIT) AS QuotaLimitReached
				,E.MaxMemberAllowed AS MaxMemberAllowed
				,E.IsSignUpRequired AS IsSignUpRequired
				--******
				,ISNULL((SELECT  COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
						INNER JOIN
							UserInfo UI
							ON UI.UserId = IA.UserId
						 LEFT JOIN
							VWTerminatedUser VTU
							ON IA.UserId = VTU.UserId
							AND VTU.OrganizationId = E.OwnerOrganizationId
					WHERE 
					IA.EventMetaId = E.EventMetaId 
					AND (IA.IsSignuped = 1  OR IA.AcceptEvent = 1 )
					AND VTU.OrgUserStatusId IS NULL
					AND UI.DeletedDate IS NULL
					AND IA.DeletedDate IS NULL),0) AS SignupCount
			FROM
				[dbo].[EventMeta] E WITH (NOLOCK)
			LEFT JOIN
				[dbo].[InviteesAttendance] IA WITH (NOLOCK)
				ON IA.EventMetaId = E.EventMetaId
				AND IA.UserId = @UserId
				AND IA.DeletedDate IS NULL
			LEFT JOIN
				[dbo].[EventUnSubscribe] ES WITH (NOLOCK)
				ON ES.EventMetaId = E.EventMetaId
				AND ES.UserId = @UserId
				AND ES.DeletedDate IS NULL
			/*LEFT JOIN
				(SELECT EPD.EventMetaId, EP1.PaidDate, EP1.PaymentStatusId, EP1.PaymentMethodSystemName
				FROM
					EventPayment EP1
				INNER JOIN
					EventPaymentDtl EPD
					ON EP1.EventPaymentId = EPD.EventPaymentId
				WHERE
					 EP1.PaidBy = @UserId) EP
				ON EP.EventMetaId = E.EventMetaId
			LEFT JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId*/
			LEFT JOIN
				[dbo].[EventPayment] EP WITH (NOLOCK)
				ON EP.EventMetaId = E.EventMetaId
				AND EP.PaidBy = @UserId
			LEFT JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON EP.PaymentStatusId = PS.PaymentStatusId
			WHERE
				E.EventMetaId =  @ParentEventId
				AND ES.EventUnSubscribeId IS NULL;
		END;
	END;
	
	
	IF EXISTS(SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @ParentEventId 
					and ISNULL(SingleFeeForGroupEvent,0) = 0)
		AND (EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE EventMetaId = @EventMetaId AND ParentEventId IS NOT NULL)
			OR EXISTS (SELECT 1 FROM [dbo].[EventMeta] WITH (NOLOCK) WHERE ParentEventId = @EventMetaId))
	BEGIN
		-- get list of all child event
		INSERT INTO #Tmp_ChildEvent (EventMetaId, EventTitle, StartDate, EndDate,StartDateWithTimeZone
		,EndDateWithTimeZone,  EventFee,PaidForEvent,PaymentStatusLookupName, PaymentStatusName
			, PaidDate, EventAcceptedFlag,SignUpDate,AcceptType,WillPayByCash ,QuotaLimitReached
			,MaxMemberAllowed,IsSignUpRequired,SignupCount)
		SELECT E.EventMetaId AS EventMetaId
			, E.EventTitle AS EventTitle
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
			
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone

			, E.FeeAmount AS EventFee
			,CAST( (CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END)  AS BIT) AS PaidForEvent
			,PS.LookupName
			,PS.PaymentStatusName
			, EP.PaidDate AS PaidDate
			, (CASE WHEN ISNULL(IA.AcceptEvent,0) > 0 THEN IA.AcceptEvent ELSE  ISNULL(IA.IsSignUped,0) END)   AS EventAcceptedFlag
			, IA.SignUpdate AS SignUpdate
			,(CASE WHEN IA.IsSignuped = 1 OR IA.AcceptEvent = 1 THEN 'S'
						WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I'
						ELSE '' END) AS AcceptType
			,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
			,CAST((CASE WHEN ISNULL(E.WaitingListAllowed,0)= 0 THEN 0 ELSE (CASE WHEN ISNULL(E.MaxMemberAllowed,1000) > (SELECT COUNT(*) FROM InviteesAttendance WITH (NOLOCK) WHERE EventMetaId = E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL) THEN 0 ELSE 1 END)
			END) AS BIT) AS QuotaLimitReached
			,E.MaxMemberAllowed AS MaxMemberAllowed
			,E.IsSignUpRequired AS IsSignUpRequired
			--******
			,ISNULL((SELECT  COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
					INNER JOIN
						UserInfo UI
						ON UI.UserId = IA.UserId
					 LEFT JOIN
						VWTerminatedUser VTU
						ON IA.UserId = VTU.UserId
						AND VTU.OrganizationId = E.OwnerOrganizationId
				WHERE 
				IA.EventMetaId = E.EventMetaId 
				AND (IA.IsSignuped = 1  OR IA.AcceptEvent = 1 )
				AND VTU.OrgUserStatusId IS NULL
				AND UI.DeletedDate IS NULL
				AND IA.DeletedDate IS NULL),0) AS SignupCount
		FROM
			[dbo].[EventMeta] E WITH (NOLOCK)
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON IA.EventMetaId = E.EventMetaId
			AND IA.UserId = @UserId
			AND IA.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[EventUnSubscribe] ES WITH (NOLOCK)
			ON ES.EventMetaId = E.EventMetaId
			AND ES.UserId = @UserId
			AND ES.DeletedDate IS NULL
		LEFT JOIN
			(SELECT EP1.EventPaymentId, EPD.EventMetaId, EP1.PaymentMethodSystemName, EP1.PaymentStatusId, EP1.EventMetaId AS ParentEventId
				,EP1.TransactionFee, EP1.CreditCardFee, EP1.CheckOutPrice, EP1.NetPayAmt, EP1.DiscountAmount
				,EP1.PaidDate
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
		WHERE
			E.ParentEventId = @ParentEventId
			AND ES.EventUnSubscribeId IS NULL;
	
	END;
	ELSE
	BEGIN
		-- get list of all child event
		INSERT INTO #Tmp_ChildEvent (EventMetaId, EventTitle, StartDate, EndDate,StartDateWithTimeZone
		,EndDateWithTimeZone,  EventFee,PaidForEvent,PaymentStatusLookupName, PaymentStatusName
			, PaidDate, EventAcceptedFlag,SignUpDate,AcceptType,WillPayByCash ,QuotaLimitReached
			,MaxMemberAllowed,IsSignUpRequired,SignupCount)
		SELECT E.EventMetaId AS EventMetaId
			, E.EventTitle AS EventTitle
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[StartDate] ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,E.[EndDate] ) AS EndDate
			
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone

			, E.FeeAmount AS EventFee
			,CAST( (CASE WHEN PS.LookUpName = 'paid' THEN 1 ELSE 0 END)  AS BIT) AS PaidForEvent
			,PS.LookUpName
			,PS.PaymentStatusName
			, EP.PaidDate AS PaidDate
			, (CASE WHEN ISNULL(IA.AcceptEvent,0) > 0 THEN IA.AcceptEvent ELSE  ISNULL(IA.IsSignUped,0) END)   AS EventAcceptedFlag
			, IA.SignUpdate AS SignUpdate
			,(CASE WHEN IA.IsSignuped = 1 OR IA.AcceptEvent = 1 THEN 'S'
						WHEN IA.IsInWaitingList = 1 THEN 'W'
						WHEN IA.IsInterested = 1 THEN 'I'
						ELSE '' END) AS AcceptType
			,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 1 ELSE 0 END)  AS WillPayByCash
			,CAST((CASE WHEN ISNULL(E.WaitingListAllowed,0)= 0 THEN 0 ELSE (CASE WHEN ISNULL(E.MaxMemberAllowed,1000) > (SELECT COUNT(*) FROM InviteesAttendance WITH (NOLOCK) WHERE EventMetaId = E.EventMetaId AND IsSignUped = 1 AND DeletedDate IS NULL) THEN 0 ELSE 1 END)
			END) AS BIT) AS QuotaLimitReached
			,E.MaxMemberAllowed AS MaxMemberAllowed
			,E.IsSignUpRequired AS IsSignUpRequired
			--******
			,ISNULL((SELECT  COUNT(*) FROM [dbo].[InviteesAttendance] IA WITH (NOLOCK)
					INNER JOIN
						UserInfo UI
						ON UI.UserId = IA.UserId
					 LEFT JOIN
						VWTerminatedUser VTU
						ON IA.UserId = VTU.UserId
						AND VTU.OrganizationId = E.OwnerOrganizationId
				WHERE 
				IA.EventMetaId = E.EventMetaId 
				AND (IA.IsSignuped = 1  OR IA.AcceptEvent = 1 )
				AND VTU.OrgUserStatusId IS NULL
				AND UI.DeletedDate IS NULL
				AND IA.DeletedDate IS NULL),0) AS SignupCount
		FROM
			[dbo].[EventMeta] E WITH (NOLOCK)
		LEFT JOIN
			[dbo].[InviteesAttendance] IA WITH (NOLOCK)
			ON IA.EventMetaId = E.EventMetaId
			AND IA.UserId = @UserId
			AND IA.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[EventUnSubscribe] ES WITH (NOLOCK)
			ON ES.EventMetaId = E.EventMetaId
			AND ES.UserId = @UserId
		LEFT JOIN
			[dbo].[EventPayment] EP WITH (NOLOCK)
			ON EP.EventMetaId = @ParentEventId
			AND EP.PaidBy = @UserId
		LEFT JOIN
			[dbo].[PaymentStatus] PS WITH (NOLOCK)
			ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE
			E.ParentEventId = @ParentEventId
			AND ES.EventUnSubscribeId IS NULL;
	END;
	
	SELECT * FROM #Tmp_ChildEvent;
	
	DROP TABLE #Tmp_ChildEvent;
	
END;
