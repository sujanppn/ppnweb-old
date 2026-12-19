

/* This procedure is used to get the Organization Membership Fee Category
Created by:      Manoj Kumar Shrestha
Created Date:    27-Feb-2017
Desc:            To Get Data From [dbo].[OrgMembershipFeeCategory] 
Test: 
EXEC [dbo].[sp.OrgMembershipFeeCategory.Get]
@OrgMembershipFeeCategoryId = 0,
@OrganizationId = 2
,@FeeCategory = ''
,@RequestingUserId = 0
,@IsActive = 1
,@PageNumber = 1
,@PageSize = 2
,@ShowAll = 1

*/

/*
Updated By: Amrit Nepal
Change Log Date: February 14, 2020
Desc: Display info message about membership bill start date so coach can change it for any particular player or group of players while adding in membership
*/

ALTER PROCEDURE [dbo].[sp.OrgMemberShipFeeCategory.Get]
(
	@OrgMembershipFeeCategoryId INT = 0
	,@OrganizationId INT = 0
	,@FeeCategory VARCHAR(300) = ''
	,@RequestingUserId INT = 0
	,@IsActive BIT = 1
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE(), @TotalRevenueCurrentMonth NUMERIC(12,2), @TotalRevenueCurrentYear NUMERIC(12,2) ;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY O.[FeeCategory]))  AS RowNumber
	,O.OrgMembershipFeeCategoryId
	FROM
	[dbo].[OrgMembershipFeeCategory] O WITH(NOLOCK)
	WHERE 
		(ISNULL(@OrgMembershipFeeCategoryId,0) = 0 OR O.OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId)
		AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
		AND (ISNULL(@FeeCategory,'') = '' OR O.FeeCategory = @FeeCategory)
		/*AND ((CASE WHEN @IsActive IS NULL THEN 1 END) = 1
			OR O.IsActive = @IsActive))*/
		
	)
	SELECT
		RowNumber
		,ISNULL(O.[OrgMembershipFeeCategoryId],0) AS OrgMembershipFeeCategoryId
		,ISNULL(O.[OrganizationId],0) AS OrganizationId
		, OI.OrganizationName AS OrganizationName
		,ISNULL(O.[FeeCategory],'') AS FeeCategory
		,ISNULL(O.[ShortName],'') AS ShortName
		,ISNULL(O.MonthlyFeeAmount,0) AS MonthlyFeeAmount
		,ISNULL(O.YearlyFeeAmount,0) AS YearlyFeeAmount
		,ISNULL(O.MonthlyBaseAmount,ISNULL(O.MonthlyFeeAmount,0)) AS MonthlyBaseAmount
		,ISNULL(O.YearlyBaseAmount,ISNULL(O.YearlyFeeAmount,0)) AS YearlyBaseAmount
		,ISNULL(O.TCandCCPaidByPlayer,0) AS TCandCCPaidByPlayer
		,O.[CreatedBy] AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(O.[IsActive],1) AS IsActive
		,ISNULL(O.HasFixedBillingDay,0) AS HasFixedBillingDay
		,O.MonthDayToBill AS MonthDayToBill
		,O.UpdatedBy AS UpdatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.UpdatedDate,1),'') AS UpdatedDate	
		,(SELECT COUNT(*) FROM OrgMembershipRegistration OM INNER JOIN UserInfo UI ON OM.UserId = UI.UserId
		LEFT JOIN
			VWTerminatedUser VU
			ON VU.OrganizationId = OM.OrganizationId
			AND VU.UserId = OM.UserId
			WHERE OrgMembershipFeeCategoryId = O.OrgMembershipFeeCategoryId 
			AND VU.OrgUserStatusId IS NULL
			AND UI.DeletedDate IS NULL
			AND @CurDate BETWEEN OM.EffectiveDate AND (CASE WHEN AutoCancelMembership = 1 THEN OM.EffectiveToDate
				WHEN CancelFrom IS NOT NULL THEN CancelFrom
				WHEN OM.EffectiveToDate <= @CurDate THEN @CurDate
				ELSE OM.EffectiveToDate END)) AS ActiveMemberCount,
		'The bill start date is set as ' + CAST(O.MonthDayToBill AS VARCHAR(20)) + ' of month. You can change billing date.' AS InfoMessage
	INTO #TBL_OrgMembershipFeeCategory
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrgMembershipFeeCategory] O  WITH(NOLOCK) 
		ON O.OrgMembershipFeeCategoryId = T.OrgMembershipFeeCategoryId
	INNER JOIN
		OrganizationInfo OI 
		ON OI.OrganizationId = O.OrganizationId

	SELECT * FROM #TBL_OrgMembershipFeeCategory
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgMembershipFeeCategory

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END

		 
	
	SELECT 
		@TotalRevenueCurrentMonth = SUM(paidAmount) 
	FROM
		OrgMembershipFeeCategory FC
	INNER JOIN
		OrgMembershipRegistration OMR
		ON FC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
	INNER JOIN
		OrgMembershipBill OMB
		ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
	INNER JOIN	
		OrgMembershipPayment OMP
		ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
	INNER JOIN
		PaymentStatus PS
		ON OMP.PaymentStatusId = PS.PaymentStatusId
	WHERE
		(ISNULL(@OrgMembershipFeeCategoryId,0) = 0 OR FC.OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId)
		AND (ISNULL(@OrganizationId,0) = 0 OR FC.OrganizationId = @OrganizationId)
		AND (ISNULL(@FeeCategory,'') = '' OR FC.FeeCategory = @FeeCategory)
		/*AND @CurDate BETWEEN OMB.FromDate AND OMB.ToDate -- (Calculating according to the bill date)*/
		AND OMP.PaidDate BETWEEN  DATEADD(MM,DATEDIFF(MM,0,GETUTCDATE()),0) 
					AND DATEADD(mm, DATEDIFF(mm, 0, GETDATE()) + 1, 0) -- (Paid date between current Month start and end)
		/*AND OMP.PaidDate BETWEEN  DATEADD(MM,(DATEDIFF(MM,0,@CurDate)-1),0) 
					AND DATEADD(DD,-1, DATEADD(MM,DATEDIFF(MM,0,@CurDate),0)) -- ( Since prepayment is done for current month bill user pays on last month)
		*/
		AND ((OMP.PaymentMethodSystemName = 'CreditCard' AND PS.LookupName IN ('paid','partiallyrefunded'))
			OR (OMP.PaymentMethodSystemName = 'CashCheck' AND PS.LookupName IN ('paid','pending')))


	SELECT 
		@TotalRevenueCurrentYear = SUM(paidAmount) 
	FROM
		OrgMembershipFeeCategory FC
	INNER JOIN
		OrgMembershipRegistration OMR
		ON FC.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
	INNER JOIN
		OrgMembershipBill OMB
		ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
	INNER JOIN	
		OrgMembershipPayment OMP
		ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
	INNER JOIN
		PaymentStatus PS
		ON OMP.PaymentStatusId = PS.PaymentStatusId
	WHERE
		(ISNULL(@OrgMembershipFeeCategoryId,0) = 0 OR FC.OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId)
		AND (ISNULL(@OrganizationId,0) = 0 OR FC.OrganizationId = @OrganizationId)
		AND (ISNULL(@FeeCategory,'') = '' OR FC.FeeCategory = @FeeCategory)
		/*AND @CurDate BETWEEN OMB.FromDate AND OMB.ToDate -- (Calculating according to the bill date)*/
		AND OMP.PaidDate BETWEEN DATEADD(yy, DATEDIFF(yy, 0, GETDATE()), 0) 
					AND DATEADD (dd, -1, DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) +1, 0)) -- (Paid date between current year start and end)
		/*AND OMP.PaidDate BETWEEN  DATEADD(MM,(DATEDIFF(MM,0,@CurDate)-1),0) 
					AND DATEADD(DD,-1, DATEADD(MM,DATEDIFF(MM,0,@CurDate),0)) -- ( Since prepayment is done for current month bill user pays on last month)
		*/
		AND ((OMP.PaymentMethodSystemName = 'CreditCard' AND PS.LookupName IN ('paid','partiallyrefunded'))
			OR (OMP.PaymentMethodSystemName = 'CashCheck' AND PS.LookupName IN ('paid','pending')))

			
	SELECT SUM(MonthlyBaseAmount*ActiveMemberCount) AS TotalMonthlyFeeAmount, SUM(MonthlyBaseAmount*ActiveMemberCount*12) AS TotalYearlyFeeAmount
		, SUM(ActiveMemberCount) AS TotalActiveMemberCount, SUM(MonthlyBaseAmount * ActiveMemberCount) AS TotalAmt
		,@TotalRevenueCurrentMonth AS TotalRevenueCurrentMonth, @TotalRevenueCurrentYear AS TotalRevenueCurrentYear
	FROM 
		 #TBL_OrgMembershipFeeCategory;
	
END
