/****** Object:  StoredProcedure [dbo].[sp.Reservation.PaymentReminder]    Script Date: 6/22/2017 4:37:05 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.PaymentReminder]
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      SELECT r.ReservationId,
             DateDiff(HH, GETDATE(), R.StartDate)   AS RemainderTime,
             ui.UserEmail,
             Concat(ui.FirstName, ' ', ui.LastName) AS Username,
             r.ReservedBy,
             s.StationName,
             r.StartDate,
             r.EndDate,
             r.Title,
             r.IsPaid
      FROM   Reservation AS R
             INNER JOIN Station AS s
                     ON r.StationId = s.StationId
                        AND r.OrganizationId = s.OrganizationId
                        AND s.DeletedDate IS NULL
             INNER JOIN UserInfo AS ui
                     ON r.ReservedBy = ui.UserId
      WHERE  DateDiff(HH, GETDATE(), R.StartDate) BETWEEN 0 AND 24
             AND R.DeletedDate IS NULL
             AND ISNULL(R.IsPaid, 0) <> 1
  END