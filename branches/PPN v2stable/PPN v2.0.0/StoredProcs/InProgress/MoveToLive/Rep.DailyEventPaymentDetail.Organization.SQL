

/* THIS PROCEDURE IS USED TO CHECK DAILY PAYMENT DETAIL DONE BY PLAYER FOR Organization
Created by:      Manoj Kumar Shrestha
Created Date:    22-Dec-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.DailyEventPaymentDetail.Organization]
	@OrganizationId  = 2
	,@PaidFromDate  = '2016/1/1'
	,@PaidToDate =NULL
	,@RequestingUserId  = 0
	,@PageNumber  = 1
	,@PageSize  = 100
	,@ShowAll  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.DailyEventPaymentDetail.Organization]
(
	@OrganizationId INT = 0
	,@PaidFromDate DATE=NULL
	,@PaidToDate DATE=NULL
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
		ROW_NUMBER() OVER(ORDER BY EP.PaidDate, EP.PaymentMethodSystemName, EM.EventTitle) AS RowNumber
		,EP.PaidDate AS PaidDate
		,EM.EventTitle AS EventTitle
		,UI.UserId AS UserId
		,UP.UserProfileImage AS ProfileImage
		,UI.FullName  AS PlayerName
		,EP.CardType AS CardType
		,EP.PaymentMethodSystemName AS PaymentMethodSystemName
		,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
				WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
		,EP.EventFee AS EventFee
		,EP.DiscountAmount AS DiscountAmount
		,(CASE WHEN EP.TransactionFeesByInvitee = 1 THEN ISNULL(EP.TransactionFee,0.00) ELSE 0.00 END) AS TransactionFee
		,(CASE WHEN EP.CreditCardFeesByInvitee = 1 THEN ISNULL(EP.CreditCardFee,0.00) ELSE 0.00 END) AS CreditCardFee
		, ISNULL(EP.CheckOutPrice,0.00) AS TotalPaidAmt
	INTO #Tmp_EventPayment
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EM.EventMetaId = EP.EventMetaId
	INNER JOIN [dbo].[VW_UserProfile] UI 
		ON UI.UserId=EP.PaidBy
	INNER JOIN [dbo].[UserProfile] UP 
		ON UP.UserId=UI.UserId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON  EP.PaymentStatusId=PS.PaymentStatusId
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
		AND CAST(EP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
		AND PS.LookupName = 'paid'
		AND EM.DeletedDate IS NULL;
		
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