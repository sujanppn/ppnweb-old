/*
Created by:      Manoj Kumar Shrestha
Created Date:    14-Nov-2016
Desc:            To Get Data From [dbo].[Discount] 
Test: 
	EXEC [dbo].[sp.Discount.Get]
	@DiscountId = 0
	,@DiscountName = ''
	,@OrganizationId = 0
	,@DiscountTypeId = 0
	,@CouponCode = ''
	,@RequestingUserId = 0
	,@IsSystemRequest = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.Discount.Get]
(
	@DiscountId INT = 0
	,@DiscountName VARCHAR(200) = ''
	,@OrganizationId INT = 0
	,@DiscountTypeId INT = 0
	,@DiscountTypeLookupName  VARCHAR(50) = ''
	,@CouponCode VARCHAR(100) = ''
	,@RequestingUserId INT = 0
	,@IsSystemRequest BIT = 0
	,@ActiveDiscountOnly BIT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATETIME = GETUTCDATE(), @ActiveDate DATETIME 
	
	IF ISNULL(@ActiveDiscountOnly,0) = 1
		SET @ActiveDate = @CurDate
	ELSE
		SET @ActiveDate = NULL;
		
	IF ISNULL(@DiscountTypeLookupName ,'') <> ''
		SELECT @DiscountTypeId = DiscountTypeId FROM [dbo].[DiscountType] WITH (NOLOCK)
		WHERE LookupName = @DiscountTypeLookupName;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY D.[DiscountId]))  AS RowNumber
	,D.DiscountId
	FROM
	[dbo].[Discount] D WITH(NOLOCK)
	WHERE 
		(ISNULL(@DiscountId,0) = 0 OR D.DiscountId = @DiscountId)
		AND (ISNULL(@DiscountName,'') = '' OR D.DiscountName = @DiscountName)
		AND (ISNULL(@OrganizationId,0) = 0 OR D.OrganizationId = @OrganizationId)
		AND (ISNULL(@DiscountTypeId,0) = 0 OR D.DiscountTypeId = @DiscountTypeId)
		AND (ISNULL(@CouponCode,'') = '' OR D.CouponCode = @CouponCode)
		AND ISNULL(@ActiveDate,ISNULL(D.EffectiveDate,@CurDate)) BETWEEN ISNULL(D.EffectiveDate,@CurDate) AND ISNULL(D.EffectiveToDate,@CurDate)
	)
	SELECT
		RowNumber
		,ISNULL(D.[DiscountId],0) AS DiscountId
		,ISNULL(D.[DiscountName],'') AS DiscountName
		,ISNULL(D.[OrganizationId],0) AS OrganizationId
		,ISNULL(D.[DiscountTypeId],0) AS DiscountTypeId
		,ISNULL(D.[UsePercentage],1) AS UsePercentage
		,ISNULL(D.[DiscountPercentage],0) AS DiscountPercentage
		,ISNULL(D.[DiscountAmount],0) AS DiscountAmount
		,ISNULL(D.[MaximumDiscountAmount],0) AS MaximumDiscountAmount
		,D.[EffectiveDate] AS EffectiveDate
		,D.[EffectiveToDate] AS EffectiveToDate
		,ISNULL(D.[RequiresCouponCode],1) AS RequiresCouponCode
		,ISNULL(D.[CouponCode],'') AS CouponCode
		,ISNULL(D.[LimitationTimes],0) AS LimitationTimes
		,ISNULL(D.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),D.[CreatedDate],1),'') AS CreatedDate	
	INTO #TBL_Discount
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[Discount] D  WITH(NOLOCK) 
		ON D.DiscountId = T.DiscountId

	SELECT * FROM #TBL_Discount
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_Discount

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
