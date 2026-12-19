/*THIS PROCEDURE IS USED TO get PAID BILL
@Created By: Manoj Kumar Shrestha
Created Date: 27-Jun-2017
Test: 
DECLARE  @MsgType VARCHAR(20), @MsgText VARCHAR(100)
EXEC [dbo].[Lc.OrgLicensePaidBill.get]
	@OrganizationId		 = 3565
	,@FromDate = 
	,@ToDate = 
	, @RequestingUserId  = 335
	, @PageNumber = 1
	,@Pagesize = 2
	,@ShowAll =	0

SELECT @MsgType, @MsgText

*/

/*
Updated By: 	
Change Log Date:
Desc: 

*/

ALTER PROCEDURE [dbo].[Lc.OrgLicensePaidBill.get]
(
	@OrganizationId		INT = 0
	,@FromDate			DATETIME = NULL
	,@ToDate			DATETIME = NULL
	,@RequestingUserId	INT = null
	,@PageNumber 		INT = 1
	,@PageSize 			INT = 1
	,@ShowAll 			INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT, @CurDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@FromDate,'') = '' AND ISNULL(@ToDate,'') = ''
	BEGIN
		SET @FromDate = DATEADD(MM,-1, @CurDate);
		SET @ToDate = @CurDate;
	END;
	ELSE IF ISNULL(@FromDate,'') <> '' AND ISNULL(@ToDate,'') = ''
	BEGIN
		SET @ToDate = DATEADD(MM,1, @FromDate);
	END;
	ELSE IF ISNULL(@FromDate,'') =  '' AND ISNULL(@ToDate,'') <> ''
	BEGIN
		SET @FromDate = DATEADD(MM,-1, @ToDate);
	END;
	
	--==========
	SELECT ROW_NUMBER() OVER( ORDER BY OI.OrganizationName, OLB.BillFromDate DESC) AS RowNumber
		,OI.OrganizationId, OI.OrganizationName
		,LT.LicenseTypeId, LT.LicenseTypeName
		, OLB.BillFromDate, OLB.BillToDate
		, OLB.OrgLicenseBillId
		,TotalAmount AS BillAmount
		,PS.PaymentStatusId
		,PS.PaymentStatusName
	INTO #Tmp_PaidBill
	FROM
		[dbo].[OrgLicense] OL WITH (NOLOCK)
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = OL.LicenseTypeId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OL.OrganizationId
	INNER JOIN
		[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
		ON OLB.OrgLicenseId = OL.OrgLicenseId
	INNER JOIN
		[dbo].[OrgLicensePaymentDtl] OLPD WITH (NOLOCK)
		ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
	INNER JOIN
		[dbo].[OrgLicensePayment] OLP WITH (NOLOCK)
		ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON PS.PaymentStatusId = OLP.PaymentStatusId
	WHERE
		OLB.TotalAmount <> 0 
		AND OLP.PaidDate BETWEEN @FromDate AND @ToDate
		AND OI.OrganizationId = CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OI.OrganizationId ELSE @OrganizationId END
		AND PS.LookupName NOT IN ('cancel');
		
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_PaidBill;
	
	
	--PAGINATION AS PER GIVEN PARAMETER
	SELECT * FROM #Tmp_PaidBill
	WHERE (@ShowAll= 1 OR (RowNumber > ((@PageNumber - 1) * @PageSize))) 
		AND (@ShowAll = 1 OR ( RowNumber <= (@PageNumber * @PageSize)));

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

	DROP TABLE #Tmp_PaidBill;
	
END;