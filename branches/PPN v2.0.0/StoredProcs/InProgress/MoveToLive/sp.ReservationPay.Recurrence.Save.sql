/****** Object:  StoredProcedure [dbo].[sp.ReservationPay.Recurrence.Save]    Script Date: 6/22/2017 4:54:32 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationPay.Recurrence.Save](
  @ActionType                      VARCHAR(10) = NULL
  ,@ReservationPaymentId           BIGINT = 0
  ,@ReservationId                  BIGINT = NULL
  ,@ReservationIdCsv               VARCHAR(max) = NULL
  ,@ReservationFee                 NUMERIC(17, 2) = NULL
  ,@PaidBy                         INT = NULL
  ,@Remarks                        VARCHAR(500) = NULL
  ,@PaymentStatusId                INT = NULL
  ,@PaymentMethodSystemName        VARCHAR(20) = NULL
  ,@BillingAddressId               INT = NULL
  ,@VatNumber                      VARCHAR(50) = NULL
  ,@VatBillNumber                  VARCHAR(50) = NULL
  ,@VatAmount                      MONEY = NULL
  ,@CardType                       VARCHAR(512) = NULL
  ,@CardName                       VARCHAR(512) = NULL
  ,@CardNumber                     VARCHAR(512) = NULL
  ,@MaskedCreditCardNumber         VARCHAR(512) = NULL
  ,@CardCvv2                       VARCHAR(512) = NULL
  ,@CardExpirationMonth            VARCHAR(512) = NULL
  ,@CardExpirationYear             VARCHAR(512) = NULL
  ,@AuthorizationTransactionId     VARCHAR(512) = NULL
  ,@AuthorizationTransactionCode   VARCHAR(512) = NULL
  ,@AuthorizationTransactionResult VARCHAR(Max) = NULL
  ,@CaptureTransactionId           VARCHAR(512) = NULL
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
  ,@RequestingUserId               INT = NULL
  ,@PaymentGuid                    VARCHAR(50) = NULL
  ,@ReturnPrimaryID                VARCHAR(25) = NULL Output
  ,@MsgType                        VARCHAR(10) = NULL OUTPUT
  ,@MsgText                        VARCHAR(200) = NULL OUTPUT)
AS
  BEGIN
      SET NOCOUNT ON;

      BEGIN TRY
          BEGIN TRANSACTION Individual_Event

          DECLARE @v_ReservationId       BIGINT,
                  @_ReservationPaymentId BIGINT,
                  @IsPaymentAdded        BIT = 0,
                  @NetPaymentAmount      DECIMAL(17, 2),
                  @NoOfReservation       INT,
                  @GroupId               VARCHAR(50)

          SELECT items AS ReservationId
          INTO   #Tmp_Reservations
          FROM   [dbo].[SplitBy](@ReservationIdCsv, ',');

          SELECT @NetPaymentAmount = SUM(r.Amount),
                 @NoOfReservation = count(*),
                 @GroupId = Max(IsNull(r.GroupId, ''))
          FROM   Reservation AS r
                 INNER JOIN #Tmp_Reservations AS tmp
                         ON r.ReservationId = tmp.ReservationId

          SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get](@NetPaymentAmount)
          SET @CreditCardFee = ( ( @TransactionFee + @NetPaymentAmount ) * 0.035 ) + 0.30

          DECLARE PaymentCursor CURSOR FOR
            SELECT ReservationId
            FROM   #Tmp_Reservations

          OPEN PaymentCursor

          FETCH NEXT FROM PaymentCursor INTO @v_ReservationId

          WHILE @@FETCH_STATUS = 0
            BEGIN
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
                      VALUES      ( @v_ReservationId,
                                    @NetPaymentAmount,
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
                                    @NetPaymentAmount,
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
                  END

                IF( ISNULL(@GroupId, '') <> '' )
                  BEGIN
                      INSERT INTO ReservationPaymentDetail
                                  (ReservationId,
                                   ReservationPaymentId,
                                   ReservationFee)
                      SELECT @v_ReservationId,
                             @_ReservationPaymentId,
                             Amount
                      FROM   Reservation
                      WHERE  ReservationId = @v_ReservationId
                  END

                UPDATE Reservation
                SET    IsPaid = 1
                WHERE  ReservationId = @v_ReservationId

                FETCH NEXT FROM PaymentCursor INTO @v_ReservationId
            END

          CLOSE PaymentCursor;

          DEALLOCATE PaymentCursor;

          COMMIT TRANSACTION Individual_Event;

          SET @ReturnPrimaryID = ''
          SET @MsgType = 'OK'
          SET @MsgText = 'Reservation Book and Pay saved successfully.'
      END TRY
      BEGIN CATCH
          ROLLBACK TRANSACTION Individual_Event;
          SET @ReturnPrimaryID = ''
          SET @MsgType = 'ERROR'
          SET @MsgText = 'Reservation Pay not saved.'
      END CATCH
  END 
