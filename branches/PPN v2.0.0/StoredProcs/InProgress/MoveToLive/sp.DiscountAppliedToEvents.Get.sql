/*
Created by:      Manoj Kumar Shrestha
Created Date:    14-Nov-2016
Desc:            To Get Data From [dbo].[DiscountAppliedToEvents] 
Test: 
	EXEC [dbo].[sp.DiscountAppliedToEvents.Get]
	@DiscountAppliedToEventsId = 0
	,@DiscountId = 0
	,@EventMetaId = 0
	,@RequestingUserId = 0
	,,@IsSystemRequest  = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.DiscountAppliedToEvents.Get]
(
	@DiscountAppliedToEventsId INT = 0
	,@DiscountId INT = 0
	,@EventMetaId BIGINT = 0
	,@RequestingUserId  INT = 0
	,@IsSystemRequest BIT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	
	SELECT
		(ROW_NUMBER() OVER(ORDER BY E.[StartDate] DESC))  AS RowNumber
		,ISNULL(D.[DiscountAppliedToEventsId],0) AS DiscountAppliedToEventsId
		,ISNULL(D.[DiscountId],0) AS DiscountId
		,Di.DiscountName  as DiscountName
		,Di.CouponCode AS CouponCode
		,ISNULL(D.[EventMetaId],0) AS EventMetaId
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[StartDate]) AS StartDateWithTimeZone
		,[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (E.EventTimeZone,E.[EndDate] ) AS EndDateWithTimeZone
		,(SELECT DisplayName FROM  [TSqlToolbox].[DateTimeUtil].[Timezone] a
			WHERE a.Identifier = E.EventTimeZone ) AS TimeZoneDisplayName
		,E.EventTitle AS EventTitle
		,([dbo].[Fn.EventLocation.Get](E.EventMetaId)) AS Location
		,ISNULL(E.FeeAmount,0) AS FeeAmount
	INTO #TBL_DiscountAppliedToEvents
	FROM 
		[dbo].[DiscountAppliedToEvents] D  WITH(NOLOCK) 
	INNER JOIN
		[dbo].[Discount] Di WITH (NOLOCK)
		ON D.DiscountId = Di.DiscountId
	INNER JOIN
		[dbo].[EventMeta] E WITH (NOLOCK)
		ON E.EventMetaId = D.EventMetaId
	WHERE 
		(ISNULL(@DiscountAppliedToEventsId,0) = 0 OR D.DiscountAppliedToEventsId = @DiscountAppliedToEventsId)
		AND (ISNULL(@DiscountId,0) = 0 OR D.DiscountId = @DiscountId)
		AND (ISNULL(@EventMetaId,0) = 0 OR D.EventMetaId = @EventMetaId)
	

	SELECT * FROM #TBL_DiscountAppliedToEvents
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_DiscountAppliedToEvents

	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
END
