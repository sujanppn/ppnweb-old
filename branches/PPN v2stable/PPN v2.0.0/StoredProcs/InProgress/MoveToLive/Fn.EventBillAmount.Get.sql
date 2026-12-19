
/*THIS FUNCTION IS USED GET Event Bill Amount
@Created By: Manoj Kumar Shrestha
Created Date: 13-Oct-2017
Test:

	
	SELECT [dbo].[Fn.EventPayPrice.Get] 
	(
		2
		,'creditcard'
		,'abc'
	) EventBillAmount;
	
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.EventBillAmount.Get]
(
	@EventMetaId BIGINT = 0
	,@PaymentType VARCHAR(20) = 'CreditCard' 	-- 'CreditCard', 'Cash', 'Cheque'
	--,@CouponCode 	VARCHAR(50) = ''
	,@DiscountAmount NUMERIC(15,2) = 0
	
)
RETURNS NUMERIC(15,2) 
AS
BEGIN
	
	DECLARE @EventFee NUMERIC(15,2), @CheckOutPrice NUMERIC(15,2), @NetPay NUMERIC(15,2), @ReturnAmt NUMERIC(15,2)
		,@CreditCardFeesByInvitee BIT, @TransactionFeesByInvitee BIT, @TransactionFee NUMERIC(15,2), @CreditCardFee NUMERIC(15,2)
		;
		
	
	SELECT  @EventFee = FeeAmount
		, @CreditCardFeesByInvitee = ISNULL(CreditCardFeesByInvitee,1), @TransactionFeesByInvitee = ISNULL(TransactionFeesByInvitee,1)
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @EventMetaId;
		
	
	
	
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
					
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee;
					
				END;
			END;
			-- Creditcard fees by User and Transaction fee by Organization
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 1 AND ISNULL(@TransactionFeesByInvitee,0) = 0
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  @EventFee
				BEGIN
					SET @CheckOutPrice = 0;
					
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee  + @CreditCardFee ;
					
				END;
			END;
			-- Creditcard fees by Organization and Transaction fee by User
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 0 AND ISNULL(@TransactionFeesByInvitee,0) = 1
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  (@EventFee + @TransactionFee)
				BEGIN
					SET @CheckOutPrice = 0;
					
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee  + @TransactionFee;
					
				END;
			END;
			-- Creditcard fees by User	and Transaction fee by User
			ELSE IF ISNULL(@CreditCardFeesByInvitee,0) = 1 AND ISNULL(@TransactionFeesByInvitee,0) = 1
			BEGIN
				-- FULL DISCOUNT IS GIVEN
				IF @DiscountAmount >=  (@EventFee + @TransactionFee)
				BEGIN
					SET @CheckOutPrice = 0;
					
				END;
				ELSE
				BEGIN
					SET @CheckOutPrice = @EventFee + @TransactionFee + @CreditCardFee;
					
				END;
			END;
		END;
		-- IF PAYMENT IS DONE BY CASH OR CHEQUE
		ELSE
		BEGIN
			IF @DiscountAmount >=  (@EventFee)
			BEGIN
				SET @CheckOutPrice = 0
				
			END;
			ELSE
			BEGIN
				SET @CheckOutPrice = @EventFee 
				
			END;
		END;
	END;
	
	
		SET @ReturnAmt = (@CheckOutPrice);
	
		
	RETURN (@ReturnAmt);

END;