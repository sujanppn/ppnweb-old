
/* Convert ALL exception DATETIME  into LOCAL datetime
Created by:      Manoj Kumar Shrestha
Created Date:    06-Jun-2016

Test:
	
	SELECT [dbo].[Fn.AllException.GetUTCToLocal] ('Nepal Standard Time', '20160706T184500Z;20160704T184500Z;20160705T184500Z;20160703T184500Z;20160708T184500Z;20160709T184500Z;')
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.AllException.GetUTCToLocal]
(
	@UserTimeZone VARCHAR(100) = NULL
	,@RecurrenceException VARCHAR(1000) = NULL
) RETURNS VARCHAR(1000)
AS
BEGIN
	DECLARE @TotException INT, @LoopCnt INT = 0,@LastException VARCHAR(30);
	DECLARE @ExceptionResult VARCHAR(1000) = ''
	DECLARE @DateOnly VARCHAR(10), @TimeOnly VARCHAR(8), @FullDate DATETIME
	
	IF ISNULL(@RecurrenceException,'') <> ''
	BEGIN
		--CHECKING NUMBER OF EXCEPTION
		SET @TotException = LEN(@RecurrenceException+'~') - LEN(REPLACE(@RecurrenceException,';','')+'~');
		
		WHILE @LoopCnt < @TotException
		BEGIN
			-- GET THE LAST EXCEPTION ONLY
			SET @LastException = SUBSTRING(@RecurrenceException, (@LoopCnt * 17) + 1, 16);
			
			-- GET DATE PART ONLY FROM LastException
			SET @DateOnly = SUBSTRING(@LastException,1,8)
			
			-- GET TIME PART ONLY FROM LastException in 'HH:MI:SS' Format
			SET @TimeOnly = SUBSTRING(@LastException,10,2) + ':'
							+ SUBSTRING(@LastException,12,2) + ':'
							+ SUBSTRING(@LastException,14,2) ;
			
			SET @FullDate = @DateOnly + ' ' + @TimeOnly;
			
			-- convert datetime in to UTC datetime
			SET @FullDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@UserTimeZone,@FullDate);
			
			-- Selecting datepart only from converted date IN 'yyyymmdd' format
			SET @DateOnly = CONVERT(VARCHAR,@FullDate, 112)
			
			-- Selecting Time only from converted date in 'HH24MiSS' FORMAT
			SET @TimeOnly = 'T' + REPLACE(CONVERT(VARCHAR,@FullDate, 108),':','') + 'Z';
			
			SET @ExceptionResult = @ExceptionResult + @DateOnly + @TimeOnly + ';' ;
			
			SET @LoopCnt = @LoopCnt + 1
		END;
		
		SET @RecurrenceException = @ExceptionResult
	END;

	RETURN (@RecurrenceException);

END;