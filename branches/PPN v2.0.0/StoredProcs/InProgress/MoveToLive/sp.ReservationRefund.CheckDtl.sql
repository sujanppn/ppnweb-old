
/*
Created by:      Manoj Kumar Shrestha
Created Date:    17-Oct-2017
Desc:            To Get Data From [dbo].[EventMeta] 
Test:

DECLARE @MsgType VARCHAR(20),@MsgText VARCHAR(200)
EXEC [dbo].[sp.ReservationRefund.CheckDtl]
	@PaymentGUID      ='080971DD-4783-429C-A3B4-97A7E03DC8E3'
	,@ReservationId		 = 1773
	,@IsGroupRefund	 = 1
	,@RequestingUserId	= 3
	,@MsgType	 = @MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	
SELECT @MsgType, @MsgText


*/

/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.ReservationRefund.CheckDtl]
(
	@PaymentGUID       VARCHAR(50)=NULL
	,@ReservationId		BIGINT = 0
	,@IsGroupRefund		BIT = 0
	,@RequestingUserId	INT
	,@MsgType		VARCHAR(20) = NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*-- check Reservation is paid or not
	IF EXISTS (SELECT 1 FROM 
				ReservationPayment RP			
				INNER JOIN
					PaymentStatus PS
					ON PS.PaymentStatusId = RP.PaymentStatusId
				LEFT JOIN
					ReservationPaymentDetail RPD	
					ON RP.ReservationPaymentId = RPD.ReservationPaymentId
				WHERE
					PS.LookUPName <> 'paid'
					AND (RP.ReservationId = @ReservationId
						OR RPD.ReservationId = @ReservationId))
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='Reservation is not eligible to refund.'
		RETURN;
	END;*/
	
	DECLARE @ReservationPaymentId  INT, @CheckOutPrice NUMERIC(12,2), @PaymentCnt INT,@MaxRefundAmount NUMERIC(12,2)
		,@DiscountAmount NUMERIC(12,2), @ReservationAmount NUMERIC(12,2), @RefundAmount NUMERIC(12,2),@OrganizationId INT
		,@ReservationStartDate DATETIME, @CurDateTime DATETIME = GETUTCDATE();
	
	-- get the Organization 
	SELECT @OrganizationId = OrganizationId
	FROM
		Reservation 
	WHERE
		ReservationId = @ReservationId;
	
	-- CHECK REQUESTING USER IS PLAYER OR COACH
	IF EXISTS (SELECT 1 FROM UserInfo UI
				INNER JOIN EditionCategory EC 
					ON EC.EditionCategoryId = UI.EditionCategoryId
				WHERE
					UI.UserId = @RequestingUserId 
					AND EC.ShortName = 'PL')
	BEGIN
		SET @MsgType='ERROR'
		SET @MsgText='You are not a authorized person to refund.'
		RETURN;
	END;
	ELSE	-- REQUESTING USER IS COACH
	BEGIN
		--CASE OF Single Refund
		IF @IsGroupRefund = 0
		BEGIN
			SELECT @ReservationStartDate = StartDate
			FROM
				Reservation
			WHERE 
				ReservationId = @ReservationId;
				
		END;
		ELSE -- CASE OF Group Refund
		BEGIN
			
			SET @ReservationStartDate = (SELECT Min(StartDate)
										FROM
											ReservationPayment RP
										INNER JOIN
											ReservationPaymentDetail RPD
											ON RP.ReservationPaymentId = RPD.ReservationPaymentId
										INNER JOIN
											Reservation R
											ON R.ReservationId = RPD.ReservationId			
										WHERE 
											PaymentGUID = @PaymentGUID);
		END;
		
		-- Checked Organization admin in parent organization also
		IF ([dbo].[Fn.IsOrgExecutive] (@RequestingUserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@RequestingUserId,@OrganizationId,'NAME')) = 'Org_Admin' 
		BEGIN
			IF DATEADD(HOUR,-1,@CurDateTime)>= @ReservationStartDate
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Reservation cancel/refund not allowed'
				RETURN;
			END;
		END;
		ELSE -- Normal Coach
		BEGIN
			IF DATEADD(HOUR,-24,@CurDateTime)>= @ReservationStartDate
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Reservation cancel/refund not allowed'
				RETURN;
			END;
			--DATEDIFF(MINUTE, [R].[CreatedDate], @CurDateUtc) BETWEEN 0 AND(24 * 60)
		END;
	END;
	
	--======== CASE OF Single Refund ==================================
	IF @IsGroupRefund = 0
	BEGIN
		
		SELECT @ReservationPaymentId = ReservationPaymentId, @CheckOutPrice = CheckOutPrice
		FROM
			ReservationPayment RP
		WHERE
			PaymentGUID = @PaymentGUID;
			
		SELECT @PaymentCnt = COUNT(1)
		FROM
			ReservationPaymentDetail
		WHERE
			ReservationPaymentId = @ReservationPaymentId;
		
	--============== CASE SINGLE PAYMENT RESERVATION ====================		
		IF @PaymentCnt <= 1 
		BEGIN
			-- Refund Amount check
			SET @RefundAmount = ISNULL((SELECT MaxRepayment
								FROM
									ReservationPaymentRefund
								WHERE 
									ReservationPaymentId = @ReservationPaymentId
									AND DeletedDate IS NULL),0);
				
			SET @MaxRefundAmount = @CheckOutPrice - @RefundAmount;
			PRINT 'MAN1'
		END;
		--=========== SINGLE REFUND FROM BULK PAYMENT CASE ================
		ELSE
		BEGIN
			IF EXISTS (SELECT 1 FROM Reservation
						WHERE
							ReservationId = @ReservationId
							AND IsEntireLocation = 1)
			BEGIN
				SET @MsgType='ERROR'
				SET @MsgText='Single reservation refund is not allowed.'
				RETURN;
			END;
		
			-- CHECK IF ANY DISCOUNT GIVEN
			SET @DiscountAmount =  ISNULL((SELECT DiscountAmount
							FROM
								ReservationDiscountDetail
							WHERE
								ReservationId = @ReservationId),0);
			--PRINT 'RES ID ' + CAST (@ReservationId AS VARCHAR(10))
			-- ReservationAmount
			SELECT @ReservationAmount = Amount
			FROM
				Reservation 
			WHERE
				ReservationId = @ReservationId;
				
			--PRINT 'RES AMT ' + CAST (@ReservationAmount AS VARCHAR(10))
				
			-- Refund Amount check
			SET @RefundAmount = ISNULL((SELECT SUM(R.MaxRepayment)
								FROM
									ReservationPaymentRefund R
								WHERE 
									ReservationPaymentId = @ReservationPaymentId
									AND R.DeletedDate IS NULL),0);
			
			
			IF (@ReservationAmount - @DiscountAmount) > (@CheckOutPrice - @RefundAmount)
			BEGIN
				SET @MaxRefundAmount = ISNULL(@CheckOutPrice,0) - ISNULL(@RefundAmount,0);
				PRINT 'MAN2'
			END
			ELSE
			BEGIN
			--PRINT 'RESERV ' + CAST( @ReservationAmount AS VARCHAR(10))
			--PRINT 'DISC ' + CAST(@DiscountAmount AS VARCHAR(10))
				SET @MaxRefundAmount = ISNULL(@ReservationAmount,0) - ISNULL(@DiscountAmount,0)
				--PRINT 'MAN3'
			END;
								

		END;
		
	
	END;
	--====== CASE OF BULK RESERVATION REFUND ==============
	ELSE
	BEGIN
		-- Refund Amount check
		SET @RefundAmount = ISNULL((SELECT SUM(RR.MaxRepayment)
							FROM
								ReservationPaymentRefund RR
							INNER JOIN
								ReservationPayment RP
								ON RR.ReservationPaymentId = RP.ReservationPaymentId
							WHERE 
								RP.PaymentGUID = @PaymentGUID
								AND RR.DeletedDate IS NULL),0);
								
		SET @CheckOutPrice = (SELECT  CheckOutPrice
							FROM
								ReservationPayment RP
							WHERE
								PaymentGUID = @PaymentGUID);
								
		SET @MaxRefundAmount = @CheckOutPrice - @RefundAmount;
	
	END;
	
	IF @IsGroupRefund = 0
	BEGIN 
		SELECT 
			R.ReservationId AS ReservationId, 
			S.StationName AS StationName, 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (R.Timezone,R.StartDate )  AS StartDate , 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (R.Timezone,R.EndDate )  AS EndDate, 
			R.Amount AS ReservationFee
		FROM
			Reservation R
		INNER JOIN Station S
			ON S.StationId = R.StationId
		WHERE
			R.ReservationId = @ReservationId
			AND R.DeletedDate IS NULL;
	END;
	ELSE 
	BEGIN
		
		SELECT 
			R.ReservationId AS ReservationId, 
			S.StationName AS StationName, 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (R.Timezone,R.StartDate )  AS StartDate , 
			[TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (R.Timezone,R.EndDate )  AS EndDate, 
			R.Amount AS ReservationFee
		FROM
			ReservationPayment RP
		INNER JOIN
			ReservationPaymentDetail RPD
			ON RP.ReservationPaymentId = RPD.ReservationPaymentId
		INNER JOIN
			Reservation R
			ON R.ReservationId = RPD.ReservationId
		INNER JOIN Station S
			ON S.StationId = R.StationId
		WHERE
			RP.PaymentGUID = @PaymentGUID
			AND R.DeletedDate IS NULL;
	END;
		
	SELECT @MaxRefundAmount AS MaxRefundAmount
	
	SET @MsgType='OK'
	SET @MsgText='OK'
					
	
END;