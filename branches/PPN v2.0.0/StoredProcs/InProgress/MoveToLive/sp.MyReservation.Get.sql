/*

-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>

Test:
 DECLARE @JsonOutput VARCHAR(MAX)
	   Exec [dbo].[sp.MyReservation.Get] 
		  @OrganizationId = 1504, 
		  @ReservedBy = 944, 
		  @StartDate = '2020-02-20', 
		  @EndDate = '2020-05-21', 
		  @LocationId = 866,
		  @JsonOutput = @JsonOutput output
	   select @JsonOutput

Updated By : Amrit Nepal
Updated Date: Feb 21, 2020
Desc: Get IsPaid flag as well

*/
ALTER PROCEDURE [dbo].[sp.MyReservation.Get]
  @OrganizationId INT = NULL
  ,@ReservedBy    INT = NULL
  ,@StartDate     DATETIME = NULL
  ,@EndDate       DATETIME = NULL
  ,@LocationId    INT = NULL
  ,@JsonOutput    VARCHAR(Max) = '' output
AS
  BEGIN
      SET NOCOUNT ON;

      SET @JsonOutput = (SELECT STUFF((SELECT DISTINCT 
								', {"StationId": ' + Cast(Station.StationId AS VARCHAR) + ', '
                                        + '"StationName": "' + IsNull(Station.StationName, '') + '", '
                                        + '"OpeningHour": "' + CONVERT(VARCHAR(18), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(Station.StationTimeZone, Station.OpeningHour), 108)
								+ '", ' + '"ClosingHour": "' + CONVERT(VARCHAR(18), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(Station.StationTimeZone, Station.ClosingHour), 108)
								+ '", ' + '"TimeZoneShortName": "' + TSqlToolbox.DateTimeUtil.UDF_GetTimeZoneShortName(Station.StationTimeZone)
								+ '", ' + '"TimeZone": "' + Station.StationTimeZone + '", '
								+ '"StationType": "' + IsNULL(StationType.StationTypeName, '') 
								+ '", ' + '"ReservationList": [' + ( STUFF((SELECT ', {' + '"ReservationId":' + cast(r.ReservationId AS VARCHAR) + ','
                                                                                                 + '"Title":"' + r.Title + '",' 
																			  + '"StartDate":"' + CONVERT(VARCHAR(25), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.StartDate), 127)
																			  + '",' + '"EndDate":"' + CONVERT(VARCHAR(25), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.EndDate), 127)
																			  + '",' + '"EventId": ' + cast(ISNULL(em.EventMetaId, '') AS VARCHAR)
																			  + ',' + '"PaidDate":"' + CASE WHEN rp.PaidDate IS NULL THEN '' ELSE CONVERT(VARCHAR(25), rp.PaidDate, 127) END
																			  + '",' + '"IsPaid":"' + CAST(ISNULL(r.IsPaid,'') AS VARCHAR)
																			  + '",' + '"ReservationCharge":' + cast(IsNull(rp.ReservationFee, r.Amount) AS VARCHAR) 
																			  + ',' + '"TotalAmount":' + cast(ISNULL(rp.CheckoutPrice, 0) AS VARCHAR)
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
