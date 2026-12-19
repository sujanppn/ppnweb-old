

/*THIS FUNCTION IS USED TO GET CREDIT CARD FEE WHILE PAYING MULTIPLE EVENTS IN GROUP
@Created By: Manoj Kumar Shrestha
Created Date: 13-Jan-2017
Test:

	
	SELECT [dbo].[Fn.CreditCardFeeForGroup.Get] 
	(
		7113
		,0
		,0
	) CreditCardFee;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.CreditCardFeeForGroup.Get]
(
	@TotalAmount NUMERIC(15,2) = 0
	,@TransactionFeesByInvitee BIT = 0
	,@DiscountAmount NUMERIC(15,2)  = 0
)
RETURNS NUMERIC(15,2)  
AS
BEGIN

	DECLARE @TransactionFee NUMERIC(15,2) , @CreditCardPercent NUMERIC (5,2) = 3.5, @CreditCardFee NUMERIC(15,2) ;
			
	SET @DiscountAmount = ISNULL(@DiscountAmount,0);		
			
	-- TRANSACTION FEE PAYS BY PLAYER
	IF @TransactionFeesByInvitee  = 1
	BEGIN
		-- get the transaction fee
		SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@TotalAmount);
	
		-- FULL DISCOUNT IS GIVEN, NO CREDIT CARD FEE APPLIED
		IF @DiscountAmount >= (@TotalAmount + @TransactionFee)
			SET @CreditCardFee = 0;
		ELSE
		BEGIN
			SET @CreditCardFee = (@TotalAmount + @TransactionFee - @DiscountAmount ) * @CreditCardPercent/100 + 0.30;
		END;	
	END;
	ELSE -- TRANSACTION FEE PAYS BY ORGANIZATION
	BEGIN
		-- FULL DISCOUNT IS GIVEN, NO CREDIT CARD FEE APPLIED
		IF @DiscountAmount >= (@TotalAmount)
			SET @CreditCardFee = 0;
		ELSE
		BEGIN
			SET @CreditCardFee = (@TotalAmount - @DiscountAmount ) * @CreditCardPercent/100 + 0.30;
		END;	
	END;
		
	RETURN (@CreditCardFee);

END;