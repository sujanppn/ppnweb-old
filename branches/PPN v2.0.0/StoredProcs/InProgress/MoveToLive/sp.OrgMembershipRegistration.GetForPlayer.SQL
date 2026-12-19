
/* THIS PROCEDURE IS USED TO CHECK Player Membership Registration
Created by:      Manoj Kumar Shrestha
Created Date:    31-Mar-2017
Desc:            To Get Data From [dbo].[OrgMembershipRegistration] 
Test: 
EXEC [dbo].[sp.OrgMembershipRegistration.GetForPlayer]
@OrgMembershipRegistrationId = 26168
,@UserId = 1517
,@OrganizationId = 0
,@RequestingUserId = 1517
*/

/*
Updated By: Amrit Nepal
Change Log Date: February 10, 2020
Desc: Display GenerateNextBillOn and also InfoMessage for coaches so they get informed about latest bill of player
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipRegistration.GetForPlayer]
(
	@OrgMembershipRegistrationId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@RequestingUserId INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE();
	
	IF ISNULL(@OrgMembershipRegistrationId,0) <> 0 
	BEGIN
		SELECT
			ISNULL(M.[OrgMembershipRegistrationId],0) AS OrgMembershipRegistrationId
			,M.[GenerateNextBillOn] AS GenerateNextBillOn
			, ISNULL(M.AutoCancelMembership,0) AS AutoCancelMembership
			, M.CancelBy AS CancelBy
			, (UI1.FullName) AS CancelByName
			,M.CancelledDate AS CancelledDate
			,M.CancelFrom AS CancelFrom
			,ISNULL(M.[OrganizationId],0) AS OrganizationId
			,OI.OrganizationName AS OrganizationName
			,ISNULL(M.[UserId],0) AS UserId
			, (UI.FullName) AS UserFullName
			,UI.UserEmail AS UserEmail
			,ISNULL(M.[OrgMembershipFeeCategoryId],0) AS OrgMembershipFeeCategoryId
			,OM.FeeCategory AS FeeCategory
			,ISNULL(M.[MembershipTypeId],0) AS MembershipTypeId
			,MT.MembershipTypeName AS MembershipTypeName
			,M.[EffectiveDate] AS EffectiveDate
			,M.[EffectiveToDate] AS EffectiveToDate
			,M.NumberOfInstallment AS NumberOfInstallment
			,ISNULL(M.[MembershipFee],0) AS MembershipFee
			,ISNULL(M.[DiscountAmt],0) AS DiscountAmt
			,ISNULL(M.[TaxAmt],0) AS TaxAmt
			,ISNULL(M.[TotalAmt],0) AS TotalAmt
			,VLM.OrgMembershipBillId AS OrgMembershipBillId
			,VLM.FromDate AS BillFromDate
			,VLM.ToDate AS BillToDate
			,VLM.TotalAmt AS BillAmount
			,(CASE WHEN VLM.FromDate IS NOT NULL 
				AND NOT EXISTS (SELECT 1 FROM OrgMembershipPayment MP
								INNER JOIN
								    PaymentStatus PS
								    ON PS.PaymentStatusId = MP.PaymentStatusId
							WHERE
								MP.OrgMembershipBillId = VLM.OrgMembershipBillId
								AND PS.LookupName = 'paid')
				AND EXISTS (SELECT 1 FROM CardNumber WHERE UserId = M.UserId)
				AND DATEADD(DD,6,VLM.CreatedDate) < VLM.FromDate
				THEN DATEADD(DD, 2, VLM.CreatedDate) END) AS AutomaticPaymentDate
			,CAST((CASE WHEN OMP.OrgMembershipPaymentId IS NULL THEN 0 ELSE 1 END) AS BIT) AS  IsBillPaid
		INTO #TBL_MembershipRegistration
		FROM 
			[dbo].[OrgMembershipRegistration] M  WITH(NOLOCK) 
		INNER JOIN 
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON UI.UserId = M.USerId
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
			VWLatestOrgMembershipBill VLM
			ON VLM.OrgMembershipRegistrationId = M.OrgMembershipRegistrationId
		LEFT JOIN
			OrgMembershipPayment OMP
			ON OMP.OrgMembershipBillId = VLM.OrgMembershipBillId
		LEFT JOIN
			VW_UserProfile UI1 WITH(NOLOCK)
			ON UI1.UserId = M.CancelBy
		WHERE 
			M.OrgMembershipRegistrationId = @OrgMembershipRegistrationId;

		-- Add custom info message for coach to display information about latest bill that exists for particular player
		ALTER TABLE #TBL_MembershipRegistration ADD InfoMessage VARCHAR(MAX)
		DECLARE @LatestBillFromDate DATE, @LatestBillToDate DATE;
		IF EXISTS (SELECT 1 FROM [VWLatestOrgMembershipBill] WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId)
		BEGIN
			SELECT @LatestBillFromDate = FromDate, @LatestBillToDate = ToDate FROM [dbo].[VWLatestOrgMembershipBill] WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId
			
			UPDATE #TBL_MembershipRegistration SET InfoMessage = 'Latest bill is from ' + CONVERT(VARCHAR(20),@LatestBillFromDate,111) + ' to ' + CONVERT(VARCHAR(20),@LatestBillToDate,111) + '. Updating next invoice date can result in bill gap or overlap of bill dates. For bill gap case coach can manually generate prorated bill'
		END
		
		SELECT * FROM #TBL_MembershipRegistration ORDER BY UserFullName;
		DROP TABLE #TBL_MembershipRegistration;
	END;
	ELSE
	BEGIN
		SELECT
			ISNULL(M.[OrgMembershipRegistrationId],0) AS OrgMembershipRegistrationId
			,M.[GenerateNextBillOn] AS GenerateNextBillOn
			, ISNULL(M.AutoCancelMembership,0) AS AutoCancelMembership
			, M.CancelBy AS CancelBy
			, (UI1.FullName) AS CancelByName
			,M.CancelledDate AS CancelledDate
			,M.CancelFrom AS CancelFrom
			,ISNULL(M.[OrganizationId],0) AS OrganizationId
			,OI.OrganizationName AS OrganizationName
			,ISNULL(M.[UserId],0) AS UserId
			, (UI.FullName) AS UserFullName
			,UI.UserEmail AS UserEmail
			,ISNULL(M.[OrgMembershipFeeCategoryId],0) AS OrgMembershipFeeCategoryId
			,OM.FeeCategory AS FeeCategory
			,ISNULL(M.[MembershipTypeId],0) AS MembershipTypeId
			,MT.MembershipTypeName AS MembershipTypeName
			,M.[EffectiveDate] AS EffectiveDate
			,M.[EffectiveToDate] AS EffectiveToDate
			,M.NumberOfInstallment AS NumberOfInstallment
			,ISNULL(M.[MembershipFee],0) AS MembershipFee
			,ISNULL(M.[DiscountAmt],0) AS DiscountAmt
			,ISNULL(M.[TaxAmt],0) AS TaxAmt
			,ISNULL(M.[TotalAmt],0) AS TotalAmt
			,VLM.OrgMembershipBillId AS OrgMembershipBillId
			,VLM.FromDate AS BillFromDate
			,VLM.ToDate AS BillToDate
			,VLM.TotalAmt AS BillAmount
			,(CASE WHEN VLM.FromDate IS NOT NULL 
				AND NOT EXISTS (SELECT 1 FROM OrgMembershipPayment MP
								INNER JOIN
								    PaymentStatus PS
								    ON PS.PaymentStatusId = MP.PaymentStatusId
							WHERE
								MP.OrgMembershipBillId = VLM.OrgMembershipBillId
								AND PS.LookupName = 'paid')
				AND EXISTS (SELECT 1 FROM CardNumber WHERE UserId = M.UserId)
				AND DATEADD(DD,6,VLM.CreatedDate) < VLM.FromDate
				THEN DATEADD(DD, 2, VLM.CreatedDate) END) AS AutomaticPaymentDate
			,CAST((CASE WHEN OMP.OrgMembershipPaymentId IS NULL THEN 0 ELSE 1 END) AS BIT) AS  IsBillPaid
		INTO #TBL_MembershipRegistration1
		FROM 
			[dbo].[OrgMembershipRegistration] M  WITH(NOLOCK) 
		INNER JOIN 
			[dbo].[VW_UserProfile] UI WITH (NOLOCK)
			ON UI.UserId = M.USerId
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
			VWLatestOrgMembershipBill VLM
			ON VLM.OrgMembershipRegistrationId = M.OrgMembershipRegistrationId
		LEFT JOIN
			OrgMembershipPayment OMP
			ON OMP.OrgMembershipBillId = VLM.OrgMembershipBillId
		LEFT JOIN
			VW_UserProfile UI1 WITH(NOLOCK)
			ON UI1.UserId = M.CancelBy
		WHERE 
			M.OrganizationId = @OrganizationId
			AND M.UserId = @UserId
			--AND @CurDate BETWEEN M.EffectiveDate AND M.EffectiveToDate
			AND @CurDate BETWEEN M.EffectiveDate AND 
			(CASE 
				WHEN M.CancelFrom IS NOT NULL THEN M.CancelFrom 
				WHEN M.AutoCancelMembership = 1 THEN M.EffectiveToDate
				ELSE @CurDate END)

		SELECT * FROM #TBL_MembershipRegistration1 ORDER BY UserFullName;
		DROP TABLE #TBL_MembershipRegistration1;
	END;
		
END
