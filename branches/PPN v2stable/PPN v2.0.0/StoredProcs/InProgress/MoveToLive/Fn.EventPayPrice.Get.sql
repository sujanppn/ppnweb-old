

/*THIS FUNCTION IS USED GET Event pay by Player if @PriceType = 'CP' other wise Organization Net receivable amoount (if @PriceType = 'NP')
@Created By: Manoj Kumar Shrestha
Created Date: 28-Sep-2016
Test:

	
	SELECT [dbo].[Fn.EventPayPrice.Get] 
	(
		2
		,500
	) EventPayPrice;
	
*/

/*
Updated By:  Manoj Kumar Shrestha
Change Log Date: 30-Dec-2016	
Desc: Parameter @EventCnt is added. In case of creating Individual Events if user pays multiple Events from one transaction then Transaction fee and Credit  card fees are calculated in grand amount.
*/

ALTER FUNCTION [dbo].[Fn.EventPayPrice.Get]
(
	@EventMetaId BIGINT = 0
	,@PriceType VARCHAR(4) = 'CP'  -- 'CP' CHECKOUT PRICE, 'NP' NET PAY
	,@PaymentType VARCHAR(20) = 'CreditCard' 	-- 'CreditCard', 'Cash', 'Cheque'
	,@CouponCode 	VARCHAR(50) = ''
)
RETURNS NUMERIC(15,2) 
AS
BEGIN
	
	DECLARE @EventFee NUMERIC(15,2), @CheckOutPrice NUMERIC(15,2), @NetPay NUMERIC(15,2), @ReturnAmt NUMERIC(15,2)
		,@CreditCardFeesByInvitee BIT, @TransactionFeesByInvitee BIT, @TransactionFee NUMERIC(15,2), @CreditCardFee NUMERIC(15,2)
		,@DiscountAmount NUMERIC(15,2);
		
	IF ISNULL(@PriceType,'') = ''
		SET @PriceType = 'CP'
	
	SELECT  @EventFee = FeeAmount
		, @CreditCardFeesByInvitee = ISNULL(CreditCardFeesByInvitee,1), @TransactionFeesByInvitee = ISNULL(TransactionFeesByInvitee,1)
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
		
	-- Getting DiscountAmount 
	SET  @DiscountAmount =  [dbo].[Fn.EventDiscountAmt.Get] (@EventMetaId,@CouponCode);
	
	
	SET @EventFee = ISNULL(@EventFee,0) ;
	
	-- Check if event fee is -ve
	IF SIGN(@EventFee) = -1
		SET @EventFee = 0
		
	IF ISNULL(@EventFee,0) = 0
	BEGIN
		SET @CheckOutPrice = 0;
		SET @NetPay = 0;
	END;
	ELSE
	BEGIN	
		-- for transaction fee discount will not deduct	
		SET @TransactionFee = [dbo].[Fn.EventfeeForPPN.Get] (@EventFee);
		
		-- Credit Card Fee after discount if any
		SET @CreditCardFee = [dbo].[Fn.CreditCardFee.Get] (@EventMetaId,@DiscountAmount);
			
		-- IF PAYMENT IS DONE BY CREDIT CARD
		IF @PaymentType = 'CreditCard'
		BEGIN
			-- Creditcard fees by Organization and Transaction fee by Organization
			IF ISNULL(@CreditCardFeesByInvitee,0) = 0 AND ISNULL(@TransactionFeesByInvitee,0) = 0
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  @EventFee
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee - @DiscountAmount;
					SET @NetPay = @EventFee - @DiscountAmount - @TransactionFee - @CreditCardFee;
				END;
			END;
			-- Creditcard fees by User and Transaction fee by Organization
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 1 AND ISNULL(@TransactionFeesByInvitee,0) = 0
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  @EventFee
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee - @DiscountAmount + @CreditCardFee ;
					SET @NetPay = @EventFee - @DiscountAmount - @TransactionFee;
				END;
			END;
			-- Creditcard fees by Organization and Transaction fee by User
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 0 AND ISNULL(@TransactionFeesByInvitee,0) = 1
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  (@EventFee + @TransactionFee)
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee - @DiscountAmount + @TransactionFee;
					SET @NetPay = @EventFee - @DiscountAmount  - @CreditCardFee;
				END;
			END;
			-- Creditcard fees by User	and Transaction fee by User
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 1 AND ISNULL(@TransactionFeesByInvitee,0) = 1
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  (@EventFee + @TransactionFee)
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee - @DiscountAmount + @TransactionFee + @CreditCardFee;
					SET @NetPay = @EventFee - @DiscountAmount ;
				END;
			END;
		END;
		-- IF PAYMENT IS DONE BY CASH OR CHEQUE
		ELSE
		BEGIN
			IF @DiscountAmount >=  (@EventFee)
			BEGIN
				SET @CheckOutPrice = 0
				SET @NetPay = -@TransactionFee;
			END;
			ELSE
			BEGIN
				SET @CheckOutPrice = @EventFee - @DiscountAmount 
				SET @NetPay = -@TransactionFee;
			END;
		END;
	END;
	
	IF @PriceType = 'CP'
		SET @ReturnAmt = (@CheckOutPrice);
	ELSE 
		SET @ReturnAmt = (@NetPay);
		
	RETURN (@ReturnAmt);

END;