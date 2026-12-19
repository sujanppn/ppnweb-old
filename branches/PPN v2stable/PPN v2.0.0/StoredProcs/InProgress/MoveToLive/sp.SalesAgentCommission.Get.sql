

/* GET THE Sales Agent Commission 
Created by:      Manoj Kumar Shrestha
Created Date:    11-Jul-2017
Desc:            To Get Data From [dbo].[OrgMembershipPayment], EventPayment, ReservationPayment
Test: 
EXEC [dbo].[sp.SalesAgentCommission.Get]
	@OrganizationId = 2
	,@SalesAgentId = 918
	,@Year = 2017
	,@RequestingUserId = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.SalesAgentCommission.Get]
(
	@OrganizationId INT = 0
	,@SalesAgentId INT = 0
	,@Year   INT = 2017
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATETIME = GETUTCDATE();
	
	
	/*DECLARE Cur_Package CURSOR FOR  
	SELECT SAD.PPNPackageId, PP.LookUpName AS PackageLookupName
	INTO 
		#Tmp_PackageCommission
	FROM
		SalesAgent SA WITH (NOLOCK)
	INNER JOIN
		SalesAgentDtl SAD WITH (NOLOCK)
		ON SAD.SalesAgentId = SA.SalesAgentId
	LEFT JOIN
		PPNPackage PP WITH (NOLOCK)
		ON PP.PPNPackageId = SAD.PPNPackageId
	WHERE
		SA.OrganizationId = @OrganizationId
		AND SA.UserId = @UserId
		AND (SA.EffectiveDate BETWEEN @FromDate AND @ToDate
			OR SA.EffectiveToDate BETWEEN @FromDate AND @ToDate
			OR @FromDate BETWEEN SA.EffectiveDate AND  SA.EffectiveToDate
			OR @ToDate BETWEEN SA.EffectiveDate AND  SA.EffectiveToDate);
			
	OPEN Cur_Package 
	FETCH NEXT FROM Cur_Package INTO @PPNPackageId, @PPNpackageLookupName
	
	WHILE @@FETCH_STATUS = 0
	BEGIN
	
		IF PPNpackageLookupName = 'eventpayment'
		BEGIN 
			SELECT [dbo].[Fn.OrgCommission.PeriodicSummary.Get](2,'01/01/2016','07/10/2017','eventpayment') OrgCommission;
		END;
		
	
	
		OPEN Cur_Package 
		FETCH NEXT FROM Cur_Package INTO @PPNPackageId, @PPNpackageLookupName
	END; 
	
	CLOSE Cur_Package;
	DEALLOCATE Cur_Package;
	
	*/
	
	DECLARE @TotalMonth INT, @Cnt INT = 1
	
	CREATE TABLE #Tbl_Month
	(
		MonthNumber 	INT
	);
	
	-- IF FUTURE YEAR IS SELECTED
	IF (DATEPART(Year,getutcdate()) < @Year)
	BEGIN
		SET @TotalMonth = 0
	END;
	ELSE IF (DATEPART(Year,getutcdate()) > @Year)  -- FOR PAST YEAR DATA
	BEGIN
		SET @TotalMonth = 12;
	END;
	ELSE -- FOR CURRENT YEAR, RESULT SHOULD BE UPTO CURRENT MONTH
	BEGIN
		SET @TotalMonth = Month(getutcdate());
	END;
	
	-- INSERTING NUMBER OF MONTH (THAT SHOULD BE DISPLAYED ON REPORT)
	WHILE (@Cnt > 0 AND @Cnt <= @TotalMonth)
	BEGIN
		INSERT INTO #Tbl_Month
		(MonthNumber)
		VALUES
		(@Cnt);
		
		SET @Cnt = @Cnt + 1;
	END;
	
	-- get the agent who is active in given year
	SELECT SA.EffectiveDate, ISNULL(SA.EffectiveToDate, @CurDate) AS EffectiveToDate, SAD.CommissionPercent
	, SAD.CommissionTypeId AS PPNPackageId, CT.LookUpName AS PackageLookupName, CT.Value AS PackageName, SA.OrgSalesAgentId
	INTO 
		#Tmp_Package
	FROM
		OrgSalesAgent SA WITH (NOLOCK)
	INNER JOIN
		OrgSalesAgentDtl SAD WITH (NOLOCK)
		ON SAD.OrgSalesAgentId = SA.OrgSalesAgentId
	INNER JOIN
		CommissionType CT WITH (NOLOCK)
		ON CT.Id = SAD.CommissionTypeId
	WHERE
		SA.OrganizationId = @OrganizationId
		AND SA.SalesAgentId = @SalesAgentId
		AND @Year BETWEEN YEAR(SA.EffectiveDate) AND YEAR(ISNULL(SA.EffectiveToDate,@CurDate))
		
	--select * from #Tmp_Package
	
	-- get the agent commission month wise
	SELECT 
		C.PPNPackageId
		,C.PackageLookupName
		,C.PackageName
		, T.MonthNumber
		, DATENAME(MONTH, DATEADD( MONTH , T.MonthNumber , -1 ) ) AS MonthFullName
		,( CASE WHEN C.PackageLookupName = 'TransactionFee' THEN([dbo].[Fn.TransactionFee.PeriodicSummary.Get]
		(@OrganizationId
		, (CASE WHEN C.EffectiveDate > CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE) THEN C.EffectiveDate ELSE CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE) END)
		, (CASE WHEN C.EffectiveToDate > DATEADD(dd, -1, DATEADD(mm, 1, CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE))) THEN DATEADD(dd, -1, DATEADD(mm, 1, CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE))) ELSE C.EffectiveToDate END)
		,'all') * C.CommissionPercent/100 )
			WHEN C.PackageLookupName = 'PPNLicense' THEN
			(SELECT 
				ISNULL(SUM(OLPD.BillAmount),0) AS PPNLicense
			FROM
				OrgLicense OL
			INNER JOIN
				OrgLicenseBill OLB
				ON OL.OrgLicenseId = OLB.OrgLicenseId
			INNER JOIN
				OrgLicensePaymentDtl OLPD
				ON OLB.OrgLicenseBillId = OLPD.OrgLicenseBillId
			INNER JOIN
				OrgLicensePayment OLP
				ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId	
			INNER JOIN
				PaymentStatus PS
				ON PS.PaymentStatusId = OLP.PaymentStatusId
			WHERE
				OLP.OrganizationId = @OrganizationId
				AND OLP.PaidDate BETWEEN (CASE WHEN C.EffectiveDate > CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE) 	THEN C.EffectiveDate ELSE CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE) END)
					AND  (CASE WHEN C.EffectiveToDate > DATEADD(dd, -1, DATEADD(mm, 1, CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE))) THEN DATEADD(dd, -1, DATEADD(mm, 1, CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE))) ELSE C.EffectiveToDate END)
				AND PS.LookupName = 'paid') * C.CommissionPercent/100 END) AS AgentCommission
		, ISNULL((SELECT SUM(Amount) FROM [dbo].[OrgSalesAgentPayment] 
			WHERE 
				OrganizationId = @OrganizationId
				AND OrgSalesAgentId = C.OrgSalesAgentId
				ANd CAST(PaidDate AS DATE) BETWEEN CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE)
						AND  DATEADD(dd, -1, DATEADD(mm, 1, CAST((Str(@Year)+ RIGHT('0' + ltrim(rtrim(Str(T.MonthNumber))), 2) + '01') AS DATE)))),0) AS PaidAmount
	INTO #Tmp_PackageCommission
	FROM 
		#Tmp_Package C
	CROSS JOIN
		#Tbl_Month T
		
	select * from #Tmp_PackageCommission
		
	SELECT MonthNumber, MonthFullName
	,TransactionFee ,PPNLicense
	,PaidAmount
	FROM 
	(SELECT MonthNumber, MonthFullName, PackageLookupName, AgentCommission, PaidAmount
	FROM
		#Tmp_PackageCommission) T
	PIVOT
	(
	  SUM(AgentCommission)
	  FOR PackageLookupName
	  IN (
		[TransactionFee], [PPNLicense]
	  )
	) PivotTable
	ORDER BY MonthNumber

	/*
	SELECT SA.EffectiveDate, SA.EffectiveToDate,SA.CommissionPercent
	,(CASE WHEN SA.EffectiveDate > @FromDate THEN SA.EffectiveDate ELSE @FromDate END) AS FromDate
	,(CASE WHEN SA.EffectiveToDate > @ToDate THEN @ToDate ELSE SA.EffectiveToDate END) AS ToDate
	, SAD.PPNPackageId, PP.LookUpName AS PackageLookupName
	INTO 
		#Tmp_PackageCommission
	FROM
		SalesAgent SA WITH (NOLOCK)
	INNER JOIN
		SalesAgentDtl SAD WITH (NOLOCK)
		ON SAD.SalesAgentId = SA.SalesAgentId
	LEFT JOIN
		PPNPackage PP WITH (NOLOCK)
		ON PP.PPNPackageId = SAD.PPNPackageId
	WHERE
		SA.OrganizationId = @OrganizationId
		AND SA.UserId = @UserId
		AND (SA.EffectiveDate BETWEEN @FromDate AND @ToDate
			OR SA.EffectiveToDate BETWEEN @FromDate AND @ToDate
			OR @FromDate BETWEEN SA.EffectiveDate AND  SA.EffectiveToDate
			OR @ToDate BETWEEN SA.EffectiveDate AND  SA.EffectiveToDate);
			
			
	SELECT PackageLookupName, FromDate, ToDate, CommissionPercent
	, ([dbo].[Fn.OrgCommission.PeriodicSummary.Get](@OrganizationId, FromDate, ToDate,PackageLookupName) * CommissionPercent/100) AS AgentCommission
	FROM
		#Tmp_PackageCommission
		*/
	
END;