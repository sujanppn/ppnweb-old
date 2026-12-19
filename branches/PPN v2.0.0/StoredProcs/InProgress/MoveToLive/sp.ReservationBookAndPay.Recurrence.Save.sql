/****** Object:  StoredProcedure [dbo].[sp.ReservationBookAndPay.Recurrence.Save]    Script Date: 6/22/2017 4:48:12 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
ALTER PROCEDURE [dbo].[sp.ReservationBookAndPay.Recurrence.Save](
  @ActionType                      VARCHAR(6) = NULL
  ,@ReservationId                  BIGINT = 0
  ,@OrganizationId                 INT = 0
  ,@ReservedBy                     INT = 0
  ,@ReservationTypeId              INT = 0
  ,@Title                          VARCHAR(60) = NULL
  ,@Description                    VARCHAR(2000) = NULL
  ,@StartDate                      DATETIME = NULL
  ,@EndDate                        DATETIME = NULL
  ,@TimeZone                       VARCHAR(60) = NULL
  ,@Amount                         DECIMAL(18, 2) = NULL -- need to calculate internally from start and end date
  ,@IsPaid                         BIT = NULL
  ,@RequestingUserId               INT = NULL
  ,@ReservationPaymentId           BIGINT = NULL
  ,@ReservationFee                 NUMERIC(17, 2) = NULL
  ,@PaidBy                         INT = NULL
  ,@Remarks                        VARCHAR(500) = NULL
  ,@PaymentStatusId                INT = NULL
  ,@PaymentMethodSystemName        VARCHAR(20) = NULL
  ,@BillingAddressId               INT = NULL
  ,@VatNumber                      VARCHAR(50) = NULL
  ,@VatBillNumber                  VARCHAR(50) = NULL
  ,@VatAmount                      MONEY = NULL
  ,@CardType                       VARCHAR(Max) = NULL
  ,@CardName                       VARCHAR(Max) = NULL
  ,@CardNumber                     VARCHAR(Max) = NULL
  ,@MaskedCreditCardNumber         VARCHAR(Max) = NULL
  ,@CardCvv2                       VARCHAR(max) = NULL
  ,@CardExpirationMonth            VARCHAR(Max) = NULL
  ,@CardExpirationYear             VARCHAR(max) = NULL
  ,@PaymentGuid                    VARCHAR(max) = NULL
  ,@GroupId                        VARCHAR(50) = NULL
  ,@AuthorizationTransactionId     VARCHAR(max) = NULL
  ,@AuthorizationTransactionCode   VARCHAR(Max) = NULL
  ,@AuthorizationTransactionResult VARCHAR(Max) = NULL
  ,@CaptureTransactionId           VARCHAR(max) = NULL
  ,@CaptureTransactionResult       VARCHAR(Max) = NULL
  ,@TransactionFee                 NUMERIC(12, 2) = NULL
  ,@CreditCardFee                  NUMERIC(12, 2) = NULL
  ,@CheckOutPrice                  NUMERIC(17, 2) = NULL
  ,@CouponCode                     VARCHAR(10) = NULL
  ,@NetPayAmt                      NUMERIC(17, 2) = NULL
  ,@OrgCommission                  NUMERIC(12, 2) = NULL
  ,@CreditCardFeesByInvitee        BIT = NULL
  ,@TransactionFeesByInvitee       BIT = NULL
  ,@RefundedAmount                 NUMERIC(17, 2) = NULL
  ,@ChequeNumber                   VARCHAR(50) = NULL
  ,@DiscountAmount                 NUMERIC(17, 2) = NULL
  ,@IsGroupPayment                 BIT = NULL
  ,@IsSettled                      BIT = NULL
  ,@ReservationDatesXml            XML = NULL
  ,@ReturnPrimaryID                VARCHAR(50) = NULL OUTPUT
  ,@MsgType                        VARCHAR(10) = NULL OUTPUT
  ,@MsgText                        VARCHAR(500) = NULL OUTPUT)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @tblOutput TABLE
        (
           ReservationId INT
        )
      -- To check if the record is inserted in ReservationPayment once
      -- If inserted once avoid the other records
      -- Or To insert only one record for groupPayment instead of all
      DECLARE @IsPaymentAdded BIT = 0
      DECLARE @DiscountValue DECIMAL(17, 2)

      SET @ReturnPrimaryID = ''
      SET @MsgType = ''
      SET @MsgText = ''

      BEGIN TRY
          DECLARE @v_StartDate            DATETIME,
                  @v_EndDate              DATETIME,
                  @_ReservationId         BIGINT,
                  @_ReservationPaymentId  BIGINT,
                  @CurrentUtcDate         DATETIME = GETUTCDATE(),
                  @v_StationId            INT,
                  @TotalReservationCharge DECIMAL(17, 2),
                  @v_reservationCharge    DECIMAL(17, 2),
                  @Lookupname             VARCHAR(25) = 'reservation'
          DECLARE @UsePercentage         BIT,
                  @DiscountPercentage    NUMERIC(18, 4),
                  @MaximumDiscountAmount NUMERIC(18, 4),
                  @LimitationTimes       INT,
                  @DiscountId            INT,
                  @HistoryCount          INT,
                  @NewAmount             NUMERIC (18, 4),
                  @EffectiveTill         DATETIME

          IF ( IsNULL(@CouponCode, '') <> '' )
            BEGIN
                IF( [dbo].[fn.CheckCouponIsValid](@CouponCode, @OrganizationId, @Lookupname) = 0 )
                  BEGIN
                      SET @ReturnPrimaryID = ''
                      SET @MsgType = 'ERROR'
                      SET @MsgText = 'Coupon code is not valid.'

                      RETURN
                  END

                SELECT @DiscountId = DiscountId,
                       @LimitationTimes = LimitationTimes,
                       @EffectiveTill = d.EffectiveToDate
                FROM   Discount AS d
                       INNER JOIN DiscountType AS dt
                               ON d.DiscountTypeId = dt.DiscountTypeId
                WHERE  dt.LookupName = @Lookupname
                       AND OrganizationId = @OrganizationId
                       AND CouponCode = @CouponCode
                       AND @CurrentUtcDate BETWEEN EffectiveDate AND EffectiveToDate

                -- Check if limitation exceeds
                SELECT @HistoryCount = count(DiscountId)
                FROM   ReservationDiscountHistory
                WHERE  DiscountId = @DiscountId

                IF ( @HistoryCount > @LimitationTimes
                     AND @LimitationTimes > 0 )
                    OR @CurrentUtcDate > @EffectiveTill
                  BEGIN
                      SET @ReturnPrimaryID = ''
                      SET @MsgType = 'ERROR'
                      SET @MsgText = 'Coupon code is not valid.'

                      RETURN
                  END

			   SET @DiscountValue = [dbo].[fn.GetDiscountByCouponCode](@CouponCode, @CheckOutPrice)
            END

          SELECT T.C.value('StationId[1]', 'INT')                   AS StationId,
                 T.C.value('StartDate[1]', 'DATETIME')              AS StartDate,
                 T.C.value('EndDate[1]', 'DATETIME')                AS EndDate,
                 T.C.value('ReservationCharge[1]', 'DECIMAL(17,2)') AS ReservationCharge
          INTO   #Tmp_EventDates
          FROM   @ReservationDatesXml.nodes('/ArrayOfReservationDateListViewModel/ReservationDateListViewModel') T(C);

          DECLARE @CurrentDate DATETIME = TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(@TimeZone, GETUTCDATE())

          -- Check if the provided date is past or not
          IF EXISTS(SELECT StationId
                    FROM   #Tmp_EventDates
                    WHERE  @CurrentDate > StartDate
                            OR @CurrentDate > EndDate)
            BEGIN
                SET @ReturnPrimaryId = '';
                SET @MsgType = 'ERROR';
                SET @MsgText = 'Reservation can not be done for past date.';

                RETURN
            END

          SELECT @TotalReservationCharge = sum(s.FeePerThirtyMinutes * ( DateDiff(minute, te.StartDate, te.EndDate) / 30 )) - ISNULL(@DiscountValue, 0)
          FROM   Station AS s
                 INNER JOIN #Tmp_EventDates AS te
                         ON s.StationId = te.StationId
          WHERE  s.DeletedDate IS NULL

          SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get](@TotalReservationCharge)
          SET @CreditCardFee = ( ( @TotalReservationCharge + @TransactionFee ) * 0.035 ) + 0.30

          IF EXISTS (SELECT 1
                     FROM   #Tmp_EventDates te
                            INNER JOIN Station s
                                    ON te.StationId = s.StationId
                     WHERE  ( cast(te.StartDate AS TIME) < cast(TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, s.OpeningHour) AS TIME)
                               OR cast(te.EndDate AS TIME) > cast(TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, s.ClosingHour) AS TIME) )
                            AND s.DeletedDate IS NULL)
            BEGIN
                SET @ReturnPrimaryId = '';
                SET @MsgType = 'ERROR';
                SET @MsgText = 'Reservation date is outside of business hours.';

                RETURN
            END

          BEGIN TRANSACTION Individual_Event

          IF ( @ReservationId <> 0 )
            BEGIN
                IF NOT EXISTS (SELECT r.StationId
                               FROM   Reservation AS r
                                      INNER JOIN #Tmp_EventDates AS te
                                              ON r.StationId = te.StationId
                               WHERE  (( [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (r.Timezone, r.StartDate) < te.EndDate
                                         AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier] (r.Timezone, r.EndDate) > te.StartDate ))
                                      AND r.DeletedDate IS NULL)
                  BEGIN
                      DECLARE @CurrerntDate DATETIME = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@TimeZone, @CurrentUTCDate)

                      IF EXISTS(SELECT StationId
                                FROM   #Tmp_EventDates AS te
                                WHERE  te.StartDate < @CurrerntDate
                                        OR te.EndDate < @CurrerntDate)
                        BEGIN
                            SET @ReturnPrimaryId = '';
                            SET @MsgType = 'ERROR';
                            SET @MsgText = 'Reservation can not be shifted for past date.';

                            RETURN
                        END

                      UPDATE R
                      SET    Title = @Title,
                             [Description] = @Description,
                             StartDate = TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, TE.StartDate),
                             EndDate = TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@TimeZone, TE.EndDate)
                      FROM   Reservation R
                             INNER JOIN #Tmp_EventDates TE
                                     ON R.StationId = TE.StationId
                      WHERE  ReservationId = @ReservationId
                             AND DeletedDate IS NULL

                      SET @ReturnPrimaryId = ''
                      SET @MsgType = 'OK'
                      SET @MsgText = 'Reservation updated successfully.'
                  END
                ELSE
                  BEGIN
                      SET @ReturnPrimaryId = ''
                      SET @MsgType = 'ERROR'
                      SET @MsgText = 'Reservation already occupied.'
                  END
            END
          ELSE
            BEGIN
                DECLARE DateCursor CURSOR FOR
                  SELECT StationId,
                         StartDate,
                         EndDate,
                         ReservationCharge
                  FROM   #Tmp_EventDates;

                OPEN DateCursor

                FETCH NEXT FROM DateCursor INTO @v_StationId, @v_StartDate, @v_EndDate, @v_reservationCharge

                WHILE @@FETCH_STATUS = 0
                  BEGIN
                      INSERT INTO Reservation
                                  (ReservedBy,
                                   StationId,
                                   ReservationTypeId,
                                   OrganizationId,
                                   Title,
                                   [Description],
                                   Amount,
                                   StartDate,
                                   EndDate,
                                   TimeZone,
                                   IsPaid,
                                   GroupId,
                                   CreatedBy,
                                   CreatedDate)
                      output      inserted.ReservationId
                      INTO @tblOutput(ReservationId)
                      VALUES      (@ReservedBy,
                                   @v_StationId,
                                   @ReservationTypeId,
                                   @OrganizationId,
                                   @Title,
                                   @Description,
                                   @v_reservationCharge,
                                   TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@Timezone, @v_StartDate),
                                   TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@Timezone, @v_EndDate),
                                   @TimeZone,
                                   @IsPaid,
                                   @GroupId,
                                   @RequestingUserId,
                                   @CurrentUtcDate );

                      SET @_ReservationId = @@IDENTITY

                      IF ( @IsPaymentAdded = 0 )
                        BEGIN
                            INSERT INTO ReservationPayment
                                        (ReservationId,
                                         ReservationFee,
                                         PaidDate,
                                         PaidBy,
                                         Remarks,
                                         PaymentStatusId,
                                         PaymentMethodSystemName,
                                         BillingAddressId,
                                         VatNumber,
                                         VatBillNumber,
                                         VatAmount,
                                         CardType,
                                         CardName,
                                         CardNumber,
                                         MaskedCreditCardNumber,
                                         CardCvv2,
                                         CardExpirationMonth,
                                         CardExpirationYear,
                                         AuthorizationTransactionId,
                                         AuthorizationTransactionCode,
                                         AuthorizationTransactionResult,
                                         CaptureTransactionId,
                                         CaptureTransactionResult,
                                         PaymentGUID,
                                         TransactionFee,
                                         CreditCardFee,
                                         CheckOutPrice,
                                         NetPayAmt,
                                         OrgCommission,
                                         CreditCardFeesByInvitee,
                                         TransactionFeesByInvitee,
                                         RefundedAmount,
                                         ChequeNumber,
                                         DiscountAmount,
                                         IsGroupPayment,
                                         IsSettled)
                            VALUES      ( @_ReservationId,
                                          @TotalReservationCharge,
                                          GETUTCDATE(),
                                          @PaidBy,
                                          @Remarks,
                                          @PaymentStatusId,
                                          @PaymentMethodSystemName,
                                          @BillingAddressId,
                                          @VatAmount,
                                          @VatBillNumber,
                                          @VatAmount,
                                          @CardType,
                                          @CardName,
                                          @CardNumber,
                                          @MaskedCreditCardNumber,
                                          @CardCvv2,
                                          @CardExpirationMonth,
                                          @CardExpirationYear,
                                          @AuthorizationTransactionId,
                                          @AuthorizationTransactionCode,
                                          @AuthorizationTransactionResult,
                                          @CaptureTransactionId,
                                          @CaptureTransactionResult,
                                          @PaymentGuid,
                                          @TransactionFee,
                                          @CreditCardFee,
                                          @CheckOutPrice,
                                          @TotalReservationCharge,
                                          @OrgCommission,
                                          @CreditCardFeesByInvitee,
                                          @TransactionFeesByInvitee,
                                          @RefundedAmount,
                                          @ChequeNumber,
                                          @DiscountAmount,
                                          @IsGroupPayment,
                                          @IsSettled )

                            SET @_ReservationPaymentId = @@IDENTITY
                            SET @IsPaymentAdded = 1

					   INSERT INTO ReservationDiscountHistory
                                        (ReservationId,
                                         DiscountId,
                                         DiscountAmount,
                                         GroupId,
                                         CreatedBy,
                                         CreatedDate)
                            VALUES      (@_ReservationId,
                                         @DiscountId,
                                         @DiscountValue,
                                         @GroupId,
                                         @RequestingUserId,
                                         @CurrentUtcDate)
                        END

                      IF( ISNULL(@GroupId, '') <> '' )
                        BEGIN
                            INSERT INTO ReservationPaymentDetail
                                        (ReservationId,
                                         ReservationPaymentId,
                                         ReservationFee)
                            VALUES      ( @_ReservationId,
                                          @_ReservationPaymentId,
                                          @v_reservationCharge )
                        END
				    
                      FETCH NEXT FROM DateCursor INTO @v_StationId, @v_StartDate, @v_EndDate, @v_reservationCharge
                  END

                CLOSE DateCursor;

                DEALLOCATE DateCursor;

                COMMIT TRANSACTION Individual_Event;

                SET @ReturnPrimaryID = ''
                SET @MsgType = 'OK'
                SET @MsgText = 'Reservation Book and Pay saved successfully.'
            END
      END TRY
      BEGIN CATCH
          ROLLBACK TRANSACTION Individual_Event;
          SET @ReturnPrimaryID = ''
          SET @MsgType = 'ERROR'
          SET @MsgText = 'Reservation Book and Pay not saved.'
      END CATCH
  END