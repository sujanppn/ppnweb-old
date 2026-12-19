
/* THIS PROCEDURE IS USED TO CHECK OrgMembership Payment by Player
Created by:      Manoj Kumar Shrestha
Created Date:    03-APR-2017
Desc:            To Get Data From [dbo].[OrgMembershipPayment],OrgMembershipBill,OrgMembershipRegistration, OrgMembershipFeeCategory 
Test: 
EXEC [dbo].[Rep.OrgMembershipPayment.Player]
	@OrganizationId  = 0
	,@UserId = 335
	,@PaidFromDate  = '2017/1/1'
	,@PaidToDate = '2017/3/31'
	,@RootURL = 'https://api.ppnsports.com'
	,@SearchByPlayerName = ''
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


ALTER PROCEDURE [dbo].[Rep.OrgMembershipPayment.Player]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@PaidFromDate DATE=NULL
	,@PaidToDate DATE=NULL
	,@RootURL VARCHAR(300) = 'https://api.ppnsports.com'
	,@SearchByPlayerName VARCHAR(MAX) = ''
	,@RequestingUserId INT = 0
	,@SettledPaymentOnly BIT = 1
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
		ROW_NUMBER() OVER(ORDER BY MP.PaidDate DESC) AS RowNumber
		,MP.PaidDate AS PaidDate
		, MP.PaymentMethodSystemName AS PaymentMethodSystemName
		,(CASE WHEN MP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
				WHEN MP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
		, PS.PaymentStatusName
		,UI.UserId AS UserId
		,(SELECT EditionCategoryName FROM EditionCategory EC WHERE EC.EditionCategoryId = UI.EditionCategoryId) AS Category	
		,(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS ProfileImage		
		,UI.FullName  AS PlayerName
		,MP.CardType AS CardType
		--,EP.PaymentMethodSystemName AS PaymentMethodSystemName
		,MP.PaidAmount AS PaidAmount
		,MP.BillAmount AS PaidBillAmount
		,MP.TransactionFee AS TransactionFee
		,MP.CreditCardFee AS CreditCardFee
		--,MP.BillAmount AS BillAmount
		,MP.PaymentGUID AS PaymentGUID
		,MP.OrgMembershipPaymentId AS OrgMembershipPaymentId
		,MP.IsSettled AS IsSettled
		,MC.FeeCategory  AS OrgMembershipFeeCategory
		,MR.EffectiveDate AS OrgMembershipFromDate
		,MR.EffectiveToDate AS OrgMembershipToDate
		,MB.FromDate AS BillFromDate
		,MB.ToDate AS BillToDate
		,MB.TotalAmt AS BillAmount		
	INTO #Tmp_OrgMembershipPayment
	FROM
		[dbo].[OrgMembershipPayment] MP WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipBill] MB WITH (NOLOCK)
		ON MB.OrgMembershipBillId = MP.OrgMembershipBillId
	INNER JOIN
		OrgMembershipRegistration MR WITH (NOLOCK)
		ON MR.OrgMembershipRegistrationId = MB.OrgMembershipRegistrationId
	INNER JOIN
		OrgMembershipFeeCategory MC WITH (NOLOCK)
		ON MC.OrgMembershipFeeCategoryId = MR.OrgMembershipFeeCategoryId
	INNER JOIN [dbo].[VW_UserProfile] UI 
		ON UI.UserId=MP.PaidBy
	INNER JOIN [dbo].[UserProfile] UP 
		ON UP.UserId=UI.UserId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON  MP.PaymentStatusId=PS.PaymentStatusId
	WHERE
		MR.UserId = @UserId
		AND MR.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN MR.OrganizationId ELSE @OrganizationId END)
		AND CAST(MP.PaidDate AS DATE) BETWEEN @PaidFromDate AND @PaidToDate
		AND (UI.FullName LIKE '%'+(CASE WHEN ISNULL(@SearchByPlayerName,'') = '' THEN UI.FullName ELSE @SearchByPlayerName END)+'%')
		;
		
	SELECT * FROM #Tmp_OrgMembershipPayment
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_OrgMembershipPayment

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	DROP TABLE #Tmp_OrgMembershipPayment;
END;