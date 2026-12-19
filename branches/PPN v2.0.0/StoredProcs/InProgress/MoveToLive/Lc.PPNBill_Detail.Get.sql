
/*
Created by:      Raj Silwal
Created Date:    8/29/2016
Desc:            To Get Data From [dbo].[PPNBill] 
Test: 
EXEC [dbo].[Lc.PPNBill_Detail.Get]
@PPNBillId = 0
,@BillNumber = ''
,@BillFor = ''
,@BillType = ''
,@OrganizationId = 0
,@UserId = 0
,@EffectiveFromDate = ''
,@TotalMonth = 0
,@EffectiveToDate = ''
,@TotalAmount = 0.0
,@VatAmount = 0.0
,@BillDate = ''
,@BillBy = 0
,@Remarks = ''
,@BillState = ''
,@RemainingAmount = 0.0
,@LicenseDtlId = 0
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

ALTER PROCEDURE [dbo].[Lc.PPNBill_Detail.Get]
(
	@PPNBillId INT = NULL
	,@BillNumber VARCHAR(12) = ''
	,@BillFor VARCHAR(20) = ''
	,@BillType VARCHAR(30) = ''
	,@OrganizationId INT = NULL
	,@UserId INT = NULL
	,@EffectiveFromDate DATETIME = NULL
	,@TotalMonth INT = NULL
	,@EffectiveToDate DATETIME = NULL
	,@TotalAmount MONEY = NULL
	,@VatAmount MONEY = NULL
	,@BillDate DATETIME = NULL
	,@BillBy INT = NULL
	,@Remarks VARCHAR(500) = ''
	,@BillState VARCHAR(20) = ''
	,@RemainingAmount MONEY = NULL
	,@LicenseDtlId INT = NULL
	,@RequestingUserId INT = NULL
	--,@PageNumber INT = 1
	--,@ShowDeleted SMALLINT = 0
	--,@PageSize INT = 20
	--,@ShowAll INT = 0
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	
	SELECT
	(ROW_NUMBER() OVER(ORDER BY P.[PPNBillId]))  AS RowNumber
	,P.PPNBillId
	INTO #temp
	FROM
	[dbo].[PPNBill] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@PPNBillId,0) = 0 OR P.PPNBillId = @PPNBillId)
		AND (ISNULL(@BillNumber,'') = '' OR P.BillNumber = @BillNumber)
		AND (ISNULL(@BillFor,'') = '' OR P.BillFor = @BillFor)
		AND (ISNULL(@BillType,'') = '' OR P.BillType = @BillType)
		AND (ISNULL(@OrganizationId,0) = 0 OR P.OrganizationId = @OrganizationId)
		AND (ISNULL(@UserId,0) = 0 OR P.UserId = @UserId)
		AND (ISNULL(@EffectiveFromDate,'') = '' OR P.EffectiveFromDate = @EffectiveFromDate)
		AND (ISNULL(@TotalMonth,0) = 0 OR P.TotalMonth = @TotalMonth)
		AND (ISNULL(@EffectiveToDate,'') = '' OR P.EffectiveToDate = @EffectiveToDate)
		AND (ISNULL(@TotalAmount,0.0) = 0.0 OR P.TotalAmount = @TotalAmount)
		AND (ISNULL(@VatAmount,0.0) = 0.0 OR P.VatAmount = @VatAmount)
		AND (ISNULL(@BillDate,'') = '' OR P.BillDate = @BillDate)
		AND (ISNULL(@BillBy,0) = 0 OR P.BillBy = @BillBy)
		AND (ISNULL(@Remarks,'') = '' OR P.Remarks = @Remarks)
		AND (ISNULL(@BillState,'') = '' OR P.BillState = @BillState)
		AND (ISNULL(@RemainingAmount,0.0) = 0.0 OR P.RemainingAmount = @RemainingAmount)
		AND (ISNULL(@LicenseDtlId,0) = 0 OR P.LicenseDtlId = @LicenseDtlId)
	

	SELECT
		RowNumber
		,ISNULL(P.[PPNBillId],0) AS PPNBillId
		,ISNULL(P.[BillNumber],'') AS BillNumber
		,ISNULL(P.[BillFor],'') AS BillFor
		,ISNULL(P.[BillType],'') AS BillType
		, (CASE WHEN P.BillType = 'PPNLICENSE' THEN 'PPNLicense' 
			WHEN P.BillType = 'ACTIVEPLAYER' THEN 'Player Activation' END) AS BillOf
		,ISNULL(P.[OrganizationId],0) AS OrganizationId
		,ISNULL(P.[UserId],0) AS UserId
		,ISNULL(CONVERT(VARCHAR(10),P.[EffectiveFromDate],1),'') AS EffectiveFromDate
		--,ISNULL(P.[TotalMonth],0) AS TotalMonth
		,ISNULL(CONVERT(VARCHAR(10),P.[EffectiveToDate],1),'') AS EffectiveToDate
		--,ISNULL(P.[TotalAmount],0.0) AS TotalAmount
		,ISNULL(P.[VatAmount],0.0) AS VatAmount
		,ISNULL(CONVERT(VARCHAR(10),P.[BillDate],1),'') AS BillDate
		,ISNULL(UI.[FirstName]+ ' ' +UI.[LastName],'') AS BillBy
		,ISNULL(P.[Remarks],'') AS Remarks
		,ISNULL(P.[BillState],'') AS BillState
		,ISNULL(P.[RemainingAmount],0.0) AS RemainingAmount
		,ISNULL(P.[LicenseDtlId],0) AS LicenseDtlId
		,ISNULL(PBD.[ItemName],'') AS ItemName
		,ISNULL(PBD.[Quantity], 0) AS Quantity
		,ISNULL(PBD.[Rate],0) AS Rate
		,ISNULL(P.[TotalAmount],0) AS TotalAmount
		,ISNULL(PBD.[TotalMonth],0) AS TotalMonth
 	
	INTO #TBL_PPNBill
	FROM 
	#temp T

	 INNER JOIN 

	[dbo].[PPNBill] P  WITH(NOLOCK) ON P.PPNBillId = T.PPNBillId

	 INNER JOIN

	[dbo].[PPNBillDtl] PBD WITH(NOLOCK) ON PBD.PPNBillId=T.PPNBillId
	
	INNER JOIN
	[dbo].[UserInfo] UI  WITH(NOLOCK) ON UI.UserId=P.BillBy
	 SELECT * FROM #TBL_PPNBill
	 --WHERE 
	 --(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 --AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 ---- Finally Bind Pagination Info
	 --SELECT @TotalRecords = COUNT(1) FROM #TBL_PPNBill

	 --SELECT
	 --@PageNumber AS PageNumber
	 --,@PageSize AS PageSize
	 --,@TotalRecords AS TotalRecords
	 --,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END
