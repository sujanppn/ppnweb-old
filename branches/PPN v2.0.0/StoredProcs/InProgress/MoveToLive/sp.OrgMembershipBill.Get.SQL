
/* get the Peding Bill list
Created by:      Manoj Kumar Shrestha
Created Date:    25-Apr-2017
Desc:            To Get Data From [dbo].[OrgMembershipRegistration], OrgMembershipBill
Test: 
EXEC [dbo].[sp.OrgMembershipBill.Get]
	@OrganizationId = 10
	,@UserId = 1448
	,@OrgMemberShipFeeCategoryId = 0
	,@BillState = 'all'  -- 'pending', 'paid','all'
	,@BillFromDate  = '12/1/2018'
	,@BillToDate  = '10/30/2019'
	,@MembershipTypeId = 0
	,@RequestingUserId = 0
	,@PageNumber = 1
	,@PageSize = 2
	,@ShowAll = 1
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 25-Feb-2019
Desc: PaymentStatusId, PaymentStatusName SELECTED
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipBill.Get]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@OrgMembershipBillId INT = 0
	,@OrgMemberShipFeeCategoryId INT = 0
	,@MembershipTypeId SMALLINT = 0
	,@BillState 	VARCHAR(20)= 'pending' 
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
	
	/*IF ISNULL(@BillFromDate,'') = '' AND ISNULL(@BillToDate,'') = ''
	BEGIN
		SET @BillToDate = @CurDate;
		SET @BillFromDate = DATEADD(MONTH,-1,@BillToDate);
	END;
	ELSE IF ISNULL(@BillFromDate,'') <> '' AND ISNULL(@BillToDate,'') = ''
	BEGIN
		SET @BillToDate = DATEADD(MONTH,1,@BillFromDate);
	END;
	ELSE IF ISNULL(@BillFromDate,'') = '' AND ISNULL(@BillToDate,'') <> ''
	BEGIN
		SET @BillFromDate = DATEADD(MONTH,-1,@BillToDate);
	END;*/
	
	/*CREATE TABLE #Tmp_PendingBill( RowNumber INT, OrganizationName VARCHAR(200), PlayerName VARCHAR(200),MembershipFeeCategory VARCHAR(100)
		,MembershipTypeName VARCHAR(100), MembershipFromDate DATE, MembershipToDate DATE, BillFromDate DATE, BillToDate DATE
		,MembershipFee NUMERIC(12,2), DiscountAmt NUMERIC(12,2), TaxAmt NUMERIC(12,2), BillTotalAmt NUMERIC(12,2), Remarks VARCHAR(500)
		,PaidDate DATETIME);*/

	SELECT ROW_NUMBER() OVER(ORDER BY OMB.FromDate DESC, UI.FullName) AS RowNumber
		,OMB.OrgMembershipBillId AS OrgMembershipBillId
		,OI.OrganizationName As OrganizationName
		,UI.UserId AS UserId
		, (UI.Fullname) AS PlayerName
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
		,ISNULL(OMP.PaidAmount, OMP1.PaidAmount) AS PaidAmount
		,ISNULL(OMP.TransactionFee, OMP1.TransactionFee) AS PaidTransactionFee
		,ISNULL(OMP.CreditCardFee, OMP1.CreditCardFee) AS PaidCreditCardFee
		,ISNULL(OMP.PaidDate,OMP1.PaidDate) AS PaidDate
		,ISNULL(OMP.PaymentMethodSystemName,OMP1.PaymentMethodSystemName) AS PaymentMethodSystemName
		,(SELECT Top 1 MP.ErrorRemarks FROM OrgMembershipPayment MP 
			WHERE MP.OrgMembershipBillId = OMB.OrgMembershipBillId 
				Order by MP.PaidDate)  AS ErrorRemarks
		,(SELECT Top 1 MP.PaymentTries FROM OrgMembershipPayment MP 
			WHERE MP.OrgMembershipBillId = OMB.OrgMembershipBillId 
				Order by MP.PaidDate)  AS PaymentTries  
		,(SELECT SUM(OMB1.TotalAmt) FROM OrgMembershipBill OMB1
			INNER JOIN OrgMembershipRegistration OMR1
				ON OMR1.OrgMembershipRegistrationId = OMB1.OrgMembershipRegistrationId
			LEFT JOIN OrgMembershipPayment OMP1
				ON OMP1.OrgMembershipBillId = OMB1.OrgMembershipBillId
				AND OMP1.PaymentStatusId <> --(CASE WHEN PaymentMethodSystemName = 'creditcard' THEN 
												(SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending')
											--ELSE 0 END)*/
			WHERE OMR1.UserId = OMR.UserId
			AND OMR1.OrganizationId = OMR.OrganizationId
			AND OMP1.OrgMembershipPaymentId IS NULL
				--OR OMP1.PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending'))
				
			--===AND OMR1.OrgMembershipFeeCategoryId = OMR.OrgMembershipFeeCategoryId
			--AND OMB1.OrgMembershipBillId = OMB.OrgMembershipBillId
			) AS PendingAmount
			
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
			,ISNULL(OMP.PaymentStatusId, OMP1.PaymentStatusId) AS PaymentStatusId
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
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
		ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
		AND OMP.PaymentMethodSystemName = 'CreditCard'
		AND OMP.PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus 
										WHERE LookupName IN('cancel','pending')) 
	LEFT JOIN
		[dbo].[OrgMembershipPayment] OMP1 WITH (NOLOCK)
		ON OMP1.OrgMembershipBillId = OMB.OrgMembershipBillId
		AND OMP1.PaymentMethodSystemName = 'cashcheck'
		AND OMP1.PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus 
										WHERE LookupName IN('cancel')) 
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

		/*AND (OMB.FromDate BETWEEN @BillFromDate AND @BillToDate
			OR OMB.ToDate BETWEEN @BillFromDate AND @BillToDate
			OR @BillFromDate BETWEEN OMB.FromDate AND OMB.ToDate
			OR @BillToDate BETWEEN OMB.FromDate AND OMB.ToDate)*/
		--AND OMP.OrgMembershipPaymentId IS NULL
	
	
	IF @BillState = 'pending' 
	BEGIN
		SELECT ROW_NUMBER() OVER(ORDER BY T.RowNumber) AS RowNumber1
		, T.* 
		,(SELECT PaymentStatusName FROM PaymentStatus WHERE PaymentStatusId = T.PaymentStatusId) AS PaymentStatusName
		INTO #Tmp_PendingBill1 
		FROM #Tmp_PendingBill T
		WHERE PaidDate IS NULL
		OR PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending');
		
		SELECT * FROM #Tmp_PendingBill1
		WHERE 
		(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_PendingBill1

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		DROP TABLE #Tmp_PendingBill1;
	END;
	ELSE IF @BillState = 'paid' 
	BEGIN
		SELECT ROW_NUMBER() OVER(ORDER BY T.RowNumber) AS RowNumber1
		, T.* 
		,(SELECT PaymentStatusName FROM PaymentStatus WHERE PaymentStatusId = T.PaymentStatusId) AS PaymentStatusName
		INTO #Tmp_PendingBill2 
		FROM #Tmp_PendingBill T
		WHERE PaidDate IS NOT NULL
		AND PaymentStatusId <> (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending');
		
		SELECT * FROM #Tmp_PendingBill2
		WHERE 
		(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
		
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
		,(SELECT PaymentStatusName FROM PaymentStatus WHERE PaymentStatusId = T.PaymentStatusId) AS PaymentStatusName
		FROM #Tmp_PendingBill T
		WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		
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
END
