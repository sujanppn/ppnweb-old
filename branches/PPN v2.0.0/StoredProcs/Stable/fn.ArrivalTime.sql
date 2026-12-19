/* THIS FUNCTION IS USED TO CONVERT MINUTE (GIVEN IN INTEGER) TO THE CHARECTER 
EXAMPLE : IF 90 IS GIVEN THEN RETURN VALUE IS 1 HOURS 30 MINUTE BEFORE, IF 30 IS GIVENT THEN RETURN VALUE IS 30 MINUTE BEFORE

This function is used to calculate upto 24 hour.

@Created By: Manoj Kumar Shrestha
Created Date: 25-Nov-20015
Test:
	SELECT [dbo].[fn.ArrivalTime] (60)

*/
CREATE FUNCTION [dbo].[fn.ArrivalTime]
(
	@ArrivalTime INT
) RETURNS VARCHAR(100) AS
BEGIN
	DECLARE @TimeInChar VARCHAR(100);
	DECLARE @vHour INT, @vMinute INT;
	
	IF @ArrivalTime = 0
		SET @TimeInChar = 'No Arrival Time'
	ELSE
	BEGIN
		-- CONVERTING MINUTE INTO HOUR
		SET @vHour = @ArrivalTime/ 60
		
		-- calculating remainder minute
		SET @vMinute = @ArrivalTime%60
		
		IF @vHour = 0
			SET @TimeInChar = CAST(@vMinute AS VARCHAR)+ ' Minutes before'
		ELSE IF @vMinute = 0 
			SET @TimeInChar = CAST(@vHour AS VARCHAR)+ ' Hours before'
		ELSE
			SET @TimeInChar = CAST(@vHour AS VARCHAR)+ ' Hours ' + CAST(@vMinute AS VARCHAR)+ ' Minutes before'
	END;
	
	RETURN (@TimeInChar);
	 
END;
