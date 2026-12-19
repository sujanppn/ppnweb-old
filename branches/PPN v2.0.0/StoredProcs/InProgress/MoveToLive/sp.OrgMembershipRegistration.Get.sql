
/*
Created by:      Manoj Kumar Shrestha
Created Date:    28-Feb-2017
Desc:            To Get Data From [dbo].[OrgMembershipRegistration] 
Test: 
EXEC [dbo].[sp.OrgMembershipRegistration.Get]
@OrgMembershipRegistrationId = 0
,@OrganizationId = 2
,@UserId = 1336
,@OrgMemberShipFeeCategoryId = 19344
,@MembershipTypeId = 0
,@EffectiveDate = ''
,@EffectiveToDate = 0
,@MembershipFee = 0
,@DiscountAmt = 0
,@TaxAmt = 0
,@TotalAmt = 0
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

ALTER PROCEDURE [dbo].[sp.OrgMembershipRegistration.Get]
(
	@OrgMembershipRegistrationId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@OrgMemberShipFeeCategoryId INT = 0
	,@MembershipTypeId SMALLINT = 0
	,@EffectiveDate DATETIME = ''
	,@EffectiveToDate DATETIME = ''
	--,@PaymentFrequencyId INT = 0
	,@MembershipFee NUMERIC(12,2) = 0
	,@DiscountAmt NUMERIC(12,2) = 0
	,@TaxAmt NUMERIC(12,2) = 0
	,@RootUrl VARCHAR(100) = 'https://api.ppnsports.com'
	,@TotalAmt NUMERIC(12,2) = 0
	,@SearchText VARCHAR(300) = ''
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE() ;
	
	IF ISNULL(@EffectiveDate,'') = ''
		SET @EffectiveDate = @CurDate;
		
	IF ISNULL(@EffectiveToDate,'') = ''
		SET @EffectiveToDate = @CurDate;
		
			
	IF ISNULL(@OrgMembershipRegistrationId,0) <> 0
	BEGIN
		WITH TMP_TBL AS
		(
		SELECT
		(ROW_NUMBER() OVER(ORDER BY UI.FullName DESC ))  AS RowNumber
		,M.OrgMembershipRegistrationId
		FROM
		[dbo].[OrgMembershipRegistration] M WITH(NOLOCK)
		INNER JOIN
			VW_UserProfile UI WITH (NOLOCK)
			ON UI.UserId = M.UserId
		WHERE 
			M.OrgMembershipRegistrationId = @OrgMembershipRegistrationId				
		)
		SELECT
			RowNumber
			,ISNULL(M.[OrgMembershipRegistrationId],0) AS OrgMembershipRegistrationId
			,ISNULL(M.IsSuspended,0) AS IsSuspended
			,ISNULL(M.[OrganizationId],0) AS OrganizationId
			,OI.OrganizationName AS OrganizationName
			,ISNULL(M.[UserId],0) AS UserId
			, (UI.FullName) AS UserFullName
			, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,ISNULL(M.[OrgMembershipFeeCategoryId],0) AS OrgMembershipFeeCategoryId
			,OM.FeeCategory AS FeeCategory
			,ISNULL(M.[MembershipTypeId],0) AS MembershipTypeId
			,MT.MembershipTypeName AS MembershipTypeName
		--	,ISNULL(CONVERT(VARCHAR(10),M.[EffectiveDate],1),'') AS EffectiveDate
		--	,ISNULL(CONVERT(VARCHAR(10),M.[EffectiveToDate],1),'') AS EffectiveToDate
			,M.[EffectiveDate] AS EffectiveDate
			,M.[EffectiveToDate] AS EffectiveToDate
			--,ISNULL(M.[BaseAmount],0) AS BaseAmount
			--,ISNULL(M.[TAandCCPaidByPlayer],0) AS TAandCCPaidByPlayer
			,ISNULL(M.[MembershipFee],0) AS MembershipFee
			,ISNULL(M.[DiscountAmt],0) AS DiscountAmt
			,ISNULL(M.[TaxAmt],0) AS TaxAmt
			,ISNULL(M.[TotalAmt],0) AS TotalAmt
			,ISNULL(M.TCandCCPaidByPlayer,OM.TCandCCPaidByPlayer) AS TCandCCPaidByPlayer
			,ISNULL(M.[TransactionFee],0) AS TransactionFee
			,ISNULL(M.[CreditCardFee],0) AS CreditCardFee
			, '[' + ISNULL(STUFF((SELECT ', ' 
							+ '{"BillDueDate":"'+ ISNULL(CONVERT(VARCHAR(35),ISNULL(BillDueDate,FromDate), 101), '') + '",'
							+ '"MembershipFee":"' + ISNULL(CAST(MembershipFee AS VARCHAR(25)),'') + '"}'
						FROM
							OrgMembershipBill
						WHERE 
							OrgMembershipRegistrationId = M.OrgMembershipRegistrationId
							AND FromDate BETWEEN [dbo].[Fn.CurrentPeriod.Get] (M.OrgMembershipRegistrationId, 'START')
											AND [dbo].[Fn.CurrentPeriod.Get] (M.OrgMembershipRegistrationId, 'END')
						 FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'), 1, 2, ''),'')
						+ ']' AS BillDueDates
			,M.[CreatedBy] AS CreatedBy
			, ISNULL(M.AutoCancelMembership,0) AS AutoCancelMembership
			, M.CancelBy AS CancelBy
			, (UI1.FirstName + ' ' + UI1.LastName) AS CancelByName
			,M.CancelledDate AS CancelledDate
			,M.CancelFrom AS CancelFrom
			,M.[CreatedDate] AS CreatedDate
			
			,(CASE WHEN M.CancelFrom IS NOT NULL AND DATEADD(MONTH,-1,M.CancelFrom) < @CurDate  THEN NULL
				WHEN M.AutoCancelMembership = 1 AND DATEADD(MONTH,-1,M.EffectiveToDate) < @CurDate THEN NULL
				ELSE (CASE WHEN M.GenerateNextBillOn IS NULL THEN
						(SELECT DATEADD(DAY,1,Todate) FROM VWLatestOrgMembershipBill VM WHERE VM.OrgMembershipRegistrationId = M.OrgMembershipRegistrationId)
				ELSE M.GenerateNextBillOn END)
				END ) AS GenerateNextBillOn
			
			--,M.GenerateNextBillOn AS GenerateNextBillOn
			,CAST((CASE WHEN (SELECT COUNT(*) FROM OrgMembershipBill OMB  
						INNER JOIN
						[dbo].[OrgMembershipPayment] OMP  WITH(NOLOCK) 
							ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON PS.PaymentStatusId = OMP.PaymentStatusId
						WHERE OMB.OrgMembershipRegistrationId = M.OrgMembershipRegistrationId
						AND PS.LookupName <> 'cancel') > 0 THEN 1 ELSE 0 END) AS BIT) AS HasPaymentLog
			
		INTO #TBL_MembershipRegistration1
		FROM 
			TMP_TBL T
		INNER JOIN 
			[dbo].[OrgMembershipRegistration] M  WITH(NOLOCK) 
			ON M.OrgMembershipRegistrationId = T.OrgMembershipRegistrationId
		INNER JOIN 
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON UI.UserId = M.USerId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UP.UserId = UI.UserId
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OI.OrganizationId = M.OrganizationId
		INNER JOIN 
			[dbo].[OrgMembershipFeeCategory] OM WITH (NOLOCK)
			ON OM.OrgMembershipFeeCategoryId = M.OrgMembershipFeeCategoryId
		INNER JOIN 
			[dbo].[MembershipType] MT WITH (NOLOCK)
			ON MT.MembershipTypeId = M.MembershipTypeId
		LEFT JOIN
			UserInfo UI1 WITH(NOLOCK)
			ON UI1.UserId = M.CancelBy
		WHERE
			(UI.FullName LIKE '%' + ISNULL(@SearchText,'') + '%'
			OR UI.FullName1 LIKE '%' + ISNULL(@SearchText,'') + '%')
		
		

		SELECT * FROM #TBL_MembershipRegistration1
		WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #TBL_MembershipRegistration1
		
		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		
		DROP TABLE #TBL_MembershipRegistration1;
	END;
	ELSE
	BEGIN

	
		WITH TMP_TBL AS
		(
		SELECT
		(ROW_NUMBER() OVER(ORDER BY UI.FullName DESC ))  AS RowNumber
		,M.OrgMembershipRegistrationId
		FROM
		[dbo].[OrgMembershipRegistration] M WITH(NOLOCK)
		INNER JOIN
			VW_UserProfile UI WITH (NOLOCK)
			ON UI.UserId = M.UserId
		WHERE 
			(ISNULL(@OrgMembershipRegistrationId,0) = 0 OR M.OrgMembershipRegistrationId = @OrgMembershipRegistrationId)
			AND (ISNULL(@OrganizationId,0) = 0 OR M.OrganizationId = @OrganizationId)
			AND (ISNULL(@UserId,0) = 0 OR M.UserId = @UserId)
			AND (ISNULL(@OrgMembershipFeeCategoryId,0) = 0 OR M.OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId)
			AND (ISNULL(@MembershipTypeId,0) = 0 OR M.MembershipTypeId = @MembershipTypeId)
			AND (@EffectiveDate BETWEEN M.EffectiveDate AND (CASE WHEN M.AutoCancelMembership = 1 THEN M.EffectiveToDate
					WHEN M.CancelFrom IS NOT NULL THEN M.CancelFrom ELSE @EffectiveDate END)
				OR @EffectiveToDate BETWEEN M.EffectiveDate AND (CASE WHEN M.AutoCancelMembership = 1 THEN M.EffectiveToDate
					WHEN M.CancelFrom IS NOT NULL THEN M.CancelFrom ELSE @EffectiveToDate END)
				OR M.EffectiveDate BETWEEN @EffectiveDate AND @EffectiveToDate
				OR (CASE WHEN M.AutoCancelMembership = 1 THEN M.EffectiveToDate
					WHEN M.CancelFrom IS NOT NULL THEN M.CancelFrom ELSE @CurDate END) BETWEEN @EffectiveDate AND @EffectiveToDate)
			--AND (ISNULL(@EffectiveDate,'') = '' OR M.EffectiveDate = @EffectiveDate)
			--AND (ISNULL(@EffectiveToDate,'') = '' OR M.EffectiveToDate = @EffectiveToDate)
			AND (ISNULL(@MembershipFee,0) = 0 OR M.MembershipFee = @MembershipFee)
			AND (ISNULL(@DiscountAmt,0) = 0 OR M.DiscountAmt = @DiscountAmt)
			AND (ISNULL(@TaxAmt,0) = 0 OR M.TaxAmt = @TaxAmt)
			AND (ISNULL(@TotalAmt,0) = 0 OR M.TotalAmt = @TotalAmt)
		)
		SELECT
			RowNumber
			,ISNULL(M.[OrgMembershipRegistrationId],0) AS OrgMembershipRegistrationId
			,ISNULL(M.IsSuspended,0) AS IsSuspended
			,ISNULL(M.[OrganizationId],0) AS OrganizationId
			,OI.OrganizationName AS OrganizationName
			,ISNULL(M.[UserId],0) AS UserId
			, (UI.FullName) AS UserFullName
			, (CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN @RootURL+UP.[UserProfileImage] ELSE '' END) AS UserProfileImage
			,ISNULL(M.[OrgMembershipFeeCategoryId],0) AS OrgMembershipFeeCategoryId
			,OM.FeeCategory AS FeeCategory
			,ISNULL(M.[MembershipTypeId],0) AS MembershipTypeId
			,MT.MembershipTypeName AS MembershipTypeName
		--	,ISNULL(CONVERT(VARCHAR(10),M.[EffectiveDate],1),'') AS EffectiveDate
		--	,ISNULL(CONVERT(VARCHAR(10),M.[EffectiveToDate],1),'') AS EffectiveToDate
			,M.[EffectiveDate] AS EffectiveDate
			,M.[EffectiveToDate] AS EffectiveToDate
			--,ISNULL(M.[BaseAmount],0) AS BaseAmount
			--,ISNULL(M.[TAandCCPaidByPlayer],0) AS TAandCCPaidByPlayer
			,ISNULL(M.[MembershipFee],0) AS MembershipFee
			,ISNULL(M.[DiscountAmt],0) AS DiscountAmt
			,ISNULL(M.[TaxAmt],0) AS TaxAmt
			,ISNULL(M.[TotalAmt],0) AS TotalAmt
			,ISNULL(M.TCandCCPaidByPlayer,OM.TCandCCPaidByPlayer) AS TCandCCPaidByPlayer
			,ISNULL(M.[TransactionFee],0) AS TransactionFee
			,ISNULL(M.[CreditCardFee],0) AS CreditCardFee
			, '[' + STUFF((SELECT ', ' 
							+ '{"BillDueDate":"'+ ISNULL(CONVERT(VARCHAR(35),ISNULL(BillDueDate, FromDate), 101), '') + '",'
							+ '"MembershipFee":"' + ISNULL(CAST(MembershipFee AS VARCHAR(25)),'') + '"}'
						FROM
							OrgMembershipBill
						WHERE 
							OrgMembershipRegistrationId = M.OrgMembershipRegistrationId
							AND FromDate BETWEEN [dbo].[Fn.CurrentPeriod.Get] (M.OrgMembershipRegistrationId, 'START')
											AND [dbo].[Fn.CurrentPeriod.Get] (M.OrgMembershipRegistrationId, 'END')
						 FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'), 1, 2, '')
						+ ']' AS BillDueDates
			,M.[CreatedBy] AS CreatedBy
			, ISNULL(M.AutoCancelMembership,0) AS AutoCancelMembership
			, M.CancelBy AS CancelBy
			, (UI1.FirstName + ' ' + UI1.LastName) AS CancelByName
			,M.CancelledDate AS CancelledDate
			,M.CancelFrom AS CancelFrom
			,M.[CreatedDate] AS CreatedDate
			,(CASE WHEN M.CancelFrom IS NOT NULL AND DATEADD(MONTH,-1,M.CancelFrom) < @CurDate  THEN NULL
				WHEN M.AutoCancelMembership = 1 AND DATEADD(MONTH,-1,M.EffectiveToDate) < @CurDate THEN NULL
				ELSE (CASE WHEN M.GenerateNextBillOn IS NULL THEN
						(SELECT DATEADD(DAY,1,Todate) FROM VWLatestOrgMembershipBill VM WHERE VM.OrgMembershipRegistrationId = M.OrgMembershipRegistrationId)
				ELSE M.GenerateNextBillOn END)
				END ) AS GenerateNextBillOn
			,CAST((CASE WHEN (SELECT COUNT(*) FROM OrgMembershipBill OMB  
						INNER JOIN
						[dbo].[OrgMembershipPayment] OMP  WITH(NOLOCK) 
							ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
						INNER JOIN
							[dbo].[PaymentStatus] PS WITH (NOLOCK)
							ON PS.PaymentStatusId = OMP.PaymentStatusId
						WHERE OMB.OrgMembershipRegistrationId = M.OrgMembershipRegistrationId
						AND PS.LookupName <> 'cancel') > 0 THEN 1 ELSE 0 END) AS BIT) AS HasPaymentLog
			
		INTO #TBL_MembershipRegistration
		FROM 
			TMP_TBL T
		INNER JOIN 
			[dbo].[OrgMembershipRegistration] M  WITH(NOLOCK) 
			ON M.OrgMembershipRegistrationId = T.OrgMembershipRegistrationId
		INNER JOIN 
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON UI.UserId = M.USerId
		INNER JOIN
			[dbo].[UserProfile] UP WITH (NOLOCK)
			ON UP.UserId = UI.UserId
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON OI.OrganizationId = M.OrganizationId
		INNER JOIN 
			[dbo].[OrgMembershipFeeCategory] OM WITH (NOLOCK)
			ON OM.OrgMembershipFeeCategoryId = M.OrgMembershipFeeCategoryId
		INNER JOIN 
			[dbo].[MembershipType] MT WITH (NOLOCK)
			ON MT.MembershipTypeId = M.MembershipTypeId
		LEFT JOIN
			VWTerminatedUser VU
			ON VU.OrganizationId = M.OrganizationId
			AND VU.UserId = M.UserId
		LEFT JOIN
			UserInfo UI1 WITH(NOLOCK)
			ON UI1.UserId = M.CancelBy
		WHERE
			VU.OrgUserStatusId IS NULL AND
			(UI.FullName LIKE '%' + ISNULL(@SearchText,'') + '%'
			OR UI.FullName1 LIKE '%' + ISNULL(@SearchText,'') + '%')
		

		SELECT * FROM #TBL_MembershipRegistration
		WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		ORDER BY RowNumber
		
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #TBL_MembershipRegistration
		
		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		
		DROP TABLE #TBL_MembershipRegistration;
	END;
	
	
END
