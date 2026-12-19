
/****** Object:  StoredProcedure [dbo].[sp.Reservation.PaymentDate.Update]    Script Date: 6/22/2017 4:34:55 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.PaymentDate.Update] (
  @ReservationId BIGINT = NULL)
AS
  BEGIN
      SET NOCOUNT ON;

      DECLARE @MaxProcessCount INT = 1
      DECLARE @GroupId          VARCHAR(50),
              @CurrentStartDate DATETIME,
              @CurrentEndDate   DATETIME

      SELECT @GroupId = GroupId,
             @CurrentStartDate = StartDate,
             @CurrentEndDate = EndDate
      FROM   Reservation
      WHERE  ReservationId = @ReservationId
             AND DeletedDate IS NULL

      UPDATE Reservation
      SET    paymentProcessCount = ISNULL(PaymentProcessCount, 0) + 1,
             PaymentProcessedDate = GETUTCDATE()
      WHERE  ( ReservationId = @ReservationId
                OR GroupId = @GroupId )
             AND ( StartDate < @CurrentEndDate
                   AND EndDate > @CurrentStartDate )
             AND ( ISNULL(PaymentProcessCount, 0) < @MaxProcessCount )
		   AND PaymentProcessedDate IS NULL
  END 