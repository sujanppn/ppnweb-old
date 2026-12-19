
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.Update_V4]
(@OrganizationId             [INT]=NULL,
 @ReservationDateXML           XML=NULL,
 @TimeZone            VARCHAR(100)=NULL,
 @ReservationTypeId          [INT]=NULL,
 @ReservationId           [BIGINT]=NULL,
 @GroupId             VARCHAR(100)=NULL,
 @RequestId                  [INT]=NULL,
 @Title                VARCHAR(60)=NULL,
 @Description        VARCHAR(2000)=NULL,
 @IsPaid                       BIT=NULL,
 @IsBulkPayment                BIT=NULL,
 @IsEntireLocation             BIT=NULL,
 @IsWholeDay                   BIT=NULL,
 @ReservedBy                 [INT]=NULL,
 @CouponCode           VARCHAR(10)=NULL,
 @RequestingUserId           [INT]=NULL,
 @ReturnPrimaryId      VARCHAR(25)=NULL OUTPUT,
 @MsgType              VARCHAR(10)=NULL OUTPUT,
 @MsgText             VARCHAR(200)=NULL OUTPUT
)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   DECLARE @CurrentUtcDate DATETIME=GETUTCDATE();

		   IF ISNULL(@TimeZone, '') = ''
			  BEGIN
				 SET @TimeZone=
				 (
					SELECT [Timezone]
					FROM [OrganizationInfo]
					WHERE [OrganizationId] = @OrganizationId
				 )
			  END

