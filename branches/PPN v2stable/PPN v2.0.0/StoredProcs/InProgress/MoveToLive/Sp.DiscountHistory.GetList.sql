
/* This procedure is used to get list of Tryout Events
Created by:      Manoj Kumar Shrestha
Created Date:    17-Nov-2016
Desc:            To Get Data From [dbo].[EventMeta] 
Test: 

	EXEC [dbo].[Sp.DiscountHistory.GetList]
	@EventMetaId	 = 0
	,@DiscountId 	 = 0
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@IsSystemRequest  = 0
	,@PageSize  = 20
	,@ShowAll  = 0
	
	
	
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[Sp.DiscountHistory.GetList]
(	
	@EventMetaId	BIGINT = 0
	,@DiscountId 	INT = 0
	,@RequestingUserId	INT = 0
	,@IsSystemRequest BIT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0;
	--SET @ShowAll = 1;
	
	
	IF ISNULL(@EventMetaId,0) = 0 AND ISNULL(@DiscountId,0) = 0 
	BEGIN
		SELECT null RowNumber, DiscountId, null DiscountName, null CouponCode, NULL StartDateWithTimeZone, NULL EndDateWithTimeZone
		,NULL TimeZoneDisplayName, NULL EventTitle, NULL Location, NULL FeeAmount, NULL DiscountAmount, NULL PaidBy, NULL PaidByName
		FROM
			[dbo].[DiscountHistory]
		WHERE
			1 = 0
		RETURN;
	END;
	
	SELECT
		ROW_NUMBER() OVER (ORDER  BY EP.PaidDate DESC) AS RowNumber
		,DH.DiscountId AS DiscountId
		,D.DiscountName AS DiscountName
		,D.CouponCode AS CouponCode
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
		,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
		,E.EventMetaId AS EventMetaId
		,E.EventTitle AS EventTitle
		,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
		,ISNULL(E.FeeAmount,0) AS FeeAmount
		,EP.DiscountAmount AS DiscountAmount
		,EP.PaidBy AS PaidBy
		, (UI.FirstName + ' ' + UI.LastName) AS PaidByName
	INTO #Tmp_DiscountHistory
	FROM
		[dbo].[DiscountHistory] DH WITH (NOLOCK)
	INNER JOIN
		[dbo].[Discount] D WITH (NOLOCK)
		ON DH.DiscountId = D.DiscountId
	INNER JOIN
		[dbo].[EventPayment] EP WITH (NOLOCK)
		ON DH.EventPaymentId = EP.EventPaymentId
	INNER JOIN
		[dbo].[EventMeta] E WITH (NOLOCK)
		ON EP.EventMetaId = E.EventMetaId
	INNER JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON EP.PaidBy = UI.UserId
	WHERE
		(ISNULL(@DiscountId,0) = 0 OR DH.DiscountId = @DiscountId)
		AND (ISNULL(@EventMetaId,0) = 0 OR EP.EventMetaId = @EventMetaId)
		
	
	SELECT * FROM #Tmp_DiscountHistory
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_DiscountHistory		
	
	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
	
	DROP TABLE #Tmp_DiscountHistory;

END;