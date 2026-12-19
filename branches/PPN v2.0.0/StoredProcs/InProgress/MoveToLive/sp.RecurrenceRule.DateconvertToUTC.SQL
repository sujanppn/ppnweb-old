/* Convert RecurrenceRule's UNTIL datetime into UTC datetime using time from EndDate
Created by:      Manoj Kumar Shrestha
Created Date:    31-May-2016

Test: 
DECLARE @ConvertedRecurrenceRule VARCHAR(1000)
EXEC [dbo].[sp.RecurrenceRule.DateconvertToUTC]
	@EndDate = GETDATE()
	,@EventTimeZone = 'Central Standard Time'
	,@RecurrenceRule = 'FREQ=DAILY;UNTIL=20150705T181500Z'
	,@ConvertedRecurrenceRule = @ConvertedRecurrenceRule OUTPUT
	
	SELECT @ConvertedRecurrenceRule AS ConvertedRecurrenceRule
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.RecurrenceRule.DateconvertToUTC]
(
	@EndDate DATETIME = NULL
	,@EventTimeZone VARCHAR(100) = NULL
	,@RecurrenceRule VARCHAR(1000) = NULL
	,@ConvertedRecurrenceRule VARCHAR(1000) = NULL OUTPUT
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @RecurrenceDate VARCHAR(12), @EndTime VARCHAR(10), @ActDate DATETIME, @ActDateUTC DATETIME, @StartPos INT;
	
	
	IF ISNULL(CHARINDEX('UNTIL',@recurrenceRule),0) <> 0
	BEGIN
		-- Selecting Date only from Recurrence Rule
		SET @RecurrenceDate = SUBSTRING(@recurrenceRule,CHARINDEX('UNTIL',@recurrenceRule)+6,8)
		
		-- Selecting Time Only from EndDate 
		SET @EndTime =  convert(VARCHAR(8), @EndDate ,108)
		
		-- SELECTING datetime combining both from above
		SET @ActDate = @RecurrenceDate + ' ' + @EndTime
		
		-- Converting datetime into UTC datetime
		SET @ActDateUTC = [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier](@EventTimeZone,@ActDate) 
		
		-- Selecting datepart only from converted date
		SET @RecurrenceDate = CONVERT(VARCHAR,@ActDateUTC, 112)
		
		-- Selecting Time only from converted date
		SET @EndTime= 'T'+REPLACE(CONVERT(VARCHAR,@ActDateUTC, 108),':','')+'Z';
		
		SET @StartPos = CHARINDEX('UNTIL',@recurrenceRule);
		
		-- RecurrenceRule with converted UTC datetime
		SET @ConvertedRecurrenceRule =  SUBSTRING(@recurrenceRule,0,CHARINDEX('UNTIL',@recurrenceRule)+6) + @RecurrenceDate + @EndTime ;
		
		SET @ConvertedRecurrenceRule = @ConvertedRecurrenceRule + SUBSTRING(@recurrenceRule, (CASE WHEN CHARINDEX(';',@recurrenceRule, @StartPos) = 0 THEN LEN(@recurrenceRule) ELSE CHARINDEX(';',@recurrenceRule, @StartPos) END) ,LEN(@recurrenceRule));
		
	END;
	ELSE
		--same as input recurrenceRule
		SET @ConvertedRecurrenceRule = @RecurrenceRule;
		
	
	

END;