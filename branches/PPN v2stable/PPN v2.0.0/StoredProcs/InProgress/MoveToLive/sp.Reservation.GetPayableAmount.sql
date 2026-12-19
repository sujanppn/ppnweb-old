
/****** Object:  StoredProcedure [dbo].[sp.Reservation.GetPayableAmount]    Script Date: 9/13/2017 6:01:19 PM ******/

SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
/* 
    Test:
    exec [dbo].[sp.Reservation.GetPayableAmount] 18
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.Reservation.GetPayableAmount](@ReservationId BIGINT)
AS
	    BEGIN
		   SET NOCOUNT ON;
		   DECLARE @GroupId                 VARCHAR(50),
				 @StartDate                  DATETIME,
				 @EndDate                    DATETIME,
				 @IsBulkPayment                   BIT,
				 @IsEntireLocation                BIT,
				 @IsWholeDay                      BIT,
				 @StationId                  [BIGINT],
				 @Interval                      [INT],
				 @NoOfRecords                   [INT],
				 @NoOfDistinctStations          [INT],
				 @ReservationFee       DECIMAL(17, 2),
				 @TransactionFee       DECIMAL(15, 2),
				 @CreditCardFee        DECIMAL(15, 2),
				 @DiscountAmount       DECIMAL(15, 2)
		   SELECT @GroupId=[r].[GroupId],
				@StartDate=[r].[Startdate],
				@EndDate=[r].[EndDate],
				@IsBulkPayment=[r].[IsBulkPayment],
				@IsEntireLocation=[r].[IsEntireLocation],
				@IsWholeDay=[r].[IsWholeDay],
				@StationId=[r].[StationId],
				@Interval=DATEDIFF(minute, [r].[startDate], [r].[EndDate]) / 30
		   FROM [Reservation] AS [r]
		   WHERE [r].[ReservationId] = @ReservationId
			    AND [r].[DeletedDate] IS NULL;

		   SELECT @NoOfRecords=COUNT(1),
				@NoOfDistinctStations=COUNT(DISTINCT [StationId])
		   FROM [Reservation]
		   WHERE [ReservationId] = @ReservationId
			    OR [GroupId] = @GroupId

		   DECLARE @LocationId                    [BIGINT],
				 @LocationFeePer30Minutes DECIMAL(15, 2),
				 @LocationFeePerDay       DECIMAL(15, 2),
				 @FeePer30Minutes         DECIMAL(15, 2)

		   IF(@IsEntireLocation = 1)
			  BEGIN
				 SELECT @LocationId=[s].[LocationId],
					   @LocationFeePer30Minutes=([l].[FeePerThirtyMinutes] * @Interval * (@NoOfRecords / @NoOfDistinctStations)),
					   @LocationFeePerDay=([l].[FeePerDay] * (@NoOfRecords / @NoOfDistinctStations))
				 FROM [Station] AS [s]
				 INNER JOIN [Location] AS [l] ON [l].[LocationId] = [s].[LocationId]
										   AND [l].[DeletedDate] IS NULL
				 WHERE [s].[StationId] = @StationId
					  AND [s].[DeletedDate] IS NULL

				 IF(ISNULL(@LocationFeePer30Minutes, 0) = 0
				    AND ISNULL(@LocationFeePerDay, 0) = 0)
					BEGIN
					    SELECT @LocationFeePer30Minutes=SUM([s].[FeePerThirtyMinutes]) * @Interval * (@NoOfRecords / @NoOfDistinctStations),
							 @LocationFeePerDay=SUM([s].[FeePerThirtyMinutes]) * @Interval * (@NoOfRecords / @NoOfDistinctStations)
					    FROM [Station] AS [s]
					    WHERE [s].[LocationId] = @LocationId
							AND [s].[DeletedDate] IS NULL
					END
			  END
		   SELECT @DiscountAmount=ISNULL(SUM([rdd].[DiscountAmount]), MAX([rdh].[DiscountAmount]))
		   FROM [ReservationDiscountHistory] AS [rdh]
		   INNER JOIN [ReservationDiscountDetail] AS [rdd] ON [rdh].[HistoryId] = [rdd].[HistoryId]
		   WHERE([rdh].[GroupId] = @GroupId
			    OR [rdh].[ReservationId] = @ReservationId)
		   SET @DiscountAmount=ISNULL(@DiscountAmount, 0)

		   IF(ISNULL(@IsBulkPayment, 0) = 1)
			  BEGIN
				 IF(ISNULL(@IsEntireLocation, 0) = 1)
					BEGIN
					    IF(ISNULL(@IsWholeDay, 0) = 1)
						   BEGIN
							  SET @ReservationFee=@LocationFeePerDay
						   END
						   ELSE
						   BEGIN
							  SET @ReservationFee=@LocationFeePer30Minutes
						   END
					END
					ELSE
					BEGIN
					    SELECT @ReservationFee=SUM([r].[Amount])
					    FROM [Reservation] AS [r]
					    WHERE [r].[GroupId] = @GroupId
					END
			  END
			  ELSE
			  BEGIN
				 IF(ISNULL(@GroupId, '') <> '')
					BEGIN
					    SELECT @ReservationFee=SUM([r].[Amount])
					    FROM [Reservation] AS [r]
					    WHERE [r].[GroupId] = @GroupId
					END
					ELSE
					BEGIN
					    SELECT @ReservationFee=[r].[Amount]
					    FROM [Reservation] AS [r]
					    WHERE [r].[ReservationId] = @ReservationId
					END
			  END

		   SET @TransactionFee=[dbo].[fn.EventfeeForPPN.Get](@ReservationFee)
		   SET @CreditCardFee=CASE
							 WHEN @ReservationFee = 0
								 OR @ReservationFee <= @DiscountAmount
							 THEN 0
							 ELSE(((@ReservationFee - @DiscountAmount) + @TransactionFee) * 0.035) + 0.3
							 END

		   SELECT @ReservationId AS       [ReservationId],
				ISNULL(@GroupId, '') AS [GroupId],
				@ReservationFee AS      [ReservationFee],
				@TransactionFee AS      [TransactionFee],
				@CreditCardFee AS       [CreditCardFee],
				CASE
				    WHEN @DiscountAmount >= @ReservationFee
				    THEN 0
				    ELSE(@ReservationFee - @DiscountAmount) + @TransactionFee + @CreditCardFee
				    END AS              [TotalAmount],
				@DiscountAmount AS      [DiscountAmount]
	    END
