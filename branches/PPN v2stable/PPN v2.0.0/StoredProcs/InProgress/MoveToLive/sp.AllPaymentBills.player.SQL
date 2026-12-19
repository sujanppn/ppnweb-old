
/* This procedure is used to get the all bills of player 
Created by:      Manoj Kumar Shrestha
Created Date:    05-May-2017
Desc:            To Get Data From [dbo].[OrgMembershipBill],
currently OrgMembership Bill, Event Payment Bill 
Test: 
EXEC [dbo].[sp.AllPaymentBills.player]
	@OrganizationId = 0
	,@UserId  = 335
	,@PaymentStatus = 'all'  -- 'pending','paid','all'
	,@FromDate  = ''
	,@ToDate  = '' 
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

create PROCEDURE [dbo].[sp.AllPaymentBills.player]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@PaymentStatus VARCHAR(30) = ''  -- 'pending','paid','all'
	,@FromDate DATE = ''
	,@ToDate DATE = '' 
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE();
	
	IF ISNULL(@FromDate,'') = ''
		SET @FromDate = @CurDate
	IF ISNULL(@ToDate,'') = ''
		SET @ToDate = @CurDate
	
	CREATE TABLE #Tmp_bill
	(BillId BIGINT, BillType VARCHAR(50), OrganizationId INT,OrganizationName VARCHAR(200), BillAmount NUMERIC(12,2)
		, BillFromDate DATETIME, BillToDate DATETIME, BillStatus VARCHAR(30), Remarks VARCHAR(500));
	
	IF @PaymentStatus IN ('pending','all')
	BEGIN
		-- OrgMembershipBill PENDING
		INSERT INTO #Tmp_bill (BillId , BillType, OrganizationId,OrganizationName , BillAmount
				, BillFromDate, BillToDate, BillStatus, Remarks)
		SELECT 
			 OMB.OrgMembershipBillId AS BillId
			,'OrgMembership' AS BillType
			,OI.OrganizationId AS OrganizationId
			, OI.OrganizationName AS OrganizationName
			, OMB.TotalAmt AS BillAmount
			,OMB.FromDate AS BillFromDate
			,OMB.ToDate AS BillToDate
			, 'Pending' AS BillStatus
			,OMB.Remarks AS Remarks
		FROM
			OrgMembershipRegistration OMR WITH (NOLOCK)
		INNER JOIN
			OrgMembershipBill OMB WITH (NOLOCK)
			ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
		INNER JOIN
			OrganizationInfo OI WITH (NOLOCK)
			ON OI.OrganizationId = OMR.OrganizationId
		LEFT JOIN
			OrgMembershipPayment OMP WITH (NOLOCK)
			ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
			AND OMP.PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName in ('cancel','pending'))
		WHERE
			OMR.UserId = @UserId
			AND OMR.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OMR.OrganizationId ELSE @OrganizationId END)
			AND OMP.OrgMembershipPaymentId IS NULL
			AND (OMB.FromDate BETWEEN @FromDate AND @ToDate
				OR OMB.ToDate BETWEEN @FromDate AND @ToDate
				OR @FromDate BETWEEN OMB.FromDate AND OMB.ToDate
				OR @ToDate BETWEEN OMB.FromDate AND OMB.ToDate);
	END;
	
	IF @PaymentStatus IN ('paid','all')
	BEGIN
		-- OrgMembershipBill PENDING
		INSERT INTO #Tmp_bill (BillId , BillType, OrganizationId,OrganizationName , BillAmount
				, BillFromDate, BillToDate, BillStatus, Remarks)
		SELECT 
			 OMB.OrgMembershipBillId AS BillId
			,'OrgMembership' AS BillType
			,OI.OrganizationId AS OrganizationId
			, OI.OrganizationName AS OrganizationName
			, OMB.TotalAmt AS BillAmount
			,OMB.FromDate AS BillFromDate
			,OMB.ToDate AS BillToDate
			, 'Pending' AS BillStatus
			,OMB.Remarks AS Remarks
		FROM
			OrgMembershipRegistration OMR WITH (NOLOCK)
		INNER JOIN
			OrgMembershipBill OMB WITH (NOLOCK)
			ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
		INNER JOIN
			OrganizationInfo OI WITH (NOLOCK)
			ON OI.OrganizationId = OMR.OrganizationId
		INNER JOIN
			OrgMembershipPayment OMP WITH (NOLOCK)
			ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
		WHERE
			OMR.UserId = @UserId
			AND OMR.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OMR.OrganizationId ELSE @OrganizationId END)
			AND OMP.PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName in ('cancel','pending'))
			AND (OMB.FromDate BETWEEN @FromDate AND @ToDate
				OR OMB.ToDate BETWEEN @FromDate AND @ToDate
				OR @FromDate BETWEEN OMB.FromDate AND OMB.ToDate
				OR @ToDate BETWEEN OMB.FromDate AND OMB.ToDate);
	END;
	
	SELECT  ROW_NUMBER() OVER (ORDER BY BillFromDate desc) AS RowNumber, * INTO #Tmp_bill1	FROM  #Tmp_bill;
	
	SELECT * FROM #Tmp_bill1
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_bill1

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

END;