
/*THIS PROCEDURE IS USED CHECK Discount coupon validity
@Created By: Manoj Kumar Shrestha
Created Date: 16-Nov-2016
Test:
	
DECLARE @MsgType VARCHAR(20), @MsgText VARCHAR(100)	
	EXEC [dbo].[Sp.CheckDiscountCoupon.Validity] 
	@EventMetaId  = 0
	,@CouponCode 	 = ''
	,@MsgType = @MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
SELECT @MsgType MsgType, @MsgText MsgText
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

-- DROP FUNCTION [dbo].[Fn.CheckDiscountCoupon.Validity]

ALTER PROCEDURE [dbo].[SP.CheckDiscountCoupon.Validity]
(
	@EventMetaId BIGINT = 0
	,@CouponCode 	VARCHAR(50) = ''
	,@MsgType		VARCHAR(20) = NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @DiscountId INT, @LimitationTimes INT;
	
	-- CHECKING FOR EventMeta
	IF ISNULL(@EventMetaId,0) = 0 
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'EventMetaId not found';
		RETURN;
	END;
	
	-- IF COUPONCODE NOT GIGNE
	IF ISNULL(@CouponCode,'') = ''
	BEGIN
		SET @MsgType = 'OK';
		SET @MsgText = 'OK';
		RETURN;
	END;
	ELSE
	BEGIN
		IF EXISTS (SELECT 1 FROM [dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK) 
					INNER JOIN [dbo].[Discount] D WITH (NOLOCK)
						ON D.DiscountId = DAE.DiscountId
					WHERE DAE.EventMetaId = @EventMetaId
					AND D.CouponCode = @CouponCode
					AND @CurDate BETWEEN ISNULL(D.EffectiveDate, @Curdate) AND ISNULL(D.EffectiveToDate, @CurDate))
		BEGIN
			SELECT @DiscountId = D.DiscountId, @LimitationTimes = D.LimitationTimes
			FROM 
				[dbo].[DiscountAppliedToEvents] DAE WITH (NOLOCK) 
			INNER JOIN [dbo].[Discount] D WITH (NOLOCK)
				ON D.DiscountId = DAE.DiscountId
			WHERE DAE.EventMetaId = @EventMetaId
			AND D.CouponCode = @CouponCode
			AND @CurDate BETWEEN ISNULL(D.EffectiveDate, @Curdate) AND ISNULL(D.EffectiveToDate, @CurDate)
			
			IF (SELECT COUNT(*) FROM [dbo].[DiscountHistory] WITH (NOLOCK)
					WHERE DiscountId = @DiscountId) >= (CASE WHEN ISNULL(@LimitationTimes,0) = 0 
					THEN (SELECT COUNT(*) + 1 FROM [dbo].[DiscountHistory] WITH (NOLOCK)
						WHERE DiscountId = @DiscountId)
					ELSE @LimitationTimes END)
			BEGIN
				SET @MsgType = 'ERROR';
				SET @MsgText = 'Coupon limitation exeeds';
				RETURN;
			END
			ELSE
			BEGIN
				SET @MsgType = 'OK';
				SET @MsgText = 'OK';
				RETURN;
			END;
			
		END;
		ELSE
		BEGIN
			SET @MsgType = 'ERROR';
			SET @MsgText = 'Invalid coupon code';
			RETURN;
		END;
	
	END;
		
END;