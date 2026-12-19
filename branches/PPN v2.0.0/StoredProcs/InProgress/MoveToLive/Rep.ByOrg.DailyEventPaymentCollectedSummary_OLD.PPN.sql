
/* THIS PROCEDURE IS USED TO GET Date wise, by organization Event payment summary for PPN
Created by:      Manoj Kumar Shrestha
Created Date:    26-Dec-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByOrg.DailyEventPaymentCollectedSummary_old.PPN]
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


ALTER PROCEDURE [dbo].[Rep.ByOrg.DailyEventPaymentCollectedSummary_OLD.PPN]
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
	
	SELECT
		ROW_NUMBER() OVER(ORDER BY CAST(EP.PaidDate AS DATE), OI.OrganizationName,EP.PaymentMethodSystemName) AS RowNumber
		,OI.OrganizationId AS OrganizationId
		,OI.OrganizationName AS OrganizationName
		,EP.PaymentMethodSystemName AS PaymentMethodSystemName
		,CAST(EP.PaidDate AS DATE) AS PaidDate
		, SUM(EP.EventFee) AS TotalEventFee
		, SUM(EP.DiscountAmount) AS TotalDiscountAmount
		, (CASE WHEN EP.PaymentMethodSystemName = 'CreditCard' THEN(SELECT SUM(TransactionFee) 
			FROM 
				[dbo].[EventPayment] EP1 WITH (NOLOCK) 
			INNER JOIN
				[dbo].[EventMeta] EM1 WITH (NOLOCK)
				ON EP1.EventMetaId = EM1.EventMetaId
			INNER JOIN
				[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
				ON  EP1.PaymentStatusId=PS1.PaymentStatusId 
			WHERE EM1.OwnerOrganizationId = OI.OrganizationId 
				AND EP1.PaymentMethodSystemName = PaymentMethodSystemName
				AND CAST(EP1.PaidDate AS DATE) = CAST(EP.PaidDate AS DATE)
				AND EP1.TransactionFeesByInvitee = 1 
				AND PS1.LookupName = 'paid') ELSE 0.00 END) AS TotalTransactionFeeCollectedFromPlayer
		, (SELECT SUM(CreditCardFee) 
			FROM 
				[dbo].[EventPayment] EP1 WITH (NOLOCK) 
			INNER JOIN
				[dbo].[EventMeta] EM1 WITH (NOLOCK)
				ON EP1.EventMetaId = EM1.EventMetaId
			INNER JOIN
				[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
				ON  EP1.PaymentStatusId=PS1.PaymentStatusId 
			WHERE EM1.OwnerOrganizationId = OI.OrganizationId 
				AND EP1.PaymentMethodSystemName = PaymentMethodSystemName
				AND CAST(EP1.PaidDate AS DATE) = CAST(EP.PaidDate AS DATE)
				AND EP1.CreditCardFeesByInvitee = 1 
				AND PS1.LookupName = 'paid') AS TotalCreditCardFeeCollectedFromPlayer
		, SUM(EP.CheckOutPrice) AS TotalPaidAmt
		,(SELECT SUM(TransactionFee) 
			FROM 
				[dbo].[EventPayment] EP1 WITH (NOLOCK) 
			INNER JOIN
				[dbo].[EventMeta] EM1 WITH (NOLOCK)
				ON EP1.EventMetaId = EM1.EventMetaId
			INNER JOIN
				[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
				ON  EP1.PaymentStatusId=PS1.PaymentStatusId 
			WHERE EM1.OwnerOrganizationId = OI.OrganizationId  
				AND EP1.PaymentMethodSystemName = PaymentMethodSystemName
				AND CAST(EP1.PaidDate AS DATE) = CAST(EP.PaidDate AS DATE)
				AND EP1.TransactionFeesByInvitee <> 1 
				AND PS1.LookupName = 'paid') 
			+ (CASE WHEN EP.PaymentMethodSystemName = 'CashCheck' THEN
				(SELECT SUM(TransactionFee) 
			FROM 
				[dbo].[EventPayment] EP1 WITH (NOLOCK) 
			INNER JOIN
				[dbo].[EventMeta] EM1 WITH (NOLOCK)
				ON EP1.EventMetaId = EM1.EventMetaId
			INNER JOIN
				[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
				ON  EP1.PaymentStatusId=PS1.PaymentStatusId 
			WHERE EM1.OwnerOrganizationId = OI.OrganizationId 
				AND EP1.PaymentMethodSystemName = PaymentMethodSystemName
				AND CAST(EP1.PaidDate AS DATE) = CAST(EP.PaidDate AS DATE)
				AND EP1.TransactionFeesByInvitee = 1 
				AND PS1.LookupName = 'paid')
			ELSE 0.00 END) AS TotalTransactionFeeTobeCollectFromOrg
		, (SELECT SUM(CreditCardFee) 
			FROM 
				[dbo].[EventPayment] EP1 WITH (NOLOCK) 
			INNER JOIN
				[dbo].[EventMeta] EM1 WITH (NOLOCK)
				ON EP1.EventMetaId = EM1.EventMetaId
			INNER JOIN
				[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
				ON  EP1.PaymentStatusId=PS1.PaymentStatusId 
			WHERE EM1.OwnerOrganizationId = OI.OrganizationId  
				AND EP1.PaymentMethodSystemName = PaymentMethodSystemName
				AND CAST(EP1.PaidDate AS DATE) = CAST(EP.PaidDate AS DATE)
				AND EP1.CreditCardFeesByInvitee <> 1 
				AND PS1.LookupName = 'paid') AS TotalCreditCardFeeTobeCollectFromOrg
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
		AND PS.LookupName = 'paid'
		AND EM.DeletedDate IS NULL
	GROUP BY OI.OrganizationId,OI.OrganizationName,EP.PaymentMethodSystemName, CAST(EP.PaidDate AS DATE);
	
	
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