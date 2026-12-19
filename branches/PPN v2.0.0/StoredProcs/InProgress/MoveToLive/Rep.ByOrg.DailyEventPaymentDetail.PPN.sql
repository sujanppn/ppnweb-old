
/* THIS PROCEDURE IS USED TO CHECK DAILY PAYMENT details for organization and PPN
Created by:      Manoj Kumar Shrestha
Created Date:    27-Dec-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByOrg.DailyEventPaymentDetail.PPN]
	@OrganizationId  = 2
	,@PaidFromDate  = '2017/1/1'
	,@PaidToDate =NULL
	,@CashPaymentOnly = 1
	,@CreditCardPaymentOnly = 1
	,@SearchByPlayerName = ''
	,@SearchByEventTitle = ''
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


ALTER PROCEDURE [dbo].[Rep.ByOrg.DailyEventPaymentDetail.PPN]
(
	@OrganizationId INT = 0
	,@PaidFromDate DATE=NULL
	,@PaidToDate DATE=NULL
	,@CashPaymentOnly	BIT = 1
	,@CreditCardPaymentOnly BIT = 1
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
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE(), @MaxRowNumber INT ;
	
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
	
	CREATE TABLE #Tmp_EventPayment
	(PaidDate DATETIME,EventMetaId BIGINT, EventTitle VARCHAR(200), UserId INT, Category VARCHAR(50)
	,ProfileImage VARCHAR(500), PlayerName VARCHAR(120), CardType VARCHAR(20), PaymentMethodSystemName VARCHAR(60)
	, PaymentMethodDisplayName VARCHAR(60)
	,PaymentStatus VARCHAR(60), EventFee NUMERIC(15,2), DiscountAmount NUMERIC(12,2), TotalPaidAmt NUMERIC(15,2)
	,RefundedAmount NUMERIC(15,2), TransactionFee NUMERIC(15,2), CreditCardFee NUMERIC(15,2)
	, OrgCommission NUMERIC(15,2), BalanceAmt NUMERIC(15,2), PaymentGUID UNIQUEIDENTIFIER, MaxRefundAmount NUMERIC(15,2)
	,EventPaymentId INT, IsGroupPayment BIT, IsSettled BIT, SeasonName VARCHAR(500));
	
	IF @SettledPaymentOnly = 0
	BEGIN 
		IF @CreditCardPaymentOnly = 1
		BEGIN
			-- only credit card paid
			INSERT INTO #Tmp_EventPayment
			( PaidDate,EventMetaId, EventTitle, UserId, Category, ProfileImage, PlayerName, CardType, PaymentMethodSystemName
			, PaymentMethodDisplayName
			,PaymentStatus, EventFee, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, EventPaymentId, IsGroupPayment, IsSettled,SeasonName)
			SELECT 
				EP.PaidDate AS PaidDate
				,EM.EventMetaId AS EventMetaId
				,EM.EventTitle AS EventTitle
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS Category		
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
				,UI.FullName  AS PlayerName
				,EP.CardType AS CardType
				,EP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,EP.EventFee AS EventFee
				,EP.DiscountAmount AS DiscountAmount
				,ISNULL(EP.CheckOutPrice,0.00) AS TotalPaidAmt
				--,ISNULL(EP.RefundedAmount,0.00) AS RefundedAmount
				, ISNULL((SELECT SUM(ER.RefundedAmount) FROM EventPaymentRefund ER WHERE ER.EventPaymentId = EP.EventPaymentId),0.00) AS RefundedAmount
				
				,ISNULL(EP.TransactionFee,0.00) AS TransactionFee
				,ISNULL(EP.CreditCardFee,0.00) AS CreditCardFee
				,ISNULL(EP.OrgCommission,0.00) AS OrgCommission
				, ISNULL(EP.CheckOutPrice,0.00) - ISNULL(EP.TransactionFee,0.00) 
					- ISNULL(EP.CreditCardFee,0.00) + ISNULL(EP.OrgCommission,0.00)
					- ISNULL((SELECT SUM(ER.RefundedAmount) FROM EventPaymentRefund ER WHERE ER.EventPaymentId = EP.EventPaymentId),0.00)	AS Payable
				, EP.PaymentGUID AS PaymentGUID
				,(ISNULL(EP.CheckOutPrice,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[EventPaymentRefund] WITH (NOLOCK) 
						WHERE EventPaymentId = EP.EventPaymentId),0.00)) AS MaxRefundAmount
				,EP.EventPaymentId AS EventPaymentId
				,EP.IsGroupPayment AS IsGroupPayment
				,EP.IsSettled AS IsSettled
				,OS.SeasonName
			--INTO #Tmp_EventPayment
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
			LEFT JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OS.SeasonId = EM.SeasonId
			WHERE
				EM.OwnerOrganizationId = @OrganizationId
				AND CAST(EP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND ISNULL(EP.IsSettled,0) = 0
				AND EP.PaymentMethodSystemName = 'CreditCard'
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded')
				AND EM.EventTitle LIKE '%'+(CASE WHEN ISNULL(@SearchByEventTitle,'') = '' THEN EM.EventTitle ELSE @SearchByEventTitle END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
				--AND EM.DeletedDate IS NULL;
		END;
		
		
		IF @CashPaymentOnly	 = 1
		BEGIN
			-- only cash/check payment
			INSERT INTO #Tmp_EventPayment
			( PaidDate,EventMetaId, EventTitle, UserId, Category, ProfileImage, PlayerName, CardType, PaymentMethodSystemName , PaymentMethodDisplayName
			,PaymentStatus, EventFee, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, EventPaymentId, IsGroupPayment, IsSettled,SeasonName)
			SELECT 
				EP.PaidDate AS PaidDate
				,EM.EventMetaId AS EventMetaId
				,EM.EventTitle AS EventTitle
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS Category	
				,UP.UserProfileImage AS ProfileImage
				,UI.FullName  AS PlayerName
				,EP.CardType AS CardType
				,EP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,EP.EventFee AS EventFee
				,EP.DiscountAmount AS DiscountAmount
				,ISNULL(EP.CheckOutPrice,0.00) AS TotalPaidAmt
				,ISNULL(EP.RefundedAmount,0.00) AS RefundedAmount
				,ISNULL(EP.TransactionFee,0.00) AS TransactionFee
				,0.00 AS CreditCardFee
				, ISNULL(EP.OrgCommission,0.00) AS OrgCommission
				, ISNULL(EP.OrgCommission,0.00) - ISNULL(EP.TransactionFee,0.00) AS ReceivableAmt
				, EP.PaymentGUID AS PaymentGUID
				,(ISNULL(EP.CheckOutPrice,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[EventPaymentRefund] WITH (NOLOCK) 
						WHERE EventPaymentId = EP.EventPaymentId),0.00)) AS MaxRefundAmount
				,EP.EventPaymentId AS EventPaymentId
				,EP.IsGroupPayment AS IsGroupPayment
				,EP.IsSettled AS IsSettled
				,OS.SeasonName AS SeasonName
			--INTO #Tmp_EventPayment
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
			LEFT JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OS.SeasonId = EM.SeasonId
			WHERE
				EM.OwnerOrganizationId = @OrganizationId
				AND CAST(EP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND EP.PaymentMethodSystemName = 'CashCheck'
				AND ISNULL(EP.IsSettled,0) = 0
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded','pending')
				AND EM.EventTitle LIKE '%'+(CASE WHEN ISNULL(@SearchByEventTitle,'') = '' THEN EM.EventTitle ELSE @SearchByEventTitle END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
				--AND EM.DeletedDate IS NULL;
		END;
	END;
	ELSE
	BEGIN
	
		IF @CreditCardPaymentOnly = 1
		BEGIN
			-- only credit card paid
			INSERT INTO #Tmp_EventPayment
			( PaidDate,EventMetaId, EventTitle, UserId, Category, ProfileImage, PlayerName, CardType, PaymentMethodSystemName
			, PaymentMethodDisplayName
			,PaymentStatus, EventFee, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, EventPaymentId, IsGroupPayment, IsSettled,SeasonName)
			SELECT 
				EP.PaidDate AS PaidDate
				,EM.EventMetaId AS EventMetaId
				,EM.EventTitle AS EventTitle
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS Category		
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
				,UI.FullName  AS PlayerName
				,EP.CardType AS CardType
				,EP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,EP.EventFee AS EventFee
				,EP.DiscountAmount AS DiscountAmount
				,ISNULL(EP.CheckOutPrice,0.00) AS TotalPaidAmt
				--,ISNULL(EP.RefundedAmount,0.00) AS RefundedAmount
				,ISNULL((SELECT SUM(ER.RefundedAmount) FROM EventPaymentRefund ER WHERE ER.EventPaymentId = EP.EventPaymentId),0.00) AS RefundedAmount
				,ISNULL(EP.TransactionFee,0.00) AS TransactionFee
				,ISNULL(EP.CreditCardFee,0.00) AS CreditCardFee
				,ISNULL(EP.OrgCommission,0.00) AS OrgCommission
				, ISNULL(EP.CheckOutPrice,0.00) - ISNULL(EP.TransactionFee,0.00) 
					- ISNULL(EP.CreditCardFee,0.00) + ISNULL(EP.OrgCommission,0.00)
					- ISNULL((SELECT SUM(ER.RefundedAmount) FROM EventPaymentRefund ER WHERE ER.EventPaymentId = EP.EventPaymentId),0.00)	AS Payable
				, EP.PaymentGUID AS PaymentGUID
				,(ISNULL(EP.CheckOutPrice,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[EventPaymentRefund] WITH (NOLOCK) 
						WHERE EventPaymentId = EP.EventPaymentId),0.00)) AS MaxRefundAmount
				,EP.EventPaymentId AS EventPaymentId
				,EP.IsGroupPayment AS IsGroupPayment
				,EP.IsSettled AS IsSettled
				,OS.SeasonName AS SeasonName
			--INTO #Tmp_EventPayment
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
			LEFT JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OS.SeasonId = EM.SeasonId
			WHERE
				EM.OwnerOrganizationId = @OrganizationId
				AND CAST(EP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND EP.PaymentMethodSystemName = 'CreditCard'
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded')
				AND EM.EventTitle LIKE '%'+(CASE WHEN ISNULL(@SearchByEventTitle,'') = '' THEN EM.EventTitle ELSE @SearchByEventTitle END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
				--AND EM.DeletedDate IS NULL;
		END;
		
		
		IF @CashPaymentOnly	 = 1
		BEGIN
			-- only cash/check payment
			INSERT INTO #Tmp_EventPayment
			( PaidDate,EventMetaId, EventTitle, UserId, Category, ProfileImage, PlayerName, CardType, PaymentMethodSystemName , PaymentMethodDisplayName
			,PaymentStatus, EventFee, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, EventPaymentId, IsGroupPayment, IsSettled,SeasonName)
			SELECT 
				EP.PaidDate AS PaidDate
				,EM.EventMetaId AS EventMetaId
				,EM.EventTitle AS EventTitle
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS Category	
				,UP.UserProfileImage AS ProfileImage
				,UI.FullName  AS PlayerName
				,EP.CardType AS CardType
				,EP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,EP.EventFee AS EventFee
				,EP.DiscountAmount AS DiscountAmount
				,ISNULL(EP.CheckOutPrice,0.00) AS TotalPaidAmt
				,ISNULL(EP.RefundedAmount,0.00) AS RefundedAmount
				,ISNULL(EP.TransactionFee,0.00) AS TransactionFee
				,0.00 AS CreditCardFee
				, ISNULL(EP.OrgCommission,0.00) AS OrgCommission
				, ISNULL(EP.OrgCommission,0.00) - ISNULL(EP.TransactionFee,0.00) AS ReceivableAmt
				, EP.PaymentGUID AS PaymentGUID
				,(ISNULL(EP.CheckOutPrice,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[EventPaymentRefund] WITH (NOLOCK) 
						WHERE EventPaymentId = EP.EventPaymentId),0.00)) AS MaxRefundAmount
				,EP.EventPaymentId AS EventPaymentId
				,EP.IsGroupPayment AS IsGroupPayment
				,EP.IsSettled AS IsSettled
				,OS.SeasonName AS SeasonName
			--INTO #Tmp_EventPayment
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
			LEFT JOIN
				[dbo].[OrgSeason] OS WITH (NOLOCK)
				ON OS.SeasonId = EM.SeasonId
			WHERE
				EM.OwnerOrganizationId = @OrganizationId
				AND CAST(EP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND EP.PaymentMethodSystemName = 'CashCheck'
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded','pending')
				AND EM.EventTitle LIKE '%'+(CASE WHEN ISNULL(@SearchByEventTitle,'') = '' THEN EM.EventTitle ELSE @SearchByEventTitle END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
				--AND EM.DeletedDate IS NULL;
		END;
	END;
	
	SELECT  ROW_NUMBER() OVER(ORDER BY PaidDate, EventTitle) AS RowNumber,*  INTO #Tmp_EventPayment1 FROM #Tmp_EventPayment;
			
	SELECT * FROM #Tmp_EventPayment1
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_EventPayment1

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
	DROP TABLE #Tmp_EventPayment1;
END;