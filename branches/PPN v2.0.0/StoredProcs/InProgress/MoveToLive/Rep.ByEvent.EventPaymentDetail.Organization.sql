


/* THIS PROCEDURE IS USED TO GET EventPayment Detail by Event FOR Organization
Created by:      Manoj Kumar Shrestha
Created Date:    23-Dec-2016
Desc:            To Get Data From [dbo].[OrgPayment] 
Test: 
EXEC [dbo].[Rep.ByEvent.EventPaymentDetail.Organization]
	@EventMetaId = 4154
	,@RequestingUserId  = 0
	,@IsSystemUser  = 0
	,@PageNumber  = 1
	,@PageSize  = 100
	,@ShowAll  =1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[Rep.ByEvent.EventPaymentDetail.Organization]
(
	@EventMetaId BIGINT = 0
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
	
	IF ISNULL(@EventMetaId,0) = 0
	BEGIN
		RETURN;
	END;
			
	-- SELECT SUMMARY OF EVENT PAYMENT BY EVENTS
	SELECT 
		ROW_NUMBER() OVER (ORDER BY UI.FullName) AS RowNumber
		,UI.UserId AS UserId
		,UP.UserProfileImage AS ProfileImage
		,UI.FullName  AS PlayerName
		,EP.CardType AS CardType
		,EP.PaymentMethodSystemName AS PaymentMethodSystemName
		,(CASE WHEN EP.PaymentMethodSystemName = 'cashcheck' THEN 'Cash/Check'  
				WHEN EP.PaymentMethodSystemName = 'creditcard' THEN 'Credit Card' END) AS PaymentMethodDisplayName
		,EP.PaidDate AS PaidDate
		,EP.EventFee AS EventFee
		,EP.DiscountAmount AS DiscountAmount
		,(CASE WHEN EP.TransactionFeesByInvitee = 1 THEN ISNULL(EP.TransactionFee,0.00) ELSE 0.00 END) AS TransactionFee
		,(CASE WHEN EP.CreditCardFeesByInvitee = 1 THEN ISNULL(EP.CreditCardFee,0.00) ELSE 0.00 END) AS CreditCardFee
		, ISNULL(EP.CheckOutPrice,0.00) AS TotalPaidAmt
	INTO
		#Tmp_EventPayment
	FROM
		[dbo].[EventPayment] EP WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON EM.EventMetaId = EP.EventMetaId
	INNER JOIN [dbo].[VW_UserProfile] UI 
		ON UI.UserId = EP.PaidBy
	INNER JOIN [dbo].[UserProfile] UP 
		ON UP.UserId = UI.UserId
	INNER JOIN
		[dbo].[PaymentStatus] PS WITH (NOLOCK)
		ON  EP.PaymentStatusId=PS.PaymentStatusId
	WHERE
		EM.EventMetaId  = @EventMetaId
		AND PS.LookupName = 'paid'
		AND EM.DeletedDate IS NULL;
	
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
	