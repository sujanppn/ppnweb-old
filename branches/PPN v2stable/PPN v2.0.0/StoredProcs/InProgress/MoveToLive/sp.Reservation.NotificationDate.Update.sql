SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[sp.Reservation.NotificationDate.Update]
  @ReservationId INT
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @GroupId VARCHAR(50)

      SELECT @GroupId = r.GroupId
      FROM   Reservation AS r
      WHERE  r.ReservationId = @ReservationId

      UPDATE Reservation
      SET    NotificationDate = GETUTCDATE()
      WHERE  ( ReservationId = @ReservationId
                OR GroupId = @GroupId )
             AND DeletedDate IS NULL
  END 