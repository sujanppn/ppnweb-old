/* TO SAVE Membership Bill Payment
Created by:      Manoj Kumar Shrestha
Created Date:    10-Mar-2017
Desc:            Update Data to [dbo].[OrgMembershipPayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgMembershipPayment.update]
@OrgMembershipPaymentId = 0
,@OrgMembershipBillId = 0
,@PaidAmount = 0.0
,@PaidDate = ''
,@PaidBy = 0
,@Remarks = ''
,@PaymentStatusId = 1
,@PaymentMethodSystemName = ''
,@BillingAddressId = 0
,@VatNumber = ''
,@VatBillNumber = ''
,@VatAmount = 0.0
,@CardType = ''
,@CardName = ''
,@CardNumber = ''
,@MaskedCreditCardNumber = ''
,@CardCvv2 = ''
,@CardExpirationMonth = ''
,@CardExpirationYear = ''
,@AuthorizationTransactionId = ''
,@AuthorizationTransactionCode = ''
,@AuthorizationTransactionResult = ''
,@CaptureTransactionId = ''
,@CaptureTransactionResult = ''
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@PaymentGUID = @PaymentGUID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj Kumar Shrestha	
Change Log Date: 10-Aug-2018	
Desc: If Coach entered all the payment detail of player and Payment is done by cash/check then payment Status will be 'paid'

Updated By: Manoj Kumar Shrestha	
Change Log Date: 14-Aug-2018	
Desc: cash/check payment transactionFee = 0 and OrgCommission = 0

Updated By : Manoj Kumar Shrestha
Change Log Date: 10-Sep-2018	
Desc: Previous days BillAmount is calculated with MembershipFee- DiscountAmt + trasactionFee + CreditCardFee But Now BillAmount = MembershipFee - DiscountAmt
means ways to calculate total paid amount is just reverse as of previous
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipPayment.update]
(
	@OrgMembershipPaymentId INT = 0
	,@OrgMembershipBillId	INT = 0
	,@PaidDate DATETIME = ''
	,@PaidBy	INT = 0
	,@Remarks VARCHAR(500) = ''
	--,@TransactionFee	NUMERIC(12,2) = 0
	--,@CreditCardFee		NUMERIC(12,2) = 0
	--,@BillAmount 	NUMERIC(12,2) = 0
	,@PaidAmount 	NUMERIC(12,2) = 0
	,@PaymentStatusId INT = 0
	,@PaymentMethodSystemName VARCHAR(MAX) = ''
	,@BillingAddressId INT = 0
	,@VatNumber VARCHAR(30) = ''
	,@VatBillNumber VARCHAR(30) = ''
	,@VatAmount NUMERIC(12,2) = 0.0
	,@CheckNumber VARCHAR(50) = ''
	--,@DiscountAmt NUMERIC(12,2) = 0.0
	,@CardType NVARCHAR(MAX) = ''
	,@CardName NVARCHAR(MAX) = ''
	,@CardNumber NVARCHAR(MAX) = ''
	,@MaskedCreditCardNumber NVARCHAR(MAX) = ''
	,@CardCvv2 NVARCHAR(MAX) = ''
	,@CardExpirationMonth NVARCHAR(MAX) = ''
	,@CardExpirationYear NVARCHAR(MAX) = ''
	,@AuthorizationTransactionId NVARCHAR(MAX) = ''
	,@AuthorizationTransactionCode NVARCHAR(MAX) = ''
	,@AuthorizationTransactionResult NVARCHAR(MAX) = ''
	,@CaptureTransactionId NVARCHAR(MAX) = ''
	,@CaptureTransactionResult NVARCHAR(MAX) = ''
	,@RequestingUserId 	INT = NULL
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@PaymentGUID VARCHAR(500) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrgMembershipPaymentIdOUTPUT TABLE (Id INT, PaymentGUID VARCHAR(500));
	DECLARE @PaidStatusId INT,@PreOrgMembershipPaymentId INT, @PrePaymentMethodSystemName VARCHAR(50), @IsSettled BIT;
	DECLARE @BillAmount NUMERIC(12,2),@OrganizationId INT, @CreditCardPercent NUMERIC(5,2) = 3.5, @OrgCommission NUMERIC(12,2); 
	DECLARE @TransactionFee NUMERIC(12,2),@CreditCardFee NUMERIC(12,2),@NetPayAmt NUMERIC(12,2), @PreTransactionFee NUMERIC(12,2), @PreNetPayAmt NUMERIC(12,2)
		,@PreOrgCommission NUMERIC(12,2),@TCandCCPaidByPlayer BIT;
	
	SET @ReturnPrimaryID = ''
	SET @PaymentGUID = ''
			
	
	SET @PaidStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK)
							WHERE
								LookUpName = 'paid')
	
	BEGIN TRANSACTION SaveData;
	
	-- IF PAYMENT ID IS NOT GIVEN 
	IF ISNULL(@OrgMembershipPaymentId,0) = 0
	BEGIN
		
		-- get the bill amount
		SELECT @BillAmount = OMB.TotalAmt, @OrganizationId = OMR.OrganizationId
		, @TCandCCPaidByPlayer = OMR.TCandCCPaidByPlayer
		FROM
			OrgMembershipBill OMB WITH (NOLOCK)
		INNER JOIN
			OrgMembershipRegistration OMR WITH (NOLOCK)
			ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
		WHERE
			OMB.OrgMembershipBillId = @OrgMembershipBillId;
			
		-- coach entered the Payment detail then mark payment as 'paid'
		IF EXISTS (SELECT 1 FROM dbo.OrganizationCoach 
					WHERE 
						OrganizationId = @OrganizationId
						AND UserId = @RequestingUserId
						AND DeletedDate IS NULL)
			AND @PaymentMethodSystemName = 'CashCheck'
		BEGIN
			SET @PaymentStatusId = @PaidStatusId;
		END;
			
		-- Transaction fee and CreditcardFee are calculated assuming both fee will pay by organization	
		IF 	@BillAmount = 0 
		BEGIN
			SET @TransactionFee = 0;
			SET @CreditCardFee = 0;
			SET @PaidAmount = 0;
		END;
		ELSE
		BEGIN
			SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@BillAmount);
			SET @CreditCardFee = ((@BillAmount + @TransactionFee) * @CreditCardPercent/100) + 0.30 ;
		END;
		
		IF @PaymentMethodSystemName = 'creditcard'
		BEGIN
			
			SET @OrgCommission = [dbo].[fn.OrgComission.Get] (@BillAmount, @OrganizationId);
			SET @CheckNumber = '';
			
			IF @TCandCCPaidByPlayer = 1 
			BEGIN
				-- PPN pays back to the Organization
				SET @NetPayAmt = @PaidAmount ;
			END;
			ELSE
			BEGIN
				-- PPN pays back to the Organization
				SET @NetPayAmt = @PaidAmount - @TransactionFee - @CreditCardFee;
			END;
			
		END;
		ELSE
		BEGIN
			SET @CreditCardFee = 0;			
			SET @PaidAmount = @PaidAmount;
			SET @TransactionFee = 0;
			
			SET @OrgCommission = 0;			
			SET @NetPayAmt = 0 ;
		END;
		
		-- if data already exists
		IF EXISTS (SELECT 1 FROM OrgMembershipPayment WITH (NOLOCK)
					WHERE OrgMembershipBillId = @OrgMembershipBillId
					AND PaidBy = @PaidBy)
					
		BEGIN
		--====================*********
		-- GET PREVIOUS DATA 
			WITH OrgMem AS(
			SELECT (ROW_NUMBER() OVER(ORDER BY PaidDate Desc))  AS RowNumber
				,OrgMembershipPaymentId , PaymentMethodSystemName, IsSettled, TransactionFee, NetPayAmt, OrgCommission
			FROM 
				[dbo].[OrgMembershipPayment]
			WHERE
				OrgMembershipPaymentId = @OrgMembershipPaymentId
				AND PaidBy = @PaidBy)
			SELECT 
				@PreOrgMembershipPaymentId = OrgMembershipPaymentId 
				, @PrePaymentMethodSystemName = PaymentMethodSystemName
				, @IsSettled = IsSettled
				,@PreTransactionFee = TransactionFee
				,@PreOrgCommission = OrgCommission
				,@PreNetPayAmt = NetPayAmt
			FROM
				OrgMem
			WHERE RowNumber = 1
				
				
			-- CASH PAYMENT IS SETTLED WITH ORGANIZATION BUT AGAIN CREDIT CARD PAYMENT IS DONE, REVERSE TRANSACTION TO BE GENERATED
			IF @PrePaymentMethodSystemName = 'CashCheck' AND @PaymentMethodSystemName = 'CreditCard' AND @IsSettled = 1
			BEGIN
				--MARK previous event as reversed
				BEGIN TRY
					UPDATE
						[dbo].[OrgMembershipPayment] 
					SET
						IsReversed = 1
						,PaymentStatusId = @PaidStatusId
						,ReverseRemarks = 'Cashcheck payment is cancelled and paid using CreditCard'
					WHERE
						OrgMembershipPaymentId = @OrgMembershipPaymentId;
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in updating paymentmethod.'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'sp.OrgMembershipPayment.update',
					'Data update error in Membership payment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH
				
				-- created a new reverse transaction
				BEGIN TRY	
					INSERT INTO [dbo].[OrgMembershipPayment]
					(
						OrgMembershipBillId
						,[PaidDate]
						,TransactionFee
						,CreditCardFee
						,OrgCommission
						,BillAmount
						,[PaidBy]
						,PaidAmount
						,[Remarks]
						,[PaymentStatusId]
						,[PaymentMethodSystemName]
						,[BillingAddressId]
						,[VatNumber]
						,[VatBillNumber]
						,[VatAmount]
						,[CardType]
						,[CardName]
						,[CardNumber]
						,[MaskedCreditCardNumber]
						,[CardCvv2]
						,[CardExpirationMonth]
						,[CardExpirationYear]
						,[AuthorizationTransactionId]
						,[AuthorizationTransactionCode]
						,[AuthorizationTransactionResult]
						,[CaptureTransactionId]
						,[CaptureTransactionResult]
						,NetPayAmt
						,ReverseId
						,Isreversed
						,ReverseRemarks
						,CheckNumber
					)
					VALUES
					(
						@OrgMembershipBillId	
						,@PaidDate
						,(0 - @PreTransactionFee)
						,0
						,(0 - @PreOrgCommission)
						,@BillAmount
						,@PaidBy
						,0
						,@Remarks
						,@PaymentStatusId
						,@PaymentMethodSystemName
						,''
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,NULL
						,(0 - @PreNetPayAmt)
						,@OrgMembershipPaymentId
						,1
						,'Cash payment cancelled. Reverse transaction generated'
						,''
					);
					
								
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in saving Orgmembership payment information'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'sp.orgMembershipPayment.update',
					'Data Insert error in Orgmembership payment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH
				
				-- created a new actual transaction paid using Credit card
				BEGIN TRY
				INSERT INTO [dbo].[OrgMembershipPayment]
				(
					OrgMembershipBillId
					,[PaidDate]
					,TransactionFee
					,CreditCardFee
					,OrgCommission
					,BillAmount
					,[PaidBy]
					,PaidAmount
					,[Remarks]
					,[PaymentStatusId]
					,[PaymentMethodSystemName]
					,[BillingAddressId]
					,[VatNumber]
					,[VatBillNumber]
					,[VatAmount]
					,[CardType]
					,[CardName]
					,[CardNumber]
					,[MaskedCreditCardNumber]
					,[CardCvv2]
					,[CardExpirationMonth]
					,[CardExpirationYear]
					,[AuthorizationTransactionId]
					,[AuthorizationTransactionCode]
					,[AuthorizationTransactionResult]
					,[CaptureTransactionId]
					,[CaptureTransactionResult]
					,NetPayAmt
					,CheckNumber
				)
				OUTPUT inserted.OrgMembershipPaymentId, inserted.PaymentGUID INTO @OrgMembershipPaymentIdOUTPUT
				VALUES
				(
					@OrgMembershipBillId	
					,@PaidDate
					,@TransactionFee
					,@CreditCardFee
					,@OrgCommission
					,@BillAmount
					,@PaidBy
					,@PaidAmount
					,@Remarks
					,@PaymentStatusId
					,@PaymentMethodSystemName
					,@BillingAddressId
					,@VatNumber
					,@VatBillNumber
					,@VatAmount
					,@CardType
					,@CardName
					,@CardNumber
					,@MaskedCreditCardNumber
					,@CardCvv2
					,@CardExpirationMonth
					,@CardExpirationYear
					,@AuthorizationTransactionId
					,@AuthorizationTransactionCode
					,@AuthorizationTransactionResult
					,@CaptureTransactionId
					,@CaptureTransactionResult
					,@NetPayAmt
					,(CASE WHEN @PaymentMethodSystemName = 'cashcheck' THEN @CheckNumber ELSE '' END)
				);
				
				SELECT @ReturnPrimaryID = Id, @PaymentGUID = PaymentGUID FROM @OrgMembershipPaymentIdOUTPUT
				
				
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in saving OrgMembership payment information'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'sp.OrgMembershipPayment.update',
					'Data Insert error in OrgMembership payment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH
			END;
		
		
		--===========*******************
			ELSE
			BEGIN
				BEGIN TRY
				UPDATE [dbo].[OrgMembershipPayment]
				SET
					PaidDate = @PaidDate
					,PaidAmount = @PaidAmount
					,TransactionFee = @TransactionFee
					,CreditCardFee = @CreditCardFee
					,OrgCommission = @OrgCommission
					,BillAmount = @BillAmount
					,Remarks = @Remarks
					,PaymentStatusId = @PaymentStatusId
					,PaymentMethodSystemName = @PaymentMethodSystemName
					,BillingAddressId = @BillingAddressId
					,VatNumber = @VatNumber
					,VatBillNumber = @VatBillNumber
					,VatAmount = @VatAmount
					,CardType = @CardType
					,CardName = @CardName
					,CardNumber = @CardNumber
					,MaskedCreditCardNumber = @MaskedCreditCardNumber
					,CardCvv2 = @CardCvv2
					,CardExpirationMonth = @CardExpirationMonth
					,CardExpirationYear = @CardExpirationYear
					,AuthorizationTransactionId = @AuthorizationTransactionId
					,AuthorizationTransactionCode = @AuthorizationTransactionCode
					,AuthorizationTransactionResult = @AuthorizationTransactionResult
					,CaptureTransactionId = @CaptureTransactionId
					, CaptureTransactionResult= @CaptureTransactionResult
					,NetPayAmt = @NetPayAmt
					,CheckNumber = @CheckNumber
				WHERE 
					OrgMembershipBillId = @OrgMembershipBillId
					AND PaidBy = @PaidBy;
					
				SELECT @ReturnPrimaryID = OrgMembershipPaymentId, @PaymentGUID = PaymentGUID 
				FROM 
					[dbo].[OrgMembershipPayment] WITH (NOLOCK)
				WHERE
					OrgMembershipBillId = @OrgMembershipBillId
					AND PaidBy = @PaidBy;
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in saving Membership payment Info'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'sp.OrgMembershipPayment.update',
					'Data update error in OrgMembershipPayment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH;
			END;
		END;
		ELSE
		BEGIN	
			BEGIN TRY
			INSERT INTO [dbo].[OrgMembershipPayment]
			(
				OrgMembershipBillId
				,[PaidDate]
				,TransactionFee
				,CreditCardFee
				,OrgCommission
				,BillAmount
				,[PaidBy]
				,PaidAmount
				,[Remarks]
				,[PaymentStatusId]
				,[PaymentMethodSystemName]
				,[BillingAddressId]
				,[VatNumber]
				,[VatBillNumber]
				,[VatAmount]
				,[CardType]
				,[CardName]
				,[CardNumber]
				,[MaskedCreditCardNumber]
				,[CardCvv2]
				,[CardExpirationMonth]
				,[CardExpirationYear]
				,[AuthorizationTransactionId]
				,[AuthorizationTransactionCode]
				,[AuthorizationTransactionResult]
				,[CaptureTransactionId]
				,[CaptureTransactionResult]
				,NetPayAmt
				,CheckNumber
			)
			OUTPUT inserted.OrgMembershipPaymentId, inserted.PaymentGUID INTO @OrgMembershipPaymentIdOUTPUT
			VALUES
			(
				@OrgMembershipBillId	
				,@PaidDate
				,@TransactionFee
				,@CreditCardFee
				,@OrgCommission
				,@BillAmount
				,@PaidBy
				,@PaidAmount
				,@Remarks
				,@PaymentStatusId
				,@PaymentMethodSystemName
				,@BillingAddressId
				,@VatNumber
				,@VatBillNumber
				,@VatAmount
				,@CardType
				,@CardName
				,@CardNumber
				,@MaskedCreditCardNumber
				,@CardCvv2
				,@CardExpirationMonth
				,@CardExpirationYear
				,@AuthorizationTransactionId
				,@AuthorizationTransactionCode
				,@AuthorizationTransactionResult
				,@CaptureTransactionId
				,@CaptureTransactionResult
				,@NetPayAmt
				,@CheckNumber
			);
			
			SELECT @ReturnPrimaryID = Id, @PaymentGUID = PaymentGUID FROM @OrgMembershipPaymentIdOUTPUT
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = NULL
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in saving membership payment information'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'sp.OrgMembershipPayment.update',
				'Data Insert error in OrgMembershipPayment', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
		END;
	END;
	ELSE
	BEGIN
		/*-- get the bill amount
		SELECT @BillAmount = OMB.TotalAmt, @OrganizationId = OMR.OrganizationId
		FROM
			OrgMembershipBill OMB WITH (NOLOCK)
		INNER JOIN
			OrgMembershipPayment OMP WITH (NOLOCK)
			ON OMP.OrgMembershipBillId = OMB.OrgMembershipBillId
		INNER JOIN
			OrgMembershipRegistration OMR WITH (NOLOCK)
			ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
		WHERE
			OMP.OrgMembershipPaymentId = @OrgMembershipPaymentId;
			
		-- Transaction fee and CreditcardFee are calculated assuming both fee will pay by organization	
			
		SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@BillAmount);
		IF @PaymentMethodSystemName = 'creditcard'
		BEGIN
			SET @CreditCardFee = (@BillAmount * @CreditCardPercent/100) + 0.30
			SET @NetPayAmt = @PaidAmount - @TransactionFee - @CreditCardFee;
		END;
		ELSE
		BEGIN
			SET @CreditCardFee = 0;
			SET @NetPayAmt = 0 - @TransactionFee - @CreditCardFee;
		END;*/
		
		---**************
		
		BEGIN TRY
		UPDATE [dbo].[OrgMembershipPayment]
		SET
			PaidDate = @PaidDate
			,PaidAmount = @PaidAmount
			--,TransactionFee = @TransactionFee
			--,CreditCardFee = @CreditCardFee
			--,BillAmount = @BillAmount
			,Remarks = @Remarks
			,PaymentStatusId = @PaymentStatusId
			,PaymentMethodSystemName = @PaymentMethodSystemName
			,BillingAddressId = @BillingAddressId
			,VatNumber = @VatNumber
			,VatBillNumber = @VatBillNumber
			,VatAmount = @VatAmount
			,CardType = @CardType
			,CardName = @CardName
			,CardNumber = @CardNumber
			,MaskedCreditCardNumber = @MaskedCreditCardNumber
			,CardCvv2 = @CardCvv2
			,CardExpirationMonth = @CardExpirationMonth
			,CardExpirationYear = @CardExpirationYear
			,AuthorizationTransactionId = @AuthorizationTransactionId
			,AuthorizationTransactionCode = @AuthorizationTransactionCode
			,AuthorizationTransactionResult = @AuthorizationTransactionResult
			,CaptureTransactionId = @CaptureTransactionId
			, CaptureTransactionResult= @CaptureTransactionResult
			,NetPayAmt = @NetPayAmt
			,CheckNumber = @CheckNumber
		WHERE 
			OrgMembershipPaymentId = @OrgMembershipPaymentId;
			
		SELECT @ReturnPrimaryID = OrgMembershipPaymentId, @PaymentGUID = PaymentGUID 
		FROM 
			[dbo].[OrgMembershipPayment] WITH (NOLOCK)
		WHERE
			OrgMembershipPaymentId = @OrgMembershipPaymentId;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving membership payment information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'sp.OrgMembershipPayment.update',
			'Data update error in OrgMembershipPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
	END;
	COMMIT TRANSACTION SaveData;
	SET @MsgType = 'OK'
	SET @MsgText = 'Data added successfully'
	
END;