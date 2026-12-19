
/* Convert last exception into UTC datetime
Created by:      Manoj Kumar Shrestha
Created Date:    06-Jun-2016

Test:
	
	SELECT [dbo].[Fn.LastException.GetLocalToUTC] ('Nepal Standard Time', '20160706T184500Z;20160704T184500Z;20160705T184500Z;20160703T184500Z;20160708T184500Z;20160709T184500Z;')
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.LastException.GetLocalToUTC]
(
	@UserTimeZone VARCHAR(100) = NULL
	,@RecurrenceException VARCHAR(1000) = NULL
) RETURNS VARCHAR(1000)
AS
BEGIN
	DECLARE @TotException INT, @LastException VARCHAR(30);
	DECLARE @DateOnly VARCHAR(10), @TimeOnly VARCHAR(8), @FullDate DATETIME
	
	IF ISNULL(@RecurrenceException,'') <> ''
	BEGIN
		--CHECKING NUMBER OF EXCEPTION
		SET @TotException = LEN(@RecurrenceException+'~') - LEN(REPLACE(@RecurrenceException,';','')+'~');
		
		-- GET THE LAST EXCEPTION ONLY
		SET @LastException = SUBSTRING(@RecurrenceException, ((@TotException - 1) * 17) + 1, 16);
		
		-- GET DATE PART ONLY FROM LastException
		SET @DateOnly = SUBSTRING(@LastException,1,8)
		
		-- GET TIME PART ONLY FROM LastException in 'HH:MI:SS' Format
		SET @TimeOnly = SUBSTRING(@LastException,10,2) + ':'
						+ SUBSTRING(@LastException,12,2) + ':'
						+ SUBSTRING(@LastException,14,2) ;
		
		SET @FullDate = @DateOnly + ' ' + @TimeOnly;
		
		-- convert datetime in to UTC datetime
		SET @FullDate = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@UserTimeZone,@FullDate);
		
		-- Selecting datepart only from converted date IN 'yyyymmdd' format
		SET @DateOnly = CONVERT(VARCHAR,@FullDate, 112)
		
		-- Selecting Time only from converted date in 'HH24MiSS' FORMAT
		SET @TimeOnly = 'T' + REPLACE(CONVERT(VARCHAR,@FullDate, 108),':','') + 'Z';
		
		SET @RecurrenceException =SUBSTRING(@RecurrenceException,1, ((@TotException - 1) * 17)) + @DateOnly + @TimeOnly + ';' ;
	
	END;
	
	RETURN @RecurrenceException;
	
	
END;