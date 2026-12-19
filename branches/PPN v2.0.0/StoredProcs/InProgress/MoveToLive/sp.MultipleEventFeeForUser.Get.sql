
/* To get the Event Fee for the User
Created by:     Manoj Shrestha
Created Date:	2017-Jan-24
Desc:           To Get Data From [dbo].[EventMeta] 
Test:
	
DECLARE @MsgType VARCHAR(20), @MsgText VARCHAR(100)
	EXEC [dbo].[sp.MultipleEventFeeForUser.Get]
	@EventMetaIds = '97386' --,97387'
	--,@EventGuid = ''
	,@UserID = 3
	,@CouponCode = '10%Wilson'
	,@MsgType	= @MsgType OUTPUT
	,@MsgText	 =	@MsgText OUTPUT

SELECT @MsgType MsgType, @MsgText MsgText

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.MultipleEventFeeForUser.Get]
(
	@EventMetaIds VARCHAR(MAX) = NULL
	,@UserID INT
	,@CouponCode 	VARCHAR(50) = ''
	,@MsgType		VARCHAR(20) = NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TransactionFee MONEY,@CreditCardFee MONEY,@CheckOutPrice MONEY,@NetPayAmt MONEY,@OrganizationId INT
		,@OrgCommission MONEY, @CreditCardFeesByInvitee BIT,  @TransactionFeesByInvitee BIT, @DiscountAmount NUMERIC(14,4);
	DECLARE @ParentEventId BIGINT,@EventCnt INT, @TotalAmount NUMERIC(15,2),@CheckOutPriceWithoutDiscount NUMERIC(12,2);
	DECLARE @SingleFeeForGroupEvent BIT;
	
	-- Eventsids store in tabular form
	SELECT 
		CAST(items AS BIGINT) AS EventMetaId
	INTO #Tmp_Events
	FROM [dbo].[SplitBy](@EventMetaIds,',');
		
	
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
		RETURN;
	END;
	
	-- GETTING PARENT ID
	SELECT @ParentEventId = EM.ParentEventId
	FROM
		[dbo].[EventMeta] EM WITH(NOLOCK)
	INNER JOIN
		#Tmp_Events T
		ON EM.EventMetaId = T.EventMetaId
	WHERE
		EM.DeletedDate IS NULL
		AND EM.ParentEventId IS NOT NULL
	GROUP BY EM.ParentEventId
	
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
		RETURN;
	END;
	
	-- only parent event is passed
	IF @ParentEventId IS NULL
		SELECT	@ParentEventId = EM.EventMetaId
		FROM
			[dbo].[EventMeta] EM WITH(NOLOCK)
		INNER JOIN
			#Tmp_Events T
			ON EM.EventMetaId = T.EventMetaId
		WHERE
			EM.DeletedDate IS NULL
			AND EM.ParentEventId IS NULL;
	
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
		RETURN;	
	END;
	
	-- PARENT EVENT ID IS NULL THEN GIVEN EVENT IS INVALID ONE
	IF @ParentEventId IS NULL
	BEGIN
		SET @MsgType = 'ERROR';
		SET @MsgText = 'Invalid Event'
		RETURN;
	END;
	
	--==========================	
	SELECT @OrganizationId = OwnerOrganizationId, @CreditCardFeesByInvitee = ISNULL(CreditCardFeesByInvitee,1) 
		,@TransactionFeesByInvitee = ISNULL(TransactionFeesByInvitee,1), @SingleFeeForGroupEvent = SingleFeeForGroupEvent
	FROM
		[dbo].[EventMeta] WITH (NOLOCK)
	WHERE
		EventMetaId = @ParentEventId;
	
	
	-- DISCOUNT COUPON TO USED ONLY ONE TIME FOR ALL SERIES INDIVIDUAL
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
		RETURN;
	END;
	
	IF ISNULL(@SingleFeeForGroupEvent,0) = 0
	BEGIN
		-- selecting total fee amount of individual events
		SELECT @TotalAmount = SUM(EM.FeeAmount)
		FROM
			#Tmp_Events T
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON T.EventMetaId = EM.EventMetaId;
	END
	ELSE IF @SingleFeeForGroupEvent = 1
	BEGIN
		-- selecting total fee amount of individual events with single fee for group event
		SELECT @TotalAmount = EM.FeeAmount
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		WHERE
			EventMetaId = @ParentEventId;
	END
	
		
	--getting discount Amount
	SET  @DiscountAmount =  [dbo].[Fn.GroupPaymentDiscountAmt.Get] (@ParentEventId, @TotalAmount, @CouponCode); 
	
	SET @CreditCardFee = [dbo].[Fn.CreditCardFeeForGroup.Get] (@TotalAmount,@TransactionFeesByInvitee, @DiscountAmount);
		
	SET @CheckOutPrice = [dbo].[Fn.GroupEventPayPrice.Get] 
					(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'CP',DEFAULT, @DiscountAmount);
	SET @CheckOutPriceWithoutDiscount = [dbo].[Fn.GroupEventPayPrice.Get] 
					(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'CP',DEFAULT, DEFAULT)
	
	SET @NetPayAmt = [dbo].[Fn.GroupEventPayPrice.Get] 
					(@TotalAmount,@TransactionFeesByInvitee,@CreditCardFeesByInvitee,'NP',DEFAULT, @DiscountAmount);
	
	SET @OrgCommission = [dbo].[Fn.GroupEventOrgCommission.Get] (@OrganizationId, @TransactionFeesByInvitee, @TotalAmount);
	
	SELECT
		[dbo].[fn.EventfeeForPPN.Get] (@TotalAmount ) AS TransactionFee
		,@CreditCardFee AS CreditCardFee
		,@CheckOutPrice AS CheckOutPrice
		,@CheckOutPriceWithoutDiscount AS CheckOutPriceWithoutDiscount
		,@NetPayAmt AS NetPay
		,@DiscountAmount AS DiscountAmount
	
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK'
	
	/*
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
		SET @MsgText = 'OK'*/
		
	
END;