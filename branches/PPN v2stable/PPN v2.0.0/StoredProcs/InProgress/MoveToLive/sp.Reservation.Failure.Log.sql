/****** Object:  StoredProcedure [dbo].[sp.Reservation.Failure.Log]    Script Date: 6/22/2017 4:28:35 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.Failure.Log] (
  @LogId          INT = NULL
  ,@ReservationId BIGINT = NULL
  ,@Reason        VARCHAR(500) = NULL
  ,@ProcessedBy   INT = NULL
  ,@CardNumber    VARCHAR(512) = NULL)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @CurrentUtcDate DATETIME = GETUTCDATE()

      INSERT INTO ReservationLog
                  (ReservationId,
                   [Date],
                   Reason,
                   ProcessedBy,
                   CardNumber)
      VALUES      (@ReservationId,
                   @CurrentUtcDate,
                   @Reason,
                   @ProcessedBy,
                   @CardNumber)

      UPDATE Reservation
      SET    PaymentProcessCount = IsNull(PaymentProcessCount, 0) + 1,
             DeletedDate = @CurrentUtcDate
      WHERE  ReservationId = @ReservationId
  END 
