/* get the Peding Membership Bill list
Created by:      Manoj Kumar Shrestha
Created Date:    25-Apr-2017
Desc:            To Get Data From [dbo].[OrgMembershipRegistration], OrgMembershipBill
Test: 
EXEC [dbo].[sp.OrgMembershipPendingBill.Get]
	@OrganizationId = 2
	,@UserId = 0
	,@OrgMemberShipFeeCategoryId = 0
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

ALTER PROCEDURE [dbo].[sp.OrgMembershipPendingBill.Get]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@OrgMemberShipFeeCategoryId INT = 0
	,@MembershipTypeId SMALLINT = 0
	--,@EffectiveDate DATETIME = ''
	--,@EffectiveToDate DATETIME = ''
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;
	
	
	SELECT ROW_NUMBER() OVER(ORDER BY OMB.FromDate, UI.FirstName) AS RowNumber
		,OI.OrganizationName As OrganizationName
		, (UI.Firstname + ' ' + UI.Lastname) AS PlayerName
		,OMC.ShortName AS MembershipFeeCategory 
		,MT.MembershipTypeName AS MembershipTypeName
		,OMR.EffectiveDate AS MembershipFromDate
		,OMR.EffectiveToDate AS MembershipToDate
		,OMB.OrgMembershipBillId AS OrgMembershipBillId
		,OMB.FromDate AS BillFromDate
		,OMB.ToDate AS BillToDate
		,OMB.MembershipFee AS MembershipFee
		,OMB.DiscountAmt AS DiscountAmt
		,OMB.TaxAmt AS TaxAmt
		,OMB.TotalAmt AS BillTotalAmt
		,OMB.Remarks AS Remarks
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
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON UI.UserId = OMR.UserId
	LEFT JOIN
		[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
		ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
		AND OMP.PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'cancel')
	WHERE
		OMR.OrganizationId = (CASE WHEN ISNULL(@OrganizationId,0) = 0 THEN OMR.OrganizationId  ELSE @OrganizationId END)
		AND OMR.UserId = (CASE WHEN ISNULL(@UserId,0) = 0 THEN OMR.UserId  ELSE @UserId END)
		AND OMR.OrgMemberShipFeeCategoryId = (CASE WHEN ISNULL(@OrgMemberShipFeeCategoryId,0) = 0 THEN OMR.OrgMemberShipFeeCategoryId  ELSE @OrgMemberShipFeeCategoryId END)
		AND OMR.MembershipTypeId = (CASE WHEN ISNULL(@MembershipTypeId,0) = 0 THEN OMR.MembershipTypeId  ELSE @MembershipTypeId END)
		AND OMP.OrgMembershipPaymentId IS NULL
	
	
	
	

	SELECT * FROM #Tmp_PendingBill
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
	
	DROP TABLE #Tmp_PendingBill;
END
