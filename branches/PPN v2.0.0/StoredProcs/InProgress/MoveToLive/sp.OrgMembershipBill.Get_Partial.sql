
/* Get the Membership bill with paidamount, UnverifiedAmount and DueAmount
Created by:      Manoj Kumar Shrestha
Created Date:    21-Mar-2019
Desc:            To Get Data From [dbo].[OrgMembershipRegistration], OrgMembershipBill,OrgMembershipPayment
Test: 
@GetFor  = 'paymenthistory' -- only get the paid bill other wise all bill will get
			'pending' -- only bill which due amount is greater than zero

EXEC [dbo].[sp.OrgMembershipBill.Get_Partial]
	@OrganizationId = 10
	,@UserId = 1448
	,@OrgMemberShipFeeCategoryId = 0
	,@GetFor  = 'paymenthistory'
	,@BillFromDate  = '01/1/2018'
	,@BillToDate  = '10/30/2019'
	,@MembershipTypeId = 0
	,@RequestingUserId = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.Get_Partial]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@OrgMembershipBillId INT = 0
	,@OrgMemberShipFeeCategoryId INT = 0
	,@MembershipTypeId SMALLINT = 0
	,@GetFor VARCHAR(30)  = 'paymenthistory'
	,@BillFromDate 	DATETIME = ''
	,@BillToDate 	DATETIME = ''
	,@SearchText	VARCHAR(512) = ''
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@BillFromDate,'') > ISNULL(@BillFromDate,'')
	BEGIN
		RETURN;
	END;
	
	
	SELECT 
		ROW_NUMBER() OVER(ORDER BY OMB.FromDate DESC, UI.FullName,OI.OrganizationName) AS RowNumber
		,OMB.OrgMembershipBillId AS OrgMembershipBillId
		,OI.OrganizationName As OrganizationName
		,UI.UserId AS UserId
		, (UI.Fullname) AS PlayerName
		,UI.UserEmail AS PlayerEmail
		,OMC.ShortName AS MembershipFeeCategory 
		,MT.MembershipTypeName AS MembershipTypeName
		,OMR.EffectiveDate AS MembershipFromDate
		,OMR.EffectiveToDate AS MembershipToDate
		,OMR.TCandCCPaidByPlayer AS TCandCCPaidByPlayer
		,OMB.FromDate AS BillFromDate
		,OMB.ToDate AS BillToDate
		,OMB.MembershipFee AS MembershipFee
		,OMB.DiscountAmt AS DiscountAmt
		,OMB.TaxAmt AS TaxAmt
		,OMB.TransactionFee AS TransactionFee
		,OMB.CreditCardFee AS CreditCardFee
		,OMB.TotalAmt AS BillTotalAmt
		,(CASE WHEN OMB.TotalAmt = 0 THEN NULL ELSE  ISNULL(OMB.BillDueDate, OMB.FromDate) END) AS BillDueDate
		,OMB.Remarks AS Remarks
		,CAST((CASE WHEN C.Id IS NOT NULL THEN 1 ELSE 0 END) AS BIT) HasCreditCard
		
		,(MDA.PaidBillAmount - MDA.RefundedAmount) AS PaidBillAmount
		,MDA.UnverifiedAmount
		,MDA.RefundedAmount
		,MDA.BillDueAmount
		,(CASE WHEN OMR.TCandCCPaidByPlayer = 1 
			THEN (CASE WHEN MDA.BillDueAmount = 0  THEN 0 ELSE CAST([dbo].[fn.EventfeeForPPN.Get] (MDA.BillDueAmount) AS NUMERIC(12,2)) END)
			ELSE 0 END) AS TransactionFeeForDueAmt
		,(CASE WHEN OMR.TCandCCPaidByPlayer = 1 
			THEN (CASE WHEN MDA.BillDueAmount = 0  THEN 0 
					ELSE CAST((((MDA.BillDueAmount + [dbo].[fn.EventfeeForPPN.Get] (MDA.BillDueAmount)) * 3.5/100) + 0.30) AS NUMERIC(12,2)) END)
			ELSE 0 END) AS CreditCardFeeForDueAmt
		
		,(SELECT Top 1 MP.ErrorRemarks FROM OrgMembershipPayment MP 
			WHERE MP.OrgMembershipBillId = OMB.OrgMembershipBillId 
				Order by MP.PaidDate)  AS ErrorRemarks
		,(SELECT Top 1 MP.PaymentTries FROM OrgMembershipPayment MP 
			WHERE MP.OrgMembershipBillId = OMB.OrgMembershipBillId 
				Order by MP.PaidDate)  AS PaymentTries  
					
		,(SELECT MAX(OP.PaidDate) FROM OrgMembershipPayment OP 
			INNER JOIN
				OrgMembershipBill OB
				ON OB.OrgMembershipBillId = OP.OrgMemberShipBillId
			WHERE 
				OB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
				AND ((OP.PaymentMethodSystemName = 'CreditCard'
					AND OP.PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus 
													WHERE LookupName IN('cancel','pending')))
					OR
					(OP.PaymentMethodSystemName = 'cashcheck'
					AND OP.PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus 
													WHERE LookupName IN('cancel'))))
			) AS LastPaidDate
			,ISNULL(OMB.IsManualBill,CAST(0 AS BIT)) AS IsManualBill	
			,OMR.OrganizationId
		
	INTO 
		#Tmp_PendingBill
	FROM
		[dbo].[OrgMembershipFeeCategory] OMC WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgMembershipRegistration] OMR WITH (NOLOCK)
		ON OMR.OrgMembershipFeeCategoryId = OMC.OrgMembershipFeeCategoryId
	INNER JOIN
		[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
		ON OMB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
	INNER JOIN
		[dbo].[MembershipType] MT WITH (NOLOCK)
		ON MT.MembershipTypeId = OMR.MembershipTypeId
	INNER JOIN
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OI.OrganizationId = OMR.OrganizationId
	INNER JOIN
		[dbo].[VW_UserProfile] UI WITH (NOLOCK)
		ON UI.UserId = OMR.UserId
	LEFT JOIN
		[dbo].[CardNumber] C WITH (NOLOCK)
		ON C.UserId = OMR.UserId
	LEFT JOIN
		VW_OrgMembershipBillDueAmt MDA
		ON MDA.OrgMembershipBillId = OMB.OrgMembershipBillId
	
	
	WHERE
		OMR.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OMR.OrganizationId  ELSE @OrganizationId END)
		AND OMB.OrgMembershipBillId = (CASE WHEN ISNULL(@OrgMembershipBillId,0) = 0 THEN OMB.OrgMembershipBillId  ELSE @OrgMembershipBillId END)
		--AND OMB.TotalAmt > 0
		AND OMR.UserId = (CASE WHEN ISNULL(@UserId,0) = 0 THEN OMR.UserId  ELSE @UserId END)
		AND OMR.OrgMemberShipFeeCategoryId = (CASE WHEN ISNULL(@OrgMemberShipFeeCategoryId,0) = 0 THEN OMR.OrgMemberShipFeeCategoryId  ELSE @OrgMemberShipFeeCategoryId END)
		AND OMR.MembershipTypeId = (CASE WHEN ISNULL(@MembershipTypeId,0) = 0 THEN OMR.MembershipTypeId  ELSE @MembershipTypeId END)
		AND (OMB.FromDate BETWEEN (CASE WHEN  ISNULL(@BillFromDate,'') = '' THEN OMB.FromDate ELSE  @BillFromDate END)  
							 AND (CASE WHEN  ISNULL(@BillToDate,'') = '' THEN OMB.ToDate ELSE  @BillToDate END)
			OR OMB.ToDate BETWEEN (CASE WHEN  ISNULL(@BillFromDate,'') = '' THEN OMB.FromDate ELSE  @BillFromDate END)  
							 AND (CASE WHEN  ISNULL(@BillToDate,'') = '' THEN OMB.ToDate ELSE  @BillToDate END)
			OR (CASE WHEN  ISNULL(@BillFromDate,'') = '' THEN OMB.FromDate ELSE  @BillFromDate END)  BETWEEN OMB.FromDate AND OMB.ToDate
			OR (CASE WHEN  ISNULL(@BillToDate,'') = '' THEN OMB.ToDate ELSE  @BillToDate END) BETWEEN OMB.FromDate AND OMB.ToDate)
		AND UI.Fullname LIKE '%'+ ISNULL(@SearchText,'') +'%'

		
	
	IF @GetFor = 'paymenthistory'
	BEGIN
		SELECT ROW_NUMBER() OVER(ORDER BY T.RowNumber) AS RowNumber1
		, T.* 
		INTO #Tmp_paymenthistory 
		FROM #Tmp_PendingBill T
		WHERE T.PaidBillAmount > 0 
			OR T.UnverifiedAmount > 0;
		
		SELECT * FROM #Tmp_paymenthistory
		WHERE 
		(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber1
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_paymenthistory

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		DROP TABLE #Tmp_paymenthistory;
	END;
	ELSE IF @GetFor = 'pending' 
	BEGIN
		SELECT ROW_NUMBER() OVER(ORDER BY T.RowNumber) AS RowNumber1
		, T.* 
		INTO #Tmp_PendingBill2 
		FROM #Tmp_PendingBill T
		WHERE T.BillDueAmount > 0
		
		SELECT * FROM #Tmp_PendingBill2
		WHERE 
		(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber1;
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_PendingBill2

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		DROP TABLE #Tmp_PendingBill2;
	END;
	ELSE
	BEGIN
		SELECT T.* 
		FROM #Tmp_PendingBill T
		WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_PendingBill

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
	END;
	
	DROP TABLE #Tmp_PendingBill;
END;
	
