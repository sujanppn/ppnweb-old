/****** Object:  UserDefinedFunction [dbo].[fn.GetStationFeeDetails]    Script Date: 6/22/2017 5:25:03 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
ALTER FUNCTION [dbo].[fn.GetStationFeeDetails]
(
	@StationId int,
	@StartDate datetime,
	@EndDate datetime,
	@NoOfReservations int
)
RETURNS @feeTable table(
    StationId int,
    ReservationFee decimal(17, 2),
    TransactionFee decimal(17, 2),
    CreditCardFee	decimal(17, 2),
    NetPaymentAmount decimal(17, 2),
    TotalAmount decimal (17, 2)
)
AS
BEGIN
	-- Declare the return variable here
	Declare @ReservationFee decimal(17, 2), @TransactionFee decimal(17, 2),
	@CreditCardFee decimal(17, 2), @TotalAmount decimal(17, 2), @NetPayment decimal(17, 2)

	Select @ReservationFee = FeePerThirtyMinutes * (DateDiff(Minute, @StartDate, @EndDate) / 30) 
	from Station where StationId = @StationId

	SET @TransactionFee = [dbo].[fn.EventfeeForPPN.Get](@ReservationFee * @NoOfReservations)
	SET @CreditCardFee = (((@ReservationFee * @NoOfReservations) + @TransactionFee) * 0.035) + 0.30
	SET @NetPayment = @ReservationFee * @NoOfReservations
	SET @TotalAmount = (@ReservationFee * @NoOfReservations) + @TransactionFee + @CreditCardFee

	insert into @feeTable(StationId, ReservationFee, TransactionFee, CreditCardFee, TotalAmount)
	   Select @StationId, @ReservationFee, @TransactionFee, @CreditCardFee, @TotalAmount

    Return
END