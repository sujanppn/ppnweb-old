

/*THIS FUNCTION IS USED GET DISCOUNT AMOUNT ( WHEN USER DOES PAYMENT OF MULTIPLE INDIVIDUAL EVENT IN ONE TRANSACTION)
@Created By: Manoj Kumar Shrestha
Created Date: 13-Jan-2017
Test:

	
	SELECT [dbo].[Fn.GroupPaymentDiscountAmt.Get] 
	(
		2
		, 200
		,'21313'
	) EventDiscountAmt;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.GroupPaymentDiscountAmt.Get]
(
	@ParentEventId BIGINT = 0
	,@TotalAmount NUMERIC(15,2) = 0
	,@CouponCode 	VARCHAR(50) = ''
)
RETURNS NUMERIC(15,2) 
AS
BEGIN
	DECLARE @UsePercentage BIT, @DiscountPercentage NUMERIC(7,4), @DiscountAmount NUMERIC(15,2) , @EventFee NUMERIC(15,2) 
		,@CurDate DATETIME = GETUTCDATE();
	DECLARE @TransactionFeesByInvitee BIT, @CreditCardFeesByInvitee BIT,@TransactionFee NUMERIC(15,2);
	
	-- Checking for coupon code
	IF ISNULL(@CouponCode,'') <> ''
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM [dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK) 
					INNER JOIN [dbo].[Discount] D WITH (NOLOCK)
						ON D.DiscountId = DAE.DiscountId
					WHERE DAE.EventMetaId = @ParentEventId
					AND D.CouponCode = @CouponCode
					AND @CurDate BETWEEN ISNULL(D.EffectiveDate, @Curdate) AND ISNULL(D.EffectiveToDate, @CurDate))
		BEGIN
			SET @DiscountAmount = 0
		END;
		
		-- GET THE DISCOUNT PERCENTAGE OR AMOUNT
		SELECT @UsePercentage = D.UsePercentage, @DiscountPercentage = D.DiscountPercentage, @DiscountAmount = D.DiscountAmount 
			,@EventFee = EM.FeeAmount, @TransactionFeesByInvitee = ISNULL(EM.TransactionFeesByInvitee,1)
			,@CreditCardFeesByInvitee = ISNULL(EM.CreditCardFeesByInvitee,1)
		FROM 
			[dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK) 
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON DAE.EventMetaId = EM.EventMetaId
		INNER JOIN 
			[dbo].[Discount] D WITH (NOLOCK)
			ON D.DiscountId = DAE.DiscountId
		WHERE 
			DAE.EventMetaId = @ParentEventId
			AND D.CouponCode = @CouponCode
		
		-- Discount is in flat amount
		IF ISNULL(@UsePercentage,0) = 0
			SET @DiscountAmount =  ISNULL(@DiscountAmount,0);
		ELSE -- discount is in percent
		BEGIN
			-- if transaction fee paid by invitees
			IF @TransactionFeesByInvitee = 1
			BEGIN
				IF @DiscountPercentage = 100
				BEGIN
					SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get](@TotalAmount);
					SET @DiscountAmount = (ISNULL(@TotalAmount,0) + @TransactionFee) * ISNULL(@DiscountPercentage,0) /100;	
				END;
				ELSE
					SET @DiscountAmount = ISNULL(@TotalAmount,0) * ISNULL(@DiscountPercentage,0) /100;	
			END;
			ELSE 
				SET @DiscountAmount = ISNULL(@TotalAmount,0) * ISNULL(@DiscountPercentage,0) /100;		
			
		END;
		
	END;
	ELSE
		SET @DiscountAmount = 0
		
	RETURN(@DiscountAmount);
	
END;