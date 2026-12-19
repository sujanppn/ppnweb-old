
/* THIS PROCEDURE IS USED TO GET EventPayment summary by Event FOR Organization
Created by:      Manoj Kumar Shrestha
Created Date:    23-Dec-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByEvent.EventPaymentSummary.Organization]
	@OrganizationId  = 2
	,@EventStartDate  = '2016/1/1'
	,@EventEndDate =NULL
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


ALTER PROCEDURE [dbo].[Rep.ByEvent.EventPaymentSummary.Organization]
(
	@OrganizationId INT = 0
	,@EventStartDate DATE=NULL
	,@EventEndDate DATE=NULL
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
	
	
	IF @EventEndDate IS NULL
		SET @EventEndDate = @CurDate;
	IF @EventStartDate IS NULL
		SET @EventStartDate = DATEADD(DAY,-7, @EventEndDate);
		
	IF @EventStartDate > @CurDate OR @EventEndDate > @CurDate
	BEGIN
		RETURN;
	END;
	
	IF @EventStartDate > @EventEndDate
	BEGIN
		RETURN;
	END;
	
	-- SELECT SUMMARY OF EVENT PAYMENT BY EVENTS
	SELECT 
		ROW_NUMBER() OVER (ORDER BY EM.EventTitle) AS RowNumber
		,EM.EventMetaId AS EventMetaId
		,EM.EventTitle AS EventTitle
		,CAST(EM.StartDate AS DATE) AS EventStartDate
		, SUM(EP.EventFee) AS TotalEventFee
		, SUM(EP.DiscountAmount) AS TotalDiscountAmount
		, (SELECT SUM(TransactionFee) 
			FROM 
				[dbo].[EventPayment] EP1 WITH (NOLOCK) 
			INNER JOIN
				[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
				ON  EP1.PaymentStatusId=PS1.PaymentStatusId 
			WHERE EP1.EventMetaId = EM.EventMetaId 
				AND EP1.TransactionFeesByInvitee = 1 
				AND PS1.LookupName = 'paid') AS TotalTransactionFee
		, (SELECT SUM(CreditCardFee) 
			FROM 
				[dbo].[EventPayment] EP1 WITH (NOLOCK) 
			INNER JOIN
				[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
				ON  EP1.PaymentStatusId=PS1.PaymentStatusId 
			WHERE EP1.EventMetaId = EM.EventMetaId 
				AND EP1.CreditCardFeesByInvitee = 1 
				AND PS1.LookupName = 'paid') AS TotalCreditCardFee
		, SUM(EP.CheckOutPrice) AS TotalPaidAmt
	INTO
		#Tmp_EventPayment
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EM.EventMetaId = EP.EventMetaId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON  EP.PaymentStatusId=PS.PaymentStatusId
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
		AND CAST(EM.StartDate AS DATE) BETWEEN @EventStartDate AND @EventEndDate
		AND PS.LookupName = 'paid'
		AND EM.DeletedDate IS NULL
	GROUP BY EM.EventMetaId,EM.EventTitle,CAST(EM.StartDate AS DATE);
	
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
	