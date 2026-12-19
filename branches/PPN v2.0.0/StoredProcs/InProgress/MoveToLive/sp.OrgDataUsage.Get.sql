/*
Created by:      Sunil Paudel
Created Date:    18-Oct-2017
Desc:            To Get Data From [dbo].[] 
Test:

EXEC [dbo].[sp.OrgDataUsage.Get]
	@OrganizationId = 0
	,@OrganizationName = 'STAR'
	,@FromDate	= '1/1/2016'
	,@ToDate 	= '10/16/2017'
	,@LicenseType	 = ''  -- 'PL' : Paid License,'TL' : Trial License, 'FL' : Free License

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 20-Dec-2017
Desc: transactionProcessing count, Active/inactive Player count, Event cancelled count selected
*/
ALTER PROCEDURE [dbo].[sp.OrgDataUsage.Get]
(
	@OrganizationId INT=NUll
	,@OrganizationName	VARCHAR(100) = ''
	,@FromDate	DATETIME=NULL
	,@ToDate 	DATETIME=NULL
	,@LicenseType	VARCHAR(10) = ''
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @IsPaidLicenseOnly BIT = 0,@IsFreeLicenseOnly BIT = 0, @IsTrialLicenseOnly BIT = 0

	IF @FromDate IS NULL
		SET @FromDate=GETUTCDATE()-365;

	IF @ToDate IS NULL
		SET  @ToDate=GETUTCDATE();
		
	-- PAID LICENSE	
	IF @LicenseType = 'PL'
		SET @IsPaidLicenseOnly = 1;
	--FREE LICENSE
	IF @LicenseType = 'FL'
		SET @IsFreeLicenseOnly = 1;
	-- TRAIL LICENSE
	IF @LicenseType = 'TL'
		SET @IsTrialLicenseOnly = 1;
	
			
	SELECT OI.OrganizationId
	INTO #Tmp_Organization
	FROM
		OrganizationInfo OI
	LEFT JOIN
		OrgLicense OL
		ON OI.OrganizationId = OL.OrganizationId
	LEFT JOIN
		LicenseType LT
		ON OL.LicenseTypeId = LT.LicenseTypeId
	WHERE
		OI.OrganizationId = (CASE WHEN @OrganizationId IS NULL OR @OrganizationId = 0 THEN OI.OrganizationId ELSE @OrganizationId END)
		AND OI.OrganizationName LIKE '%' + @OrganizationName + '%'
		AND ISNULL(LT.IsFree,1) = (CASE WHEN @IsPaidLicenseOnly = 1 THEN 0 ELSE  ISNULL(LT.IsFree,1) END)
		AND ISNULL(LT.IsFree,0) = (CASE WHEN @IsFreeLicenseOnly = 1 THEN 1 ELSE  ISNULL(LT.IsFree,0) END)
		AND ISNULL(OL.IsTrialUsed,0) = (CASE WHEN @IsTrialLicenseOnly = 1 THEN 1 ELSE  ISNULL(OL.IsTrialUsed,0) END)	
		AND ((LT.LookupName = 'enterprise' AND ISNULL(OL.EnterpriseLicensePrice,0) > 0 AND @IsPaidLicenseOnly = 1)
				OR LT.LookupName <> 'enterprise' OR @IsPaidLicenseOnly = 0)
	


------------********************************************
	;WITH PS AS (
	SELECT Row_Number() OVER (partition by US.OrganizationId, US.UserId order by US.EffectiveDate Desc) AS RowNumber,
	US.OrgUserStatusId, US.OrganizationId, US.UserId, US.UserStatusId, US.EffectiveDate,US.EffectiveToDate
	FROM 
		dbo.OrgUserStatus AS US
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = US.OrganizationId
	INNER JOIN
		UserInfo UI
		ON UI.UserId = US.UserId
	INNER JOIN
		dbo.EditionCategory EC
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
	--	US.EffectiveToDate >= @FromDate AND
			EC.ShortName ='PL' 
	--	AND US.EffectiveToDate < DATEADD(D,1,@ToDate) 
		AND US.DeletedDate IS NULL)
	SELECT 
	OrgUserStatusId, OrganizationId, UserId, UserStatusId, EffectiveDate, EffectiveToDate
	INTO #Tmp_UserStatus
	FROM PS
	WHERE RowNumber = 1;
	
	
	SELECT OrganizationId, [inactiveUserStatus] AS InactivePlayerCnt ,[releaseduserstatus] AS TerminatedPlayerCnt
	,[activeuserstatus] AS ActivePlayerCnt,[trial30daysUserstatus] AS Trial30daysCnt
	INTO #Tmp_UserStatusCnt
	FROM
	(SELECT ous.OrganizationId, CS.LookupName,ous.UserId
	FROM
		#Tmp_UserStatus OUS
	INNER JOIN
		dbo.ContractStatus CS
		ON CS.StatusId = OUS.UserStatusId) as s
    pivot
    (count(UserId)
    for lookupname in ([inactiveUserStatus],[releaseduserstatus],[activeuserstatus],[trial30daysUserstatus])
    ) AS P
	
	-- Total coaches
	SELECT OC.OrganizationId, COUNT(1) AS CoachCnt 
	INTO #Tmp_CoachCnt
	FROM
		dbo.OrganizationCoach OC
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = OC.OrganizationId
	WHERE
		OC.CreatedDate < DATEADD(D,1,@ToDate)
		AND OC.DeletedDate IS NULL
	GROUP BY
		OC.OrganizationId ;
		
	-- Total New Player
	SELECT OP.OrganizationId, COUNT(1) AS NewPlayerCnt
	INTO #Tmp_NewPlayerCnt
	FROM
		dbo.OrgPlayer OP
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = OP.OrganizationId
	WHERE
		OP.CreatedDate > @FromDate
		AND OP.CreatedDate < DATEADD(D,1,@ToDate)
		AND OP.DeletedDate IS NULL
	GROUP BY
		OP.OrganizationId ;
	
	-- Total New Coach
	SELECT C.OrganizationId, COUNT(1) AS NewCoachCnt
	INTO #Tmp_NewCoachCnt 	
	FROM
		dbo.OrganizationCoach C
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = C.OrganizationId
	WHERE
		C.CreatedDate > @FromDate
		AND C.CreatedDate < DATEADD(D,1,@ToDate)
		AND C.DeletedDate IS NULL
	GROUP BY
		C.OrganizationId ;
		
	-- Total Unique LogIn Players
	SELECT OP.OrganizationId, COUNT(1) AS PlayerLoginCnt
	INTO #Tmp_PlayerLoginCnt
	FROM
		dbo.OrgPlayer OP
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = OP.OrganizationId
	INNER JOIN
		dbo.UserInfo UI
		ON UI.UserId = OP.UserId
	WHERE
		OP.CreatedDate < DATEADD(D,1,@ToDate)
		AND UI.LastLogIn > @FromDate
		AND OP.DeletedDate IS NULL
	GROUP BY
		OP.OrganizationId ;
		
	-- Total Unique LogIn Coaches
	SELECT OC.OrganizationId, COUNT(1) AS CoachLoginCnt
	INTO #Tmp_CoachLoginCnt
	FROM
		dbo.OrganizationCoach OC
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = OC.OrganizationId
	INNER JOIN
		dbo.UserInfo UI
		ON UI.UserId = OC.UserId
	WHERE
		OC.CreatedDate < DATEADD(D,1,@ToDate)
		AND UI.LastLogIn > @FromDate
		AND OC.DeletedDate IS NULL
	GROUP BY
		OC.OrganizationId ;
		
	-- Total Event Scheduled
	SELECT EM.OwnerOrganizationId AS OrganizationId, COUNT(1) AS EventScheduledCnt
	INTO #Tmp_EventScheduledCnt
	FROM
		dbo.EventMeta EM
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = EM.OwnerOrganizationId
	WHERE
		EM.StartDate >= @FromDate
		AND EM.StartDate < DATEADD(D,1,@ToDate)
		AND EM.DeletedDate IS NULL
	GROUP BY
		EM.OwnerOrganizationId ;;
		
	-- Total Event Cancelled
	SELECT EM.OwnerOrganizationId AS OrganizationId, COUNT(1) AS EventCancelledCnt
	INTO #Tmp_EventCancelledCnt
	FROM
		dbo.EventMeta EM
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = EM.OwnerOrganizationId
	INNER JOIN
		dbo.EventStatus ES
		ON ES.EventStatusId = EM.EventStatusId
	WHERE
		ES.LookupName = 'cancelled'
		AND EM.StartDate >= @FromDate
		AND EM.StartDate < DATEADD(D,1,@ToDate)
		AND EM.DeletedDate IS NULL
	GROUP BY
		EM.OwnerOrganizationId ;
		
	--====== Email Sent =========	
	SELECT Q.OrganizationId, COUNT(1) AS EmailSentCnt
	INTO #Tmp_EmailSentCnt
	FROM 
		QueuedEmail Q
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = Q.OrganizationId
	WHERE  
		Q.SentOnUTC >= @FromDate
		AND Q.SentOnUTC < DATEADD(D,1,@ToDate)
	GROUP BY
		Q.OrganizationId ;
	
	--====== Notification Sent =========	
	SELECT N.OrganizationId, COUNT(1)  AS NotificationCnt
	INTO #Tmp_NotificationCnt
	FROM 
		Notification N
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = N.OrganizationId
	INNER JOIN
		NoticeReceiver NR
		ON N.NotificationId = NR.NotificationId
	WHERE  
		N.CreatedDate >= @FromDate
		AND N.CreatedDate < DATEADD(D,1,@ToDate)
	GROUP BY
		N.OrganizationId ;	
		
	--========= Event Payment
	SELECT EM.OwnerOrganizationId AS OrganizationId, COUNT(1) AS EventPaymentCnt
	INTO #Tmp_EventPaymentCnt
	FROM 
		EventMeta EM
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = EM.OwnerOrganizationId
	INNER JOIN
		EventPayment EP
		ON EM.EventMetaId = EP.EventMetaId
	WHERE
		EP.PaidDate >= @FromDate
		AND EP.PaidDate < DATEADD(D,1,@ToDate)
		AND EP.IsReversed IS NULL
	GROUP BY
		EM.OwnerOrganizationId ;
		
	--========= Reservation Payment
	SELECT  R.OrganizationId, COUNT(1) AS ReservationPaymentCnt
	INTO #Tmp_ReservationPaymentCnt
	FROM 
		Reservation R
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = R.OrganizationId
	INNER JOIN
		ReservationPayment RP
		ON R.ReservationId = RP.ReservationId
	WHERE
		RP.PaidDate >= @FromDate
		AND Rp.PaidDate < DATEADD(D,1,@ToDate)
	GROUP BY
		R.OrganizationId ;
	
	--========= License Payment
	SELECT  LP.OrganizationId, COUNT(1) AS LicensePaymentCnt
	INTO #Tmp_LicensePaymentCnt
	FROM 
		OrgLicensePayment LP
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = LP.OrganizationId
	WHERE
		LP.PaidDate >= @FromDate
		AND LP.PaidDate < DATEADD(D,1,@ToDate)
		AND LP.IsReversed IS NULL
	GROUP BY
		LP.OrganizationId ;
		
	--========= Membership Payment
	SELECT  OMR.OrganizationId,COUNT(1) AS MembershipPaymentCnt
	INTO #Tmp_MembershipPaymentCnt
	FROM 
		OrgMembershipRegistration OMR
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = OMR.OrganizationId
	INNER JOIN
		OrgMembershipBill OMB
		ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
	INNER JOIN
		OrgMembershipPayment OMP
		ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
	WHERE
		OMP.PaidDate >= @FromDate
		AND OMP.PaidDate < DATEADD(D,1,@ToDate)
	GROUP BY
		OMR.OrganizationId ;
		
	--======= LAST Payment Date AND Amount Of organization License
	WITH CTE AS 
	(SELECT ROW_NUMBER() OVER (PARTITION BY LP.OrganizationId ORDER BY LP.PaidDate DESC) AS RowNumber
	  , LP.OrganizationId AS OrganizationId
	   ,LP.PaidDate AS PaidDate
	   ,LP.BillTotal AS  PaidAmount
	FROM
		OrgLicensePayment LP
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = LP.OrganizationId
	WHERE
		LP.PaidDate >= @FromDate
		AND LP.PaidDate < DATEADD(D,1,@ToDate)
	)
	SELECT OrganizationId, PaidDate AS LastpaidDate, PaidAmount AS LastPaidAmount
	INTO #Tmp_LastPayment
	FROM CTE 
	WHERE RowNumber = 1
	
	--======= LAST Payment Date AND Amount Of organization License
	;WITH CTE AS 
	(SELECT ROW_NUMBER() OVER (PARTITION BY OL.OrganizationId ORDER BY LB.BillFromDate) AS RowNumber
	  , OL.OrganizationId AS OrganizationId
	   ,LB.TotalAmount AS DueAmount
	   ,LB.BillFromDate AS  DueDate
	FROM
		OrgLicense OL
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = OL.OrganizationId
	INNER JOIN
		OrgLicenseBill LB
		ON OL.OrgLicenseId =  LB.OrgLicenseId
	LEFT JOIN
		OrgLicensePaymentDtl LPD
		ON LB.OrgLicenseBillId = LPD.OrgLicenseBillId
	WHERE
		LB.BillFromDate >= @ToDate
	)
	SELECT OrganizationId, DueAmount AS NextDueAmount, DueDate AS NextDueDate
	INTO #Tmp_DuePayment
	FROM CTE 
	WHERE RowNumber = 1
	
		
	
	--========= LAST RESULT ============
	SELECT 
		OI.OrganizationId, OI.OrganizationName, OI.EmailAddress AS OrganizationEmail, OI.PhoneNumber AS OrganizationPhoneNumber
		, UP.FullName AS OwnerFullName, UP.UserEmail AS OwnerEmail , UP.PhoneNumber AS OwnerPhoneNumber
		,LT.LicenseTypeName AS LicenseTypeName
		, ISNULL(US.InactivePlayerCnt,0) AS InactivePlayerCnt, ISNULL(US.ActivePlayerCnt,0) AS ActivePlayerCnt
		, ISNULL(US.Trial30daysCnt,0) AS Trial30daysCnt, ISNULL(US.TerminatedPlayerCnt,0) AS TerminatedPlayerCnt
		, ISNULL(C.CoachCnt,0) AS CoachCnt,  ISNULL(NP.NewPlayerCnt,0) AS NewPlayerCnt
		, ISNULL(NC.NewCoachCnt,0) AS NewCoachCnt, ISNULL(PL.PlayerLoginCnt,0) AS PlayerLoginCnt
		, ISNULL(CL.CoachLogInCnt,0) AS CoachLogInCnt, ISNULL(ES.EventScheduledCnt,0) AS EventScheduledCnt
		, ISNULL(EC.EventCancelledCnt,0) AS EventCancelledCnt 
		, ISNULL(ESE.EmailSentCnt,0) AS EmailSentCnt, ISNULL(N.NotificationCnt,0) AS NotificationCnt
		,(ISNULL(EP.EventPaymentCnt,0) + ISNULL(RP.ReservationPaymentCnt,0) + ISNULL(LP.LicensePaymentCnt,0) + ISNULL(MP.MembershipPaymentCnt,0)) AS TransactionProcessCnt
		, L.LastpaidDate, L.LastpaidAmount
		, DP.NextDueDate, DP.NextDueAmount
	FROM
		OrganizationInfo OI 
	INNER JOIN
		#Tmp_Organization T
		ON T.OrganizationId = OI.OrganizationId
	INNER JOIN
		VW_UserProfile UP
		ON UP.UserId = OI.UserId
	LEFT JOIN
		OrgLicense OL
		ON OI.OrganizationId = OL.OrganizationId
	LEFT JOIN
		LicenseType LT
		ON OL.LicenseTypeId = LT.LicenseTypeId
	LEFT JOIN
		#Tmp_UserStatusCnt US
		ON OI.OrganizationId = US.OrganizationId
	LEFT JOIN
		#Tmp_CoachCnt C
		ON OI.OrganizationId = C.OrganizationId
	LEFT JOIN
		#Tmp_NewPlayerCnt NP
		ON OI.OrganizationId = NP.OrganizationId
	LEFT JOIN
		#Tmp_NewCoachCnt NC
		ON OI.OrganizationId = NC.OrganizationId
	LEFT JOIN
		#Tmp_PlayerLoginCnt PL
		ON OI.OrganizationId = PL.OrganizationId
	LEFT JOIN
		#Tmp_CoachLoginCnt CL
		ON OI.OrganizationId = CL.OrganizationId
	LEFT JOIN
		#Tmp_EventScheduledCnt ES
		ON OI.OrganizationId = ES.OrganizationId
	LEFT JOIN
		#Tmp_EventCancelledCnt EC
		ON OI.OrganizationId = EC.OrganizationId
	LEFT JOIN
		#Tmp_EmailSentCnt ESE
		ON OI.OrganizationId = ESE.OrganizationId
	LEFT JOIN
		#Tmp_NotificationCnt N
		ON OI.OrganizationId = N.OrganizationId
	LEFT JOIN
		#Tmp_EventPaymentCnt EP
		ON OI.OrganizationId = EP.OrganizationId
	LEFT JOIN
		#Tmp_ReservationPaymentCnt RP
		ON OI.OrganizationId = RP.OrganizationId
	LEFT JOIN
		#Tmp_LicensePaymentCnt LP
		ON OI.OrganizationId = LP.OrganizationId
	LEFT JOIN
		#Tmp_MembershipPaymentCnt MP
		ON OI.OrganizationId = MP.OrganizationId
	LEFT JOIN
		#Tmp_LastPayment L
		ON OI.OrganizationId = L.OrganizationId
	LEFT JOIN
		#Tmp_DuePayment DP
		ON OI.OrganizationId = DP.OrganizationId
	ORDER BY
		OI.OrganizationName ;
	
	/*SELECT OrganizationId, OrganizationName, @InactivePlayerCnt AS InactivePlayerCnt
	, @ActivePlayerCnt AS ActivePlayerCnt, @Trial30daysCnt AS Trial30daysCnt, @TerminatedPlayerCnt AS TerminatedPlayerCnt
	,@CoachCnt AS CoachCnt,  @NewPlayerCnt AS NewPlayerCnt, @NewCoachCnt AS NewCoachCnt, @PlayerLoginCnt AS PlayerLoginCnt
	, @CoachLogInCnt AS CoachLogInCnt	,@EventScheduledCnt AS EventScheduledCnt, @EventCancelledCnt AS EventCancelledCnt 
	, @EmailSentCnt AS EmailSentCnt, @NotificationCnt AS NotificationCnt
	,(@EventPaymentCnt + @ReservationPaymentCnt + @LicensePaymentCnt + @MembershipPaymentCnt) AS TransactionProcessCnt
	FROM
		OrganizationInfo OI 
	WHERE 
		OrganizationId = @OrganizationId*/
	
END;
