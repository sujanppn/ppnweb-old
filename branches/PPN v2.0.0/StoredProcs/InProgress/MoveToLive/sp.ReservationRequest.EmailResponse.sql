/****** Object:  StoredProcedure [dbo].[sp.ReservationRequest.EmailResponse]    Script Date: 6/22/2017 4:58:54 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationRequest.EmailResponse] (
  @RequestId INT)
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @ReservationId  BIGINT,
              @OrganizationId INT,
              @UserId         INT,
              @UserEmai       VARCHAR(100),
              @Fullname       VARCHAR(100),
              @RequestStatus  INT,
              @LocationId     BIGINT,
              @LocationName   VARCHAR(100),
              @StationName    VARCHAR(100)

      SELECT @RequestStatus = rr.RequestStatus,
             @OrganizationId = rr.OrganizationId,
             @ReservationId = r.ReservationId,
             @LocationId = s.LocationId,
             @StationName = s.StationName
      FROM   ReservationRequest AS rr
             INNER JOIN Station AS s
                     ON rr.StationId = s.StationId
                        AND s.DeletedDate IS NULL
             LEFT JOIN Reservation AS r
                    ON rr.RequestId = r.RequestId
                       AND r.DeletedDate IS NULL
      WHERE  rr.RequestId = @RequestId

      SELECT @LocationName = CASE
                               WHEN L.LocationId IS NULL THEN ''
                               ELSE Isnull(L.LocationName, '')
                                    + CASE
                                        WHEN L.City IS NULL
                                             AND SP.StateName IS NULL THEN ''
                                        ELSE ' (' + Isnull(L.City, '')
                                             + CASE
                                                 WHEN L.City IS NULL
                                                       OR SP.StateName IS NULL THEN ''
                                                 ELSE ', '
                                               END
                                             + Isnull(SP.StateName, '') + ')'
                                      END
                             END
      FROM   Location l
             LEFT JOIN StateProvince AS sp
                    ON l.StateId = sp.StateId
      WHERE  l.LocationId = @LocationId
             AND l.DeletedDate IS NULL

      IF @RequestStatus = 2
        BEGIN
            EXEC [dbo].[sp.Reservation.DetailForEmail]
              @ReservationId
        END
      ELSE
        BEGIN
            SELECT r.OrganizationId,
                   r.Title,
                   r.ReservedBy as ReservedById,
                   ui.UserEmail as ReservedByEmail,
                   Concat(ui.FirstName, ' ', ui.LastName) AS ReservedByName,
                   @LocationName                          AS LocationName,
                   CASE
                     WHEN r.RequestStatus = 1 THEN 'Pending'
                     WHEN r.RequestStatus = 2 THEN 'Approved'
                     WHEN r.RequestStatus = 3 THEN 'Cancelled'
                   END                                    AS RequestStatus
            FROM   ReservationRequest AS r
                   LEFT JOIN UserInfo AS ui
                          ON r.ReservedBy = ui.UserId
            WHERE  r.RequestId = @RequestId

            SELECT @StationName  AS StationName,
                   rr.Title,
                   @LocationName AS LocationName,
                   rr.Timezone   AS Timezone,
                   rr.StartDate  AS StartDate,
                   rr.EndDate    AS EndDate,
                   NULL          AS OldStartDate,
                   NULL          AS OldEndDate
            FROM   ReservationRequest AS rr
            WHERE  rr.RequestId = @RequestId
                   AND rr.RequestStatus <> 2
        END
  END 
