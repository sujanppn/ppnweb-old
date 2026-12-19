
-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 
-- Description:	Reservation Refund calculation
-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationPayment.Refund]
(@ReservationPaymentGuid         VARCHAR(100),
 @ReservationId                BIGINT=0,
 @OrganizationId                  INT=0,
 @SeriesRefund                    BIT=0,
 @RefundAmount         DECIMAL(17, 2)=0,
 @RequestingUserId                INT,
 @MsgType                 VARCHAR(10)='' OUTPUT,
 @MsgText                VARCHAR(200)='' OUTPUT
)
AS
	    BEGIN
		   SET NOCOUNT ON;
-------------------------------- Declaration Section ---------------------------------------
		   DECLARE @GroupId                VARCHAR(50),
				 @IsEntireLocation               BIT,
				 @CurDateUtc                DATETIME=GETUTCDATE(),
				 @StartDate                 DATETIME,
				 @EndDate                   DATETIME,
				 @MaxRefundableAmount DECIMAL(17, 2),
--@ReservationPaymentId            INT,
--@PaymentGuid             VARCHAR(50),
				 @RefundId                       INT

		   DECLARE @tblOutput TABLE([RefundId] INT)
--------------------------  check if there exists a cancelled reservation. ------------------
		   IF NOT EXISTS
		   (
			  SELECT 1
			  FROM [Reservation]
			  WHERE [ReservationId] = @ReservationId
				   AND [DeletedDate] IS NOT NULL
		   )
			  BEGIN
				 SET @MsgType='ERROR'
				 SET @MsgText='Reservation not found for refund process. Please make sure the provided reservation is cancelled.'
				 RETURN
			  END
------------------------------- Assign variables --------------------------------------------
		   SELECT @GroupId=[R].[GroupId],
				@MaxRefundableAmount=CASE
									WHEN DATEDIFF(MINUTE, [R].[CreatedDate], @CurDateUtc) BETWEEN 0 AND(24 * 60)
									THEN [RP].[NetPayAmt]
									ELSE [RP].[ReservationFee]
									END,
				@StartDate=[R].[StartDate],
				@EndDate=[R].[EndDate],
				@IsEntireLocation=[R].[IsEntireLocation],
--@ReservationPaymentId=[RP].[ReservationPaymentId],
--@PaymentGuid=[RP].[PaymentGUID],
				@OrganizationId=CASE
								WHEN ISNULL(@OrganizationId, 0) = 0
								THEN [R].[OrganizationId]
								ELSE @OrganizationId
								END
		   FROM [Reservation] AS [R]
		   LEFT JOIN [ReservationPaymentDetail] AS [RPD] ON [R].[ReservationId] = [RPD].[ReservationId]
		   LEFT JOIN [ReservationPayment] AS [RP] ON [RPD].[ReservationPaymentId] = [RP].[ReservationPaymentId]
											OR [R].[ReservationId] = [RP].[ReservationId]
		   WHERE [R].[ReservationId] = @ReservationId
			    AND [IsPaid] = 1
			    AND [R].[DeletedDate] IS NOT NULL
------------------------------- check if the user is admin or not. --------------------------
		   DECLARE @IsAdmin VARCHAR(100)=
		   (
			  SELECT [dbo].[Fn.AdminUserRole.check](@RequestingUserId, @OrganizationId, 'Name')
		   );

		   IF @IsAdmin <> 'Org_Admin'
			  BEGIN
				 SET @MsgType='ERROR';
				 SET @MsgText='You are not authorized to refund.';
				 RETURN;
			  END;
----------------------- Check if Reservation is outdated (i.e. passed). ---------------------
		   IF @StartDate < @CurDateUtc
			  BEGIN
				 SELECT 'Date Expired: Reservation payment can not be refunded.'
				 RETURN
			  END

