


/*THIS FUNCTION IS USED GET Credit card fee of Event
@Created By: Manoj Kumar Shrestha
Created Date: 04-Jan-2016
Test:

	
	SELECT [dbo].[Fn.CreditCardFee.Get] 
	(
		7113
		,0
	) CreditCardFee;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.CreditCardFee.Get]
(
	@EventMetaId 	BIGINT = 0
	,@DiscountAmount NUMERIC(15,2)  = 0
)
RETURNS NUMERIC(15,2)  
AS
BEGIN

	DECLARE @TransactionFee NUMERIC(15,2) , @CreditCardPercent NUMERIC (5,2) = 3.5, @CreditCardFee NUMERIC(15,2) ;
	DECLARE @EventFee NUMERIC(15,2),@TransactionFeesByInvitee BIT
	
	-- GET THE EventFee and who pays the transaction fee
	SELECT @EventFee = EM.FeeAmount, @TransactionFeesByInvitee = ISNULL(EM.TransactionFeesByInvitee,1)
	FROM 
		[dbo].[EventMeta] EM WITH (NOLOCK)
	WHERE 
		EM.EventMetaId = @EventMetaId;
		
	SET @DiscountAmount = ISNULL(@DiscountAmount,0);
		
			
	-- TRANSACTION FEE PAYS BY PLAYER
	IF @TransactionFeesByInvitee  = 1
	BEGIN
		-- get the transaction fee
		SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get] (@EventFee);
	
		-- FULL DISCOUNT IS GIVEN, NO CREDIT CARD FEE APPLIED
		IF @DiscountAmount >= (@EventFee + @TransactionFee)
			SET @CreditCardFee = 0;
		ELSE
		BEGIN
			SET @CreditCardFee = (@EventFee + @TransactionFee - @DiscountAmount ) * @CreditCardPercent/100 + 0.30;
		END;	
	END;
	ELSE -- TRANSACTION FEE PAYS BY ORGANIZATION
	BEGIN
		-- FULL DISCOUNT IS GIVEN, NO CREDIT CARD FEE APPLIED
		IF @DiscountAmount >= (@EventFee)
			SET @CreditCardFee = 0;
		ELSE
		BEGIN
			SET @CreditCardFee = (@EventFee - @DiscountAmount ) * @CreditCardPercent/100 + 0.30;
		END;	
	END;
		
	RETURN (@CreditCardFee);

END;