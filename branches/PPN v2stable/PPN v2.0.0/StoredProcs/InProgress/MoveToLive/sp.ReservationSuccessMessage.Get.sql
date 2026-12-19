/****** Object:  StoredProcedure [dbo].[sp.ReservationSuccessMessage.Get]    Script Date: 6/22/2017 5:00:33 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationSuccessMessage.Get] (
  @ParamId           VARCHAR(50) = NULL
  ,@RequestingUserId INT = NULL)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @GroupId                      VARCHAR(50),
              @ReservationFee               DECIMAL(17, 2),
              @ReservationFeeBeforeDiscount DECIMAL(17, 2),
              @ChargedOn                    DATETIME,
              @ChargingAmount               DECIMAL(17, 2),
              @ChargingAmountBeforeDiscount DECIMAL(17, 2),
              @TransactionFee               DECIMAL(10, 2),
              @CreditCardFee                DECIMAL(10, 2),
              @TransactionFeeBeforeDiscount DECIMAL(10, 2),
              @CreditCardFeeBeforeDiscount  DECIMAL(10, 2),
              @DiscountAmount               DECIMAL(10, 2),
              @IsEntireLocation             BIT,
              @IsBulkPayment                BIT,
              @StationId                    BIGINT,
              @IsPaid                       BIT,
              @IsWholeDay                   BIT,
              @LocationId                   BIGINT,
              @Interval                     INT,
              @PaidDate                     DATETIME,
              @TotalAmount                  DECIMAL(17, 2),
              @ReservationId                BIGINT = cast(@ParamId AS BIGINT),
              @TotalAmountBeforeDiscount    DECIMAL(17, 2),
              @LocationFeePer30Minutes      DECIMAL(10, 2),
              @LocationFeePerDay            DECIMAL(10, 2),
              @NoOfDistinctStations         INT,
              @NoOfRepeatations             INT

      SELECT @IsPaid = IsPaid,
             @GroupId = GroupId,
             @IsEntireLocation = IsEntireLocation,
             @IsBulkPayment = IsBulkPayment,
             @IsWholeDay = IsWholeDay,
             @StationId = StationId,
             @Interval = DateDiff(MINUTE, StartDate, EndDate) / 30
      FROM   Reservation
      WHERE  ReservationId = @ReservationId
             AND DeletedDate IS NULL

      IF ( @IsPaid = 1 )
        BEGIN
            SELECT @ReservationFee = rp.ReservationFee,
                   @TransactionFee = rp.TransactionFee,
                   @CreditCardFee = rp.CreditCardFee,
                   @DiscountAmount = rp.DiscountAmount,
                   @TotalAmount = rp.NetPayAmt,
                   @PaidDate = rp.PaidDate
            FROM   Reservation AS r
                   LEFT JOIN ReservationPaymentDetail AS rpd
                          ON r.ReservationId = rpd.ReservationId
                   LEFT JOIN ReservationPayment AS rp
                          ON r.ReservationId = rp.ReservationId
                              OR rp.ReservationPaymentId = rpd.ReservationPaymentId
            WHERE  r.ReservationId = @ReservationId

            SET @TransactionFeeBeforeDiscount = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
            SET @CreditCardFeeBeforeDiscount = ( ( @ReservationFee
                                                   + @TransactionFeeBeforeDiscount ) * 0.035 ) + 0.3
            SET @TotalAmountBeforeDiscount = @ReservationFee
                                             + @TransactionFeeBeforeDiscount
                                             + @CreditCardFeeBeforeDiscount
        END
      ELSE
        BEGIN
            IF( ISNULL(@GroupId, '') <> '' )
              BEGIN
                  SELECT @DiscountAmount = DiscountAmount
                  FROM   ReservationDiscountHistory
                  WHERE  GroupId = @GroupId

                  SELECT @NoOfDistinctStations = count(DISTINCT StationId),
                         @NoOfRepeatations = count(GroupId)
                  FROM   Reservation
                  WHERE  GroupId = @GroupId

                  --print @NoOfDistinctStations
                  --print @NoOfRepeatations
                  SET @DiscountAmount = ISNULL(@DiscountAmount, 0)

                  IF @IsBulkPayment = 1
                    BEGIN
                        IF @IsEntireLocation = 1
                          BEGIN
                              SELECT @LocationId = s.LocationId,
                                     @LocationFeePer30Minutes = ( l.FeePerThirtyMinutes * @Interval ) * ( @NoOfRepeatations / @NoOfDistinctStations ),
                                     @LocationFeePerDay = l.FeePerDay * ( @NoOfRepeatations / @NoOfDistinctStations )
                              FROM   Station AS s
                                     LEFT JOIN Location AS l
                                            ON s.LocationId = l.LocationId
                                               AND l.DeletedDate IS NULL
                              WHERE  s.StationId = @StationId
                                     AND s.DeletedDate IS NULL

                              IF ISNULL(@LocationFeePer30Minutes, 0) = 0
                                  OR IsNULL(@LocationFeePerDay, 0) = 0
                                BEGIN
                                    SELECT @LocationFeePer30Minutes = Sum(s.FeePerThirtyMinutes) * @Interval * ( @NoOfRepeatations / @NoOfDistinctStations ),
                                           @LocationFeePerDay = Sum(s.FeePerThirtyMinutes) * @Interval * ( @NoOfRepeatations / @NoOfDistinctStations ) -- Actually this must be FeePerDay instead on FeePer30Minutes
                                    FROM   Station s
                                    WHERE  LocationId = @LocationId
                                           AND DeletedDate IS NULL
                                END

                              IF @IsWholeDay = 1
                                BEGIN
                                    SET @ReservationFee = @LocationFeePerDay
                                END
                              ELSE
                                BEGIN
                                    SET @ReservationFee = @LocationFeePer30Minutes
                                END

                              SET @TransactionFee = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                              SET @CreditCardFee = CASE
                                                     WHEN @ReservationFee - @DiscountAmount = 0 THEN 0
                                                     ELSE ( ( ( @ReservationFee + @TransactionFee ) - @DiscountAmount ) * 0.035 ) + 0.3
                                                   END
                              SET @TotalAmount = ( @ReservationFee - @DiscountAmount ) + @CreditCardFee + @TransactionFee
                              SET @TransactionFeeBeforeDiscount = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                              SET @CreditCardFeeBeforeDiscount = ( ( @ReservationFee + @TransactionFee ) * 0.035 ) + 0.3
                              SET @TotalAmountBeforeDiscount = @ReservationFee
                                                               + @TransactionFeeBeforeDiscount
                                                               + @CreditCardFeeBeforeDiscount
                          END
                        ELSE
                          BEGIN
                              SELECT @ReservationFee = SUM(r.Amount)
                              FROM   Reservation AS r
                              WHERE  r.GroupId = @GroupId
                                     AND r.DeletedDate IS NULL
                              GROUP  BY r.GroupId

                              SET @TransactionFee = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                              SET @CreditCardFee = CASE
                                                     WHEN @ReservationFee - @DiscountAmount = 0 THEN 0
                                                     ELSE ( ( ( @ReservationFee + @TransactionFee ) - @DiscountAmount ) * 0.035 ) + 0.3
                                                   END
                              SET @TotalAmount = ( @ReservationFee - @DiscountAmount ) + @CreditCardFee + @TransactionFee
                              SET @TransactionFeeBeforeDiscount = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                              SET @CreditCardFeeBeforeDiscount = ( ( @ReservationFee + @TransactionFee ) * 0.035 ) + 0.3
                              SET @TotalAmountBeforeDiscount = @ReservationFee
                                                               + @TransactionFeeBeforeDiscount
                                                               + @CreditCardFeeBeforeDiscount
                          END
                    END
                  ELSE
                    BEGIN
                        SELECT @ReservationFee = SUM(Amount)
                        FROM   Reservation
                        WHERE  GroupId = @GroupId
                               AND DeletedDate IS NULL

                        SET @TransactionFee = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                        SET @CreditCardFee = CASE
                                               WHEN @ReservationFee - @DiscountAmount = 0 THEN 0
                                               ELSE ( ( ( @ReservationFee + @TransactionFee ) - @DiscountAmount ) * 0.035 ) + 0.3
                                             END
                        SET @TotalAmount = ( @ReservationFee - @DiscountAmount ) + @CreditCardFee + @TransactionFee
                        SET @TransactionFeeBeforeDiscount = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                        SET @CreditCardFeeBeforeDiscount = ( ( @ReservationFee + @TransactionFee ) * 0.035 ) + 0.3
                        SET @TotalAmountBeforeDiscount = @ReservationFee
                                                         + @TransactionFeeBeforeDiscount
                                                         + @CreditCardFeeBeforeDiscount
                    END
              END
            ELSE
              BEGIN
                  SELECT @ReservationFee = r.Amount,
                         @DiscountAmount = rdh.DiscountAmount
                  FROM   Reservation AS r
                         LEFT JOIN ReservationDiscountHistory AS rdh
                                ON ( r.ReservationId = rdh.ReservationId
                                      OR r.GroupId = rdh.GroupId )
                  WHERE  r.ReservationId = @ReservationId
                         AND r.DeletedDate IS NULL

                  -- If Discount Amount is null set to zero.
                  SET @DiscountAmount = IsNUll(@DiscountAmount, 0)
                  SET @TransactionFee = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                  SET @CreditCardFee = CASE
                                         WHEN @ReservationFee - @DiscountAmount = 0 THEN 0
                                         ELSE ( ( ( @ReservationFee + @TransactionFee ) - @DiscountAmount ) * 0.035 ) + 0.3
                                       END
                  SET @TotalAmount = ( @ReservationFee - @DiscountAmount ) + @CreditCardFee + @TransactionFee
                  SET @TransactionFeeBeforeDiscount = dbo.[fn.EventfeeForPPN.Get](@ReservationFee)
                  SET @CreditCardFeeBeforeDiscount = ( ( @ReservationFee
                                                         + @TransactionFeeBeforeDiscount ) * 0.035 ) + 0.3
                  SET @TotalAmountBeforeDiscount = @ReservationFee
                                                   + @TransactionFeeBeforeDiscount
                                                   + @CreditCardFeeBeforeDiscount
              END
        END

      SELECT r.Title,
             s.StationName,
             s.StationTimeZone                                                         AS TimeZone,
             StartDate = TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.StartDate),
             EndDate = TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.EndDate),
             s.FeePerThirtyMinutes * ( DateDiff(MINUTE, r.StartDate, r.EndDate) / 30 ) AS ReservationCharge,
             DateAdd(Hour, -24, r.StartDate)                                           AS ChargedOn
      FROM   Reservation r
             INNER JOIN Station s
                     ON s.StationId = r.StationId
                        AND s.DeletedDate IS NULL
      WHERE  ( CONVERT(VARCHAR(50), r.GroupId) = @GroupId
                OR cast(r.ReservationId AS VARCHAR) = @ParamId )
             AND r.DeletedDate IS NULL

      SELECT CASE
               WHEN @ReservationFee = @DiscountAmount THEN 0
               ELSE @TransactionFee
             END                           AS TransactionFee,
             @CreditCardFee                AS CreditCardFee,
             ISNULL(@DiscountAmount, 0.00) AS Discount,
             CASE
               WHEN @ReservationFee = @DiscountAmount THEN 0
               ELSE @TotalAmount
             END                           AS TotalAmount,
             @TotalAmountBeforeDiscount    AS TotalAmountBeforeDiscount,
             NULL                          AS ConfirmationCode,
             cn.MaskedCreditCardNumber,
             @PaidDate                     AS PaidDate,
             cn.CardType
      FROM   CardNumber AS cn
      WHERE  UserId = @RequestingUserId
  END 