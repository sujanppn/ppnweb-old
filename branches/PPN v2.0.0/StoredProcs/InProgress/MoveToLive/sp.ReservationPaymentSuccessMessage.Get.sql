/****** Object:  StoredProcedure [dbo].[sp.ReservationPaymentSuccessMessage.Get]    Script Date: 6/22/2017 4:57:50 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationPaymentSuccessMessage.Get]
  @TransactionCode VARCHAR(50) = NULL
AS
  BEGIN
      SET NOCOUNT ON;

      SELECT r.Title,
             s.StationName,
             s.StationTimeZone                                                                           AS Timezone,
             TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.StartDate) AS StartDate,
             TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.EndDate)   AS EndDate,
             s.FeePerThirtyMinutes                                                                       AS ReservationCharge
      FROM   Reservation r
             INNER JOIN Station s
                     ON s.StationId = r.StationId
                        AND s.DeletedDate IS NULL
             LEFT JOIN ReservationPaymentDetail AS rpd
                    ON r.ReservationId = rpd.ReservationId
             LEFT JOIN ReservationPayment AS rp
                    ON rp.ReservationPaymentId = rpd.ReservationPaymentId
                        OR rp.ReservationId = r.ReservationId
      WHERE  rp.PaymentGUID = @TransactionCode
             AND r.DeletedDate IS NULL

      SELECT TransactionFee,
             CreditCardFee,
             CASE
               WHEN ReservationFee = DiscountAmount THEN 0
               ELSE NetPayAmt
             END                                                            AS TotalAmount,
             r.MaskedCreditCardNumber,
             r.CardType,
             ISNULL(r.AuthorizationTransactionCode, r.CaptureTransactionId) AS ConfirmationCode,
             r.PaidDate
      FROM   ReservationPayment AS r
      WHERE  r.PaymentGUID = @TransactionCode
  END 