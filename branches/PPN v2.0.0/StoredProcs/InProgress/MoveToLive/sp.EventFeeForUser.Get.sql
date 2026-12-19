

/* To get the Event Fee for the User
Created by:      Manoj Shrestha
Created Date:    18-Nov-2016
Desc:            To Get Data From [dbo].[EventMeta] 
Test:
	
DECLARE @MsgType VARCHAR(20), @MsgText VARCHAR(100)
	EXEC [dbo].[sp.EventFeeForUser.Get]
	@EventMetaId = 4193
	,@EventGuid = ''
	,@UserID = 3
	,@CouponCode = 'dghdfgdfg'
	,@MsgType	= @MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT

SELECT @MsgType MsgType, @MsgText MsgText

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.EventFeeForUser.Get]
(
	@EventMetaId BIGINT = NULL
	,@EventGuid VARCHAR(60) = NULL
	,@UserID INT
	,@CouponCode 	VARCHAR(50) = ''
	,@MsgType		VARCHAR(20) = NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @DiscountAmount NUMERIC(14,4)
	
	IF (ISNULL(@EventMetaId, 0) = 0)
	BEGIN
		SELECT @EventMetaId= EventMetaId FROM EventMeta WHERE EventMetaGuid = @EventGuid AND DeletedDate IS NULL
	END;
	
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
		RETURN;
	END;
	
	--getting discount Amount
	SET  @DiscountAmount =  [dbo].[Fn.EventDiscountAmt.Get] (@EventMetaId,@CouponCode);
	
	SELECT
		E.EventMetaId AS EventMetaId
		,ISNULL(E.DisableCashCheck,0) AS DisableCashCheck
		,  [dbo].[fn.EventfeeForPPN.Get] (E.FeeAmount ) AS TransactionFee
		,[dbo].[Fn.CreditCardFee.Get] (E.EventMetaId, @DiscountAmount) AS CreditCardFee
		,[dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,@CouponCode) AS CheckOutPrice
		,[dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'CP', DEFAULT,DEFAULT) AS CheckOutPriceWithoutDiscount
		,[dbo].[Fn.EventPayPrice.Get](E.EventMetaId, 'NP', DEFAULT,@CouponCode) AS NetPay
		,@DiscountAmount AS DiscountAmount
	FROM
		[dbo].[EventMeta] E WITH (NOLOCK)
	WHERE 
		E.EventMetaId = @EventMetaId
		
		SET @MsgType = 'OK'
		SET @MsgText = 'OK'
		
	
END;