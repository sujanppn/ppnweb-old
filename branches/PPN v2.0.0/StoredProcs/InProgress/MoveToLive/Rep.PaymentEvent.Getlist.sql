

/* This procedure is used to get list of  Events and check the amount to be transact between PPN and Organization
Created by:      RAJ SILWAL
Created Date:    30-Dec-2015
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

	EXEC [dbo].[Rep.PaymentEvent.Getlist]
	@StartDate ='10/1/2016'
	,@EndDate = '10/30/2016'
	,@SearchText = ''
	,@OrganizationId = 2
	,@RequestingUserId	= 3
	,@Field 	= ''
	,@Dir	= ''
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 20
	,@ShowAll  = 1
	,@TimeZoneIdentifier= "345"
	
	
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[Rep.PaymentEvent.Getlist]
(
	
	@StartDate DATETIME
	,@EndDate DATETIME
	,@SearchText	VARCHAR(100) = ''
	,@OrganizationId	INT=NULL
	,@TimeZoneIdentifier NVARCHAR(100) = 'Central Standard Time'
	,@RequestingUserId	INT
	,@Field 	VARCHAR(40)
	,@Dir		VARCHAR(5)
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;
	--==time zone checking
	--SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	 SELECT @TimeZoneIdentifier=TimeZone FROM OrganizationInfo WHERE OrganizationId=@organizationId;

	--print @TimeZoneIdentifier
	-- for Sorting purpose only
	-- creating Temp table for sorting

	CREATE TABLE #Tmp_Events
	(
		RowNumber1 INT
		,EventMetaId BIGINT
		,StartDate DATETIME
		,EndDate DATETIME
		,StartDateWithTimeZone DATETIME
		,EndDateWithTimeZone DATETIME
		,TimeZoneDisplayName VARCHAR(500)
		,EventTitle VARCHAR(100)
		,ProgramTemplateId INT
		,Location VARCHAR(1000)
		,FeeAmount VARCHAR(15)
		/*,CollectedAmount VARCHAR(15)
		,PaymentCancelCharge VARCHAR(15)
		,CashNChequeCharge VARCHAR(15)*/
		,PPNToOrgAmount VARCHAR(15)
		,CashNChequeCharge VARCHAR(15)
		,NetPPNToOrgAmount VARCHAR(15)
		,SignedUp INT
		,InWaitingList INT
		,Interested INT
		,DidNotPay INT
		,ScheduledBy VARCHAR(500)
		,Coaches VARCHAR(MAX)
		,SeatsAvailable INT
		,OrganizationName VARCHAR(500)
		,SeasonName VARCHAR(500)
	);
	
	CREATE TABLE #Tmp_EventMeta
	(
		EventMetaId BIGINT
		,StartDate DATETIME
		,EndDate DATETIME
		,StartDateWithTimeZone DATETIME
		,EndDateWithTimeZone DATETIME
		,TimeZoneDisplayName VARCHAR(500)
		,EventTitle VARCHAR(100)
		,ProgramTemplateId INT
		,Location VARCHAR(1000)
		,FeeAmount NUMERIC(15,2)
		/*,CollectedAmount NUMERIC(15,2)
		,PaymentCancelCharge NUMERIC(15,2)*/
		,PPNToOrgAmount	NUMERIC(15,2)
		,CashNChequeCharge NUMERIC(15,2)
		,SignedUp INT
		,InWaitingList INT
		,Interested INT
		,DidNotPay INT
		,ScheduledBy VARCHAR(500)
		,Coaches VARCHAR(MAX)
		,SeatsAvailable INT
		,OrganizationName VARCHAR(500)
		,SeasonName VARCHAR(500)
	);
	
	--SELECT * INTO #Tmp_EventMeta FROM #Tmp_Events WHERE 1 = 0;
	
	--== CHECKING FOR ORGANIZATION ADMIN

	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin'

	BEGIN
	
		-- inserting into tmp table from the eventmeta table whose paid amount > 0
		INSERT INTO #Tmp_EventMeta 
		( EventMetaId, StartDate, EndDate, StartDateWithTimeZone, EndDateWithTimeZone,TimeZoneDisplayName, EventTitle
		,ProgramTemplateId, Location,FeeAmount, PPNToOrgAmount,CashNChequeCharge, SignedUp,InWaitingList
		,Interested,DidNotpay,ScheduledBy,Coaches,SeatsAvailable,OrganizationName,SeasonName)
		SELECT 
			--(ROW_NUMBER() OVER(ORDER BY EventMetaId)) AS RowNumber
			EM.EventMetaId AS EventMetaId
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.StartDate AS DATETIME) ) AS StartDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EM.EndDate AS DATETIME) ) AS EndDate
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[StartDate]) AS StartDateWithTimeZone
			,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (EM.EventTimeZone,EM.[EndDate] ) AS EndDateWithTimeZone
			,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
				WHERE a.Identifier = EM.EventTimeZone ) AS TimeZoneDisplayName
			,EM.EventTitle AS EventTitle
			,EM.ProgramTemplateId As ProgramTemplateId
			,([dbo].[Fn.EventLocation.Get](EM.EventMetaId)) AS Location
			,ISNULL(EM.FeeAmount,0) AS FeeAmount
			,ISNULL((SELECT SUM(ISNULL(EP.NetPayAmt,0) + ISNULL(EP.OrgCommission,0) - ISNULL(R.RefundedAmount,0))
								FROM
									[dbo].[EventPayment] EP WITH (NOLOCK)
								INNER JOIN
									[dbo].[PaymentStatus] PS WITH (NOLOCK)
									ON EP.PaymentStatusId= PS.PaymentStatusID
								LEFT JOIN
									(SELECT  EP1.EventPaymentId, SUM(ER.RefundedAmount) AS RefundedAmount
									FROM	
										EventPaymentRefund ER
									INNER JOIN
										EventPayment EP1
										ON EP1.EventPaymentId = ER.EventPaymentId
									GROUP BY EP1.EventPaymentId) R
									ON EP.EventPaymentId = R.EventPaymentId
								WHERE
									EP.EventMetaId=EM.EventMetaId
									AND	PS.LookUpName IN ('paid','partiallyrefunded','refunded')
									AND EP.PaymentMethodSystemName = 'creditcard'),0) AS PPNToOrgAmount
			,ISNULL((SELECT ISNULL(SUM(ISNULL(EP.TransactionFee,0) - ISNULL(EP.OrgCommission,0)),0)
									FROM
										[dbo].[EventPayment] EP WITH (NOLOCK)
									INNER JOIN
										[dbo].[PaymentStatus] PS WITH (NOLOCK)
										ON EP.PaymentStatusId= PS.PaymentStatusID
									WHERE
										EP.EventMetaId=EM.EventMetaId
									AND	PS.LookUpName IN ('refunded', 'partialrefunded','paid','pending')
									AND EP.PaymentMethodSystemName = 'cashcheck'),0) AS CashNChequeCharge
									
								
			/*,(SELECT ISNULL(SUM(ISNULL(EP1.NetPayAmt,0) + ISNULL(EP1.OrgCommission,0)),0) 
					FROM [dbo].[EventPayment] EP1 INNER JOIN PaymentStatus PS1 ON EP1.PaymentStatusId=PS1.PaymentStatusId
					 WHERE EP1.EventMetaId=EM.EventMetaId AND PS1.LookUpName = 'paid' AND EP1.PaymentMethodSystemName = 'CreditCard')
				+ (SELECT ISNULL(SUM(ISNULL(EP1.NetPayAmt,0) + ISNULL(EP1.OrgCommission,0)),0) 
					FROM [dbo].[EventPayment] EP1 INNER JOIN PaymentStatus PS1 ON EP1.PaymentStatusId=PS1.PaymentStatusId
					 WHERE EP1.EventMetaId=EM.EventMetaId AND PS1.LookUpName = 'partiallyrefunded' AND EP1.PaymentMethodSystemName = 'CreditCard' 
					 AND (EP1.CheckOutPrice - EP1.RefundedAmount) >= (EP1.TransactionFee + EP1.CreditCardFee))  AS CollectedAmount
			  
			,(SELECT ISNULL(SUM(ISNULL(EP1.TransactionFee,0) + ISNULL(EP1.CreditCardFee,0)),0) 
					FROM [dbo].[EventPayment] EP1 INNER JOIN PaymentStatus PS1 ON EP1.PaymentStatusId=PS1.PaymentStatusId
					 WHERE EP1.EventMetaId=EM.EventMetaId AND PS1.LookUpName = 'refunded' AND EP1.PaymentMethodSystemName = 'CreditCard' )
				+(SELECT ISNULL(SUM(ISNULL(EP1.TransactionFee,0) + ISNULL(EP1.CreditCardFee,0)),0) 
					FROM [dbo].[EventPayment] EP1 INNER JOIN PaymentStatus PS1 ON EP1.PaymentStatusId=PS1.PaymentStatusId
					 WHERE EP1.EventMetaId=EM.EventMetaId AND PS1.LookUpName = 'partiallyrefunded' AND EP1.PaymentMethodSystemName = 'CreditCard' 
					 AND (EP1.CheckOutPrice - EP1.RefundedAmount) < (EP1.TransactionFee + EP1.CreditCardFee)) AS PaymentCancelCharge
			,(SELECT SUM(ISNULL(EP1.TransactionFee,0)) - SUM(ISNULL(EP1.OrgCommission,0))
				FROM [dbo].[EventPayment] EP1 WITH (NOLOCK) INNER JOIN PaymentStatus PS1 ON EP1.PaymentStatusId=PS1.PaymentStatusId
				WHERE EP1.EventMetaId=EM.EventMetaId 
				AND EP1.PaymentMethodSystemName IN ('Cashcheck')) AS CashNChequeCharge*/
			  
			,(SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=EM.EventMetaId and IsSignUped = 1 ) AS SignedUp
			,(SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=EM.EventMetaId and IsInWaitingList = 1
			 AND IsSignUped = 0 AND AcceptEvent=0) AS InWaitingList
			,(SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=EM.EventMetaId and IsInterested = 1 
			 AND IsSignUped = 0 AND AcceptEvent=0) AS Interested
			,((SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=EM.EventMetaId and IsSignUped = 1 ) -
			  (SELECT COUNT(1)FROM [dbo].[EventPayment] EP INNER JOIN PaymentStatus PS ON EP.PaymentStatusId=PS.PaymentStatusId
			  INNER JOIN InviteesAttendance IA ON IA.UserId=EP.PaidBy AND IA.EventMetaId= EP.EventMetaId
			  WHERE EP.EventMetaId=EM.EventMetaId AND PS.LookUpName='paid' AND IA.IsSignUped=1)) AS DidNotPay
			,UI.FullName AS ScheduledBy
			,ISNULL(STUFF((SELECT ','+UI.FullName FROM EventCoach EC INNER JOIN OrganizationCoach OC 
					ON EC.CoachId=OC.CoachId
					INNER JOIN VW_UserProfile UI ON
					OC.UserId=UI.UserId
					WHERE EC.EventMetaId=EM.EventMetaId
				FOR XML PATH('')),1,1,''),'') AS Coaches
			,CASE WHEN (EM.MaxMemberAllowed - (SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=EM.EventMetaId and IsSignUped = 1 ))<0 THEN 
			 0 ELSE (EM.MaxMemberAllowed - (SELECT COUNT(1) FROM [dbo].[InviteesAttendance] WITH (NOLOCK) WHERE EventMetaId=EM.EventMetaId and IsSignUped = 1 )) END
			 AS SeatsAvailable
			, OI.OrganizationName AS OrganizationName
			, OS.SeasonName AS SeasonName
	
		FROM 
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN [dbo].[VW_UserProfile] UI
			ON EM.CreatedBy= UI.UserId
		LEFT JOIN 
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON EM.OwnerOrganizationId = OI.OrganizationId
		LEFT JOIN
			[dbo].[OrgSeason] OS WITH (NOLOCK)
			ON OS.SeasonId = EM.SeasonId
		WHERE

			(ISNULL(@OrganizationId,0) = 0 OR OwnerOrganizationId = @OrganizationId)
			--AND ProgramTypeCode IN ('TRYOUT','EVALUATION')
			AND ([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(StartDate AS DATETIME) )  BETWEEN @StartDate AND @EndDate
				OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EndDate AS DATETIME) )  BETWEEN @StartDate AND @EndDate
				OR @StartDate BETWEEN [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(StartDate AS DATETIME) ) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(StartDate AS DATETIME) )
				OR @EndDate BETWEEN [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(StartDate AS DATETIME) )  AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (@TimeZoneIdentifier,CAST(EndDate AS DATETIME) ) )
			AND (EventTitle LIKE '%'+@SearchText+'%')
			AND (FeeAmount > 0)
			AND EM.DeletedDate IS NULL
	END

	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #Tmp_Events (RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle,ProgramTemplateId,FeeAmount
									, PPNToOrgAmount,CashNChequeCharge,NetPPNToOrgAmount, SignedUp,InWaitingList,Interested,ScheduledBy,Coaches,SeatsAvailable,DidNotpay
									,StartDateWithTimeZone,EndDateWithTimeZone,TimeZoneDisplayName,OrganizationName,SeasonName)
									SELECT 
									(ROW_NUMBER() OVER( ORDER BY '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'EventMetaId' ELSE 
									(CASE WHEN @Field = 'NetPPNToOrgAmount' THEN 'PPNToOrgAmount' ELSE @Field END)  END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) +
									')) AS RowNumber1, EventMetaId, StartDate,EndDate,Location, EventTitle,ProgramTemplateId,''$ ''+CONVERT(VARCHAR(15),FeeAmount)
									, ''$ '' + CONVERT(VARCHAR(15),PPNToOrgAmount)
									, ''$ '' + CONVERT(VARCHAR(15),CashNChequeCharge)									
									, ''$ '' + CONVERT(VARCHAR(15),(PPNToOrgAmount - CashNChequeCharge))
									,SignedUp,InWaitingList,Interested,ScheduledBy,Coaches,SeatsAvailable,DidNotpay
									,StartDateWithTimeZone,EndDateWithTimeZone,TimeZoneDisplayName,OrganizationName,SeasonName
									FROM #Tmp_EventMeta '
										 

	--print @sql
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
			@SQL
		
		
	
	
			
	SELECT * FROM #Tmp_Events
	WHERE 
	(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	order by RowNumber1
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_Events

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	
	SELECT '$ ' +CONVERT(VARCHAR(15),ISNULL(SUM(PPNToOrgAmount),0)) AS TotalPPNToOrgAmount,
		'$ ' +CONVERT(VARCHAR(15),ISNULL(SUM(PPNToOrgAmount),0)- ISNULL(SUM(CashNChequeCharge),0) ) AS TotalNetPPNToOrgAmount
		FROM #Tmp_EventMeta
	DROP TABLE #Tmp_EventMeta;
	DROP TABLE #Tmp_Events;
	
	
END;