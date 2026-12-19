/****** Object:  StoredProcedure [dbo].[sp.ValidateStationHours]    Script Date: 6/22/2017 5:13:06 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.ValidateStationHours]
  @ReservationId        BIGINT = NULL
  ,@StationId           INT = NULL
  ,@StartDate           DATETIME = NULL
  ,@EndDate             DATETIME = NULL
  ,@ReservationDatesXML XML = NULL
  ,@IsRequest           BIT = NULL
  ,@MsgType             VARCHAR(10) = NULL output
  ,@MsgText             VARCHAR(200) = NULL output
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @Timezone    VARCHAR(100),
              @OpeningHour VARCHAR(10),
              @ClosingHour VARCHAR(10)

      SELECT @TimeZone = StationTimeZone,
             @OpeningHour = CONVERT(VARCHAR(15), Cast(TSqlToolBox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(StationTimezone, OpeningHour) as Time), 100),
             @ClosingHour = CONVERT(VARCHAR(15), Cast(TSqlToolBox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(StationTimezone, ClosingHour) as Time), 100)
      FROM   Station
      WHERE  StationId = @StationId

      DECLARE @IsValid BIT = dbo.[udf.ReservationDateOutOfBoundary](@StationId, @StartDate, @EndDate, '')

      IF( @IsValid = 0 )
        BEGIN
            SET @MsgType = 'ERROR'
            SET @MsgText = 'Reservation date is outside of business hours ('
                           + @OpeningHour + ' - ' + @ClosingHour + ')'
        END
      ELSE
        BEGIN
            SET @MsgType = 'OK'
            SET @MsgText = ''
        END
  END 