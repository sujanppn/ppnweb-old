

/* THIS PROCEDURE IS USED TO CALCULATE THE AGE BASED ON SPORTS
@Created By: Manoj Kumar Shrestha
Created Date: 07-APR-2015 

Test: 
DECLARE @Age INT
Exec [dbo].[sp.AgeCalculator]
	@BirthDate =  '4/7/2010'   --CAST('7/7/2010' AS DATETIME)
	,@SportsId = 1
	,@Age =@Age OUTPUT

SELECT @Age Age
	
@Updated By :
Updated Date :
Changed Remarks :
*/


ALTER PROCEDURE [dbo].[sp.AgeCalculator]
(
	@BirthDate DATE
	,@SportsId INT
	,@Age INT OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @BirthDay INT, @BirthMonth INT, @BirthYear INT;
	DECLARE @MonthDay VARCHAR(4),@CurMonthDay VARCHAR(4);
	
	SELECT @BirthDay = DATEPART(DD, @BirthDate);
	SELECT @BirthMonth = DATEPART(MM, @BirthDate);
	SELECT @BirthYear = DATEPART(YYYY, @BirthDate);
	
	SET @MonthDay = RIGHT('0'+CAST(@BirthMonth AS VARCHAR(2)),2) + RIGHT('0'+CAST(@BirthDay AS VARCHAR(2)),2); 
	SET @CurMonthDay = RIGHT('0'+CAST(MONTH(GetUTCDate()) AS VARCHAR(2)),2) + RIGHT('0'+CAST(MONTH(GetUTCDate()) AS VARCHAR(2)),2);
			
	-- FOR BASEBALL
	IF EXISTS (SELECT SportsId FROM [dbo].[SportsType] WITH (NOLOCK)
							WHERE SportsId = @SportsId
							AND DefSportsId IN ('baseball','softball'))
		BEGIN	
			-- FOR BASEBALL 'MAR-01' IS THE BASE MONTH DAY TO CALCULATE THE AGE 
			IF CAST(@MonthDay AS INT) > 430 AND CAST(@CurMonthDay AS INT) <= 430
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear - 1
			END;
			ELSE IF CAST(@MonthDay AS INT) > 430 AND CAST(@CurMonthDay AS INT) > 430
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear
			END;
			ELSE IF CAST(@MonthDay AS INT) <= 430 AND CAST(@CurMonthDay AS INT) <= 430
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear
			END;
			ELSE IF CAST(@MonthDay AS INT) <= 430 AND CAST(@CurMonthDay AS INT) > 430
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear + 1
			END;
			
			
			
			--SELECT @Age = DATEDIFF(YEAR,@BirthDate,CAST(('4/30/'+CAST(YEAR(GETDATE()) AS VARCHAR(5))) AS DATETIME) )
		END;
	ELSE IF EXISTS (SELECT SportsId FROM [dbo].[SportsType] WITH (NOLOCK)
							WHERE SportsId = @SportsId
							AND DefSportsId = 'soccer')
		BEGIN	
			-- FOR SOCCER 'JAN-01' IS THE BASE MONTH DAY TO CALCULATE THE AGE 
			IF CAST(@MonthDay AS INT) > 101 AND CAST(@CurMonthDay AS INT) <= 101
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear - 1
			END;
			ELSE IF CAST(@MonthDay AS INT) > 101 AND CAST(@CurMonthDay AS INT) > 101
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear
			END;
			ELSE IF CAST(@MonthDay AS INT) <= 101 AND CAST(@CurMonthDay AS INT) <= 101
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear
			END;
			ELSE IF CAST(@MonthDay AS INT) <= 101 AND CAST(@CurMonthDay AS INT) > 101
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear + 1
			END;
			
			
			--SELECT @Age = DATEDIFF(YEAR,@BirthDate,CAST(('4/30/'+CAST(YEAR(GETDATE()) AS VARCHAR(5))) AS DATETIME) )
		END;
	ELSE
		BEGIN
			SET @Age = Year(GetDate()) - @BirthYear
		END;

END;




