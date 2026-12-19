
/* This procedure is used to save the payment information and update the bill state of Event (multiple individual payment at one time)
Created by:      Manoj Kumar Shrestha
Created Date:   16-Jan-2017
Desc:            Update Data to [dbo].[EventPayment] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[Lc.MultipleEventPayment]
	@EventPaymentId = 0
	,@EventMetaIds = '545628'
	,@PaidDate = ''
	,@PaidBy = 22701
	,@requestingUserId = 16640
	,@Remarks = ''
	,@PaymentStatusId = 2
	,@PaymentMethodSystemName = 'CreditCard'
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
	,@CaptureTransactionResult = ''
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: Manoj
Change Log Date: 27-Nov-2017
Desc: Parent can perform payment process 
*/

ALTER PROCEDURE [dbo].[Lc.MultipleEventPayment]
(
	@EventPaymentId INT = 0
	,@EventMetaIds	VARCHAR(MAX) = ''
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
	,@RequestingUserId	INT = null
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@PaymentGUID		VARCHAR(500) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDateTime DATETIME = GETUTCDATE(), @DiscountId INT,@MaxMemberAllowed INT,@AttendeeCnt INT;
	DECLARE @PPNBillId INT, @BillAmt MONEY, @VatAmt MONEY, @RemainingAmt MONEY, @LeftAmt MONEY, @IsParent BIT = 0 , @IsAdmin BIT = 0
		, @LicenseDtlId INT, @BillType VARCHAR(40),@PrevPaymentStatusId INT = 0 ,@BillFor VARCHAR(30);
	DECLARE @BillPaymentIdOUTPUT TABLE (Id INT, PaymentGuid VARCHAR(500));
	DECLARE @TransactionFee MONEY,@CreditCardFee MONEY,@CheckOutPrice MONEY,@NetPayAmt MONEY,@OrganizationId INT
		,@OrgCommission MONEY, @CreditCardFeesByInvitee BIT,  @TransactionFeesByInvitee BIT, @DiscountAmount NUMERIC(14,4);
	DECLARE @ParentEventId BIGINT,@EventCnt INT, @TotalAmount NUMERIC(15,2),@CheckOutPriceWithoutDiscount NUMERIC(15,2)
		, @SingleFeeForGroupEvent BIT, @IsIndividualSeries BIT;
	
	SET @ReturnPrimaryID = '';
	SET @PaymentGUID = '';
	
	IF @PaymentStatusId = 0
		SET @PaymentStatusId = NULL;
	IF @BillingAddressId = 0
		SET @BillingAddressId = NULL;
		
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
	
	
	
	
		
	-- Eventids store in tabular form
	SELECT 
		CAST(items AS BIGINT) AS EventMetaId
	INTO #Tmp_Events1
	FROM [dbo].[SplitBy](@EventMetaIds,',');
	
	--************* Parent Event of Given Events *****
	-- GETTING PARENT ID
	SELECT @ParentEventId = EM.ParentEventId
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events1 T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NOT NULL
	GROUP BY EM.ParentEventId
	
	IF @ParentEventId IS NULL
		SELECT	@ParentEventId = EM.EventMetaId
		FROM
			[dbo].[EventMeta] EM WITH(NOLOCK)
		INNER JOIN
			#Tmp_Events1 T
			ON EM.EventMetaId = T.EventMetaId
		WHERE
			EM.DeletedDate IS NULL
			AND EM.ParentEventId IS NULL;
	--***************
	
	IF EXISTS (SELECT 1 FROM EventMeta WHERE ParentEventId = @ParentEventId )
		SET @IsIndividualSeries = 1;
		
	--==========================		
	SELECT @OrganizationId = OwnerOrganizationId, @CreditCardFeesByInvitee = ISNULL(CreditCardFeesByInvitee,1) 
		,@TransactionFeesByInvitee = ISNULL(TransactionFeesByInvitee,1), @SingleFeeForGroupEvent = ISNULL(SingleFeeForGroupEvent,0)
		,@MaxMemberAllowed = ISNULL(MaxMemberAllowed,0)
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @ParentEventId;
		
	-- CHECK requesting User is Admin or not
	IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
	BEGIN
		SET @IsAdmin = CAST(1 AS BIT);
	END;
	--select @IsAdmin
	--==== ONLY ADMIN COACH OF ORGANIZAITON OR PARENT OR SELF CAN PAY FOR EVENT 
	IF @RequestingUserId <> @PaidBy
	BEGIN
		IF @IsAdmin <> 1
			AND @IsParent <> 1
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Unauthorized access. Only admin coach or parent or self can do the payment process'
			RETURN;
		END;
	END;
		
	--========
	
	
	CREATE TABLE #Tmp_Events (EventMetaId BIGINT);
	
	IF ISNULL(@EventPaymentId,0) = 0
	BEGIN
		--=== in case of coach performing the payment action of player ====
		IF @IsAdmin = 1
		BEGIN
			IF @SingleFeeForGroupEvent = 1
			BEGIN
				IF NOT EXISTS (SELECT 1 
							FROM
								EventPayment EP1
							INNER JOIN
								[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
								ON EP1.PaymentStatusId = PS1.PaymentStatusId
								--AND PS1.LookupName = 'paid'
							WHERE
								EP1.EventMetaId = @ParentEventId
								AND EP1.PaidBy = @PaidBy
								AND PS1.LookupName NOT IN ('voided','cancel','pending'))
				BEGIN
					INSERT INTO #Tmp_Events (EventMetaId)
					SELECT * FROM #Tmp_Events1;
				END;
							
						 
			END;
			ELSE
			BEGIN
				-- SELECTING NOT PAID EVENTS ONLY		
				INSERT INTO #Tmp_Events (EventMetaId)
				SELECT T.EventMetaId
				FROM
					#Tmp_Events1 T
				LEFT JOIN
					(SELECT EPD.EventMetaId
					FROM
						EventPayment EP1
					INNER JOIN
						EventPaymentDtl EPD
						ON EP1.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
						ON EP1.PaymentStatusId = PS1.PaymentStatusId
						--AND PS1.LookupName = 'paid'
					WHERE
						 EP1.PaidBy = @PaidBy
						 AND PS1.LookupName NOT IN ('voided','cancel','pending')
						 ) EP
					ON EP.EventMetaId = T.EventMetaId
				WHERE
					EP.EventMetaId IS NULL;
			END;
		END;
		ELSE
		BEGIN
			IF @SingleFeeForGroupEvent = 1
			BEGIN
				IF NOT EXISTS (SELECT 1 
							FROM
								EventPayment EP1
							INNER JOIN
								[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
								ON EP1.PaymentStatusId = PS1.PaymentStatusId
								--AND PS1.LookupName = 'paid'
							WHERE
								EP1.EventMetaId = @ParentEventId
								AND EP1.PaidBy = @PaidBy
								AND PS1.LookupName NOT IN ('voided','cancel'))
				BEGIN
					INSERT INTO #Tmp_Events (EventMetaId)
					SELECT * FROM #Tmp_Events1;
				END;
						 
			END;
			ELSE
			BEGIN
				-- SELECTING NOT PAID EVENTS ONLY		
				INSERT INTO #Tmp_Events (EventMetaId)
				SELECT T.EventMetaId
				FROM
					#Tmp_Events1 T
				LEFT JOIN
					(SELECT EPD.EventMetaId
					FROM
						EventPayment EP1
					INNER JOIN
						EventPaymentDtl EPD
						ON EP1.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						[dbo].[PaymentStatus] PS1 WITH (NOLOCK)
						ON EP1.PaymentStatusId = PS1.PaymentStatusId
						--AND PS1.LookupName = 'paid'
					WHERE
						 EP1.PaidBy = @PaidBy
						 AND PS1.LookupName NOT IN ('voided','cancel')
						 ) EP
					ON EP.EventMetaId = T.EventMetaId
				WHERE
					EP.EventMetaId IS NULL;
			END;
		END;
			
		IF (SELECT COUNT(*) FROM #Tmp_Events) = 0
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Already paid'
			SET @ReturnPrimaryID = ''
			RETURN;
		END;
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_Events (EventMetaId)
		SELECT * FROM #Tmp_Events1; 
	END;
		
	
		
	--==== CHECK ALL EVENTS HAVE SAME PARENT ID WHOSE PARENT EVENT IS NOT NULL ===== TO CHECK SAME INDIVIDAUL EVENTS	
	SELECT @EventCnt = COUNT(*) FROM
	(SELECT	 EM.ParentEventId
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NOT NULL
	GROUP BY EM.ParentEventId) A;
	
	IF @EventCnt > 1
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'All Events are not of same group'
		SET @ReturnPrimaryID = ''
		RETURN;
	END;
	
	-- GETTING PARENT ID
	/*SELECT @ParentEventId = EM.ParentEventId
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NOT NULL
	GROUP BY EM.ParentEventId*/
	
	--====== EVENTS WITH PARENT EVENT ID NULL (ie. main event) -- not to have more than one main events
	SELECT	@EventCnt = COUNT(*)
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NULL;
		
	IF @EventCnt > 1
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'All Events are not of same group'
		SET @ReturnPrimaryID = ''
		RETURN;
	END;
	
	/*IF @ParentEventId IS NULL
		SELECT	@ParentEventId = EM.EventMetaId
		FROM
			[dbo].[EventMeta] EM WITH(NOLOCK)
		INNER JOIN
			#Tmp_Events T
			ON EM.EventMetaId = T.EventMetaId
		WHERE
			EM.DeletedDate IS NULL
			AND EM.ParentEventId IS NULL;*/
	
	-- PARENT EVENT SHOULD NOT BE FROM OTHER EVENT GROUP	
	IF @ParentEventId <> ISNULL((SELECT EM.EventMetaId
							FROM
								[dbo].[EventMeta] EM WITH(NOLOCK)
							INNER JOIN
								#Tmp_Events T
								ON EM.EventMetaId = T.EventMetaId
							WHERE
								EM.DeletedDate IS NULL
								AND EM.ParentEventId IS NULL), @ParentEventId)
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'All Events are not of same group'
		SET @ReturnPrimaryID = ''
		RETURN;	
	END;
	
	-- PARENT EVENT ID IS NULL THEN GIVEN EVENT IS INVALID ONE
	IF @ParentEventId IS NULL
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Invalid Event'
		SET @ReturnPrimaryID = ''
		RETURN;
	END;
	
	
	IF EXISTS (SELECT 1 FROM
				(SELECT IA.EventMetaId, COUNT(*) AttendeeCnt 
					FROM #Tmp_Events1 T
					INNER JOIN
						InviteesAttendance IA
						ON T.EventMetaId = IA.EventMetaId
					WHERE
						(ISNULL(IA.IsSignUped,0) = 1 OR ISNULL(IA.AcceptEvent,0) = 1)
						AND IA.DeletedDate IS NULL
					GROUP BY IA.EventMetaId ) a
				WHERE
					AttendeeCnt >= @MaxMemberAllowed)
		AND EXISTS (SELECT 1 FROM
				(SELECT COUNT(IA.InviteesAttendanceId) AS CNT
					FROM #Tmp_Events1 T
					LEFT JOIN
						InviteesAttendance IA
						ON T.EventMetaId = IA.EventMetaId
						AND IA.UserId = @PaidBy
						AND (ISNULL(IA.IsSignUped,0) = 1 OR ISNULL(IA.AcceptEvent,0) = 1)
						AND IA.DeletedDate IS NULL
					GROUP BY T.EventMetaId ) a
				WHERE
					a.cnt = 0)
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Event Limit is exceeded. Please update limit or contact event owner.'
		RETURN;
	END;
				
	
	
	
	-- DISCOUNT COUPON TO USED ONLY ONE TIME FOR ALL SERIES INDIVIDUAL
	IF ISNULL(@EventPaymentId,0) = 0
	BEGIN
		-- CHECKING FOR COUPON VALIDITY
		EXEC [dbo].[Sp.CheckDiscountCoupon.Validity] 
		@EventMetaId = @ParentEventId           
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
	END;
	
	-- only one payment is required for Multiple Individual Event 	
	IF @SingleFeeForGroupEvent = 1
	BEGIN
		-- selecting total fee amount of individual events
		SELECT @TotalAmount = EM.FeeAmount
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		WHERE
			EM.EventMetaId = @ParentEventId;
	END;
	ELSE
	BEGIN
		-- selecting total fee amount of individual events
		SELECT @TotalAmount = SUM(EM.FeeAmount)
		FROM
			#Tmp_Events T
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON T.EventMetaId = EM.EventMetaId;
	END;
	
	IF @IsAdmin = 1 AND @ChequeAmount > @TotalAmount AND @PaymentMethodSystemName = 'cashcheck'
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Check amount is greater than Eventfee'
		SET @ReturnPrimaryID = ''
		RETURN;
	END;
		
	--getting discount Amount
	SET  @DiscountAmount =  [dbo].[Fn.GroupPaymentDiscountAmt.Get] (@ParentEventId, @TotalAmount, @CouponCode); 
	
	SET @CreditCardFee = ( CASE WHEN @PaymentMethodSystemName = 'cashcheck' THEN 0 ELSE [dbo].[Fn.CreditCardFeeForGroup.Get] (@TotalAmount,@TransactionFeesByInvitee, @DiscountAmount) END);
		
	SET @CheckOutPrice = [dbo].[Fn.GroupEventPayPrice.Get] 
					(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'CP',@PaymentMethodSystemName, @DiscountAmount);
					
	SET @CheckOutPriceWithoutDiscount = [dbo].[Fn.GroupEventPayPrice.Get] 
					(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'CP',@PaymentMethodSystemName, 0);
	
	SET @NetPayAmt = [dbo].[Fn.GroupEventPayPrice.Get] 
					(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'NP',@PaymentMethodSystemName, @DiscountAmount);
	
	SET @OrgCommission = [dbo].[Fn.GroupEventOrgCommission.Get] (@OrganizationId, @TransactionFeesByInvitee, @TotalAmount);
	
	IF @EventFee <> @CheckOutPrice
	BEGIN
		SET @ReturnPrimaryID = NULL
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Payable amount is ' + cast(@CheckOutPrice AS VARCHAR(30)) + '. Please verify once again';
	END;
	
	
		
	--======== check if discount is full or not
	IF @DiscountAmount >= (@CheckOutPriceWithoutDiscount)
	BEGIN
		SET @PaymentStatusId = (SELECT PaymentStatusId FROM [dbo].[PaymentStatus] WITH (NOLOCK)
								WHERE
									LookUpName = 'paid')
	END;
	
	BEGIN TRANSACTION SaveData;
	
	
	
	-- IF paymentId is not given insert new data in billpayment table
	IF ISNULL(@EventPaymentId,0) = 0
	BEGIN
		
		BEGIN TRY
		IF @IsAdmin = 1
		BEGIN
		
			-- not a singleFeeForGroupEvent 
			IF @SingleFeeForGroupEvent <> 1 AND @IsIndividualSeries =1
			BEGIN
				IF EXISTS (SELECT 1
							FROM
								EventPayment EP
							INNER JOIN
								EventPaymentDtl EPD
								ON EP.EventPaymentId = EPD.EventPaymentId
							INNER JOIN
								#Tmp_Events T
								ON T.EventMetaId = EPD.EventMetaId
							WHERE 
								EP.PaidBy = @PaidBy)
				BEGIN
					SELECT @EventPaymentId = EP.EventPaymentId
					FROM
						EventPayment EP
					INNER JOIN
						EventPaymentDtl EPD
						ON EP.EventPaymentId = EPD.EventPaymentId
					INNER JOIN
						#Tmp_Events T
						ON T.EventMetaId = EPD.EventMetaId
					WHERE 
						EP.PaidBy = @PaidBy;
					--but paid at a time for multiple events
					IF (SELECT count(*) FROM EventPaymentDtl WHERE EventPaymentId = @EventPaymentId) > 1
					BEGIN
						SET @ReturnPrimaryID = ''
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Multiple individual series event paid in one transction by player (cash/check payment).'
						ROLLBACK TRANSACTION;
						RETURN;
					END;
					ELSE
					BEGIN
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
						
						GOTO COMMIT_SECTION
						
					END;
				END;
				ELSE
				BEGIN
					GOTO INSERT_SECTION
				END;
			
			END;
			
			ELSE IF EXISTS (SELECT 1 FROM EventPayment WHERE EventMetaId = @ParentEventId AND PaidBy = @PaidBy)
			BEGIN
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
					EventMetaId = @ParentEventId
					AND PaidBy = @PaidBy;
					

				SELECT @PaymentGUID = PaymentGUID,@EventPaymentId = EventPaymentId FROM [dbo].[EventPayment]
				WHERE
					EventMetaId = @ParentEventId
					AND PaidBy = @PaidBy;
					
				UPDATE
					EventPaymentDtl
				SET	
					EventMetaId = (SELECT EventMetaId FROM #Tmp_Events)
					,EventFee = (SELECT FeeAmount FROM EventMeta WHERE EventMetaId = (SELECT EventMetaId FROM #Tmp_Events))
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
				
				GOTO COMMIT_SECTION
				
			END;
		END;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = NULL
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving event payment information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.MultipleEventPayment',
			'Data Insert error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
		
		-- only one payment is required for Multiple Individual Event 	
		IF @SingleFeeForGroupEvent = 1
		BEGIN
			-- NEW INSERT CASE
			IF ISNULL(@EventPaymentId,0) = 0
			BEGIN
				IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] WITH (NOLOCK)
							WHERE
								EventMetaId = @ParentEventId
								AND PaidBy = @PaidBy)
				BEGIN
					BEGIN TRY	
						SELECT @EventPaymentId = EventPaymentId FROM [dbo].[EventPayment] WITH (NOLOCK)
						WHERE
							EventMetaId = @ParentEventId
							AND PaidBy = @PaidBy;
							
						-- TO KEEP RECORD OF INDIVIDUAL EVENT PAID
						INSERT INTO EventPaymentDtl
						(EventPaymentId, EventMetaId, EventFee)
						SELECT @EventPaymentId, EM.EventMetaId, EM.FeeAmount
						FROM
							#Tmp_Events T
						INNER JOIN
							[dbo].[EventMeta] EM WITH (NOLOCK)
							ON T.EventMetaId = EM.EventMetaId
						LEFT JOIN
							EventPaymentDtl EPD WITH (NOLOCK)
							ON EPD.EventMetaId = EM.EventMetaId
							AND EPD.EventPaymentId = @EventPaymentId
						WHERE
							EPD.EventPaymentDtlId IS NULL;
							
						SELECT @PaymentGUID = PaymentGUID FROM [dbo].[EventPayment]
						WHERE
							EventPaymentId = @EventPaymentId;
							
					END TRY
					BEGIN CATCH
						ROLLBACK TRANSACTION SaveData;
						SET @ReturnPrimaryID = ''
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Issue in saving event payment information'
						INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
						Values(Error_number(),Error_Message(),'Lc.MultipleEventPayment',
						'Data Insert error in EventPaymentDtl For coach', Error_Line(), GetUtcDate(),@PaidBy);
						RETURN;
					END CATCH;
					
					COMMIT TRANSACTION SaveData;
					SET @ReturnPrimaryID = CAST(@EventPaymentId AS VARCHAR(20));
					SET @MsgType='OK'
					SET @MsgText='Data added successfully.'
					RETURN;
				END;
			END;
		
		END;
		
		
		INSERT_SECTION:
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
					,IsGroupPayment
					,CreatedBy
				)
				OUTPUT inserted.EventPaymentId, inserted.PaymentGUID INTO @BillPaymentIdOUTPUT
				VALUES
				(
					@ParentEventId
					,@TotalAmount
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
					,[dbo].[fn.EventfeeForPPN.Get] (@TotalAmount)
					,@CreditCardFee
					--,@CheckOutPrice 
					,(CASE WHEN @PaymentStatusId = (SELECT PaymentStatusId FROM PaymentStatus WHERE LookupName = 'paid')
						AND @PaymentMethodSystemName = 'CashCheck' THEN @ChequeAmount ELSE
						@CheckOutPrice END)
					,@NetPayAmt 
					,@OrgCommission
					,@CreditCardFeesByInvitee
					,@TransactionFeesByInvitee
					,@DiscountAmount
					,1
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
			Values(Error_number(),Error_Message(),'Lc.MultipleEventPayment',
			'Data Insert error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
		
		BEGIN TRY	
			-- TO KEEP RECORD OF INDIVIDUAL EVENT PAID
			INSERT INTO EventPaymentDtl
			(EventPaymentId, EventMetaId, EventFee)
			SELECT @EventPaymentId, EM.EventMetaId, EM.FeeAmount
			FROM
				#Tmp_Events T
			INNER JOIN
				[dbo].[EventMeta] EM WITH (NOLOCK)
				ON T.EventMetaId = EM.EventMetaId;
		END TRY
		BEGIN CATCH
			ROLLBACK TRANSACTION SaveData;
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving event payment information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.MultipleEventPayment',
			'Data Insert error in EventPaymentDtl', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;		
		
		-- find out the DiscountId
		SELECT @DiscountId = D.DiscountId FROM [dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK) 
		INNER JOIN [dbo].[Discount] D WITH (NOLOCK)
			ON D.DiscountId = DAE.DiscountId
		WHERE DAE.EventMetaId = @ParentEventId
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
		-- only one payment is required for Multiple Individual Event 	
		IF @SingleFeeForGroupEvent = 1
		BEGIN
			-- NEW INSERT CASE
			IF ISNULL(@EventPaymentId,0) = 0
			BEGIN
				IF EXISTS (SELECT 1 FROM [dbo].[EventPayment] WITH (NOLOCK)
							WHERE
								EventMetaId = @ParentEventId
								AND PaidBy = @PaidBy)
				BEGIN
					BEGIN TRY	
						SELECT @EventPaymentId = EventPaymentId FROM [dbo].[EventPayment] WITH (NOLOCK)
						WHERE
							EventMetaId = @ParentEventId
							AND PaidBy = @PaidBy;
							
						-- TO KEEP RECORD OF INDIVIDUAL EVENT PAID
						INSERT INTO EventPaymentDtl
						(EventPaymentId, EventMetaId, EventFee)
						SELECT @EventPaymentId, EM.EventMetaId, EM.FeeAmount
						FROM
							#Tmp_Events T
						INNER JOIN
							[dbo].[EventMeta] EM WITH (NOLOCK)
							ON T.EventMetaId = EM.EventMetaId
						LEFT JOIN
							EventPaymentDtl EPD WITH (NOLOCK)
							ON EPD.EventMetaId = EM.EventMetaId
							AND EPD.EventPaymentId = @EventPaymentId
						WHERE
							EPD.EventPaymentDtlId IS NULL;
							
						SELECT @PaymentGUID = PaymentGUID FROM [dbo].[EventPayment]
						WHERE
							EventPaymentId = @EventPaymentId;
							
					END TRY
					BEGIN CATCH
						ROLLBACK TRANSACTION SaveData;
						SET @ReturnPrimaryID = ''
						SET @MsgType = 'ERROR'
						SET @MsgText = 'Issue in saving event payment information'
						INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
						Values(Error_number(),Error_Message(),'Lc.MultipleEventPayment',
						'Data Insert error in EventPaymentDtl', Error_Line(), GetUtcDate(),@PaidBy);
						RETURN;
					END CATCH;
					
					COMMIT TRANSACTION SaveData;
					SET @ReturnPrimaryID = CAST(@EventPaymentId AS VARCHAR(20));
					SET @MsgType='OK'
					SET @MsgText='Data added successfully.'
					RETURN;
				END;
			END;
		
		END;
		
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
			SET @ReturnPrimaryID = ''
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Issue in saving card information'
			INSERT INTO ErrorLog(ErrorNumber, ErrorMessage, ErrorProc, ErrorManual,ErrorLine, ErrorDate, ErrorWhenUsedBy)
			Values(Error_number(),Error_Message(),'Lc.MultipleEventPayment',
			'Data update error in EventPayment', Error_Line(), GetUtcDate(),@PaidBy);
			RETURN;
		END CATCH;
	END;
	
	COMMIT_SECTION:
	COMMIT TRANSACTION SaveData;
	SET @ReturnPrimaryID = CAST(@EventPaymentId AS VARCHAR(20));
	SET @MsgType='OK'
	SET @MsgText='Data added successfully.'

END;	
	
		
	
	
	
	