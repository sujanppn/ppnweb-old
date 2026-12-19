

/* Convert RecurrenceRule's UNTIL datetime into Local datetime 
Created by:      Manoj Kumar Shrestha
Created Date:    31-May-2016

Test:
	
	SELECT [dbo].[Fn.RecurrenceRule.GetinLocalTime] ('Central Standard Time','Nepal Standard Time', 'FREQ=DAILY;UNTIL=20150705T181500Z')
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.RecurrenceRule.GetinLocalTime]
(
	@EventTimeZone VARCHAR(100) = NULL
	,@UserTimeZone VARCHAR(100) = NULL
	,@RecurrenceRule VARCHAR(1000) = NULL
) RETURNS VARCHAR(1000)
AS

BEGIN
	DECLARE @RecurrenceDate VARCHAR(12), @EndTime VARCHAR(10), @ActDate DATETIME, @ActDateLocal DATETIME, @StartPos INT;
	DECLARE @ConvertedRecurrenceRule AS VARCHAR(1000)
	
	
	IF ISNULL(CHARINDEX('UNTIL',@recurrenceRule),0) <> 0
	BEGIN
		-- Selecting Date only from Recurrence Rule
		SET @RecurrenceDate = SUBSTRING(@recurrenceRule,CHARINDEX('UNTIL',@recurrenceRule)+6,8)
		
		-- Selecting Time Only from EndDate 
		SET @EndTime = SUBSTRING(@recurrenceRule,CHARINDEX('UNTIL',@recurrenceRule)+15,2) + ':' 
						+ SUBSTRING(@recurrenceRule,CHARINDEX('UNTIL',@recurrenceRule)+17,2) + ':' 
						+ SUBSTRING(@recurrenceRule,CHARINDEX('UNTIL',@recurrenceRule)+19,2)
		--SET @EndTime =  convert(VARCHAR(8), @EndDate ,108)
		
		-- SELECTING datetime combining both from above
		SET @ActDate = @RecurrenceDate + ' ' + @EndTime
		
		-- Converting datetime FROM UTC to Event TimeZone
		SET @ActDateLocal = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertUtcToLocalByTimezoneIdentifier](@EventTimeZone,@ActDate) 
		
		
		-- Converting datetime according to User TimeZone TO UTC
		SET @ActDateLocal = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@UserTimeZone,@ActDateLocal) 
		
		-- Selecting datepart only from converted date
		SET @RecurrenceDate = CONVERT(VARCHAR,@ActDateLocal, 112)
		
		-- Selecting Time only from converted date
		SET @EndTime= 'T'+REPLACE(CONVERT(VARCHAR,@ActDateLocal, 108),':','')+'Z';
		
		SET @StartPos = CHARINDEX('UNTIL',@recurrenceRule);

		-- RecurrenceRule with converted UTC datetime
		SET @ConvertedRecurrenceRule =  SUBSTRING(@recurrenceRule,0,CHARINDEX('UNTIL',@recurrenceRule)+6) + @RecurrenceDate + @EndTime ;

		SET @ConvertedRecurrenceRule = @ConvertedRecurrenceRule + SUBSTRING(@recurrenceRule, (CASE WHEN CHARINDEX(';',@recurrenceRule, @StartPos) = 0 THEN LEN(@recurrenceRule) ELSE CHARINDEX(';',@recurrenceRule, @StartPos) END) ,LEN(@recurrenceRule));	
		
	END;
	ELSE
		--same as input recurrenceRule
		SET @ConvertedRecurrenceRule = @RecurrenceRule;
		
	
	RETURN @ConvertedRecurrenceRule

END;
