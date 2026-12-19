
/* THIS PROCEDURE IS USED TO CHECK Pending Payments
Created by:      Manoj Kumar Shrestha
Created Date:    06-Jan-2017
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByOrg.PendingEventPayment]
	@OrganizationId  = 2
	,@PaidFromDate  = '2017/1/1'
	,@PaidToDate = '2017/1/31'
	,@RequestingUserId  = 0
	,@PageNumber  = 1
	,@PageSize  = 100
	,@ShowAll  = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.ByOrg.PendingEventPayment]
(
	@OrganizationId INT = 0
	,@PaidFromDate DATE=NULL
	,@PaidToDate DATE=NULL
	,@RootURL VARCHAR(300) = 'https://api.ppnsports.com'
	,@RequestingUserId INT = 0
	,@IsSystemUser BIT = 0
	,@SettledPaymentOnly BIT = 1
	,@SearchByPlayerName VARCHAR(MAX) = ''
	,@SearchByEventTitle VARCHAR(MAX) = ''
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
		
	/*IF @PaidFromDate > @CurDate OR @PaidToDate > @CurDate
	BEGIN
		RETURN;
	END;*/
	
	IF @PaidFromDate > @PaidToDate
	BEGIN
		RETURN;
	END;
	
	-- only credit card paid
	SELECT 
		ROW_NUMBER() OVER(ORDER BY EP.PaymentMethodSystemName, EP.PaidDate, EM.EventTitle) AS RowNumber
		,EP.PaidDate AS PaidDate
		,EM.EventMetaId AS EventMetaId
		,EM.EventTitle AS EventTitle
		, EP.PaymentMethodSystemName AS PaymentMethodSystemName
		,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
				WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
		, PS.PaymentStatusName
		,UI.UserId AS UserId
		,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS Category	
		,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage		
		,UI.FirstName + ' ' + UI.LastName  AS PlayerName
		,EP.CardType AS CardType
		--,EP.PaymentMethodSystemName AS PaymentMethodSystemName
		,EP.EventFee AS EventFee
		,EP.DiscountAmount AS DiscountAmount
		,ISNULL(EP.CheckOutPrice,0.00) AS TotalPendingAmt
		,ISNULL(EP.TransactionFee,0.00) AS TransactionFee
		,ISNULL(EP.CreditCardFee,0.00) AS CreditCardFee
		,ISNULL(EP.OrgCommission,0.00) AS OrgCommission
		, EP.PaymentGUID AS PaymentGUID
		,EP.EventPaymentId AS EventPaymentId
		,EP.IsGroupPayment AS IsGroupPayment
		,EP.IsSettled AS IsSettled
		
	INTO #Tmp_EventPayment
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EM.EventMetaId = EP.EventMetaId
	INNER JOIN [dbo].[UserInfo] UI 
		ON UI.UserId=EP.PaidBy
	INNER JOIN [dbo].[UserProfile] UP 
		ON UP.UserId=UI.UserId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON  EP.PaymentStatusId=PS.PaymentStatusId
	WHERE
		EM.OwnerOrganizationId = @OrganizationId
		AND CAST(EP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
		AND EP.PaymentMethodSystemName = 'CreditCard'
		AND PS.LookupName IN ('pending','voided')
		AND EM.EventTitle LIKE '%'+(CASE WHEN ISNULL(@SearchByEventTitle,'') = '' THEN EM.EventTitle ELSE @SearchByEventTitle END)+'%'
		AND (UI.FirstName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FirstName ELSE @SearchByPlayerName END)+'%'
		OR UI.LastName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.LastName ELSE @SearchByPlayerName END) + '%')
		--AND EM.DeletedDate IS NULL;
		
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