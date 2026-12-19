/****** Object:  UserDefinedFunction [dbo].[udf.ReservationDateOutOfBoundary]    Script Date: 6/22/2017 5:33:18 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
ALTER FUNCTION [dbo].[udf.ReservationDateOutOfBoundary] (
  @StationId           INT
  ,@StartDate          DATETIME
  ,@EndDate            DATETIME
  ,@UserTimeZoneOffset VARCHAR(100))
RETURNS BIT
AS
  BEGIN
    IF ISNULL(@UserTimeZoneOffSet, '') = ''
	   SELECT @UserTimeZoneOffset = StationTimeZone from Station where StationId = @StationId

      SET @UserTimeZoneOffset = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@UserTimeZoneOffset)

      -- For converting udf to local
      DECLARE @LocalOpeningHour TIME,
              @LocalClosingHour TIME,
              @ReturnValue      BIT

      -- if UserTimeZone and StationTimeZone are same
      -- then check @StartDate and @EndDate with @LocalOpeningHour and @LocalClosingHour
      -- Otherwise Convert @StartDate and @EndDate to StationTimeZone and
      -- compare with @LocalOpeningHour and @LocalClosingHour
      SELECT @LocalOpeningHour = TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, s.OpeningHour),
             @LocalClosingHour = TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, s.ClosingHour),
             @StartDate = CASE
                            WHEN s.StationTimeZone = @UserTimeZoneOffset THEN @StartDate
                            ELSE
                          -- Converting UserTimeZone to StationTimeZone
                          TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, ( TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@UserTimeZoneOffset, @StartDate) ))
                          END,
             @EndDate = CASE
                          WHEN s.StationTimeZone = @UserTimeZoneOffset THEN @EndDate
                          ELSE
                        -- Converting UserTimeZone to StationTimeZone
                        TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(s.StationTimeZone, ( TSqlToolbox.DateTimeUtil.UDF_ConvertLocalToUtcByTimezoneIdentifier(@UserTimeZoneOffset, @EndDate) ))
                        END
      FROM   Station AS s
	 WHERE s.StationId = @StationId

      -- Boundary Condition
      IF( CAST(@LocalOpeningHour AS TIME) > Cast(@StartDate AS TIME)
           OR CAST(@LocalClosingHour AS TIME) < Cast(@EndDate AS TIME) )
        BEGIN
            SET @ReturnValue = 0
        END
      ELSE
        BEGIN
            SET @ReturnValue = 1
        END
      RETURN @ReturnValue
  END