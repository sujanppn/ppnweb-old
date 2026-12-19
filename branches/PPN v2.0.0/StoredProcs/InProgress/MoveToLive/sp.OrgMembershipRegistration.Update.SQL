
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
Updated By: Manoj Kumar Shrestha
Change Log Date: 7-Sep-2018
Desc: TransactionFee and CreditCardFee Field is added on OrgMembershipRegistration and OrgMembershipBill

Updated By: Manoj Kumar Shrestha
Change Log Date: 20-Sep-2018
Desc: 'GenerateNextBillOn' WILL BE UPDATED when bill is created

Updated By: Manoj Kumar Shrestha
Change Log Date: 27-Sep-2018
Desc: HasFixedBillingDay BIT, @MonthDayToBill smallint field is added on OrgMembershipfeeCategory Table, to generate bill according to monthdaytobill

Updated By: Manoj Kumar Shrestha
Change Log Date: 25-Feb-2019
Desc: if @ActionType = 'DELETE', Delete pending/cancel bill payment and delete registration

Updated By: Amrit Nepal
Change Log Date: 2019-12-24
Desc: If Player's membership was cancelled in the past, then allow such players to be added again

Updated By: Amrit Nepal
Change Log Date: 2020-02-14
Desc: While adding new membership, coach can set GenerateNextBillOn date, if it is not provided, then it will calculate date based on Fee Category Date
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipRegistration.Update]
(
	@ActionType VARCHAR(10)
	,@OrgMembershipRegistrationId INT = 0
	,@OrganizationId INT = 0
	,@UserId INT = 0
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
	,@AutoCancelMembership BIT = 0
	,@NumberOfInstallment INT = 1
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
	DECLARE @CurDate DATE = GETUTCDATE(), @ToDate DATETIME, @CurDateTime DATETIME = GETUTCDATE(), @BillDueDate DATETIME, @InstallmentAmount NUMERIC(12,2)
		,@ExistEffectiveDate DATETIME, @ExistOrgMemberShipFeeCategoryId INT;
	DECLARE @CurYear SMALLINT, @CurMonth SMALLINT, @CurDay SMALLINT, @EnableMultipleMembership BIT;
	DECLARE @HasFixedBillingDay BIT, @MonthDayToBill SMALLINT, @NewBillFromDate DATE,@LastdayOfMonth SMALLINT
	DECLARE @TransactionFee NUMERIC(12,2),@CreditCardFee NUMERIC(12,2), @CreditCardPercent NUMERIC(5,2) = 3.5
	DECLARE @MemberRegistrationOUTPUT TABLE (Id INT)
	DECLARE  @MembershipBillOUTPUT TABLE (Id INT);
	DECLARE  @FrequencyName VARCHAR(60), @PrevEffectiveDate DATE , @PreMebemrshipTypeId INT, @PrevNumberofInstallment INT
			, @PrevMembershipFeeCategoryId INT, @PrevDiscountAmt NUMERIC(12,2),@PrevEffectiveToDate DATETIME,@MaxEffectiveToDate DATETIME
			,@MinEffectiveDate DATETIME, @Cnt INT = 1, @InstallmentAmt NUMERIC(12,2), @NoOfMonth INT, @TotalInstallmentAmount NUMERIC(12,2);
	SET @ReturnPrimaryID = ''
	SET @ReturnMembershipBillId = ''
	
	IF ISNULL(@NumberOfInstallment,0) = 0
		SET @NumberOfInstallment = 1;

	IF @NumberOfInstallment > 4
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Maximum 4 installment allowed.'
		RETURN;
	END;

	IF ISNULL(@GenerateNextBillOnSetByCoach,'') <> '' AND  @GenerateNextBillOnSetByCoach < @EffectiveDate
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Invoice date must be greater than membership start date.'
		RETURN;
	END
	
	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration] WHERE [OrgMembershipRegistrationId] = @OrgMembershipRegistrationId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	IF (@ActionType <> 'DELETE')
	BEGIN
	
		
		--========== MembershipFee
		SELECT @HasFixedBillingDay = HasFixedBillingDay, @MonthDayToBill = MonthDayToBill
		FROM
			OrgMembershipFeeCategory OMF
		WHERE 
			OMF.OrgMembershipFeeCategoryId = @OrgMembershipFeeCategoryId;
		

		-- FIND OUT THE BILL DATE
		IF @HasFixedBillingDay = 1
		BEGIN
			IF ISNULL(@GenerateNextBillOnSetByCoach,'') <> ''
			BEGIN
				SET @NewBillFromDate = @GenerateNextBillOnSetByCoach
			END
			ELSE
			BEGIN
				IF @MonthDayToBill < 1 OR @MonthDayToBill > 31
					BEGIN
						SET @ReturnPrimaryID = ''
						SET @MsgType='ERROR'
						SET @MsgText='Day of month must be between 1 to 31.'
						RETURN;
					END;
		
					SET @CurYear = DATEPART(YEAR,@EffectiveDate);
					SET @CurMonth = DATEPART(MONTH,@EffectiveDate);
					SET @CurDay = DATEPART(DAY,@EffectiveDate);
			
					IF @CurDay = @MonthDayToBill
					BEGIN
						SET @NewBillFromDate = @EffectiveDate;
					END;
					ELSE IF @CurDay < @MonthDayToBill
					BEGIN
						-- LAST DATE OF CURRENT MONTH (end of month date)
						SET @LastdayOfMonth = DATEPART(DD,EOMONTH ( @EffectiveDate ) );
						IF @LastdayOfMonth < @MonthDayToBill
						BEGIN
							SET @NewBillFromDate = DATEFROMPARTS(@CurYear, @CurMonth, @LastdayOfMonth);
						END
						ELSE
						BEGIN
							SET @NewBillFromDate = DATEFROMPARTS(@CurYear, @CurMonth, @MonthDayToBill);
						END;
					END;
				ELSE
					BEGIN
						-- GENERATE BILL FROM NEXT MONTH
						SET @NewBillFromDate = DATEADD(MM,1,DATEFROMPARTS(@CurYear, @CurMonth, @MonthDayToBill));
					END;
			END
		END;
		ELSE
		BEGIN
			IF ISNULL(@GenerateNextBillOnSetByCoach,'') <> ''
			BEGIN
				SET @NewBillFromDate = @GenerateNextBillOnSetByCoach
			END
			ELSE
			BEGIN
				SET @NewBillFromDate = @EffectiveDate;
			END
		END;
		
		--===========================
		
		SELECT
			ROW_NUMBER() OVER(ORDER BY T.C.value('BillDueDate[1]','DATETIME')) AS RowNumber
			,T.C.value('BillDueDate[1]','DATETIME') AS BillDueDate
			,T.C.value('InstallmentAmount[1]','NUMERIC(12,2)') AS InstallmentAmount
		INTO
			#Tmp_BillDueDate
		FROM
			@BillDueDateXML.nodes('/ArrayOfBillDueDates/BillDueDates') T(C)
			
		SELECT @TotalInstallmentAmount  = SUM(InstallmentAmount) FROM #Tmp_BillDueDate;
		
		IF ISNULL(@TotalInstallmentAmount,0) <> 0
		BEGIN
			IF @TotalInstallmentAmount <> @TotalAmt 
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='InstallmentAmount not matched with total membership fee.'
				RETURN;
			END;
		END;	
		
		--=========== Calculation of Transaction Fee and Credit Fee
		IF @TCandCCPaidByPlayer = 1
		BEGIN
			IF @TotalAmt = 0 
			BEGIN
				SET @TransactionFee = 0 ;
				SET @CreditCardFee = 0 ;
			END;
			ELSE
			BEGIN
				SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@TotalAmt);
				SET @CreditCardFee = ((@TotalAmt + @TransactionFee) * @CreditCardPercent/100) + 0.30 ;
			END;
		END;
		ELSE
		BEGIN
			SET @TransactionFee = 0;
			SET @CreditCardFee = 0;
		END;
		
		--=== Membership date should not be past dated
		/*IF @EffectiveDate < DATEADD(DD,-5,@CurDate)
		BEGIN
			SET @ReturnPrimaryID =''
			SET @MsgType='ERROR'
			SET @MsgText='Membership begin date cannot be past date.';
			RETURN;
		END;*/
	
		IF (@ActionType = 'ADD')
		BEGIN
		
			--========= ==========			
			SELECT @FrequencyName = MembershipTypeName FROM MembershipType WITH (NOLOCK)
			WHERE MembershipTypeId = @MembershipTypeId;
			
			
			--========= check if multiple Membership Is allowed or not
			SELECT @EnableMultipleMembership = ISNULL(EnableMultipleMembership,1)
			FROM
				OrgMembershipPaymentSetting
			WHERE	
				OrganizationId = @OrganizationId;
			
			IF @EnableMultipleMembership IS NULL
				SET @EnableMultipleMembership = 1
				
			IF @EnableMultipleMembership = 1
			BEGIN
				--check if player has already SAME Membership or not (check using Effective from date)
				IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
							WHERE MR.OrganizationId = @OrganizationId
							AND MR.UserId = @UserId
							AND MR.OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
							AND MR.CancelledDate IS NULL
							AND (@EffectiveDate BETWEEN MR.EffectiveDate AND 
								(CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
									WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveDate END)
								OR @EffectiveToDate BETWEEN MR.EffectiveDate AND 
								(CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
									WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveToDate END)
								OR MR.EffectiveDate BETWEEN @EffectiveDate AND @EffectiveToDate
								OR MR.EffectiveToDate BETWEEN @EffectiveDate AND @EffectiveToDate)
							)
				BEGIN
					
					SET @ReturnPrimaryID =''
					SET @MsgType='ERROR'
					SET @MsgText='User already have same Membership with date overlap.';
					RETURN;					
							
				END;

				IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
							WHERE MR.OrganizationId = @OrganizationId
							AND MR.UserId = @UserId
							AND MR.OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
							AND MR.CancelledDate IS NULL
							AND MR.CancelFrom IS NULL
							AND MR.EffectiveDate > GETUTCDATE()
							)
				BEGIN
					SET @ReturnPrimaryID =''
					SET @MsgType='ERROR'
					SET @MsgText='User already has same membership starting in future date.';
					RETURN;		
				END;
				
			/*	--check if player has already Membership or not (check using Effective to date)
				IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
							WHERE MR.OrganizationId = @OrganizationId
							AND MR.UserId = @UserId
							AND MR.OrgMembershipRegistrationId= @OrgMembershipRegistrationId
							AND @EffectiveToDate BETWEEN MR.EffectiveDate AND 
								(CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
									WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveToDate END))
				BEGIN
					
					SET @ReturnPrimaryID =''
					SET @MsgType='ERROR'
					SET @MsgText='User already have same Membership';
					RETURN;						
					
				END;*/
			
			END;
			ELSE  -- single Membership allowed for organization Player
			BEGIN
				
				
				--BEGIN TRANSACTION 
				--SAVE TRANSACTION AddRegistration
				--check if player has already Membership or not (check using Effective from date)
				IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
							WHERE MR.OrganizationId = @OrganizationId
							AND MR.UserId = @UserId
							--AND MR.OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
							AND @EffectiveDate BETWEEN MR.EffectiveDate AND 
								(CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
									WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveDate END))
				BEGIN
					IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
							WHERE MR.OrganizationId = @OrganizationId
							AND MR.UserId = @UserId
							AND MR.OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
							AND @EffectiveDate BETWEEN MR.EffectiveDate AND 
								(CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
									WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveDate END))
					BEGIN
						SET @ReturnPrimaryID =''
						SET @MsgType='ERROR'
						SET @MsgText='User already have same Membership. Please, check the start date.';
						RETURN;					
					END;
				
					-- selecting active Org Membership
									
					SELECT @OrgMembershipRegistrationId = MR.OrgMembershipRegistrationId, @ExistOrgMemberShipFeeCategoryId = OrgMemberShipFeeCategoryId
					FROM 
						[dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
					WHERE 
						MR.OrganizationId = @OrganizationId
						AND MR.UserId = @UserId
						AND @EffectiveDate BETWEEN MR.EffectiveDate AND 
							 (CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
							WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveDate END)
					
					-- if Membership is already paid, cancel it and create new one
					-- Membership Registration Payment is done
					IF EXISTS (SELECT 1 FROM 
									OrgMembershipBill OMB WITH (NOLOCK)
								INNER JOIN
									OrgMembershipPayment OMP WITH (NOLOCK)
									ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
								WHERE 
									OMB.OrgMembershipRegistrationId = @OrgMembershipRegistrationId )
					BEGIN										
						--==========
						IF @ExistOrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
						BEGIN
							SET @ReturnPrimaryID =''
							SET @MsgType='ERROR'
							SET @MsgText='User already have same Membership. Please, check the start date.';
							RETURN;					
						END;
						
						UPDATE
							[dbo].[OrgMembershipRegistration]
						SET
							CancelBy = @RequestingUserId
							,CancelledDate = @CurDateTime
							,CancelFrom = (CASE WHEN EffectiveDate > DATEADD(DAY,-1,@EffectiveDate) THEN EffectiveDate ELSE DATEADD(DAY,-1,@EffectiveDate) END)
						WHERE
							OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
							
					END;
					ELSE -- NON OF BILL IS PAID
					BEGIN
						-- DELETE BILL IF ANY OF 
						DELETE FROM OrgMembershipBill WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId
						
						-- THEN DELETE THE OrgMembershipRegistration
						DELETE FROM OrgMembershipRegistration WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
						
					END;			
				END;
				
				--check if player has already Membership or not (check using Effective to date)
				IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
							WHERE MR.OrganizationId = @OrganizationId
							AND MR.UserId = @UserId
							AND @EffectiveToDate BETWEEN MR.EffectiveDate AND 
								(CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
									WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveToDate END))
				BEGIN
					IF EXISTS (SELECT 1 FROM [dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
							WHERE MR.OrganizationId = @OrganizationId
							AND MR.UserId = @UserId
							AND MR.OrgMembershipRegistrationId= @OrgMembershipRegistrationId
							AND @EffectiveToDate BETWEEN MR.EffectiveDate AND 
								(CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
									WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveToDate END))
					BEGIN
						SET @ReturnPrimaryID =''
						SET @MsgType='ERROR'
						SET @MsgText='User already have same Membership';
						RETURN;						
					END;	
						
						
					-- selecting active Org Membership
					SELECT @OrgMembershipRegistrationId = MR.OrgMembershipRegistrationId, @ExistEffectiveDate = MR.EffectiveDate
					FROM 
						[dbo].[OrgMembershipRegistration]  MR WITH (NOLOCK)
					WHERE 
						MR.OrganizationId = @OrganizationId
						AND MR.UserId = @UserId
						AND @EffectiveToDate BETWEEN MR.EffectiveDate AND 
							 (CASE WHEN MR.CancelFrom IS NOT NULL THEN MR.CancelFrom
							WHEN MR.AutoCancelMembership = 1 THEN MR.EffectiveToDate ELSE @EffectiveToDate END)
							
					-- if Membership is already paid, cancel it and create new one
					-- Membership Registration Payment is done
					IF EXISTS (SELECT 1 FROM 
									OrgMembershipBill OMB WITH (NOLOCK)
								INNER JOIN
									OrgMembershipPayment OMP WITH (NOLOCK)
									ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
								WHERE 
									OMB.OrgMembershipRegistrationId = @OrgMembershipRegistrationId )
					BEGIN										
						--==========
						/*UPDATE
							[dbo].[OrgMembershipRegistration]
						SET
							CancelBy = @RequestingUserId
							,CancelledDate = @CurDateTime
							,CancelFrom = DATEADD(DAY,-1,@EffectiveDate)
						WHERE
							OrgMembershipRegistrationId = @OrgMembershipRegistrationId;*/
							
						SET @ReturnPrimaryID =''
						SET @MsgType='ERROR'
						SET @MsgText='User already have another Membership from ' + CAST(@ExistEffectiveDate  AS VARCHAR(30))+ ' date.';
						RETURN;
							
					END;
					ELSE -- NON OF BILL IS PAID
					BEGIN
						-- DELETE BILL IF ANY OF 
						DELETE FROM OrgMembershipBill WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId
						
						-- THEN DELETE THE OrgMembershipRegistration
						DELETE FROM OrgMembershipRegistration WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
						
					END;
						
				
				END;
			
			END; -- CHECK OF MULTIPLE Membership allowed/Not allowed
			
			
						
			BEGIN TRY
				INSERT INTO [dbo].[OrgMembershipRegistration]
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
					,AutoCancelMembership
					,NumberOfInstallment
					,TransactionFee
					,CreditCardFee
					,TCandCCPaidByPlayer

				)
				OUTPUT inserted.OrgMembershipRegistrationId INTO @MemberRegistrationOUTPUT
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
					,@CurDateTime
					,@AutoCancelMembership
					,@NumberOfInstallment
					,@TransactionFee
					,@CreditCardFee
					,@TCandCCPaidByPlayer
				);
				
				SELECT @ReturnPrimaryID =  Id FROM @MemberRegistrationOUTPUT				
				IF @FrequencyName = 'monthly'
				BEGIN
					SET @ToDate = DATEADD(DD,-1,DATEADD(MM,1,@NewBillFromDate));
					--========= generating bill for OrgMembership Registration ==========
					/* -- Dont generate next month bill just after adding in membership
					INSERT INTO OrgMembershipBill
					(OrgMembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
					,TotalAmt ,  PaymentStatusId, Remarks,BillDueDate,  CreatedDate,TransactionFee,CreditCardFee)
					OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
					VALUES
					(@ReturnPrimaryID, @NewBillFromDate, @ToDate, @MembershipFee, @DiscountAmt, @TaxAmt 
					,@TotalAmt , (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending') 
					, 'Member Registration Bill' , @BillDueDate, @CurDateTime, @TransactionFee, @CreditCardFee);
					*/
					
					UPDATE OrgMembershipRegistration
						SET GenerateNextBillOn = @NewBillFromDate
					WHERE
						OrgMembershipRegistrationId = @ReturnPrimaryID 
					
					SELECT @ReturnMembershipBillId = Id FROM @MembershipBillOUTPUT;
				END;
				ELSE IF @FrequencyName = 'annually'
				BEGIN
					SET @InstallmentAmt = @MembershipFee/@NumberOfInstallment;
					SET @NoOfMonth = 12/@NumberOfInstallment; --converting year into installment month
					
					WHILE @Cnt <= @NumberOfInstallment
					BEGIN
						IF (SELECT COUNT(*) FROM #Tmp_BillDueDate) > 0
						BEGIN 
							SELECT @BillDueDate = BillDueDate, @InstallmentAmount = ISNULL(InstallmentAmount,@InstallmentAmt)  
							FROM 
								#Tmp_BillDueDate 
							WHERE RowNumber = @Cnt;
							
							IF ISNULL(@InstallmentAmount,0) = 0
								SET @InstallmentAmount = @InstallmentAmt
							
						END;
						ELSE
						BEGIN
							SET @BillDueDate = NULL;
							SET @InstallmentAmount = @InstallmentAmt
						END;
						
						SET @ToDate = DATEADD(DD,-1,DATEADD(MM,@NoOfMonth,@NewBillFromDate));
						
						--========= generating bill for OrgMembership Registration ==========
						/*
						INSERT INTO OrgMembershipBill
						(OrgMembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
						,TotalAmt ,  PaymentStatusId, Remarks, BillDueDate,  CreatedDate,TransactionFee,CreditCardFee)
						OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
						VALUES
						(@ReturnPrimaryID, @NewBillFromDate, @ToDate, @InstallmentAmount, 0, 0 
						,@InstallmentAmount , (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending') 
						, 'Member Registration Bill' , @BillDueDate,  @CurDateTime,@TransactionFee,@CreditCardFee);
						*/
						
						UPDATE OrgMembershipRegistration
							SET GenerateNextBillOn = @NewBillFromDate
						WHERE
							OrgMembershipRegistrationId = @ReturnPrimaryID 
						
						SELECT @ReturnMembershipBillId = Id FROM @MembershipBillOUTPUT;
						
						--======= EFFECTIVE DATE FOR NEXT INSTALLMENT ===========
						SET @EffectiveDate = DATEADD(MM,@NoOfMonth,@EffectiveDate);
						SET @Cnt = @Cnt + 1;
					END;
					
				END;
				
				
				
				
				--SET @ReturnMembershipBillId = ''
				SET @MsgType='OK'
				SET @MsgText='Data added successfully.'
			END TRY
			BEGIN CATCH
				--ROLLBACK TRANSACTION AddRegistration
				SET @ReturnPrimaryID = ''
				SET @ReturnMembershipBillId = ''
				SET @MsgType='ERROR'
				SET @MsgText='Error in membership registration'
				GOTO INSERT_END;
			END CATCH;
			--COMMIT TRANSACTION AddRegistration;
			
			INSERT_END:
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
		
			---================= check the Previous status ====
			SELECT @PrevEffectiveDate = EffectiveDate, @PreMebemrshipTypeId = MembershipTypeId
			, @PrevMembershipFeeCategoryId = OrgMemberShipFeeCategoryId, @PrevDiscountAmt = DiscountAmt 
			, @PrevEffectiveToDate = EffectiveToDate, @OrganizationId = OrganizationId , @UserId = UserId
			, @PrevNumberofInstallment = NumberofInstallment
			FROM 
				[dbo].[OrgMembershipRegistration]
			WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
			
			
			--========= check if multiple Membership Is allowed or not
			SELECT @EnableMultipleMembership = ISNULL(EnableMultipleMembership,1)
			FROM
				OrgMembershipPaymentSetting
			WHERE	
				OrganizationId = @OrganizationId;
			
			IF @EnableMultipleMembership IS NULL
				SET @EnableMultipleMembership = 1			
			
			
			-- IF THERE IS ALREADY BILL AFTER MEMBERSHIP REGISTRATION END DATE, THEN DON'T ALLOW TO ENABLE AutoCancelMembership
			IF EXISTS (SELECT 1 FROM OrgMembershipBill	
						WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId
						AND FromDate > @PrevEffectiveToDate)
				AND @AutoCancelMembership = 1
			BEGIN
				SET @ReturnPrimaryID =''
				SET @MsgType='ERROR'
				SET @MsgText='You can''t enable AutoCancelMembership. Bill is already generated with date greater than Membership End Date.';
				RETURN;
			END;
			
			IF EXISTS (SELECT 1 FROM OrgMembershipRegistration AS OMR
						WHERE
							OMR.OrganizationId = @OrganizationId
							AND OMR.UserId = @UserId
							AND OMR.OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
							AND OMR.OrgMembershipRegistrationId <> @OrgMembershipRegistrationId
							AND @EffectiveDate <= (CASE WHEN OMR.CancelFrom IS NOT NULL THEN OMR.CancelFrom
								WHEN OMR.AutoCancelMembership = 1 THEN OMR.EffectiveToDate ELSE @EffectiveDate END))
			BEGIN
				SET @ReturnPrimaryID =''
				SET @MsgType='ERROR'
				SET @MsgText='User already have same Membership, Please check the date.';
				RETURN;
			
			END;
			
			--************** multiple Membership enabled case
			IF @EnableMultipleMembership = 1 
			BEGIN
				-- same Membership fee type is already active
				IF EXISTS (SELECT 1 FROM OrgMembershipRegistration AS OMR
						WHERE
							OMR.OrganizationId = @OrganizationId
							AND OMR.UserId = @UserId
							AND OMR.OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
							AND OMR.OrgMembershipRegistrationId <> @OrgMembershipRegistrationId
							AND @CurDate <= (CASE WHEN OMR.CancelFrom IS NOT NULL THEN OMR.CancelFrom
								WHEN OMR.AutoCancelMembership = 1 THEN OMR.EffectiveToDate ELSE @CurDate END)) 
				
				BEGIN
					SET @ReturnPrimaryID =''
					SET @MsgType='ERROR'
					SET @MsgText='User already have same Membership.';
					RETURN;			
				END;
				
				-- check if any date overlapped for the same membership Fee type
				SELECT @MaxEffectiveToDate = MAX((CASE WHEN CancelFrom IS NOT NULL THEN CancelFrom ELSE EffectiveToDate END))
				FROM 
					[dbo].[OrgMembershipRegistration]
				WHERE
					OrganizationId = @OrganizationId 
					AND UserId = @UserId
					AND OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
					AND EffectiveDate < @PrevEffectiveDate ;
					
				--=====
				SELECT @MinEffectiveDate = Min(EffectiveDate)
				FROM 
					[dbo].[OrgMembershipRegistration]
				WHERE
					OrganizationId = @OrganizationId 
					AND UserId = @UserId
					AND OrgMemberShipFeeCategoryId = @OrgMemberShipFeeCategoryId
					AND EffectiveToDate > @PrevEffectiveToDate;
				
				-- date overlapped
				IF @MaxEffectiveToDate IS NOT NULL
				BEGIN
					IF @EffectiveDate <= @MaxEffectiveToDate 
					BEGIN					
						SET @ReturnPrimaryID =''
						SET @MsgType='ERROR'
						SET @MsgText='User already have another Membership upto ' + CAST(@MaxEffectiveToDate AS VARCHAR(30))+ ' date.';
						RETURN;
					END;
				END;
				
				IF @MinEffectiveDate IS NOT NULL
				BEGIN
					IF @EffectiveToDate >= @MinEffectiveDate 
					BEGIN
						SET @ReturnPrimaryID =''
						SET @MsgType='ERROR'
						SET @MsgText='User already have another Membership from ' + CAST(@MinEffectiveDate AS VARCHAR(30)) +  ' date.';
						RETURN;
					END;
				END;
			END;
			ELSE  -- For Single Membership allowed  case
			BEGIN
			
				--===== USER Membership should not overlapped
				SELECT @MaxEffectiveToDate = MAX((CASE WHEN CancelFrom IS NOT NULL THEN CancelFrom ELSE EffectiveToDate END))
				FROM 
					[dbo].[OrgMembershipRegistration]
				WHERE
					OrganizationId = @OrganizationId 
					AND UserId = @UserId
					AND EffectiveDate < @PrevEffectiveDate ;
					
				--=====
				SELECT @MinEffectiveDate = Min(EffectiveDate)
				FROM 
					[dbo].[OrgMembershipRegistration]
				WHERE
					OrganizationId = @OrganizationId 
					AND UserId = @UserId
					AND EffectiveToDate > @PrevEffectiveToDate;
				
				IF @MaxEffectiveToDate IS NOT NULL
				BEGIN
					IF @EffectiveDate <= @MaxEffectiveToDate 
					BEGIN
					
						SET @ReturnPrimaryID =''
						SET @MsgType='ERROR'
						SET @MsgText='User already have another Membership upto ' + CAST(@MaxEffectiveToDate AS VARCHAR(30))+ ' date.';
						RETURN;
					END;
				END;
				
				IF @MinEffectiveDate IS NOT NULL
				BEGIN
					IF @EffectiveToDate >= @MinEffectiveDate 
					BEGIN
						SET @ReturnPrimaryID =''
						SET @MsgType='ERROR'
						SET @MsgText='User already have another Membership from ' + CAST(@MinEffectiveDate AS VARCHAR(30)) +  ' date.';
						RETURN;
					END;
				END;
			END;
				
			--BEGIN TRANSACTION 	
			--SAVE TRANSACTION UpdateRegistration;
				
			--=====**********
			IF @PrevEffectiveDate <> @EffectiveDate 
			BEGIN
				-- Membership Registration Payment is done
				IF EXISTS (SELECT 1 FROM 
								OrgMembershipBill OMB WITH (NOLOCK)
							INNER JOIN
								OrgMembershipPayment OMP WITH (NOLOCK)
								ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
							WHERE OMB.OrgMembershipRegistrationId = @OrgMembershipRegistrationId
									)
				 BEGIN
					--INSERT INTO CHK (ID) VALUES(10);
					--ROLLBACK TRANSACTION UpdateRegistration
					SET @ReturnPrimaryID =''
					SET @MsgType='ERROR'
					SET @MsgText='User already made payment for this membership. Not allowed to change Membership Start Date.'
					RETURN;
					--GOTO Update_End;
					
				 END;
			  END


			IF @PreMebemrshipTypeId <> @MembershipTypeId
				OR @PrevMembershipFeeCategoryId <> @OrgMemberShipFeeCategoryId
				OR @PrevNumberofInstallment <> @NumberofInstallment
			BEGIN
				-- Membership Registration Payment is done
				IF EXISTS (SELECT 1 FROM 
								OrgMembershipBill OMB WITH (NOLOCK)
							INNER JOIN
								OrgMembershipPayment OMP WITH (NOLOCK)
								ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
							WHERE OMB.OrgMembershipRegistrationId = @OrgMembershipRegistrationId
									)
				BEGIN
					--INSERT INTO CHK (ID) VALUES(10);
					--ROLLBACK TRANSACTION UpdateRegistration
					SET @ReturnPrimaryID =''
					SET @MsgType='ERROR'
					SET @MsgText='User already made payment for this membership'
					RETURN;
					--GOTO Update_End;
					
				END;
				
				
				BEGIN TRY
					-- DELETE THE BILLS
					DELETE  FROM OrgMembershipBill WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId
					
					-- UPDATE THE Membership Registration
					UPDATE [dbo].[OrgMembershipRegistration]
					SET
						[OrgMemberShipFeeCategoryId] = @OrgMemberShipFeeCategoryId
						,[MembershipTypeId] = @MembershipTypeId
						,[EffectiveDate] = CASE WHEN ISNULL(@EffectiveDate,'') = '' THEN [EffectiveDate] ELSE @EffectiveDate END
						,[EffectiveToDate] = CASE WHEN ISNULL(@EffectiveToDate,'') = '' THEN [EffectiveToDate] ELSE @EffectiveToDate END
						--,[PaymentFrequencyId] = CASE WHEN ISNULL(@PaymentFrequencyId,0) = 0 THEN [PaymentFrequencyId] ELSE @PaymentFrequencyId END
						,[MembershipFee] = CASE WHEN @MembershipFee IS NULL THEN [MembershipFee] ELSE @MembershipFee END
						,[DiscountAmt] = CASE WHEN ISNULL(@DiscountAmt,0) = 0 THEN [DiscountAmt] ELSE @DiscountAmt END
						,[TaxAmt] = CASE WHEN ISNULL(@TaxAmt,0) = 0 THEN [TaxAmt] ELSE @TaxAmt END
						,[TotalAmt] = CASE WHEN @TotalAmt IS NULL THEN [TotalAmt] ELSE @TotalAmt END	
						,AutoCancelMembership = @AutoCancelMembership
						,NumberofInstallment= @NumberofInstallment
						,TransactionFee = @TransactionFee
						,CreditCardFee = @CreditCardFee
						,TCandCCPaidByPlayer = @TCandCCPaidByPlayer
					WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
					
					--==
					SELECT @FrequencyName = MembershipTypeName FROM MembershipType WITH (NOLOCK)
					WHERE MembershipTypeId = @MembershipTypeId;
					
					--========
					IF @FrequencyName = 'monthly'
					BEGIN
						SET @ToDate = DATEADD(DD,-1,DATEADD(MM,1,@NewBillFromDate));
						--========= generating bill for OrgMembership Registration ========== New Bill ==
						INSERT INTO OrgMembershipBill
						(OrgMembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
						,TotalAmt ,  PaymentStatusId, Remarks, BillDueDate,  CreatedDate,TransactionFee,CreditCardFee)
						OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
						VALUES
						(@OrgMembershipRegistrationId, @NewBillFromDate, @ToDate, @MembershipFee, @DiscountAmt, @TaxAmt 
						,@TotalAmt , (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending') 
						, 'Member Registration Bill' , @BillDueDate, @CurDateTime,@TransactionFee, @CreditCardFee);
						
						UPDATE OrgMembershipRegistration
							SET GenerateNextBillOn = DATEADD(DD,1,@ToDate)
						WHERE
							OrgMembershipRegistrationId = @OrgMembershipRegistrationId ;
							
						SELECT @ReturnMembershipBillId = Id FROM @MembershipBillOUTPUT;
					END;
					ELSE IF @FrequencyName = 'annually'
					BEGIN
						SET @InstallmentAmt = @MembershipFee/@NumberOfInstallment;
						SET @NoOfMonth = 12/@NumberOfInstallment; --converting year into installment month
						WHILE @Cnt <= @NumberOfInstallment
						BEGIN
							IF (SELECT COUNT(*) FROM #Tmp_BillDueDate) > 0
							BEGIN 
								SELECT @BillDueDate = BillDueDate, @InstallmentAmount = ISNULL(InstallmentAmount,@InstallmentAmt)  
								FROM 
									#Tmp_BillDueDate 
								WHERE RowNumber = @Cnt;
								
								IF ISNULL(@InstallmentAmount,0) = 0
									SET @InstallmentAmount = @InstallmentAmt
								
							END;
							ELSE
							BEGIN
								SET @BillDueDate = NULL;
								SET @InstallmentAmount = @InstallmentAmt
							END;
						
						
							SET @ToDate = DATEADD(DD,-1,DATEADD(MM,@NoOfMonth,@NewBillFromDate));
							
							--========= generating bill for OrgMembership Registration ==========
							INSERT INTO OrgMembershipBill
							(OrgMembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TaxAmt
							,TotalAmt ,  PaymentStatusId, Remarks, BillDueDate, CreatedDate,TransactionFee,CreditCardFee)
							OUTPUT inserted.OrgMembershipBillId INTO @MembershipBillOUTPUT
							VALUES
							(@OrgMembershipRegistrationId, @NewBillFromDate, @ToDate, @InstallmentAmount, 0, 0 
							,@InstallmentAmount , (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'pending') 
							, 'Member Registration Bill', @BillDueDate,  @CurDateTime,@TransactionFee,@CreditCardFee);
							
							UPDATE OrgMembershipRegistration
								SET GenerateNextBillOn = DATEADD(DD,1,@ToDate)
							WHERE
								OrgMembershipRegistrationId = @OrgMembershipRegistrationId ;
							
							SELECT @ReturnMembershipBillId = Id FROM @MembershipBillOUTPUT;
							
							--======= EFFECTIVE DATE FOR NEXT INSTALLMENT ===========
							SET @EffectiveDate = DATEADD(MM,@NoOfMonth,@EffectiveDate);
							SET @Cnt = @Cnt + 1;
						END;
					END;
					
					
				END TRY
				BEGIN CATCH
					--ROLLBACK TRANSACTION UpdateRegistration
					SET @ReturnPrimaryID = ''
					SET @MsgType='ERROR'
					SET @MsgText='Error in updating registration.'
					GOTO Update_End;
				END CATCH
				
				
				
			END;
			ELSE
			BEGIN			
				
				BEGIN TRY
					UPDATE [dbo].[OrgMembershipRegistration]
					SET
						[EffectiveDate] = CASE WHEN ISNULL(@EffectiveDate,'') = '' THEN [EffectiveDate] ELSE @EffectiveDate END
						,[EffectiveToDate] = CASE WHEN ISNULL(@EffectiveToDate,'') = '' THEN [EffectiveToDate] ELSE @EffectiveToDate END
						--,[PaymentFrequencyId] = CASE WHEN ISNULL(@PaymentFrequencyId,0) = 0 THEN [PaymentFrequencyId] ELSE @PaymentFrequencyId END
						,[MembershipFee] = CASE WHEN ISNULL(@MembershipFee,0) = 0 THEN [MembershipFee] ELSE @MembershipFee END
						,[DiscountAmt] = CASE WHEN ISNULL(@DiscountAmt,0) = 0 THEN 0.0 ELSE @DiscountAmt END				
						,[TaxAmt] = CASE WHEN ISNULL(@TaxAmt,0) = 0 THEN [TaxAmt] ELSE @TaxAmt END
						,[TotalAmt] = CASE WHEN ISNULL(@TotalAmt,0) = 0 THEN [TotalAmt] ELSE @TotalAmt END	
						,AutoCancelMembership = @AutoCancelMembership
						,TransactionFee = @TransactionFee
						,CreditCardFee = @CreditCardFee
						,TCandCCPaidByPlayer = @TCandCCPaidByPlayer
					WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
				END TRY
				BEGIN CATCH
					--ROLLBACK TRANSACTION UpdateRegistration
					SET @ReturnPrimaryID = ''
					SET @MsgType='ERROR'
					SET @MsgText='Error in updating registration.'
					GOTO Update_End;
				END CATCH
			END;
			
			
			--==============
			SELECT 
				ROW_NUMBER() OVER (ORDER BY FromDate) AS RowNumber
				,OrgMembershipBillId
			INTO 
				#TMP_OrgMembershipBill
			FROM	
				OrgMembershipBill
			WHERE
				OrgMembershipRegistrationId = @OrgMembershipRegistrationId
				AND FromDate BETWEEN [dbo].[Fn.CurrentPeriod.Get] (@OrgMembershipRegistrationId, 'START')
								AND [dbo].[Fn.CurrentPeriod.Get] (@OrgMembershipRegistrationId, 'END');
			
			BEGIN TRY 
				UPDATE
					OMB
				SET
					OMB.BillDueDate = ISNULL(T.BillDueDate, OMB.BillDueDate)
					,OMB.TotalAmt = (CASE WHEN ISNULL(T.InstallmentAmount,0) = 0 THEN OMB.TotalAmt ELSE T.InstallmentAmount END)
					,OMB.MembershipFee = (CASE WHEN ISNULL(T.InstallmentAmount,0) = 0 THEN OMB.MembershipFee ELSE T.InstallmentAmount END)
					,OMB.TransactionFee = @TransactionFee
					,OMB.CreditCardFee = @CreditCardFee
				FROM
					OrgMembershipBill OMB
				INNER JOIN
					#TMP_OrgMembershipBill TB
					ON TB.OrgMembershipBillId = OMB.OrgMembershipBillId
				INNER JOIN
					#Tmp_BillDueDate T
					ON T.RowNumber = TB.RowNumber
			END TRY
			BEGIN CATCH
				--ROLLBACK TRANSACTION UpdateRegistration
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Error in updating registration bill.'
				GOTO Update_End;
			END CATCH

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgMembershipRegistrationId)
			SET @MsgType='OK'
			SET @MsgText='Data edited successfully.'
			
			--COMMIT TRANSACTION UpdateRegistration;
			DROP TABLE #TMP_OrgMembershipBill
			DROP TABLE #Tmp_BillDueDate
			
			-- end of update
			Update_End:
			--ROLLBACK TRANSACTION UpdateRegistration;
			--NEXT ROLL BACK CALL FROM PARENT SP
			--RETURN;
		END
		
		
	END
	ELSE
	BEGIN
		-- MEMBER HAS DONE THE PAYMENT, DO NOT ALLOW TO DELETE
		IF EXISTS (SELECT 1 FROM [dbo].[OrgMemberShipPayment] WITH (NOLOCK)
					WHERE OrgMembershipBillId IN (SELECT OrgMembershipBillId FROM [dbo].[OrgMembershipBill] WITH (NOLOCK)
												WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId)
					AND PaymentStatusId NOT IN (SELECT PaymentStatusId FROM PaymentStatus 
													WHERE LookupName IN('cancel','pending')))
		BEGIN
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgMembershipRegistrationId)
			SET @MsgType='ERROR'
			SET @MsgText='User already made payment for this membership. User is not allowed do delete.'
			RETURN;
		END;
		ELSE	-- DELETE BILL THEN AFTER OrgMembership Registration
		BEGIN
			--BEGIN TRANSACTION DeleteRegistration
			--DELETE ALL THE PEDING/CANCEL BILL IF ANY EXISTS
			DELETE OP
			FROM 
				[dbo].[OrgMemberShipPayment] OP
			INNER JOIN	
				OrgMembershipBill OB
				ON OB.OrgMembershipBillId = OP.OrgMembershipBillId
			INNER JOIN
				OrgMembershipRegistration OMR
				ON OB.OrgMembershipRegistrationId = OMR.OrgMembershipRegistrationId
			WHERE 
				OMR.OrgMembershipRegistrationId = @OrgMembershipRegistrationId
				AND OP.PaymentStatusId IN (SELECT PaymentStatusId FROM PaymentStatus 
													WHERE LookupName IN('cancel','pending'));
			
			-- DELETE ALL THE BILL GENERATED
			DELETE FROM [dbo].[OrgMembershipBill] 
			WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId;
			
			DELETE FROM [dbo].[OrgMembershipRegistration]
				WHERE OrgMembershipRegistrationId = @OrgMembershipRegistrationId
			
			--COMMIT TRANSACTION DeleteRegistration;
		END;
		/*UPDATE [dbo].[MembershipRegistration]
		SET 
			[IsActive] = 0
			,[DeletedDate] = @DeletedDate
		WHERE MembershipRegistrationId = @MembershipRegistrationId*/
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgMembershipRegistrationId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
