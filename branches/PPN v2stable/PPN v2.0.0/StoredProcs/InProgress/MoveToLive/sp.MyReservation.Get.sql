/****** Object:  StoredProcedure [dbo].[sp.MyReservation.Get]    Script Date: 6/22/2017 4:15:39 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[sp.MyReservation.Get]
  @OrganizationId INT = NULL
  ,@ReservedBy    INT = NULL
  ,@StartDate     DATETIME = NULL
  ,@EndDate       DATETIME = NULL
  ,@LocationId    INT = NULL
  ,@JsonOutput    VARCHAR(Max) = '' output
AS
  BEGIN
      SET NOCOUNT ON;

      SET @JsonOutput = (SELECT STUFF((SELECT DISTINCT ', {"StationId": '
                                                       + Cast(Station.StationId AS VARCHAR) + ', '
                                                       + '"StationName": "'
                                                       + IsNull(Station.StationName, '') + '", '
                                                       + '"OpeningHour": "'
                                                       + CONVERT(VARCHAR(18), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(Station.StationTimeZone, Station.OpeningHour), 108)
                                                       + '", ' + '"ClosingHour": "'
                                                       + CONVERT(VARCHAR(18), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(Station.StationTimeZone, Station.ClosingHour), 108)
                                                       + '", ' + '"TimeZoneShortName": "'
                                                       + TSqlToolbox.DateTimeUtil.UDF_GetTimeZoneShortName(Station.StationTimeZone)
                                                       + '", ' + '"TimeZone": "'
                                                       + Station.StationTimeZone + '", '
                                                       + '"StationType": "'
                                                       + IsNULL(StationType.StationTypeName, '')
                                                       + '", ' + '"ReservationList": [' + ( STUFF((SELECT ', {' + '"ReservationId":'
                                                                                                          + cast(r.ReservationId AS VARCHAR) + ','
                                                                                                          + '"Title":"' + r.Title + '",' + '"StartDate":"'
                                                                                                          + CONVERT(VARCHAR(25), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.StartDate), 127)
                                                                                                          + '",' + '"EndDate":"'
                                                                                                          + CONVERT(VARCHAR(25), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.EndDate), 127)
                                                                                                          + '",' + '"EventId": '
                                                                                                          + cast(ISNULL(em.EventMetaId, '') AS VARCHAR)
                                                                                                          + ',' + '"PaidDate":"'
                                                                                                          + CASE
                                                                                                              WHEN rp.PaidDate IS NULL THEN ''
                                                                                                              ELSE CONVERT(VARCHAR(25), rp.PaidDate, 127)
                                                                                                            END
                                                                                                          + '",' + '"ReservationCharge":'
                                                                                                          + cast(IsNull(rp.ReservationFee, r.Amount) AS VARCHAR)
                                                                                                          + ',' + '"TotalAmount":'
                                                                                                          + cast(ISNULL(rp.CheckoutPrice, 0) AS VARCHAR)
                                                                                                          + '}'
                                                                                                   FROM   Reservation r
                                                                                                          LEFT JOIN ReservationPaymentDetail AS rpd
                                                                                                                 ON r.ReservationId = rpd.ReservationId
                                                                                                          LEFT JOIN ReservationPayment AS rp
                                                                                                                 ON rpd.ReservationPaymentId = rp.ReservationPaymentId
                                                                                                                     OR r.ReservationId = rp.ReservationId
                                                                                                          LEFT JOIN EventMeta em
                                                                                                                 ON em.ReservationId = r.ReservationId
                                                                                                   WHERE  r.StationId = Station.StationId
                                                                                                          AND ReservedBy = @ReservedBy
                                                                                                          AND r.DeletedDate IS NULL
                                                                                                          AND ( TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.StartDate) < @EndDate
                                                                                                                AND TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.EndDate) > @StartDate )
                                                                                                   ORDER  BY r.ReservationId ASC
                                                                                                   FOR XML PATH('')), 1, 1, '') ) + ']}'
                                       FROM   Station
                                              LEFT JOIN StationType
                                                     ON Station.StationTypeId = StationType.StationTypeId
                                       WHERE  ( Station.LocationId = @LocationId
                                                 OR ISNULL(@LocationId, 0) = 0 )
                                              AND Station.DeletedDate IS NULL
                                       FOR XML Path('')), 1, 1, ''))
      SET @JsonOutput = ' [ ' + ISNULL(@JsonOutput, '') + ']'
  END 