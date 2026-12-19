

/*THIS FUNCTION IS USED GET PPN transaction fee of the event
@Created By: Manoj Kumar Shrestha
Created Date: 27-Sep-2016
Test:

	
	SELECT [dbo].[fn.EventfeeForPPN.Get] 
	(
		2
		,500
	) TransactionFee;
	
*/

/*
Updated By:  
Change Log Date: 
Desc: 
*/

ALTER FUNCTION [dbo].[fn.EventfeeForPPN.Get]
(
	@FeeAmount NUMERIC(15,2)  = 0
)
RETURNS NUMERIC(15,2)  
AS
BEGIN
	
	DECLARE @TransactionFee NUMERIC(15,2) ;
	
	IF ISNULL(@FeeAmount,0) = 0
		SET @TransactionFee = 0
	ELSE
	BEGIN
	
		SELECT @TransactionFee = TransactionFee
		FROM
			[dbo].[PPNTransactionFee]
		WHERE
			UpToCost = (SELECT Min(UpToCost) FROM
											[dbo].[PPNTransactionFee]
										WHERE
											UpToCost >= @FeeAmount);
		IF @TransactionFee IS NULL
		BEGIN
			SELECT @TransactionFee = TransactionFee
			FROM
				[dbo].[PPNTransactionFee]
			WHERE
				UpToCost = (SELECT Max(UpToCost) FROM
												[dbo].[PPNTransactionFee]
											WHERE
												UpToCost < @FeeAmount)
		END;
	END;
	
	
	RETURN (ISNULL(@TransactionFee,0.00));
END; 




