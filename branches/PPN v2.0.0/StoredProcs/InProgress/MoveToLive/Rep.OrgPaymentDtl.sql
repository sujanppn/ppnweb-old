/* THIS PROCEDURE IS USED TO CHECK DAILY payment detail paid by PPN to Organization
Created by:      Manoj Kumar Shrestha
Created Date:    27-Jan-20167
Desc:            To Get Data From [dbo].[OrgPaymentdtl] 
Test: 
EXEC [dbo].[Rep.OrgPaymentDtl]
	@OrgPaymentId  = 2
	,@RequestingUserId = 0
	,@RootURL = 'https://api.ppnsports.com'
	,@PageNumber  = 1
	,@PageSize  = 100
	,@ShowAll  = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.OrgPaymentDtl]
(
	@OrgPaymentId INT = 0
	,@RequestingUserId INT = 0
	,@RootURL VARCHAR(300) = 'https://api.ppnsports.com'
	,@PageNumber INT = 1
	,@PageSize INT = 100
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE(), @MaxRowNumber INT ;
	

	
	SELECT 
		ROW_NUMBER() OVER(ORDER BY EP.PaidDate, EM.EventTitle) AS RowNumber
		,EP.PaidDate AS PaidDate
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
		,EP.EventFee AS EventFee
		,EP.DiscountAmount AS DiscountAmount
		,ISNULL(EP.CheckOutPrice,0.00) AS TotalPaidAmt
		,ISNULL(EP.RefundedAmount,0.00) AS RefundedAmount
		,ISNULL(EP.TransactionFee,0.00) AS TransactionFee
		,ISNULL(EP.CreditCardFee,0.00) AS CreditCardFee
		,ISNULL(EP.OrgCommission,0.00) AS OrgCommission
		, OPD.PaidAmount	AS Payable
		, EP.PaymentGUID AS PaymentGUID
		,(ISNULL(EP.CheckOutPrice,0.00)  - 
			ISNULL((SELECT SUM(RefundedAmount) FROM [dbo].[EventPaymentRefund] WITH (NOLOCK) 
				WHERE EventPaymentId = EP.EventPaymentId),0.00)) AS MaxRefundAmount
		,EP.EventPaymentId AS EventPaymentId
		,EP.IsGroupPayment AS IsGroupPayment
	INTO #Tmp_EventPayment
	FROM
		[dbo].[OrgPaymentDtl] OPD WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventPayment] EP WITH (NOLOCK)
		ON EP.EventPaymentId = OPD.EventPaymentId
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EM.EventMetaId = EP.EventMetaId
	INNER JOIN [dbo].[VW_UserProfile] UI 
		ON UI.UserId=EP.PaidBy
	INNER JOIN [dbo].[UserProfile] UP 
		ON UP.UserId=UI.UserId
	WHERE
		OPD.OrgPaymentId = @OrgPaymentId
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