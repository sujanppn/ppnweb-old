
/* THIS PROCEDURE IS USED TO CHECK DAILY PAYMENT details for organization and PPN (Membership Payment)
Created by:      Manoj Kumar Shrestha
Created Date:    17-Apr-2017
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByOrg.DailyMembershipPaymentDetail.PPN]
	@OrganizationId  = 2
	,@PaidFromDate  = '2016/1/1'
	,@PaidToDate =NULL
	,@CashPaymentOnly = 1
	,@CreditCardPaymentOnly = 1
	,@RootURL = 'https://api.ppnsports.com'
	,@RequestingUserId  = 0
	,@SettledPaymentOnly = 0
	,@SearchByPlayerName  = ''
	,@SearchByMembershipCategory = ''
	,@PageNumber  = 1
	,@PageSize  = 100
	,@ShowAll  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.ByOrg.DailyMembershipPaymentDetail.PPN]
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
	,@SearchByMembershipCategory VARCHAR(MAX) = ''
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
	
	CREATE TABLE #Tmp_MembershipPayment
	(RowNumber INT, PaidDate DATETIME,OrgMemberShipFeeCategoryId INT, FeeCategory VARCHAR(200)
	,OrgMembershipRegistrationId INT, OrgMembershipFromDate DATE, OrgMembershipToDate DATE
	,OrgMembershipBillId INT, BillFromDate DATE, BillToDate DATE
	, UserId INT, EditionCategory VARCHAR(50)
	,ProfileImage VARCHAR(500), PlayerName VARCHAR(120), CardType VARCHAR(20), PaymentMethodSystemName VARCHAR(60)
	, PaymentMethodDisplayName VARCHAR(60)
	,PaymentStatus VARCHAR(60), BillAmount NUMERIC(15,2), DiscountAmount NUMERIC(12,2), TotalPaidAmt NUMERIC(15,2)
	,RefundedAmount NUMERIC(15,2), TransactionFee NUMERIC(15,2), CreditCardFee NUMERIC(15,2)
	, OrgCommission NUMERIC(15,2), BalanceAmt NUMERIC(15,2), PaymentGUID UNIQUEIDENTIFIER, MaxRefundAmount NUMERIC(15,2)
	,OrgMembershipPaymentId INT, IsSettled BIT);
	
	IF @SettledPaymentOnly = 0
	BEGIN 
		IF @CreditCardPaymentOnly = 1
		BEGIN
			-- only credit card paid
			INSERT INTO #Tmp_MembershipPayment
			(RowNumber, PaidDate,OrgMemberShipFeeCategoryId, FeeCategory,OrgMembershipRegistrationId,OrgMembershipFromDate
			,OrgMembershipToDate , OrgMembershipBillId, BillFromDate, BillToDate
			,UserId, EditionCategory, ProfileImage, PlayerName, CardType, PaymentMethodSystemName
			, PaymentMethodDisplayName
			,PaymentStatus, BillAmount, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, OrgMembershipPaymentId, IsSettled)
			SELECT 
				ROW_NUMBER() OVER(ORDER BY OMP.PaidDate, OMB.FromDate) AS RowNumber
				,OMP.PaidDate AS PaidDate
				,OMC.OrgMembershipFeeCategoryId AS OrgMembershipFeeCategoryId
				,OMC.FeeCategory AS FeeCategory
				, OMR.OrgMembershipRegistrationId AS OrgMembershipRegistrationId
				,OMR.EffectiveDate AS OrgMembershipFromDate
				,OMR.EffectiveToDate AS OrgMembershipToDate
				,OMB.OrgMembershipBillId AS OrgMembershipBillId
				,OMB.FromDate AS BillFromDate
				, OMB.ToDate  AS BillToDate
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS EditionCategory		
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
				,UI.FullName  AS PlayerName
				,OMP.CardType AS CardType
				,OMP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN OMP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,OMB.TotalAmt AS BillAmount
				,OMB.DiscountAmt AS DiscountAmount
				,ISNULL(OMP.PaidAmount,0.00) AS TotalPaidAmt
				--,ISNULL(OMP.RefundedAmount,0.00) AS RefundedAmount
				,ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00) AS RefundedAmount
				,ISNULL(OMP.TransactionFee,0.00) AS TransactionFee
				,ISNULL(OMP.CreditCardFee,0.00) AS CreditCardFee
				,ISNULL(OMP.OrgCommission,0.00) AS OrgCommission
				, ISNULL(OMP.PaidAmount,0.00) - ISNULL(OMP.TransactionFee,0.00) 
					- ISNULL(OMP.CreditCardFee,0.00) + ISNULL(OMP.OrgCommission,0.00)
					- ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)	AS Payable
				, OMP.PaymentGUID AS PaymentGUID
				,(ISNULL(OMP.PaidAmount,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)) AS MaxRefundAmount
				,OMP.OrgMembershipPaymentId AS OrgMembershipPaymentId
				,OMP.IsSettled AS IsSettled
			FROM
				[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
			INNER JOIN [dbo].[VW_UserProfile] UI 
				ON UI.UserId=OMP.PaidBy
			INNER JOIN [dbo].[UserProfile] UP 
				ON UP.UserId=UI.UserId
			INNER JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON  OMP.PaymentStatusId=PS.PaymentStatusId
			INNER JOIN
				[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
				ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
			INNER JOIN
				[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
				ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
			INNER JOIN
				[dbo].[OrgMembershipFeeCategory] OMC WITH (NOLOCK)
				ON OMC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
			WHERE
				OMR.OrganizationId = @OrganizationId
				AND CAST(OMP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND ISNULL(OMP.IsSettled,0) = 0
				AND OMP.PaymentMethodSystemName = 'CreditCard'
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded')
				AND OMC.FeeCategory LIKE '%'+(CASE WHEN ISNULL(@SearchByMembershipCategory,'') = '' THEN OMC.FeeCategory ELSE @SearchByMembershipCategory END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
			
		END;
		
		SELECT @MaxRowNumber = MAX(RowNumber) FROM #Tmp_MembershipPayment;
		
		IF @CashPaymentOnly	 = 1
		BEGIN
			-- only cash/check payment
			INSERT INTO #Tmp_MembershipPayment
			(RowNumber, PaidDate,OrgMemberShipFeeCategoryId, FeeCategory,OrgMembershipRegistrationId,OrgMembershipFromDate
			,OrgMembershipToDate , OrgMembershipBillId, BillFromDate, BillToDate
			,UserId, EditionCategory, ProfileImage, PlayerName, CardType, PaymentMethodSystemName
			, PaymentMethodDisplayName
			,PaymentStatus, BillAmount, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, OrgMembershipPaymentId, IsSettled)
			SELECT 
				ROW_NUMBER() OVER(ORDER BY OMP.PaidDate, OMB.FromDate) + ISNULL(@MaxRowNumber,0) AS RowNumber
				,OMP.PaidDate AS PaidDate
				,OMC.OrgMembershipFeeCategoryId AS OrgMembershipFeeCategoryId
				,OMC.FeeCategory AS FeeCategory
				, OMR.OrgMembershipRegistrationId AS OrgMembershipRegistrationId
				,OMR.EffectiveDate AS OrgMembershipFromDate
				,OMR.EffectiveToDate AS OrgMembershipToDate
				,OMB.OrgMembershipBillId AS OrgMembershipBillId
				,OMB.FromDate AS BillFromDate
				, OMB.ToDate  AS BillToDate
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS EditionCategory		
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
				,UI.FullName  AS PlayerName
				,OMP.CardType AS CardType
				,OMP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN OMP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,OMB.TotalAmt AS BillAmount
				,OMB.DiscountAmt AS DiscountAmount
				,ISNULL(OMP.PaidAmount,0.00) AS TotalPaidAmt
				,ISNULL(OMP.RefundedAmount,0.00) AS RefundedAmount
				,ISNULL(OMP.TransactionFee,0.00) AS TransactionFee
				,ISNULL(OMP.CreditCardFee,0.00) AS CreditCardFee
				,ISNULL(OMP.OrgCommission,0.00) AS OrgCommission
				, 0 AS Payable
				/*, ISNULL(OMP.PaidAmount,0.00) - ISNULL(OMP.TransactionFee,0.00) 
					- ISNULL(OMP.CreditCardFee,0.00) + ISNULL(OMP.OrgCommission,0.00)
					-ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)	AS Payable*/
				, OMP.PaymentGUID AS PaymentGUID
				,(ISNULL(OMP.PaidAmount,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)) AS MaxRefundAmount
				,OMP.OrgMembershipPaymentId AS OrgMembershipPaymentId
				,OMP.IsSettled AS IsSettled
			FROM
				[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
			INNER JOIN [dbo].[VW_UserProfile] UI 
				ON UI.UserId=OMP.PaidBy
			INNER JOIN [dbo].[UserProfile] UP 
				ON UP.UserId=UI.UserId
			INNER JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON  OMP.PaymentStatusId=PS.PaymentStatusId
			INNER JOIN
				[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
				ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
			INNER JOIN
				[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
				ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
			INNER JOIN
				[dbo].[OrgMembershipFeeCategory] OMC WITH (NOLOCK)
				ON OMC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
			WHERE
				OMR.OrganizationId = @OrganizationId
				AND CAST(OMP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND ISNULL(OMP.IsSettled,0) = 0
				AND OMP.PaymentMethodSystemName = 'CashCheck'
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded','pending')
				AND OMC.FeeCategory LIKE '%'+(CASE WHEN ISNULL(@SearchByMembershipCategory,'') = '' THEN OMC.FeeCategory ELSE @SearchByMembershipCategory END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
			
			
		END;
	END;
	ELSE
	BEGIN
	
		IF @CreditCardPaymentOnly = 1
		BEGIN
			-- only credit card paid
			INSERT INTO #Tmp_MembershipPayment
			(RowNumber, PaidDate,OrgMemberShipFeeCategoryId, FeeCategory,OrgMembershipRegistrationId,OrgMembershipFromDate
			,OrgMembershipToDate , OrgMembershipBillId, BillFromDate, BillToDate
			,UserId, EditionCategory, ProfileImage, PlayerName, CardType, PaymentMethodSystemName
			, PaymentMethodDisplayName
			,PaymentStatus, BillAmount, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, OrgMembershipPaymentId, IsSettled)
			SELECT 
				ROW_NUMBER() OVER(ORDER BY OMP.PaidDate, OMB.FromDate) AS RowNumber
				,OMP.PaidDate AS PaidDate
				,OMC.OrgMembershipFeeCategoryId AS OrgMembershipFeeCategoryId
				,OMC.FeeCategory AS FeeCategory
				, OMR.OrgMembershipRegistrationId AS OrgMembershipRegistrationId
				,OMR.EffectiveDate AS OrgMembershipFromDate
				,OMR.EffectiveToDate AS OrgMembershipToDate
				,OMB.OrgMembershipBillId AS OrgMembershipBillId
				,OMB.FromDate AS BillFromDate
				, OMB.ToDate  AS BillToDate
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS EditionCategory		
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
				,UI.FullName  AS PlayerName
				,OMP.CardType AS CardType
				,OMP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN OMP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,OMB.TotalAmt AS BillAmount
				,OMB.DiscountAmt AS DiscountAmount
				,ISNULL(OMP.PaidAmount,0.00) AS TotalPaidAmt
				--,ISNULL(OMP.RefundedAmount,0.00) AS RefundedAmount
				,ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)  AS RefundedAmount
				,ISNULL(OMP.TransactionFee,0.00) AS TransactionFee
				,ISNULL(OMP.CreditCardFee,0.00) AS CreditCardFee
				,ISNULL(OMP.OrgCommission,0.00) AS OrgCommission
				, ISNULL(OMP.PaidAmount,0.00) - ISNULL(OMP.TransactionFee,0.00) 
					- ISNULL(OMP.CreditCardFee,0.00) + ISNULL(OMP.OrgCommission,0.00)
					- ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)	AS Payable
				, OMP.PaymentGUID AS PaymentGUID
				,(ISNULL(OMP.PaidAmount,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)) AS MaxRefundAmount
				,OMP.OrgMembershipPaymentId AS OrgMembershipPaymentId
				,OMP.IsSettled AS IsSettled
			FROM
				[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
			INNER JOIN [dbo].[VW_UserProfile] UI 
				ON UI.UserId=OMP.PaidBy
			INNER JOIN [dbo].[UserProfile] UP 
				ON UP.UserId=UI.UserId
			INNER JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON  OMP.PaymentStatusId=PS.PaymentStatusId
			INNER JOIN
				[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
				ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
			INNER JOIN
				[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
				ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
			INNER JOIN
				[dbo].[OrgMembershipFeeCategory] OMC WITH (NOLOCK)
				ON OMC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
			WHERE
				OMR.OrganizationId = @OrganizationId
				AND CAST(OMP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND OMP.PaymentMethodSystemName = 'CreditCard'
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded')
				AND OMC.FeeCategory LIKE '%'+(CASE WHEN ISNULL(@SearchByMembershipCategory,'') = '' THEN OMC.FeeCategory ELSE @SearchByMembershipCategory END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
		END;
		
		SELECT @MaxRowNumber = MAX(RowNumber) FROM #Tmp_MembershipPayment;
		
		IF @CashPaymentOnly	 = 1
		BEGIN
			-- only cash/check payment
			INSERT INTO #Tmp_MembershipPayment
			(RowNumber, PaidDate,OrgMemberShipFeeCategoryId, FeeCategory,OrgMembershipRegistrationId,OrgMembershipFromDate
			,OrgMembershipToDate , OrgMembershipBillId, BillFromDate, BillToDate
			,UserId, EditionCategory, ProfileImage, PlayerName, CardType, PaymentMethodSystemName
			, PaymentMethodDisplayName
			,PaymentStatus, BillAmount, DiscountAmount, TotalPaidAmt ,RefundedAmount , TransactionFee, CreditCardFee
			, OrgCommission, BalanceAmt, PaymentGUID, MaxRefundAmount, OrgMembershipPaymentId, IsSettled)
			SELECT 
				ROW_NUMBER() OVER(ORDER BY OMP.PaidDate, OMB.FromDate) + ISNULL(@MaxRowNumber,0) AS RowNumber
				,OMP.PaidDate AS PaidDate
				,OMC.OrgMembershipFeeCategoryId AS OrgMembershipFeeCategoryId
				,OMC.FeeCategory AS FeeCategory
				, OMR.OrgMembershipRegistrationId AS OrgMembershipRegistrationId
				,OMR.EffectiveDate AS OrgMembershipFromDate
				,OMR.EffectiveToDate AS OrgMembershipToDate
				,OMB.OrgMembershipBillId AS OrgMembershipBillId
				,OMB.FromDate AS BillFromDate
				, OMB.ToDate  AS BillToDate
				,UI.UserId AS UserId
				,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS EditionCategory		
				,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage
				,UI.FullName  AS PlayerName
				,OMP.CardType AS CardType
				,OMP.PaymentMethodSystemName AS PaymentMethodSystemName
				,(CASE WHEN OMP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
					WHEN OMP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
				, PS.PaymentStatusName AS PaymentStatus
				,OMB.TotalAmt AS BillAmount
				,OMB.DiscountAmt AS DiscountAmount
				,ISNULL(OMP.PaidAmount,0.00) AS TotalPaidAmt
				,ISNULL(OMP.RefundedAmount,0.00) AS RefundedAmount
				,ISNULL(OMP.TransactionFee,0.00) AS TransactionFee
				,ISNULL(OMP.CreditCardFee,0.00) AS CreditCardFee
				,ISNULL(OMP.OrgCommission,0.00) AS OrgCommission
				,0 AS Payable
				/*, ISNULL(OMP.PaidAmount,0.00) - ISNULL(OMP.TransactionFee,0.00) 
					- ISNULL(OMP.CreditCardFee,0.00) + ISNULL(OMP.OrgCommission,0.00)
					- ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)	AS Payable*/
				, OMP.PaymentGUID AS PaymentGUID
				,(ISNULL(OMP.PaidAmount,0.00)  - 
					ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[OrgMembershipPaymentRefund] WITH (NOLOCK) 
						WHERE OrgMembershipPaymentId = OMP.OrgMembershipPaymentId),0.00)) AS MaxRefundAmount
				,OMP.OrgMembershipPaymentId AS OrgMembershipPaymentId
				,OMP.IsSettled AS IsSettled
			FROM
				[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
			INNER JOIN [dbo].[VW_UserProfile] UI 
				ON UI.UserId=OMP.PaidBy
			INNER JOIN [dbo].[UserProfile] UP 
				ON UP.UserId=UI.UserId
			INNER JOIN
				[dbo].[PaymentStatus] PS WITH (NOLOCK)
				ON  OMP.PaymentStatusId=PS.PaymentStatusId
			INNER JOIN
				[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
				ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
			INNER JOIN
				[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
				ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
			INNER JOIN
				[dbo].[OrgMembershipFeeCategory] OMC WITH (NOLOCK)
				ON OMC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
			WHERE
				OMR.OrganizationId = @OrganizationId
				AND CAST(OMP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
				AND OMP.PaymentMethodSystemName = 'CashCheck'
				AND PS.LookupName IN ('paid','partiallyrefunded','refunded','pending')
				AND OMC.FeeCategory LIKE '%'+(CASE WHEN ISNULL(@SearchByMembershipCategory,'') = '' THEN OMC.FeeCategory ELSE @SearchByMembershipCategory END)+'%'
				AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
		END;
	END;
			
	SELECT * FROM #Tmp_MembershipPayment
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_MembershipPayment

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_MembershipPayment;
END;