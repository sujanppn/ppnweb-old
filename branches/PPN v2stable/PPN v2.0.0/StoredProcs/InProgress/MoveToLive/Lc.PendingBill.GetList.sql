
/* This procedure is used to get pending Bills
Created by:      Manoj Kumar Shrestha
Created Date:    22-Aug-2016
Desc:            get data from [dbo].[PPNBill] , PPNBillDtl
Test: 

EXEC [dbo].[Lc.PendingBill.GetList]
	@OrganizationId = 2
	,@RequestingUserId = NULL
	,@PageNumber  = 1
	,@ShowDeleted  = 0
	,@PageSize  = 1
	,@ShowAll  = 1


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.PendingBill.GetList]
(
	@OrganizationId	INT
	,@RequestingUserId	INT = NULL
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 1
	,@ShowAll INT = 1
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT ROW_NUMBER() OVER(ORDER BY EffectiveFromDate DESC) AS RowNumber
		,PPNBillId, BillNumber, BillFor, BillType, EffectiveFromDate, EffectiveToDate
		,TotalMonth, TotalAmount, VatAmount, BillDate, BillBy
		, Remarks, BillState, RemainingAmt, (TotalAmount + VatAmount) AS GrandTotal
	INTO #Tmp_PendingBills
	FROM
		[dbo].[PPNBill] WITH (NOLOCK)
	WHERE
		OrganizationId = @OrganizationId
		AND ISNULL(BillState,'NEW')  <> 'PAID' ;
	
	SELECT * FROM #Tmp_PendingBills
	WHERE(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));
		
	 -- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_PendingBills
		
	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

	DROP TABLE #Tmp_PendingBills;
	
	
END;
	