-- Either Single OR All
-- the status is refunded
-- and total amount is refunded
		   IF(@SeriesRefund = 0
			 AND ISNULL(@GroupId, '') = '')
			OR @SeriesRefund = 1
			  BEGIN
				 IF @MaxRefundableAmount >= @RefundAmount
					BEGIN
					    BEGIN TRY

						   BEGIN TRANSACTION [Reservation_Refund]

						   INSERT INTO [ReservationPaymentRefund]
						   ([TotalAmount],
						    [MaxRePayment],
						    [ReservationPaymentId],
						    [RefundedBy],
						    [RefundedDate])
						   OUTPUT [inserted].[Id]
								INTO @tblOutput([RefundId])
								SELECT @RefundAmount,
									  @MaxRefundableAmount,
									  @ReservationPaymentGuid,
									  @RequestingUserId,
									  @CurDateUtc

						   SET @RefundId=
						   (
							  SELECT TOP 1 [RefundId]
							  FROM @tblOutput
						   )

						   IF @SeriesRefund = 1
							  BEGIN

								 INSERT INTO [ReservationPaymentRefundDtl]
								 ([RefundId],
								  [ReservationId])
									   SELECT @RefundId,
											[ReservationId]
									   FROM [Reservation]
									   WHERE [GroupId] = @GroupId
										    AND [DeletedDate] IS NOT NULL
							  END
							  ELSE
							  BEGIN

								 INSERT INTO [ReservationPaymentRefundDtl]
								 ([RefundId],
								  [ReservationId])
									   SELECT @RefundId,
											@ReservationId
							  END

						   UPDATE [ReservationPayment]
						   SET
							  [PaymentStatusId]=
						   (
							  SELECT [PaymentStatusId]
							  FROM [PaymentStatus] AS [PS]
							  WHERE [PS].[LookupName] = 'refunded'
						   ),
							  [RefundedAmount]=@RefundAmount
						   WHERE PaymentGUID = @ReservationPaymentGuid
						   COMMIT TRANSACTION [Reservation_Refund]
						   SET @MsgType='OK'
						   SET @MsgText='Reservation refund successful.'
					END TRY
					    BEGIN CATCH
						   ROLLBACK TRANSACTION [Reservation_Refund]
						   SET @MsgType='ERROR'
						   SET @MsgText='Reservation refund unsuccessful.'
					END CATCH
					END
					ELSE
					BEGIN
					    SELECT 'Please provide valid amount. Maximum amount that can be refunded is : ('+CAST(@MaxRefundableAmount AS VARCHAR(10))+')'
					END
			  END
			  ELSE
-- Multiple station but single reservation refund
			  BEGIN
				 SELECT @MaxRefundableAmount=SUM([Amount]) - ISNULL(SUM([RPR].[MaxRePayment]), 0)
				 FROM [Reservation] AS [R]
				 LEFT JOIN [ReservationPaymentRefundDtl] AS [RPRD] ON [R].[ReservationId] = [RPRD].[ReservationId]
				 LEFT JOIN [ReservationPaymentRefund] AS [RPR] ON [RPRD].[RefundId] = [RPR].[Id] AND RPR.[DeletedDate] IS  NULL
				 WHERE([R].[ReservationId] = @ReservationId
					  OR [R].[GroupId] = @GroupId)
					  AND R.[DeletedDate] IS NOT NULL
					 

				 IF @MaxRefundableAmount >= @RefundAmount
					BEGIN
					    INSERT INTO [ReservationPaymentRefund]
					    ([TotalAmount],
						[MaxRePayment],
						[ReservationPaymentId],
						[RefundedBy],
						[RefundedDate])
					    OUTPUT [inserted].[Id]
							 INTO @tblOutput([RefundId])
							 SELECT @RefundAmount,
								   @MaxRefundableAmount,
								   @ReservationPaymentGuid,
								   @RequestingUserId,
								   @CurDateUtc

					    SET @RefundId=
					    (
						   SELECT TOP 1 [RefundId]
						   FROM @tblOutput
					    )

					    INSERT INTO [ReservationPaymentRefundDtl]
					    ([RefundId],
						[ReservationId])
							 SELECT @RefundId,
								   [ReservationId]
							 FROM [Reservation]
							 WHERE([ReservationId] = @ReservationId
								  AND [GroupId] = @GroupId)
								 AND [DeletedDate] IS NOT NULL

					    UPDATE [ReservationPayment]
					    SET
						   [PaymentStatusId]=
					    (
						   SELECT [PaymentStatusId]
						   FROM [PaymentStatus] AS [PS]
						   WHERE [PS].[LookupName] = 'partiallyrefunded'
					    ),
						   [RefundedAmount]=@RefundAmount
					    WHERE PaymentGuid = @ReservationPaymentGuid
					END
					ELSE
					BEGIN
					    SELECT 'Please provide valid amount. Maximum amount that can be refunded is : $'+CAST(@MaxRefundableAmount AS VARCHAR(10))
					END
			  END
	    END
