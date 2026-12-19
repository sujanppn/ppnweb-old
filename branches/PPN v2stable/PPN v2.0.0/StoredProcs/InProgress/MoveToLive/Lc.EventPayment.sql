
/* This procedure is used to save the payment information and update the bill state of Event
Created by:      Manoj Kumar Shrestha
Created Date:   19-Sep-2016
Desc:            Update Data to [dbo].[EventPayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[Lc.EventPayment]
	@EventPaymentId = 0
	,@EventMetaId = 545628
	,@PaidDate = ''
	,@PaidBy = 22701
	,@Remarks = ''
	,@PaymentStatusId = 0
	,@PaymentMethodSystemName = ''
	,@ChequeNumber = ''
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
	,@RequestingUserId = 16640
	,@CaptureTransactionResult = ''
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: Parent can perform payment process
*/

ALTER PROCEDURE [dbo].[Lc.EventPayment]
(
	@EventPaymentId INT = 0
	,@EventMetaId	BIGINT = ''
	,@EventFee MONEY = 0.0
	,@PaidDate DATETIME = ''
	,@PaidBy INT = 0
	,@Remarks VARCHAR(500) = ''
	,@PaymentStatusId INT = 0
	,@PaymentMethodSystemName VARCHAR(MAX) = '' --'cashcheque'
	,@ChequeNumber 	 VARCHAR(50) = ''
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
	,@ChequeAmount	NUMERIC(14,2) = 0
	,@CouponCode 	VARCHAR(50) = ''
	,@RequestingUserId INT = null
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@PaymentGUID		VARCHAR(500) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE(), @DiscountId INT,@PaidStatusId INT;
	DECLARE @PPNBillId INT, @BillAmt MONEY, @VatAmt MONEY, @RemainingAmt MONEY, @LeftAmt MONEY
		, @LicenseDtlId INT, @BillType VARCHAR(40),@PrevPaymentStatusId INT = 0 ,@BillFor VARCHAR(30), @IsParent BIT = 0;
	DECLARE @BillPaymentIdOUTPUT TABLE (Id INT, PaymentGuid VARCHAR(500));
	DECLARE @TransactionFee MONEY,@CreditCardFee MONEY,@CheckOutPrice MONEY,@NetPayAmt MONEY,@OrganizationId INT
		,@OrgCommission MONEY, @CreditCardFeesByInvitee BIT,  @TransactionFeesByInvitee BIT, @DiscountAmount NUMERIC(14,4)
		,@CheckOutPriceWithoutDiscount NUMERIC(15,2),@MaxMemberAllowed INT,@AttendeeCnt INT;
	DECLARE @PrePaymentMethodSystemName VARCHAR(80), @IsSettled BIT, @PreNetPayAmt NUMERIC(12,2),@PreOrgCommission NUMERIC(12,2)
		,@PreTransactionFee NUMERIC(12,2), @PreCreditCardFeesByInvitee BIT, @PreTransactionFeesByInvitee BIT;


     SET @ReturnPrimaryID = ''
	SET @PaymentGUID = ''
	
	IF @PaymentStatusId = 0
		SET @PaymentStatusId = NULL;
	IF @BillingAddressId = 0
		SET @BillingAddressId = NULL	;
		
	-- check requesting user is parent of player or not
	IF EXISTS (SELECT 1
						FROM
						ParentPlayerMap
					WHERE
						PlayerUserId = @PaidBy
						AND ParentUserId = @RequestingUserId)
	BEGIN
		SET @IsParent = CAST(1 AS BIT);
	END;
		
	SELECT @OrganizationId = OwnerOrganizationId, @CreditCardFeesByInvitee = CreditCardFeesByInvitee 
		,@TransactionFeesByInvitee = TransactionFeesByInvitee, @EventFee = FeeAmount, @MaxMemberAllowed = ISNULL(MaxMemberAllowed,0)
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
		
	IF (([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
			([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' )
		AND @ChequeAmount > @EventFee AND @PaymentMethodSystemName = 'cashcheck'
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Check amount is greater than Eventfee'
		RETURN;
	END;
		
	-- only player pay for event
	IF EXISTS (SELECT 1 FROM  UserInfo UI WITH (NOLOCK)
				INNER JOIN
					EditionCategory EC WITH (NOLOCK)
					ON EC.EditionCategoryId = UI.EditionCategoryId
				WHERE
					UI.UserId = @PaidBy
					AND EC.ShortName = 'co')
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText = 'Coach does not required to pay for event'
		RETURN;
	END;
	
	
	-- check if already paid
	IF EXISTS (SELECT 1 FROM PaymentStatus PS WITH (NOLOCK)
				INNER JOIN
					[dbo].[EventPayment] EP WITH (NOLOCK)
					ON EP.PaymentStatusId = PS.PaymentStatusId
				WHERE
					EP.EventMetaId = @EventMetaId
					AND EP.PaidBy = @PaidBy
					--AND EP.PaymentMethodSystemName = 'CreditCard'
					AND PS.LookupName = 'paid')
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='User already paid for the event'
		RETURN;
	END;
		
	--==== ONLY ADMIN COACH OF ORGANIZAITON OR SELF CAN PAY FOR EVENT
	IF @RequestingUserId <> @PaidBy
	BEGIN
		IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) <> 1 AND 
			([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) <> 'Org_Admin' 
			AND @IsParent <> 1
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Unauthorized access. Only admin coach or parent or self can do the payment process.'
			RETURN;
		END;
	END;
	
	--======== CHECK THE QUOTA OF EVENT ==========
	SELECT @AttendeeCnt = COUNT(*) 
	FROM 
		[dbo].[InviteesAttendance] WITH (NOLOCK)
	WHERE 
		EventMetaId = @EventMetaId
		AND (ISNULL(IsSignUped,0) = 1 OR ISNULL(AcceptEvent,0) = 1)
		AND DeletedDate IS NULL;
	
	
	IF @AttendeeCnt >= @MaxMemberAllowed
	AND NOT EXISTS (SELECT 1 FROM InviteesAttendance IA
					WHERE IA.EventMetaId = @EventMetaId
					AND IA.UserId = @PaidBy
					AND (IA.IsSignUped = 1 OR IA.AcceptEvent = 1))	
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Event Limit is exceeded. Please update limit or contact event owner.'
		RETURN;
	END;
	
	
	
	
	-- CHECKING FOR COUPON VALIDITY
	EXEC [dbo].[Sp.CheckDiscountCoupon.Validity] 
	@EventMetaId = @EventMetaId
	,@CouponCode = @CouponCode
	,@MsgType = @MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
		
	-- Checking for coupon code
	IF @MsgType = 'ERROR'
	BEGIN
		SET @MsgType = @MsgType
		SET @MsgText = @MsgText
		SET @ReturnPrimaryID = ''
		RETURN;
	END;
	
	SET @PaidStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK)
							WHERE
								LookUpName = 'paid')
	
	--getting discount Amount
	SET  @DiscountAmount =  [dbo].[Fn.EventDiscountAmt.Get] (@EventMetaId,@CouponCode); 
	
	SET @CheckOutPrice = [dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'CP',@PaymentMethodSystemName, @CouponCode) 
	
	SET @CheckOutPriceWithoutDiscount = [dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'CP',@PaymentMethodSystemName, DEFAULT) 
	
	IF @DiscountAmount >= (@CheckOutPriceWithoutDiscount)
	BEGIN
		SET @PaymentStatusId = @PaidStatusId;
	END;
			
	BEGIN TRANSACTION SaveData;
		
	-- IF paymentId is not given insert new data in billpayment table
	IF ISNULL(@EventPaymentId,0) = 0
	BEGIN
	
		IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] 
					WHERE
						EventMetaId = @EventMetaId
						AND PaidBy = @PaidBy)
		BEGIN
			-- GET PREVIOUS DATA 
			;WITH TBL_EVENT AS
			(SELECT ROW_NUMBER() OVER(ORDER BY EventPaymentId DESC) AS RowNumber,
				EventPaymentId FROM [dbo].[EventPayment]
				WHERE
					EventMetaId = @EventMetaId
					AND PaidBy = @PaidBy)
			SELECT @EventPaymentId = T.EventPaymentId, @PrePaymentMethodSystemName = PaymentMethodSystemName
				, @IsSettled = IsSettled, @PreNetPayAmt = NetPayAmt, @PreOrgCommission = OrgCommission
				,@PreTransactionFee = TransactionFee, @PreCreditCardFeesByInvitee = CreditCardFeesByInvitee
				,@PreTransactionFeesByInvitee = TransactionFeesByInvitee
			FROM 
				[dbo].[EventPayment] ep
			INNER JOIN
				TBL_EVENT T
				ON ep.EventPaymentId = t.EventPaymentId
			WHERE
				T.RowNumber = 1
				
			-- CASH PAYMENT IS SETTLED WITH ORGANIZATION BUT AGAIN CREDIT CARD PAYMENT IS DONE, REVERSE TRANSACTION TO BE GENERATED
			IF @PrePaymentMethodSystemName = 'CashCheck' AND @PaymentMethodSystemName = 'CreditCard' AND @IsSettled = 1
			BEGIN
				--MARK previous event as reversed
				BEGIN TRY
					UPDATE
						[dbo].[EventPayment] 
					SET
						IsReversed = 1
						,PaymentStatusId = @PaidStatusId
						,ReverseRemarks = 'Cashcheck payment is cancelled and paid using CreditCard'
						,CreatedBy = @RequestingUserId
					WHERE
						EventPaymentId = @EventPaymentId;
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in updating paymentmethod.'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'Lc.EventPayment',
					'Data update error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH
				
				-- created a new reverse transaction
				BEGIN TRY	
					INSERT INTO [dbo].[EventPayment]
					(
						[EventMetaId]
						,[EventFee]
						,[PaidDate]
						,[PaidBy]
						,[Remarks]
						,[PaymentStatusId]
						,[PaymentMethodSystemName]
						,[ChequeNumber]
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
						,TransactionFee
						,CreditCardFee
						,CheckOutPrice
						,NetPayAmt
						,OrgCommission
						,CreditCardFeesByInvitee
						,TransactionFeesByInvitee
						,DiscountAmount
						,ReverseId
						,Isreversed
						,ReverseRemarks
						,CreatedBy
					)
					VALUES
					(
						@EventMetaId
						,@EventFee
						,@PaidDate
						,@PaidBy
						,@Remarks
						,@PaidStatusId
						,@PrePaymentMethodSystemName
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
						,NULL
						,NULL
						,(0 - @PreTransactionFee)
						,0
						,0 
						,(0 - @PreNetPayAmt)
						,(0 - @PreOrgCommission)
						,@PreCreditCardFeesByInvitee
						,@PreTransactionFeesByInvitee
						,0
						,@EventpaymentId
						,1
						,'Cash payment cancelled. Reverse transaction generated'
						,@RequestingUserId
					);
								
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in saving event payment information'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'Lc.EventPayment',
					'Data Insert error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH
				
				-- created a new actual transaction paid using Credit card
				BEGIN TRY	
					INSERT INTO [dbo].[EventPayment]
					(
						[EventMetaId]
						,[EventFee]
						,[PaidDate]
						,[PaidBy]
						,[Remarks]
						,[PaymentStatusId]
						,[PaymentMethodSystemName]
						,[ChequeNumber]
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
						,TransactionFee
						,CreditCardFee
						,CheckOutPrice
						,NetPayAmt
						,OrgCommission
						,CreditCardFeesByInvitee
						,TransactionFeesByInvitee
						,DiscountAmount
						,CreatedBy
					)
					OUTPUT inserted.EventPaymentId, inserted.PaymentGUID INTO @BillPaymentIdOUTPUT
					VALUES
					(
						@EventMetaId
						,@EventFee
						,@PaidDate
						,@PaidBy
						,@Remarks
						,@PaymentStatusId
						,@PaymentMethodSystemName
						,(CASE WHEN @PaymentMethodSystemName = 'cashcheck' THEN @ChequeNumber ELSE '' END)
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
						--,[dbo].[fn.EventfeeForPPN.Get] (@OrganizationId, @EventFee) 
						--,[dbo].[Fn.CreditCardFee.Get] (@OrganizationId, @EventFee) 
						,[dbo].[fn.EventfeeForPPN.Get] (@EventFee)
						,(CASE WHEN @PaymentMethodSystemName = 'CreditCard' 
							THEN  [dbo].[Fn.CreditCardFee.Get] (@EventMetaId, @DiscountAmount) ELSE 0 END)
						,[dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'CP',@PaymentMethodSystemName, @CouponCode) 
						,[dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'NP',@PaymentMethodSystemName, @CouponCode) 
						,[dbo].[Fn.EventOrgCommission.Get] (@EventMetaId,@CouponCode)
						,@CreditCardFeesByInvitee
						,@TransactionFeesByInvitee
						,@DiscountAmount
						,@RequestingUserId
					);
					SELECT @EventPaymentId= Id, @PaymentGUID = PaymentGuid FROM @BillPaymentIdOUTPUT;
								
				
				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in saving event payment information'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'Lc.EventPayment',
					'Data Insert error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH
			END;
			
			ELSE
			BEGIN
				-- normal case
				BEGIN TRY
					UPDATE 
						[dbo].[EventPayment]
					SET
						[EventFee] = @EventFee
						,[PaidDate] = @PaidDate
						,[Remarks] = @Remarks
						,PaymentStatusId = @PaymentStatusId
						,PaymentMethodSystemName = @PaymentMethodSystemName
						,ChequeNumber = (CASE WHEN @PaymentMethodSystemName = 'cashcheck' THEN @ChequeNumber ELSE '' END)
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
						,TransactionFee =[dbo].[fn.EventfeeForPPN.Get] (@EventFee)
						,CreditCardFee = (CASE WHEN @PaymentMethodSystemName = 'CreditCard' 
							THEN  [dbo].[Fn.CreditCardFee.Get] (@EventMetaId, @DiscountAmount) ELSE 0 END)
						,CheckOutPrice = (CASE WHEN @PaymentMethodSystemName = 'CreditCard' 
							THEN [dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'CP',@PaymentMethodSystemName, @CouponCode) 
							ELSE (CASE WHEN @PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'paid')
								AND @PaymentMethodSystemName = 'CashCheck' THEN @ChequeAmount ELSE
								[dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'CP',@PaymentMethodSystemName, @CouponCode) END) END) 
						,NetPayAmt =[dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'NP',@PaymentMethodSystemName, @CouponCode) 
						,OrgCommission  =[dbo].[Fn.EventOrgCommission.Get] (@EventMetaId,@CouponCode)
						,DiscountAmount = @DiscountAmount
						,createdBy = @RequestingUserId
											
					WHERE
						EventMetaId = @EventMetaId
						AND PaidBy = @PaidBy;
						
					SELECT  @EventPaymentId = EventPaymentId,@PaymentGUID = PaymentGUID FROM [dbo].[EventPayment]
					WHERE EventMetaId = @EventMetaId
						AND PaidBy = @PaidBy;
						
						/*EventMetaId = @EventMetaId
						AND PaidBy = @PaidBy;

					SELECT @EventPaymentId = EventPaymentId, @PaymentGUID = PaymentGUID FROM [dbo].[EventPayment]
					WHERE
						EventMetaId = @EventMetaId
						AND PaidBy = @PaidBy;*/

				END TRY
				BEGIN CATCH
					ROLLBACK TRANSACTION SaveData;
					SET @ReturnPrimaryID = NULL
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Issue in saving payment Info'
					INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
					Values(Error_number(),Error_Message(),'Lc.EventPayment',
					'Data update error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
					RETURN;
				END CATCH;
			END;
		
		END;
		ELSE -- First payment case
		BEGIN
			
			-- IF ADMIN PAYS THROUGH CASH/CHECK MARK IT AS 'PAID'
			IF (([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
				([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' )
				AND @PaymentMethodSystemName = 'CashCheck'
			BEGIN
				SET @PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'paid');
			END;
		
			BEGIN TRY	
				INSERT INTO [dbo].[EventPayment]
				(
					[EventMetaId]
					,[EventFee]
					,[PaidDate]
					,[PaidBy]
					,[Remarks]
					,[PaymentStatusId]
					,[PaymentMethodSystemName]
					,[ChequeNumber]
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
					,TransactionFee
					,CreditCardFee
					,CheckOutPrice
					,NetPayAmt
					,OrgCommission
					,CreditCardFeesByInvitee
					,TransactionFeesByInvitee
					,DiscountAmount
					,CreatedBy
				)
				OUTPUT inserted.EventPaymentId, inserted.PaymentGUID INTO @BillPaymentIdOUTPUT
				VALUES
				(
					@EventMetaid
					,@EventFee
					,@PaidDate
					,@PaidBy
					,@Remarks
					,@PaymentStatusId
					,@PaymentMethodSystemName
					,(CASE WHEN @PaymentMethodSystemName = 'cashcheck' THEN @ChequeNumber ELSE '' END)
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
					--,[dbo].[fn.EventfeeForPPN.Get] (@OrganizationId, @EventFee) 
					--,[dbo].[Fn.CreditCardFee.Get] (@OrganizationId, @EventFee) 
					,[dbo].[fn.EventfeeForPPN.Get] (@EventFee)
					,(CASE WHEN @PaymentMethodSystemName = 'CreditCard' 
						THEN  [dbo].[Fn.CreditCardFee.Get] (@EventMetaId, @DiscountAmount) ELSE 0 END)
					,(CASE WHEN @PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'paid')
						AND @PaymentMethodSystemName = 'CashCheck' THEN @ChequeAmount ELSE
						[dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'CP',@PaymentMethodSystemName, @CouponCode) END)
					,[dbo].[Fn.EventPayPrice.Get](@EventMetaId, 'NP',@PaymentMethodSystemName, @CouponCode) 
					,[dbo].[Fn.EventOrgCommission.Get] (@EventMetaId,@CouponCode)
					,@CreditCardFeesByInvitee
					,@TransactionFeesByInvitee
					,@DiscountAmount
					,@RequestingUserId
				);
				SELECT @EventPaymentId= Id, @PaymentGUID = PaymentGuid FROM @BillPaymentIdOUTPUT;
							
			
			END TRY
			BEGIN CATCH
				ROLLBACK TRANSACTION SaveData;
				SET @ReturnPrimaryID = NULL
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Issue in saving event payment information'
				INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
				Values(Error_number(),Error_Message(),'Lc.EventPayment',
				'Data Insert error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
				RETURN;
			END CATCH
		END;
		-- find out the DiscountId
		SELECT @DiscountId = D.DiscountId FROM [dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK) 
		INNER JOIN [dbo].[Discount] D WITH (NOLOCK)
			ON D.DiscountId = DAE.DiscountId
		WHERE DAE.EventMetaId = @EventMetaId
		AND D.CouponCode = @CouponCode
		AND @CurDateTime BETWEEN ISNULL(D.EffectiveDate, @CurDateTime) AND ISNULL(D.EffectiveToDate, @CurDateTime);
		
		IF @DiscountId IS NOT NULL AND 
			NOT EXISTS (SELECT 1 FROM [dbo].[Discounthistory] WITH (NOLOCK) 
						WHERE DiscountId = @DiscountId
						AND EventPaymentId  = @EventPaymentId)
		BEGIN
			INSERT INTO [dbo].[Discounthistory]
			(DiscountId, EventPaymentId, CreatedBy, CreatedDate)
			VALUES
			(@DiscountId, @EventPaymentId, @PaidBy, @CurDateTime);
		END;
		
	END;
	ELSE
	BEGIN
		-- UPDATE PAYMENTSTATUS
		BEGIN TRY
		UPDATE 
			[dbo].[EventPayment]
		SET
			PaymentStatusId = @PaymentStatusId
			,PaymentMethodSystemName = (CASE WHEN ISNULL(@PaymentMethodSystemName,'') = '' THEN PaymentMethodSystemName ELSE @PaymentMethodSystemName END)
			,ChequeNumber = (CASE WHEN @PaymentMethodSystemName = 'cashcheck' THEN @ChequeNumber ELSE '' END)
			,BillingAddressId = (CASE WHEN ISNULL(@BillingAddressId,0) = 0 THEN BillingAddressId ELSE @BillingAddressId END)
			,VatNumber = (CASE WHEN ISNULL(@VatNumber,'') = '' THEN VatNumber ELSE @VatNumber END)
			,VatBillNumber = (CASE WHEN ISNULL(@VatBillNumber,'') = '' THEN VatBillNumber ELSE @VatBillNumber END)
			,VatAmount = (CASE WHEN ISNULL(@VatAmount,0) = 0 THEN VatAmount ELSE @VatAmount END)
			,DiscountAmt = (CASE WHEN ISNULL(@DiscountAmt,0) = 0 THEN DiscountAmt ELSE @DiscountAmt END)
			,CardType = (CASE WHEN ISNULL(@CardType,'') = '' THEN CardType ELSE @CardType END)
			,CardName = (CASE WHEN ISNULL(@CardName,'') = '' THEN CardName ELSE @CardName END)
			,CardNumber = (CASE WHEN ISNULL(@CardNumber,'') = '' THEN CardNumber ELSE @CardNumber END)
			,MaskedCreditCardNumber = (CASE WHEN ISNULL(@MaskedCreditCardNumber,'') = '' THEN MaskedCreditCardNumber ELSE @MaskedCreditCardNumber END)
			,CardCvv2 = (CASE WHEN ISNULL(@CardCvv2,'') = '' THEN CardCvv2 ELSE @CardCvv2 END)
			,CardExpirationMonth = (CASE WHEN ISNULL(@CardExpirationMonth,'') = '' THEN CardExpirationMonth ELSE @CardExpirationMonth END)
			,CardExpirationYear = (CASE WHEN ISNULL(@CardExpirationYear,'') = '' THEN CardExpirationYear ELSE @CardExpirationYear END)
			,AuthorizationTransactionId = (CASE WHEN ISNULL(@AuthorizationTransactionId,'') = '' THEN AuthorizationTransactionId ELSE @AuthorizationTransactionId END)
			,AuthorizationTransactionCode = (CASE WHEN ISNULL(@AuthorizationTransactionCode,'') = '' THEN AuthorizationTransactionCode ELSE @AuthorizationTransactionCode END)
			,AuthorizationTransactionResult = (CASE WHEN ISNULL(@AuthorizationTransactionResult,'') = '' THEN AuthorizationTransactionResult ELSE @AuthorizationTransactionResult END)
			,CaptureTransactionId = (CASE WHEN ISNULL(@CaptureTransactionId,'') = '' THEN  CaptureTransactionId ELSE @CaptureTransactionId END)
			,CaptureTransactionResult = (CASE WHEN ISNULL(@CaptureTransactionResult,'') = '' THEN CaptureTransactionResult ELSE @CaptureTransactionResult END)
			,DiscountAmount = (CASE WHEN ISNULL(@DiscountAmount,0) = 0 THEN DiscountAmount ELSE @DiscountAmount END)
			,CreatedBy = @RequestingUserId
		WHERE
			EventPaymentId = @EventPaymentId;

		SELECT @PaymentGUID = PaymentGUID FROM [dbo].[EventPayment]
		WHERE
			EventPaymentId = @EventPaymentId;
			
		-- find out the DiscountId
		SELECT @DiscountId = D.DiscountId 
		FROM 
			[dbo].[EventPayment] EP WITH (NOLOCK)
		INNER JOIN
			[dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK) 
			ON EP.EventMetaId = DAE.EventMetaId
		INNER JOIN 
			[dbo].[Discount] D WITH (NOLOCK)
			ON D.DiscountId = DAE.DiscountId
		WHERE EP.EventPaymentId = @EventPaymentId
		AND D.CouponCode = @CouponCode
		AND @CurDateTime BETWEEN ISNULL(D.EffectiveDate, @CurDateTime) AND ISNULL(D.EffectiveToDate, @CurDateTime);
		
		IF @DiscountId IS NOT NULL AND 
			NOT EXISTS (SELECT 1 FROM [dbo].[Discounthistory] WITH (NOLOCK) 
						WHERE DiscountId = @DiscountId
						AND EventPaymentId  = @EventPaymentId)
		BEGIN
			INSERT INTO [dbo].[Discounthistory]
			(DiscountId, EventPaymentId, CreatedBy, CreatedDate)
			VALUES
			(@DiscountId, @EventPaymentId, @PaidBy, @CurDateTime);
		END;

		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving card information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.EventPayment',
			'Data update error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
		
	END;
	
	COMMIT TRANSACTION SaveData;
	SET @ReturnPrimaryID = CAST(@EventPaymentId AS VARCHAR(20));
	SET @MsgType='OK'
	SET @MsgText='Data added successfully.'
			
END;
