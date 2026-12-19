
/*
Created by:      Manoj Kumar Shrestha
Created Date:    28-Feb-2017
Desc:            Update Data to [dbo].[OrgMembershipRegistration] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgMembershipRegistration.UpdateBulk]
@ActionType  = 'UPDATE'
,@OrgMembershipRegistrationId = 0
,@OrganizationId = 0
,@UserIds = ''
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

ALTER PROCEDURE [dbo].[sp.OrgMembershipRegistration.UpdateBulk]
(
	@ActionType VARCHAR(10)
	,@OrgMembershipRegistrationId INT = 0
	,@OrganizationId INT = 0
	,@UserIds VARCHAR(MAX) = ''
	,@OrgMemberShipFeeCategoryId INT = 0
	,@MembershipTypeId SMALLINT = 0
	,@EffectiveDate DATETIME = ''
	,@EffectiveToDate DATETIME = ''
	,@GenerateNextBillOnSetByCoach DATETIME = NULL
	,@BillDueDateXML 	XML = ''
	--,@PaymentFrequencyId INT = 0
	,@MembershipFee NUMERIC(12,2) = 0
	,@DiscountAmt NUMERIC(12,2) = 0
	,@TaxAmt NUMERIC(12,2) = 0
	,@TotalAmt NUMERIC(12,2) = 0
	,@NumberOfInstallment INT = 1
	,@AutoCancelMembership BIT = 0
	,@RequestingUserId INT = 0
	,@TCandCCPaidByPlayer BIT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnMembershipBillId	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(200) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @UserId INT = 0;
	
	SET @ReturnMembershipBillId = ''
	SET @MsgType = ''
	SET @MsgText = ''
	
	-- only bulk insert allowed, bulk update/delete not allowed
	IF (@ActionType = 'ADD')
	BEGIN
		BEGIN TRANSACTION MemberReg
		SELECT 
			items AS UserId
		INTO #TmpUsers
		FROM [dbo].[SplitBy](@UserIds,',');
	
		-- cursor declaration
		DECLARE UserCursor CURSOR FOR
			SELECT  UserId FROM #TmpUsers;
		
		-- cursor open
		OPEN UserCursor;	
		FETCH NEXT FROM UserCursor INTO @UserId
		
		-- while loop to create individual Membership Registration
		WHILE @@FETCH_STATUS = 0
		BEGIN
			EXEC [dbo].[sp.OrgMembershipRegistration.Update]
			@ActionType  = 'ADD'
			,@OrgMembershipRegistrationId = @OrgMembershipRegistrationId
			,@OrganizationId = @OrganizationId
			,@UserId = @UserId
			,@OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
			,@MembershipTypeId = @MembershipTypeId
			,@EffectiveDate = @EffectiveDate
			,@EffectiveToDate = @EffectiveToDate
			,@GenerateNextBillOnSetByCoach  = @GenerateNextBillOnSetByCoach
			,@BillDueDateXML = @BillDueDateXML
			,@MembershipFee = @MembershipFee
			,@DiscountAmt = @DiscountAmt
			,@TaxAmt = @TaxAmt
			,@TotalAmt = @TotalAmt
			,@NumberOfInstallment = @NumberOfInstallment
			,@AutoCancelMembership = @AutoCancelMembership
			,@RequestingUserId = @RequestingUserId
			,@TCandCCPaidByPlayer = @TCandCCPaidByPlayer
			,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT
			
			IF ISNULL(@MsgType,'') = 'ERROR'
			BEGIN
				ROLLBACK TRANSACTION ;
				RETURN;
			END;
			
			FETCH NEXT FROM UserCursor INTO @UserId;
		
		END;		
		CLOSE UserCursor;
		DEALLOCATE UserCursor;
		
		COMMIT TRANSACTION ;
	END;
	ELSE
	BEGIN
		BEGIN TRANSACTION MemReg1
		EXEC [dbo].[sp.OrgMembershipRegistration.Update]
		@ActionType  = @ActionType
		,@OrgMembershipRegistrationId = @OrgMembershipRegistrationId
		,@OrganizationId = @OrganizationId
		,@UserId = @UserId
		,@OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
		,@MembershipTypeId = @MembershipTypeId
		,@EffectiveDate = @EffectiveDate
		,@EffectiveToDate = @EffectiveToDate
		,@BillDueDateXML = @BillDueDateXML
		,@MembershipFee = @MembershipFee
		,@DiscountAmt = @DiscountAmt
		,@TaxAmt = @TaxAmt
		,@TotalAmt = @TotalAmt
		,@NumberOfInstallment = @NumberOfInstallment
		,@AutoCancelMembership = @AutoCancelMembership
		,@RequestingUserId = @RequestingUserId
		,@TCandCCPaidByPlayer = @TCandCCPaidByPlayer
		,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
		,@MsgType =	@MsgType OUTPUT
		,@MsgText =	@MsgText OUTPUT
		
		IF ISNULL(@MsgType,'') = 'ERROR'
		BEGIN
			ROLLBACK TRANSACTION ;
			RETURN;
		END;
		COMMIT TRANSACTION ;
	END;
END
