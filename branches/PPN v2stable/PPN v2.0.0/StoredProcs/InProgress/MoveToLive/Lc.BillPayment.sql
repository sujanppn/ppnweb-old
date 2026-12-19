

/* This procedure is used to save the payment information and update the bill state
Created by:      Manoj Kumar Shrestha
Created Date:   24-Aug-2016
Desc:            Update Data to [dbo].[BillPayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[Lc.BillPayment]
	@BillPaymentId = 0
	,@PaidFor = ''
	,@OrganizationId = 0
	,@UserId = 0
	,@TotalAmount = 0.0
	,@PaidDate = ''
	,@PaidBy = 0
	,@Remarks = ''
	,@PaymentStatus = ''
	,@PaymentMethodSystemName = ''
	,@BillingAddressId = 0
	,@VatNumber = ''
	,@VatBillNumber = ''
	,@VatAmount = 0.0
	,@DiscountAmt = 0.0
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
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.BillPayment]
(
	@BillPaymentId INT = 0
	,@PaidFor VARCHAR(20) = ''
	,@OrganizationId INT = 0
	,@UserId INT = 0
	,@TotalAmount MONEY = 0.0
	,@PaidDate DATETIME = ''
	,@PaidBy INT = 0
	,@Remarks VARCHAR(500) = ''
	,@PaymentStatusId INT = 0
	,@PaymentMethodSystemName VARCHAR(MAX) = ''
	,@BillingAddressId INT = 0
	,@VatNumber VARCHAR(30) = ''
	,@VatBillNumber VARCHAR(30) = ''
	,@VatAmount MONEY = 0.0
	,@DiscountAmt MONEY = 0.0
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
	,@BillingAddress 	VARCHAR(300) = ''
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@PaymentGUID		UNIQUEIDENTIFIER = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	DECLARE @PPNBillId INT, @BillAmt MONEY, @VatAmt MONEY, @RemainingAmt MONEY, @LeftAmt MONEY
		, @LicenseDtlId INT, @BillType VARCHAR(40),@PrevPaymentStatusId INT = 0 ,@BillFor VARCHAR(30);
	DECLARE @BillPaymentIdOUTPUT TABLE (Id INT, PaymentGuid UNIQUEIDENTIFIER);
	
	IF @PaymentStatusId = 0
		SET @PaymentStatusId = NULL;
	IF @BillingAddressId = 0
		SET @BillingAddressId = NULL	;
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		SET @PaidFor = 'ORGANIZATION';
		SET @UserId = NULL;
	END;
	
	IF @UserId = 0
		SET @UserId = NULL;
	IF @OrganizationId = 0
		SET @OrganizationId = NULL;
		
	IF ISNULL(@UserId,0) <> 0
		SET @PaidFor = 'PLAYER';
	
		
	BEGIN TRANSACTION SaveData;
	
	-- IF paymentId is not given insert new data in billpayment table
	IF ISNULL(@BillPaymentId,0) = 0
	BEGIN
		BEGIN TRY	
			/*SELECT @PrevPaymentStatusId = PaymentStatusId
			FROM 
				[dbo].[BillPayment]
			WHERE
				BillPaymentId = @BillPaymentId;*/
			
			INSERT INTO [dbo].[BillPayment]
			(
				[PaidFor]
				,[OrganizationId]
				,[UserId]
				,[TotalAmount]
				,[PaidDate]
				,[PaidBy]
				,[Remarks]
				,[PaymentStatusId]
				,[PaymentMethodSystemName]
				,[BillingAddressId]
				,[VatNumber]
				,[VatBillNumber]
				,[VatAmount]
				,[DiscountAmt]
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
				,[BillingAddress]
			)
			OUTPUT inserted.BillPaymentId, inserted.PaymentGUID INTO @BillPaymentIdOUTPUT
			VALUES
			(
				@PaidFor
				,@OrganizationId
				,@UserId
				,@TotalAmount
				,@PaidDate
				,@PaidBy
				,@Remarks
				,@PaymentStatusId
				,@PaymentMethodSystemName
				,@BillingAddressId
				,@VatNumber
				,@VatBillNumber
				,@VatAmount
				,@DiscountAmt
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
				,@BillingAddress
			);
			SELECT @BillPaymentId= Id, @PaymentGUID = PaymentGuid FROM @BillPaymentIdOUTPUT;
		
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving payment information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.BillPayment',
			'Data Insert error in BillPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH
	END;
	ELSE
	BEGIN
		BEGIN TRY
		UPDATE 
			[dbo].[BillPayment]
		SET
			PaymentStatusId = @PaymentStatusId
			,PaymentMethodSystemName = @PaymentMethodSystemName
			,BillingAddressId = @BillingAddressId
			,VatNumber = @VatNumber
			,VatBillNumber = @VatBillNumber
			,VatAmount = @VatAmount
			,DiscountAmt = @DiscountAmt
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
			,CaptureTransactionResult = @CaptureTransactionResult
		WHERE
			BillPaymentId = @BillPaymentId;

		SELECT @PaymentGUID = PaymentGUID FROM [dbo].[BillPayment]
		WHERE
			BillPaymentId = @BillPaymentId;

		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving card information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.BillPayment',
			'Data update error in BillPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
	END;

	
	
	SET @LeftAmt = @TotalAmount;
	
	-- if payment satatus is paid then insert into payment detail table and update the bill state
	IF EXISTS (SELECT 1 FROM [dbo].[PaymentStatus]
				WHERE PaymentStatusId = @PaymentStatusId
				AND LookupName = 'paid')
		/*AND NOT EXISTS (SELECT 1 FROM [dbo].[PaymentStatus]
				WHERE PaymentStatusId = @PrevPaymentStatusId
				AND LookupName = 'paid')*/
	BEGIN
		--get the unpaid bill
		DECLARE Cur_Bill CURSOR FOR
		SELECT PPNBillId, TotalAmount, VatAmount, RemainingAmount, LicenseDtlId, BillType, BillFor
		FROM
			[dbo].[PPNBill] WITH (NOLOCK)
		WHERE
			ISNULL(OrganizationId,0) = ISNULL(@OrganizationId,0)
			AND ISNULL(UserId, 0) = ISNULL(@UserId,0)
			AND ISNULL(BillState,'NEW') NOT IN ('PAID','CANCELLED')
		ORDER BY EffectiveFromDate;
			
		OPEN Cur_Bill;
		
		FETCH NEXT FROM Cur_Bill INTO 
			@PPNBillId, @BillAmt, @VatAmt, @RemainingAmt, @LicenseDtlId, @BillType, @BillFor
		
		WHILE @@FETCH_STATUS = 0  
		BEGIN
			SET @RemainingAmt = ISNULL(@RemainingAmt, (@BillAmt + @VatAmt));
			IF @RemainingAmt IS NULL
				SET @RemainingAmt = 0;
				
			-- mark the bill as paid is full paid 
			IF @LeftAmt >=  @RemainingAmt
			BEGIN
				BEGIN TRY
					UPDATE 
						[dbo].[PPNBill] 
					SET
						BillState = 'PAID'
						,RemainingAmount = 0
					WHERE
						PPNBillId = @PPNBillId;
						
					INSERT INTO [dbo].[BillPaymentDtl]
					(BillPaymentId, PPNBillId, PaidAmount, Remarks)
					VALUES
					(@BillPaymentId, @PPNBillId, @RemainingAmt, NULL);	
					
					IF @BillFor = 'ORGANIZATION' AND @BillType = 'PPNLICENSE'
					BEGIN
						UPDATE [dbo].[OrgLicenseDtl]
						SET
							IsActive = 1
						WHERE 
							OrgLicenseDtlId = @LicenseDtlId;
					END;
					IF @BillFor = 'PLAYER' AND @BillType = 'PPNLICENSE'
					BEGIN
						UPDATE [dbo].[PlayerLicenseDtl]
						SET
							IsActive = 1
						WHERE 
							PlayerLicenseDtlId = @LicenseDtlId;
					END;
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in updating billstate and paymentdetail'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'Lc.BillPayment',
					'Data Insert error in BillPaymentDtl', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH

				SET @LeftAmt = @LeftAmt - @RemainingAmt;
			END;
			ELSE
			BEGIN
				BEGIN TRY
					UPDATE 
						[dbo].[PPNBill] 
					SET
						BillState = 'PARTIAL'
						,RemainingAmount = @RemainingAmt - @LeftAmt
					WHERE
						PPNBillId = @PPNBillId;
						
					INSERT INTO [dbo].[BillPaymentDtl]
					(BillPaymentId, PPNBillId, PaidAmount, Remarks)
					VALUES
					(@BillPaymentId, @PPNBillId, @LeftAmt, NULL);	
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in updating billstate and paymentdetail'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'Lc.BillPayment',
					'Data Insert error in BillPaymentDtl', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH
				SET @LeftAmt = @LeftAmt - @LeftAmt;
			END;
			
			
			IF @LeftAmt <= 0
				BREAK;
					
			FETCH NEXT FROM Cur_Bill INTO
				@PPNBillId, @BillAmt, @VatAmt, @RemainingAmt, @LicenseDtlId, @BillType
		END;
		CLOSE Cur_Bill;  
		DEALLOCATE Cur_Bill; 
		
		-- if paid amount is greater than bill amount then save in advance
		IF @LeftAmt > 0
		BEGIN
			BEGIN TRY
				INSERT INTO [dbo].[AdvancePayment]
				(BillPaymentId, AdvanceAmount, AdvanceRemainingAmt)
				VALUES
				(@BillPaymentId, @LeftAmt, @LeftAmt );
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = NULL
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in saving advance'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'Lc.BillPayment',
				'Data Insert error in AdvancePayment', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
		END;
		
	END;
	
	COMMIT TRANSACTION SaveData;
	SET @ReturnPrimaryID = CAST(@BillPaymentId AS VARCHAR(20));
	SET @MsgType='OK'
	SET @MsgText='Data added successfully.'
			
END;
