
/*
Created by:      Raj Silwal
Created Date:    7/8/2016
Desc:            To Get Data From [dbo].[LicenseDiscountRule] 
Test: 
EXEC [dbo].[sp.LicenseDiscountRule.Get]
@LicenseDiscountRuleId = 0
,@LicenseTypeId = 0
,@LicenseSubTypeId = 0
,@NoOfPlayerFrom = 0
,@NoOfPlayerTo = 0
,@NoOfTeamFrom = 0
,@NoOfTeamTo = 0
,@DiscountPercent = 0
,@DiscountAmount = 0.0
,@IsActive = 1
,@CreatedDate = NUll
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.LicenseDiscountRule.Get]
(
	@LicenseDiscountRuleId INT = 0
	,@LicenseTypeId INT = NULL
	,@LicenseSubTypeId INT = NULL
	,@NoOfPlayerFrom INT = NULL
	,@NoOfPlayerTo INT = NULL
	,@NoOfTeamFrom INT = NULL
	,@NoOfTeamTo INT = NULL
	,@DiscountPercent NUMERIC = NULL
	,@DiscountAmount MONEY = NULL
	,@IsActive BIT = 1
	,@CreatedDate DATETIME = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY L.[LicenseDiscountRuleId]))  AS RowNumber
	,L.LicenseDiscountRuleId
	FROM
	[dbo].[LicenseDiscountRule] L WITH(NOLOCK)
	WHERE 
		(ISNULL(@LicenseDiscountRuleId,0) = 0 OR L.LicenseDiscountRuleId = @LicenseDiscountRuleId)
		AND (ISNULL(@LicenseTypeId,0) = 0 OR L.LicenseTypeId = @LicenseTypeId)
		AND (ISNULL(@LicenseSubTypeId,0) = 0 OR L.LicenseSubTypeId = @LicenseSubTypeId)
		AND (ISNULL(@NoOfPlayerFrom,0) = 0 OR L.NoOfPlayerFrom = @NoOfPlayerFrom)
		AND (ISNULL(@NoOfPlayerTo,0) = 0 OR L.NoOfPlayerTo = @NoOfPlayerTo)
		AND (ISNULL(@NoOfTeamFrom,0) = 0 OR L.NoOfTeamFrom = @NoOfTeamFrom)
		AND (ISNULL(@NoOfTeamTo,0) = 0 OR L.NoOfTeamTo = @NoOfTeamTo)
		AND (ISNULL(@DiscountPercent,0) = 0 OR L.DiscountPercent = @DiscountPercent)
		AND (ISNULL(@DiscountAmount,0.0) = 0.0 OR L.DiscountAmount = @DiscountAmount)
		AND (ISNULL(@IsActive,1) = 1 OR L.IsActive = @IsActive)
		AND (ISNULL(@CreatedDate,'') = '' OR L.CreatedDate = @CreatedDate)
	)


	SELECT
		RowNumber
		,ISNULL(L.[LicenseDiscountRuleId],0) AS LicenseDiscountRuleId
		,ISNULL(L.[LicenseTypeId],0) AS LicenseTypeId
		,ISNULL(L.[LicenseSubTypeId],0) AS LicenseSubTypeId
		,ISNULL(L.[NoOfPlayerFrom],0) AS NoOfPlayerFrom
		,ISNULL(L.[NoOfPlayerTo],0) AS NoOfPlayerTo
		,ISNULL(L.[NoOfTeamFrom],0) AS NoOfTeamFrom
		,ISNULL(L.[NoOfTeamTo],0) AS NoOfTeamTo
		,ISNULL(L.[DiscountPercent],0) AS DiscountPercent
		,ISNULL(L.[DiscountAmount],0.0) AS DiscountAmount
		,ISNULL(L.[IsActive],1) AS IsActive
		,ISNULL(CONVERT(VARCHAR(10),L.[CreatedDate],1),'') AS CreatedDate
	
	INTO #TBL_LicenseDiscountRule
	FROM 
	TMP_TBL T

	 INNER JOIN 

	[dbo].[LicenseDiscountRule] L  WITH(NOLOCK) ON L.LicenseDiscountRuleId = T.LicenseDiscountRuleId

	 SELECT * FROM #TBL_LicenseDiscountRule
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_LicenseDiscountRule

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END
