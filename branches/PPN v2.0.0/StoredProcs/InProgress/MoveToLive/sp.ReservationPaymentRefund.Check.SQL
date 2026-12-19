
-- =============================================
-- Author:		Suraj R. Shrestha
-- Create date: 
-- Description:	Reservation refund for cancelled reservation.
/*
    Test:
    Declare @MsgType varchar(10), @MsgText varchar(200)
    exec [dbo].[sp.ReservationPaymentRefund.Check] 
	   @PaymentGUID = 'E58796EB-74EB-44BA-AE13-B0A869FAF59B',
	   @RefundedAmount = 30,
	   @OrganizationId = 98,
	   @MsgType = @MsgType output,
	   @MsgText = @MsgText output

	   select @MsgType, @MsgText
*/

-- =============================================
ALTER PROCEDURE [dbo].[sp.ReservationPaymentRefund.Check]
(
--@OrganizationId            INT=NULL,
-- @PaymentGUID       VARCHAR(50)=NULL,
-- @RefundAmount NUMERIC(14, 2)=0,
-- @MsgType           VARCHAR(10)=NULL OUTPUT,
-- @MsgText          VARCHAR(200)=NULL OUTPUT
@ReservationPaymentId         BIGINT,
@RefundAmount         DECIMAL(17, 2),
@IsValid bit = 0 output
)
AS
	    BEGIN
		   SET NOCOUNT ON;

		   SELECT @IsValid = CASE
				    WHEN SUM([RP].[NetPayAmt]) - (ISNULL(SUM([RPR].[TotalAmount]), 0) + @RefundAmount) >= 0
				    THEN CAST(1 AS BIT)
				    ELSE CAST(0 AS BIT)
				    END 
		   FROM [ReservationPayment] AS [RP]
		   LEFT JOIN [ReservationPaymentRefund] AS [RPR] ON [RP].[ReservationPaymentId] = [RPR].[ReservationPaymentId] AND RPR.DeletedDate IS NULL
		   WHERE [RP].[ReservationPaymentId] = @ReservationPaymentId

--		   DECLARE @ActualAmount            NUMERIC(12, 2),
--				 @PaymentMethodSystemName    VARCHAR(20),
--				 @IsSettled                          BIT,
--				 @ReservationPaymentId               INT
--		   IF ISNULL(@PaymentGUID, '') <> ''
--			  BEGIN
--				 SELECT @ReservationPaymentId=[ReservationPaymentId],
--					   @PaymentMethodSystemName=[PaymentMethodSystemName],
--					   @IsSettled=[IsSettled]
--				 FROM [dbo].[ReservationPayment]
--				 WHERE [PaymentGUID] = @PaymentGUID;
--			  END;
--		   IF ISNULL(@PaymentGUID, '') = ''
--			 AND ISNULL(@ReservationPaymentId, 0) = 0
--			  BEGIN
--				 RETURN;
--			  END
--		   IF @IsSettled = 1
--			  BEGIN
--				 SET @MsgType='OK'
--				 SET @MsgText='OK'
--				 RETURN;
--			  END;
----====	
--		   IF @PaymentMethodSystemName = 'creditcard' OR @PaymentMethodSystemName = 'credit card'
--			  BEGIN
--				 SET @ActualAmount=
--				 (
--					SELECT SUM((CASE
--								 WHEN [RP].[PaymentMethodSystemName] = 'creditcard' OR [RP].[PaymentMethodSystemName] = 'credit card'
--								 THEN(ISNULL([RP].[CheckoutPrice], 0) - ISNULL([RP].[TransactionFee], 0) - ISNULL([RP].[CreditCardFee], 0) + ISNULL([RP].
--								 [OrgCommission], 0) - ISNULL([RP].[RefundedAmount], 0.00))
--								 ELSE(ISNULL([RP].[OrgCommission], 0) - ISNULL([RP].[TransactionFee], 0))
--								 END))
--					FROM [dbo].[ReservationPayment] AS [RP] WITH (NOLOCK)
--					INNER JOIN [dbo].[Reservation] AS [R] WITH (NOLOCK) ON [RP].[ReservationId] = [R].[ReservationId]
--					INNER JOIN [dbo].[PaymentStatus] AS [PS] WITH (NOLOCK) ON [RP].[PaymentStatusId] = [PS].[PaymentStatusId]
--					WHERE [R].[OrganizationId] = @OrganizationId
--						 AND [PS].[LookupName] IN('paid', 'partiallyrefunded')
--						AND ISNULL([RP].[IsSettled], 0) <> 1
--				 );
--				 IF @ActualAmount >= @RefundAmount
--					BEGIN
--					    SET @MsgType='OK'
--					    SET @MsgText='OK'
--					END;
--					ELSE
--					BEGIN
--					    SET @MsgType='ERROR'
--					    SET @MsgText='You do not have sufficient amount to refund'
--					END;
--			  END;
--			  ELSE
--			  BEGIN
--				 SET @MsgType='ERROR'
--				 SET @MsgText='You can''t refund amount for cash/check payment'
--			  END;
	    END