-- Converting XML to temp table
		   SELECT [Station].value('StationId[1]', 'BIGINT') AS                [StationId],
				[Station].value('StartDate[1]', 'DATETIME') AS              [StartDate],
				[Station].value('EndDate[1]', 'DATETIME') AS                [EndDate],
				[Station].value('ReservationCharge[1]', 'DECIMAL(17,2)') AS [ReservationFee]
		   INTO [#Tmp_Reservations]
		   FROM @ReservationDateXML.nodes('/ArrayOfReservationDateListViewModel/ReservationDateListViewModel') AS [tbl]([Station]);
		   IF EXISTS
		   (
			  SELECT [StationId]
			  FROM [#Tmp_Reservations]
			  WHERE [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@Timezone, @CurrentUtcDate) > [StartDate]
			  OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@Timezone, @CurrentUtcDate) > [EndDate]
		   )
			  BEGIN
				 SET @ReturnPrimaryId='';
				 SET @MsgType='ERROR';
				 SET @MsgText='Reservation can not be done for past date.';
				 RETURN;
			  END;

-- Check for station boundary
		   IF EXISTS
		   (
			  SELECT [s].[StationId]
			  FROM [#Tmp_Reservations] AS [te]
			  INNER JOIN [Station] AS [s] ON [te].[StationId] = [s].[StationId]
			  WHERE(CAST([te].[StartDate] AS TIME) < CAST([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([s].[StationTimeZone], [s].[OpeningHour])
			  AS TIME)
			  OR CAST([te].[EndDate] AS TIME) > CAST([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([s].[StationTimeZone], [s].[ClosingHour]) AS
			  TIME))
			  AND [s].[DeletedDate] IS NULL
		   )
			  BEGIN
				 SET @ReturnPrimaryId='';
				 SET @MsgType='ERROR';
				 SET @MsgText='Reservation date is outside of business hours.';
				 RETURN;
			  END;
		   DECLARE @RecordExists [INT]=
		   (
			  SELECT COUNT(1)
			  FROM [Reservation] AS [r]
			  INNER JOIN [#Tmp_Reservations] AS [te] ON [r].[StationId] = [te].[StationId]
			  WHERE(([TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([r].[Timezone], [r].[StartDate]) < [te].[EndDate]
			  AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier]([r].[Timezone], [r].[EndDate]) > [te].[StartDate]))
			  AND [r].[DeletedDate] IS NULL
		   );
		   IF ISNULL(@RecordExists, 0) > 0
			  BEGIN
				 SET @ReturnPrimaryId='';
				 SET @MsgType='ERROR';
				 SET @MsgText='Reservation already occupied.';
				 RETURN;
			  END;

-- output table for reservation table
		   DECLARE @tblReservation TABLE
		   ([ReservationId]       [BIGINT],
		    [Amount]        DECIMAL(17, 2)
		   );
		   DECLARE @DiscountId                    [INT],
				 @UsePercentage                   BIT,
				 @DiscountPercentage   NUMERIC(18, 4),
				 @DiscountAmount       DECIMAL(17, 2),
				 @LookupName              VARCHAR(25)='reservation',
				 @ReservationFee       DECIMAL(17, 2),
				 @LocationId                 [BIGINT],
				 @NoOfDistinctStations          [INT],
				 @NoOfRecords                   [INT],
				 @Interval                      [INT];
		   SELECT TOP 1 @Interval=(DATEDIFF(MINUTE, [ts].[StartDate], [ts].[EndDate]) / 30)
		   FROM [#Tmp_Reservations] AS [ts];
		   SELECT @ReservationFee=SUM([FeePerThirtyMinutes]) * @Interval,
				@NoOfDistinctStations=COUNT(DISTINCT [ts].[StationId]),
				@NoOfRecords=COUNT([ts].[StationId]),
				@LocationId=[s].[LocationId]
		   FROM [Station] AS [s]
		   INNER JOIN [#Tmp_Reservations] AS [ts] ON [s].[StationId] = [ts].[StationId]
		   WHERE [s].[DeletedDate] IS NULL
		   GROUP BY [s].[LocationId];

		   IF(@IsBulkPayment = 1)
			  BEGIN
				 IF @IsEntireLocation = 0
					BEGIN
					    SET @IsWholeDay=0;
					END

-- PRINT 'Inside Bulk Payment'
				 IF(@IsEntireLocation = 1)
					BEGIN
-- PRINT 'Inside Entire Location'
					    IF(@IsWholeDay = 1)
						   BEGIN
--PRINT 'Inside Whole Day'
							  SELECT @ReservationFee=ISNULL([FeePerDay] * (@NoOfRecords / @NoOfDistinctStations), ISNULL(@ReservationFee, 0.00))
							  FROM [Location]
							  WHERE [LocationId] = @LocationId
								   AND [DeletedDate] IS NULL;
						   END;
						   ELSE
						   BEGIN
--PRINT 'Inside Fixed Length'
							  SELECT [FeePerThirtyMinutes],
								    @NoOfRecords AS          [NoOfRecords],
								    @NoOfDistinctStations AS [NoOfDistinctStations],
								    @ReservationFee AS       [ReservationFee],
								    @Interval AS             [Interval],
								    @LocationId AS           [LocationId]
							  FROM [Location]
							  WHERE [LocationId] = @LocationId
								   AND [DeletedDate] IS NULL;

							  SELECT @ReservationFee=ISNULL([FeePerThirtyMinutes] * (@NoOfRecords / @NoOfDistinctStations) * @Interval, ISNULL(@ReservationFee, 0.00))
							  FROM [Location]
							  WHERE [LocationId] = @LocationId
								   AND [DeletedDate] IS NULL;
						   END;
					END;
					ELSE
					BEGIN
					    SET @ReservationFee=@ReservationFee;
					END;
			  END;
			  ELSE
			  BEGIN
				 SET @ReservationFee=@ReservationFee;
			  END;
--print @ReservationFee
-- check for coupon code if coupon is valid.
		   IF(IsNULL(@CouponCode, '') <> '')
			  BEGIN
--PRINT 'Inside Coupon code'
				 IF([dbo].[fn.CheckCouponIsValid](@CouponCode, @OrganizationId, @Lookupname) = 0)
					BEGIN
					    SET @ReturnPrimaryId='';
					    SET @MsgType='ERROR';
					    SET @MsgText='Coupon code is not valid.';
					    RETURN;

					END;
				 SELECT @DiscountId=[DiscountId],
					   @UsePercentage=ISNULL([UsePercentage], 0),
					   @DiscountPercentage=ISNULL([DiscountPercentage], 0.00),
					   @DiscountAmount=[DiscountAmount]
				 FROM [dbo].[fn.GetDiscountByCouponCode_V2](@CouponCode, @ReservationFee, @OrganizationId, @LookupName);
			  END;

		   DECLARE @AddCreditCardFee            BIT,
				 @TransactionFee   DECIMAL(17, 2),
				 @CreditCardFee    DECIMAL(10, 2),
				 @TotalFee         DECIMAL(17, 2),
				 @SaveCreditCard              BIT;
-- calculate transaction fee, creditcard fee and total fee 
		   IF ISNULL(@DiscountAmount, 0.00) >= @ReservationFee
			  BEGIN
				 SET @AddCreditCardFee=0;
			  END
		   SET @TransactionFee=[dbo].[fn.EventfeeForPPN.Get](@ReservationFee);
		   SET @CreditCardFee=CASE
							 WHEN @AddCreditCardFee = 1
							 THEN(((@ReservationFee - ISNULL(@DiscountAmount, 0.00)) + @TransactionFee) * 0.035) + 0.3
							 ELSE 0
							 END;
		   SET @TotalFee=(@ReservationFee - ISNULL(@DiscountAmount, 0.00)) + @TransactionFee + @CreditCardFee;
--DECLARE @UserMustPay BIT= 1;
--IF NOT EXISTS (SELECT OrganizationId
--               FROM   OrgSettings
--               WHERE  OrganizationId = @OrganizationId)
--  BEGIN
--      SET @UserMustPay = 1
--  END
--ELSE
--  BEGIN
--SET @UserMustPay = (SELECT TOP 1 [Value]
--                    FROM   OrgSettings
--                    WHERE  OrganizationId = @OrganizationId
--                           AND [Name] = 'UserMustPayReservation')
----END
--IF @UserMustPay = 0
--    SET @SaveCreditCard = 1;
		   BEGIN TRY
			  BEGIN TRANSACTION [Reservation_Update];
			  BEGIN
				 INSERT INTO [Reservation]
				 ([StationId],
				  [OrganizationId],
				  [ReservedBy],
				  [ReservationTypeId],
				  [Title],
				  [Description],
				  [StartDate],
				  [EndDate],
				  [TimeZone],
				  [Amount],
				  [IsPaid],
				  [GroupId],
				  [RequestId],
				  [CreatedBy],
				  [CreatedDate],
				  [IsEntireLocation],
				  [IsBulkPayment],
				  [IsWholeDay])
				 OUTPUT [inserted].[ReservationId],
					   [inserted].[Amount]
					   INTO @tblReservation([ReservationId],
									    [Amount])
					   SELECT [ts].[StationId],
							@OrganizationId,
							@RequestingUserId,
							@ReservationTypeId,
							@Title,
							@Description,
							[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@Timezone, [ts].[StartDate]),
							[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@Timezone, [ts].[EndDate]),
							@Timezone,
							[s].[FeePerThirtyMinutes] * (DATEDIFF(MINUTE, [ts].[StartDate], [ts].[EndDate]) / 30),
							@IsPaid,
							@GroupId,
							@RequestId,
							@RequestingUserId,
							@CurrentUtcDate,
							@IsEntireLocation,
							@IsBulkPayment,
							@IsWholeDay
					   FROM [#Tmp_Reservations] AS [ts]
					   INNER JOIN [Station] AS [s] ON [ts].[StationId] = [s].[StationId]
					   WHERE [s].[DeletedDate] IS NULL;
-- Confirmation for record insertion
				 DECLARE @Count     [INT],
					    @PaymentId [INT];
				 SELECT @Count=COUNT(1)
				 FROM @tblReservation;
				 IF @Count > 0
					BEGIN
					    IF(IsNULL(@CouponCode, '') <> '')
						   BEGIN
							  DECLARE @TotalSum         DECIMAL(17, 2)=0.00,
									@NoOfReservations          [INT],
									@AdjustmentValue  DECIMAL(17, 2);
							  SELECT @TotalSum=SUM([Amount]),
								    @NoOfReservations=COUNT([ReservationId])
							  FROM @tblReservation;

							  SET @DiscountAmount=CASE
												 WHEN @DiscountAmount >= @TotalSum
												 THEN @TotalSum
												 ELSE @DiscountAmount
												 END

--PRINT 'Inside Resevation Discount History'
							  INSERT INTO [ReservationDiscountHistory]
							  ([ReservationId],
							   [DiscountId],
							   [DiscountAmount],
							   [GroupId],
							   [CreatedBy],
							   [CreatedDate])
								    SELECT TOP 1 [ReservationId],
											  @DiscountId,
											  @DiscountAmount,
											  @GroupId,
											  @RequestingUserId,
											  @CurrentUtcDate
								    FROM @tblReservation;

							  DECLARE @HistoryId [INT]=@@IDENTITY;

							  IF ISNULL(@UsePercentage, 0) = 0
								 BEGIN
									SET @DiscountPercentage=@DiscountAmount / @TotalSum;
								 END
							  IF ISNULL(@UsePercentage, 0) = 1
								 BEGIN
									SET @DiscountPercentage=@DiscountPercentage / 100;
								 END

							  INSERT INTO [ReservationDiscountDetail]
							  ([HistoryId],
							   [ReservationId],
							   [DiscountAmount])
								    SELECT @HistoryId,
										 [ReservationId],
										 [Amount] * @DiscountPercentage
								    FROM @tblReservation;

							  SELECT @AdjustmentValue=@DiscountAmount - SUM([DiscountAmount])
							  FROM [ReservationDiscountDetail]
							  WHERE [HistoryId] = @HistoryId;

							  WITH cte
								  AS (SELECT TOP 1 [a].[ReservationId],
											    [DiscountAmount]
									 FROM [ReservationDiscountDetail] AS [a]
									 INNER JOIN @tblReservation AS [b] ON [a].[ReservationId] = [b].[ReservationId]
									 WHERE [HistoryId] = @HistoryId
									 ORDER BY CASE
											    WHEN @AdjustmentValue > 0
											    THEN [b].[Amount]
											    END DESC,
											CASE
											    WHEN @AdjustmentValue < 0
											    THEN [b].[Amount]
											    END ASC)
								  UPDATE [cte]
								  SET
									 [DiscountAmount]=[DiscountAmount] + @AdjustmentValue;
						   END;
					END;
			  END;
			  COMMIT TRANSACTION [Reservation_Update];
			  DECLARE @StartDate DATETIME
			  SET @StartDate=
			  (
				 SELECT TOP 1 [StartDate]
				 FROM [#Tmp_Reservations]
			  )
			  SET @ReturnPrimaryId=
			  (
				 SELECT TOP 1 [ReservationId]
				 FROM @tblReservation
			  );
			  SET @MsgType='OK';
			  SET @MsgText=CONVERT(VARCHAR(12), @StartDate)+'Reservation saved successfully.';
		   END TRY
		   BEGIN CATCH
			  ROLLBACK TRANSACTION [Reservation_Update];
			  SET @ReturnPrimaryId='';
			  SET @MsgType='ERROR';
			  SET @MsgText='Transaction error. Reservation failed.';
--SET @MsgText=ERROR_MESSAGE()
		   END CATCH;
	    END;
