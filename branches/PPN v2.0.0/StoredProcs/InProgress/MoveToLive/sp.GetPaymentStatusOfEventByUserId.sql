
/*
@Created By: Amrit Nepal
Created Date: January 15, 2020
Description: Get the payment status of any particular event of any user

Test: 
EXEC [dbo].[sp.GetPaymentStatusOfEventByUserId]
	@UserId = 3244,
	@EventMetaId = 90054,
	@PaymentStatusName = ''

*/

CREATE PROCEDURE [dbo].[sp.GetPaymentStatusOfEventByUserId]
(
	@UserId INT
	,@EventMetaId INT
	,@PaymentStatusName VARCHAR(100) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @PaymentStatusName = 'No Result'

	IF((SELECT FeeAmount FROM EventMeta WHERE EventMetaId = @EventMetaId) > 0)
	BEGIN
		SET @PaymentStatusName = (SELECT PS.PaymentStatusName FROM EventPayment EP
		INNER JOIN PaymentStatus PS
		ON EP.PaymentStatusId = PS.PaymentStatusId
		WHERE EventMetaId = @EventMetaId AND PaidBy = @UserId)
		RETURN;
	END
	ELSE
	BEGIN
		SET @PaymentStatusName = 'No Event Fees'
		RETURN;
	END

	
END;

