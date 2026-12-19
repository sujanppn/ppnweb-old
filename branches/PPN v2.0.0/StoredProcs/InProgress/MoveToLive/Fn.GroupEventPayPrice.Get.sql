
/*THIS FUNCTION IS USED GET Event pay by Player if @PriceType = 'CP' other wise Organization Net receivable amoount (if @PriceType = 'NP')
(while paying multiple individual event in one transaction)
@Created By: Manoj Kumar Shrestha
Created Date: 13-Jan-2017
Test:

	
	SELECT [dbo].[Fn.GroupEventPayPrice.Get] 
	(
		300
		,1
		,0
		,'CP'
		,'creditcard'
		,100
	) EventPayPrice;
	
*/

/*
Updated By:  Manoj Kumar Shrestha
Change Log Date: 30-Dec-2016	
Desc: Parameter @EventCnt is added. In case of creating Individual Events if user pays multiple Events from one transaction then Transaction fee and Credit  card fees are calculated in grand amount.
*/

ALTER FUNCTION [dbo].[Fn.GroupEventPayPrice.Get]
(
	@TotalAmount NUMERIC(15,2) = 0
	,@TransactionFeesByInvitee BIT = 0
	,@CreditCardFeesByInvitee BIT = 0
	,@PriceType VARCHAR(4) = 'CP'  -- 'CP' CHECKOUT PRICE, 'NP' NET PAY
	,@PaymentType VARCHAR(20) = 'CreditCard' 	-- 'CreditCard', 'Cash', 'Cheque'
	,@DiscountAmount NUMERIC(15,2) = 0
)
RETURNS NUMERIC(15,2) 
AS
BEGIN
	
	DECLARE  @CheckOutPrice NUMERIC(15,2), @NetPay NUMERIC(15,2), @ReturnAmt NUMERIC(15,2)
		,@TransactionFee NUMERIC(15,2), @CreditCardFee NUMERIC(15,2)
		
	IF ISNULL(@PriceType,'') = ''
		SET @PriceType = 'CP'
	
		
	-- Check if event fee is -ve
	IF SIGN(@TotalAmount) = -1
		SET @TotalAmount = 0
		
	IF ISNULL(@TotalAmount,0) = 0
	BEGIN
		SET @CheckOutPrice = 0;
		SET @NetPay = 0;
	END;
	ELSE
	BEGIN	
		-- for transaction fee discount will not deduct	
		SET @TransactionFee = [dbo].[Fn.EventfeeForPPN.Get] (@TotalAmount);
		
		-- Credit Card Fee after discount if any
		SET @CreditCardFee = [dbo].[Fn.CreditCardFeeForGroup.Get] (@TotalAmount,@TransactionFeesByInvitee,@DiscountAmount);
			
		-- IF PAYMENT IS DONE BY CREDIT CARD
		IF @PaymentType = 'CreditCard'
		BEGIN
			-- Creditcard fees by Organization and Transaction fee by Organization
			IF ISNULL(@CreditCardFeesByInvitee,0) = 0 AND ISNULL(@TransactionFeesByInvitee,0) = 0
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  @TotalAmount
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @TotalAmount - @DiscountAmount;
					SET @NetPay = @TotalAmount - @DiscountAmount - @TransactionFee - @CreditCardFee;
				END;
			END;
			-- Creditcard fees by User and Transaction fee by Organization
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 1 AND ISNULL(@TransactionFeesByInvitee,0) = 0
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  @TotalAmount
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @TotalAmount - @DiscountAmount + @CreditCardFee ;
					SET @NetPay = @TotalAmount - @DiscountAmount - @TransactionFee;
				END;
			END;
			-- Creditcard fees by Organization and Transaction fee by User
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 0 AND ISNULL(@TransactionFeesByInvitee,0) = 1
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  (@TotalAmount + @TransactionFee)
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @TotalAmount - @DiscountAmount + @TransactionFee;
					SET @NetPay = @TotalAmount - @DiscountAmount  - @CreditCardFee;
				END;
			END;
			-- Creditcard fees by User	and Transaction fee by User
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 1 AND ISNULL(@TransactionFeesByInvitee,0) = 1
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  (@TotalAmount + @TransactionFee)
				BEGIN
					SET @CheckOutPrice = 0;
					SET @NetPay =  - @TransactionFee ;
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @TotalAmount - @DiscountAmount + @TransactionFee + @CreditCardFee;
					SET @NetPay = @TotalAmount - @DiscountAmount ;
				END;
			END;
		END;
		-- IF PAYMENT IS DONE BY CASH OR CHEQUE
		ELSE
		BEGIN
			IF @DiscountAmount >=  (@TotalAmount)
			BEGIN
				SET @CheckOutPrice = 0
				SET @NetPay = -@TransactionFee;
			END;
			ELSE
			BEGIN
				SET @CheckOutPrice = @TotalAmount - @DiscountAmount 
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