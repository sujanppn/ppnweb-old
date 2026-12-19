
/****** Object:  StoredProcedure [dbo].[sp.ReservationFeeDetail.Get_V2]    Script Date: 10/6/2017 9:42:01 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date:	10/6/2017
-- Description:	Get fee details for reservation as well as availability of station for the given datetime.
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationFeeDetail.Get_V2]
  @StationId            INT = NULL
  ,@StartDate           DATETIME = NULL
  ,@EndDate             DATETIME = NULL
  ,@ReservationDatesXml XML = NULL
  ,@IsRequest           BIT = NULL
  ,@ReservationId       BIGINT = NULL
  ,@MsgType             VARCHAR(10) = NULL output
  ,@MsgText             VARCHAR(200) = NULL output
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
      SET NOCOUNT ON;

      DECLARE @TimeZone            VARCHAR(100),
              @FeePerThirtyMinutes NUMERIC(17, 2),
              @TotalAmount         NUMERIC(17, 2),
              @CreditCardFee       NUMERIC(15, 2),
              @TransactionFee      NUMERIC(17, 2),
              @ReservationFee      NUMERIC(17, 2),
              @StationName         VARCHAR(100),
              @OrganizationId      INT,
              @Count               INT,--to get no of discounts available for reservation
              @UserMustPay24Hour   BIT = 0

-- Set required values for later use.
      SELECT @TimeZone = StationTimeZone,
             @FeePerThirtyMinutes = FeePerThirtyMinutes,
             @ReservationFee = FeePerThirtyMinutes * ( DateDiff(MINUTE, @StartDate, @EndDate) / 30 ),
             @StationName = StationName,
             @OrganizationId = OrganizationId
      FROM   Station
      WHERE  StationId = @StationId
             AND DeletedDate IS NULL

      -- Check if time is outside of station opening and closing hour.
      DECLARE @IsValid BIT

      SET @MsgType = 'OK'
      SET @MsgText = ''

      -- Check either the reservation is a request or not
      -- If request than no need to check station off hour times.
      -- @IsRequest = 1 means is a request otherwise not a request
      IF( ISNULL(@IsRequest, 0) = 0 )
        BEGIN
            SET @IsValid = dbo.[udf.ReservationDateOutOfBoundary](@StationId, @StartDate, @EndDate, @TimeZone)

            IF( @IsValid = 0 )
              BEGIN
                  SET @MsgType = 'ERROR'
                  SET @MsgText = 'Invalid reservation time.'
              END
        END

      DECLARE @NoOfRecords     INT,
              @Counter         INT = 1,
              @IsDateAvailable BIT = 1

      IF ( @ReservationDatesXml IS NULL )
        BEGIN
            SET @ReservationDatesXml = (SELECT @StartDate AS 'RecurringEventDates/StartDate',
                                               @EndDate   AS 'RecurringEventDates/EndDate'
                                        FOR XML PATH('ArrayOfRecurringEventDates'), ELEMENTS)
        END

      SELECT T.C.value('StartDate[1]', 'DATETIME') AS StartDate,
             T.C.value('EndDate[1]', 'DATETIME')   AS EndDate,
             row_number()
               OVER(
                 ORDER BY T.C)                     AS RowNumber
      INTO   #Tmp_EventDates
      FROM   @ReservationDatesXml.nodes('/ArrayOfRecurringEventDates/RecurringEventDates') T(C);

      DECLARE @CurrentDate DATETIME = TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(@TimeZone, GETUTCDATE())

      IF EXISTS(SELECT 1
                FROM   #Tmp_EventDates
                WHERE  @CurrentDate > StartDate
                        OR @CurrentDate > EndDate)
        BEGIN
            SET @MsgType = 'ERROR';
            SET @MsgText = 'Reservation can not be done for past date.';

            RETURN
        END

      DECLARE @MinStartDate DATETIME,
              @MaxEndDate   DATETIME

      SELECT @MinStartDate = Min(StartDate),
             @MaxEndDate = Max(EndDate),
             @NoOfRecords = Count(*)
      FROM   #Tmp_EventDates

      IF ( DateDiff(HOUR, @CurrentDate, @MinStartDate) < 24 )
        BEGIN
            SET @UserMustPay24Hour = 1
        END

      SELECT ReservationId,
             TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.StartDate) AS StartDate,
             TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.EndDate)   AS EndDate,
             Timezone
      INTO   #Tmp_ReservationToValidate
      FROM   reservation r
      WHERE  r.StationId = @StationId
             AND ( TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.StartDate) <= @MaxEndDate
                   AND TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(r.TimeZone, r.EndDate) >= @MinStartDate )
             AND DeletedDate IS NULL

      SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get](@ReservationFee)
      SET @CreditCardFee = ( ( @ReservationFee + @TransactionFee ) * 0.035 ) + 0.30

	  IF (@ReservationFee <= 0) SET @CreditCardFee = 0;

      SET @TotalAmount = @ReservationFee + @TransactionFee
                         + @CreditCardFee

	 -- 6th Oct, 2017 
	 -- Update: Fixed the timeout issue by removing loop 
	 SELECT [t].[StartDate] AS                      [StartDate],
	  [t].[EndDate] AS                        [EndDate],
	  CASE
		 WHEN(([r].[StartDate] BETWEEN [t].[StartDate] AND DATEADD([second], -1, [t].[EndDate]))
			 OR (DATEADD([second], -1, [r].[EndDate]) BETWEEN [t].[StartDate] AND DATEADD([second], -1, [t].[EndDate]))
			 OR ([t].[StartDate] BETWEEN [r].[StartDate] AND DATEADD([second], -1, [r].[EndDate]))
			 OR (DATEADD([second], -1, [t].[EndDate]) BETWEEN [r].[StartDate] AND DATEADD([second], -1, [r].[EndDate])))
		 THEN cast (0 as bit)
		 ELSE cast(1 as bit)
		 END AS                              [IsValid],
	  @StationName AS                         [StationName],
	  @TimeZone AS                            [Timezone],
	  @StationId AS                           [StationId],
	  @FeePerThirtyMinutes AS                 [FeePerThirtyMinutes],
	  CASE
		 WHEN(([r].[StartDate] BETWEEN [t].[StartDate] AND DATEADD([second], -1, [t].[EndDate]))
			 OR (DATEADD([second], -1, [r].[EndDate]) BETWEEN [t].[StartDate] AND DATEADD([second], -1, [t].[EndDate]))
			 OR ([t].[StartDate] BETWEEN [r].[StartDate] AND DATEADD([second], -1, [r].[EndDate]))
			 OR (DATEADD([second], -1, [t].[EndDate]) BETWEEN [r].[StartDate] AND DATEADD([second], -1, [r].[EndDate])))
		 THEN 0
		 ELSE @ReservationFee
		 END AS                              ReservationCharge,
	  @CreditCardFee AS                       [CreditCardFee],
	  @TransactionFee AS                      [TransactionFee],
	  @TotalAmount AS                         [TotalAmount],
	  [ps].[PaymentStatusId],
	  ISNULL([ps].[PaymentStatusName], '') AS [PaymentStatusName],
	  @UserMustPay24Hour AS                   [UserMustPay24Hour]
FROM [#Tmp_EventDates] AS [t]
LEFT JOIN [#Tmp_ReservationToValidate] AS [r] ON(([r].[StartDate] BETWEEN [t].[StartDate] AND DATEADD([second], -1, [t].[EndDate]))
									    OR (DATEADD([second], -1, [r].[EndDate]) BETWEEN [t].[StartDate] AND DATEADD([second], -1, [t].[EndDate]))
									    OR ([t].[StartDate] BETWEEN [r].[StartDate] AND DATEADD([second], -1, [r].[EndDate]))
									    OR (DATEADD([second], -1, [t].[EndDate]) BETWEEN [r].[StartDate] AND DATEADD([second], -1, [r].[EndDate])))
LEFT JOIN [ReservationPayment] AS [rp] ON [r].[ReservationId] = [rp].[ReservationId]
LEFT JOIN [PaymentStatus] AS [ps] ON [rp].[PaymentStatusId] = [ps].[PaymentStatusId]
Order by StartDate asc
  END 