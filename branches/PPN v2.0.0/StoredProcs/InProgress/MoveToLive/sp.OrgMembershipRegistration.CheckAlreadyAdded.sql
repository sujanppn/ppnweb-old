/*
Created by:      Manoj Kumar Shrestha
Created Date:    28-Feb-2017
Desc:            Update Data to [dbo].[OrgMembershipRegistration] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgMembershipRegistration.Update]
@ActionType  = 'UPDATE'
,@OrgMembershipRegistrationId = 254
,@OrganizationId = 0
,@UserId = 0
,@OrgMemberShipFeeCategoryId = 0
,@MembershipTypeId = 0
,@EffectiveDate = ''
,@EffectiveToDate = ''
,@BillDueDateXML = '<ArrayOfBillDueDates> <BillDueDates> 
						<BillDueDate> </BillDueDate> <InstallmentAmount> </InstallmentAmount> 
					</BillDueDates></ArrayOfBillDueDates>'
,@MembershipFee = 0
,@DiscountAmt = 0
,@TaxAmt = 0
,@TotalAmt = 0
,@RequestingUserId = 0
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipRegistration.CheckAlreadyAdded]
(
	@OrganizationId INT = 0
	,@UserId INT = 0
	,@OrgMemberShipFeeCategoryId INT = 0
	,@MembershipTypeId SMALLINT = 0
	,@EffectiveDate DATETIME = ''
	,@EffectiveToDate DATETIME = ''
	,@BillDueDateXML 	XML = ''
	--,@PaymentFrequencyId INT = 0
	,@MembershipFee NUMERIC(12,2) = 0
	,@DiscountAmt NUMERIC(12,2) = 0
	,@TaxAmt NUMERIC(12,2) = 0
	,@TotalAmt NUMERIC(12,2) = 0
	,@AutoCancelMembership BIT = 0
	,@NumberOfInstallment INT = 1
	,@RequestingUserId INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE(), @ToDate DATETIME, @CurDateTime DATETIME = GETUTCDATE(), @BillDueDate DATETIME, @InstallmentAmount NUMERIC(12,2);
	DECLARE @MemberRegistrationOUTPUT TABLE (Id INT)
	DECLARE  @MembershipBillOUTPUT TABLE (Id INT);
	DECLARE  @FrequencyName VARCHAR(60), @PrevEffectiveDate DATE , @PreMebemrshipTypeId INT, @PrevNumberofInstallment INT
			, @PrevMembershipFeeCategoryId INT, @PrevDiscountAmt NUMERIC(12,2),@PrevEffectiveToDate DATETIME,@MaxEffectiveToDate DATETIME
			,@MinEffectiveDate DATETIME, @Cnt INT = 1, @InstallmentAmt NUMERIC(12,2), @NoOfMonth INT, @TotalInstallmentAmount NUMERIC(12,2);
	SET @ReturnPrimaryID = ''
	SET @ReturnMembershipBillId = ''
	
	IF ISNULL(@NumberOfInstallment,0) = 0
		SET @NumberOfInstallment = 1;
		
		
END;
		