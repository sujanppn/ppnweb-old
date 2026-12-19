

/* THIS PROCEDURE IS USED TO GET Date wise, by organization summary of Event payment done by Credit Card to get total Payable for PPN
Created by:      Manoj Kumar Shrestha
Created Date:    26-Dec-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByOrg.DailyEventPaymentCollectedSummary.PPN]
	@OrganizationId = 0
	,@PaidFromDate  = '2016/1/1'
	,@PaidToDate  = NULL
	,@RequestingUserId  = 0
	,@IsSystemUser  = 0
	,@PageNumber  = 1
	,@PageSize  = 100
	,@ShowAll  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.ByOrg.DailyEventPaymentCollectedSummary.PPN]
(
	@OrganizationId INT = 0
	,@PaidFromDate DATE = NULL
	,@PaidToDate DATE = NULL
	,@RequestingUserId INT = 0
	,@IsSystemUser BIT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 100
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE() ;
	
	IF @PaidFromDate IS NULL
		SET @PaidFromDate = @CurDate;
	IF @PaidToDate IS NULL
		SET @PaidToDate = @CurDate;
		
	IF @PaidFromDate > @CurDate OR @PaidToDate > @CurDate
	BEGIN
		RETURN;
	END;
	
	IF @PaidFromDate > @PaidToDate
	BEGIN
		RETURN;
	END;
	
	-- Payment Done by Credit Card
	SELECT
		ROW_NUMBER() OVER(ORDER BY CAST(EP.PaidDate AS DATE), OI.OrganizationName) AS RowNumber
		,OI.OrganizationId AS OrganizationId
		,OI.OrganizationName AS OrganizationName
		,COUNT(*)  AS NumberOfPayment
		--,EP.PaymentMethodSystemName AS PaymentMethodSystemName
		,CAST(EP.PaidDate AS DATE) AS PaidDate
		, SUM(ISNULL(EP.EventFee,0)) AS TotalEventFee
		, SUM(ISNULL(EP.DiscountAmount,0)) AS TotalDiscountAmount
		, SUM(ISNULL(EP.CheckOutPrice,0)) AS TotalCollectedAmt
		, SUM(ISNULL(EP.RefundedAmount,0.00)) AS RefundedAmount
		, SUM(ISNULL(EP.Transactionfee,0)) AS TotalTransactionFee
		, SUM(ISNULL(EP.CreditCardFee,0)) AS TotalCreditCardFee
		, SUM(ISNULL(EP.OrgCommission,0)) AS TotalOrgCommission
		, (SUM(ISNULL(EP.CheckOutPrice,0)) - SUM(ISNULL(EP.Transactionfee,0)) 
			- SUM(ISNULL(EP.CreditCardFee,0)) + SUM(ISNULL(EP.OrgCommission,0))
			- SUM(ISNULL(EP.RefundedAmount,0.00))) AS TotalNetPayable 
	INTO
		#Tmp_EventPayment
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EP.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON EM.OwnerOrganizationId = OI.OrganizationId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON  EP.PaymentStatusId=PS.PaymentStatusId
	WHERE
		OI.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OI.OrganizationId ELSE @OrganizationId END)
		AND CAST(EP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
		AND EP.PaymentMethodSystemName = 'CreditCard'
		AND PS.LookupName IN ('paid','partiallyrefunded','refunded')
		AND EM.DeletedDate IS NULL
	GROUP BY OI.OrganizationId,OI.OrganizationName, CAST(EP.PaidDate AS DATE);
	
	
	--SELECTING DATA FOR FINAL RESULT
	SELECT * FROM #Tmp_EventPayment
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_EventPayment

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_EventPayment;
	
END;