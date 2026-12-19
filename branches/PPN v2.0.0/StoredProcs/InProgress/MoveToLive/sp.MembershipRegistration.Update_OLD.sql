
/*
Created by:      Manoj Kumar Shrestha
Created Date:    28-Feb-2017
Desc:            Update Data to [dbo].[MembershipRegistration] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.MembershipRegistration.Update]
@ActionType  = 'UPDATE'
,@MembershipRegistrationId = 0
,@OrganizationId = 0
,@UserIds = ''
,@OrgMemberShipFeeCategoryId = 0
,@MembershipTypeId = 0
,@EffectiveDate = ''
,@EffectiveToDate = ''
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

ALTER PROCEDURE [dbo].[sp.MembershipRegistration.Update]
(
	@ActionType VARCHAR(10)
	,@MembershipRegistrationId INT = 0
	,@OrganizationId INT = 0
	,@UserIds VARCHAR(MAX) = ''
	,@OrgMemberShipFeeCategoryId INT = 0
	,@MembershipTypeId SMALLINT = 0
	,@EffectiveDate DATETIME = ''
	,@EffectiveToDate DATETIME = ''
	--,@PaymentFrequencyId INT = 0
	,@MembershipFee NUMERIC = 0
	,@DiscountAmt NUMERIC = 0
	,@TaxAmt NUMERIC = 0
	,@TotalAmt NUMERIC = 0
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@ReturnMembershipBillId	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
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
			EXEC [dbo].[sp.MembershipRegistration.Update]
			@ActionType  = 'ADD'
			,@MembershipRegistrationId = @MembershipRegistrationId
			,@OrganizationId = @OrganizationId
			,@UserId = @UserId
			,@OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
			,@MembershipTypeId = @MembershipTypeId
			,@EffectiveDate = @EffectiveDate
			,@EffectiveToDate = @EffectiveToDate
			,@MembershipFee = @MembershipFee
			,@DiscountAmt = @DiscountAmt
			,@TaxAmt = @TaxAmt
			,@TotalAmt = @TotalAmt
			,@RequestingUserId = @RequestingUserId
			,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
			,@MsgType =	@MsgType OUTPUT
			,@MsgText =	@MsgText OUTPUT
			
			IF ISNULL(@MsgType,'') = 'ERROR'
			BEGIN
				ROLLBACK TRANSACTION MemberReg;
				RETURN;
			END;
			
			FETCH NEXT FROM UserCursor INTO @UserId;
		
		END;		
		CLOSE UserCursor;
		DEALLOCATE UserCursor;
		
		COMMIT TRANSACTION MemberReg;
	END;
		
		
	DECLARE @CurDate DATE = GETUTCDATE() ;
	DECLARE @MemberRegistrationOUTPUT TABLE (Id INT)
	DECLARE  @MembershipBillOUTPUT TABLE (Id INT);
	SET @ReturnPrimaryID = ''
	SET @ReturnMembershipBillId = ''
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[MembershipRegistration] WHERE [MembershipRegistrationId] = @MembershipRegistrationId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		IF (@ActionType = 'ADD')
		BEGIN
			SELECT 
				items AS UserId
			INTO #TmpUsers
			FROM [dbo].[SplitBy](@UserIds,',');
			
			
			
			INSERT INTO [dbo].[MembershipRegistration]
			(
				[OrganizationId]
				,[UserId]
				,[OrgMemberShipFeeCategoryId]
				,[MembershipTypeId]
				,[EffectiveDate]
				,[EffectiveToDate]
				,[MembershipFee]
				,[DiscountAmt]
				,[TaxAmt]
				,[TotalAmt]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.MembershipRegistrationId INTO @MemberRegistrationOUTPUT
			SELECT 
				@OrganizationId
				,UserId
				,@OrgMemberShipFeeCategoryId
				,@MembershipTypeId
				,@EffectiveDate
				,@EffectiveToDate
				,@MembershipFee
				,@DiscountAmt
				,@TaxAmt
				,@TotalAmt
				,@RequestingUserId
				,@CurDate
			FROM #TmpUsers;
			
			SET  @ReturnPrimaryID =  ''
			
			
			
			--========= ==========
			DECLARE @ToDate DATETIME , @FrequencyName VARCHAR(60)
			SELECT @FrequencyName = MembershipTypeName FROM MembershipType WITH (NOLOCK)
			WHERE MembershipTypeId = @MembershipTypeId;
			
			IF @FrequencyName = 'monthly'
				SET @ToDate = DATEADD(DD,-1,DATEADD(MM,1,@EffectiveDate));
			ELSE IF @FrequencyName = 'annual'
				SET @ToDate = DATEADD(DD,-1,DATEADD(YY,1,@EffectiveDate));
			
			--========= generating bill for Membership Registration ==========
			INSERT INTO OrgMembershipBill
			(MembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
			,TotalAmt ,  PaymentStatusId, Remarks,  CreatedDate)
			OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
			SELECT Id, @EffectiveDate, @ToDate, @MembershipFee, @DiscountAmt, @TaxAmt 
			,@TotalAmt , (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending') 
			, 'Member Registration Bill' , @CurDate FROM @MemberRegistrationOUTPUT;
		
			/*INSERT INTO [dbo].[MembershipRegistration]
			(
				[OrganizationId]
				,[UserId]
				,[OrgMemberShipFeeCategoryId]
				,[MembershipTypeId]
				,[EffectiveDate]
				,[EffectiveToDate]
				,[MembershipFee]
				,[DiscountAmt]
				,[TaxAmt]
				,[TotalAmt]
				,[CreatedBy]
				,[CreatedDate]
			)
			OUTPUT inserted.MembershipRegistrationId INTO @MemberRegistrationOUTPUT
			VALUES
			(
				@OrganizationId
				,@UserId
				,@OrgMemberShipFeeCategoryId
				,@MembershipTypeId
				,@EffectiveDate
				,@EffectiveToDate
				,@MembershipFee
				,@DiscountAmt
				,@TaxAmt
				,@TotalAmt
				,@RequestingUserId
				,@CurDate
			);
			
			SELECT @ReturnPrimaryID =  Id FROM @MemberRegistrationOUTPUT
			
			
			
			--========= ==========
			DECLARE @ToDate DATETIME , @FrequencyName VARCHAR(60)
			SELECT @FrequencyName = MembershipTypeName FROM MembershipType WITH (NOLOCK)
			WHERE MembershipTypeId = @MembershipTypeId;
			
			IF @FrequencyName = 'monthly'
				SET @ToDate = DATEADD(DD,-1,DATEADD(MM,1,@EffectiveDate));
			ELSE IF @FrequencyName = 'annual'
				SET @ToDate = DATEADD(DD,-1,DATEADD(YY,1,@EffectiveDate));
			
			--========= generating bill for Membership Registration ==========
			INSERT INTO OrgMembershipBill
			(MembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
			,TotalAmt ,  PaymentStatusId, Remarks,  CreatedDate)
			OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
			VALUES
			(@ReturnPrimaryID, @EffectiveDate, @ToDate, @MembershipFee, @DiscountAmt, @TaxAmt 
			,@TotalAmt , (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending') 
			, 'Member Registration Bill' , @CurDate);
			SELECT @ReturnMembershipBillId = Id FROM @MembershipBillOUTPUT;
			*/
			
			SET @ReturnMembershipBillId = ''
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			UPDATE [dbo].[MembershipRegistration]
			SET
				[EffectiveDate] = CASE WHEN ISNULL(@EffectiveDate,'') = '' THEN [EffectiveDate] ELSE @EffectiveDate END
				,[EffectiveToDate] = CASE WHEN ISNULL(@EffectiveToDate,'') = '' THEN [EffectiveToDate] ELSE @EffectiveToDate END
				--,[PaymentFrequencyId] = CASE WHEN ISNULL(@PaymentFrequencyId,0) = 0 THEN [PaymentFrequencyId] ELSE @PaymentFrequencyId END
				,[MembershipFee] = CASE WHEN ISNULL(@MembershipFee,'') = '' THEN [MembershipFee] ELSE @MembershipFee END
				,[DiscountAmt] = CASE WHEN ISNULL(@DiscountAmt,'') = '' THEN [DiscountAmt] ELSE @DiscountAmt END
				,[TaxAmt] = CASE WHEN ISNULL(@TaxAmt,'') = '' THEN [TaxAmt] ELSE @TaxAmt END
				,[TotalAmt] = CASE WHEN ISNULL(@TotalAmt,'') = '' THEN [TotalAmt] ELSE @TotalAmt END				
			WHERE MembershipRegistrationId = @MembershipRegistrationId


			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@MembershipRegistrationId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
		END
	END
	ELSE
	BEGIN
		-- MEMBER HAS DONE THE PAYMENT, DO NOT ALLOW TO DELETE
		IF EXISTS (SELECT 1 FROM [dbo].[OrgMemberShipPayment] WITH (NOLOCK)
					WHERE OrgMembershipBillId IN (SELECT OrgMembershipBillId FROM [dbo].[OrgMembershipBill] WITH (NOLOCK)
												WHERE MembershipRegistrationId = @MembershipRegistrationId))
		BEGIN
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@MembershipRegistrationId)
			SET @MsgType='ERROR'
			SET @MsgText='Payment data found.'
		END;
		ELSE	-- DELETE BILL THEN AFTER Membership Registration
		BEGIN
			-- DELETE ALL THE BILL GENERATED
			DELETE FROM [dbo].[OrgMembershipBill] 
			WHERE MembershipRegistrationId = @MembershipRegistrationId;
			
			DELETE FROM [dbo].[MembershipRegistration]
				WHERE MembershipRegistrationId = @MembershipRegistrationId
		END;
		/*UPDATE [dbo].[MembershipRegistration]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
		WHERE MembershipRegistrationId = @MembershipRegistrationId*/
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@MembershipRegistrationId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
