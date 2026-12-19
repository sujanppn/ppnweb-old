/* THIS FUNCTION IS USED TO CALCULATE THE AGE BASED ON SPORTS
@Created By: Manoj Kumar Shrestha
Created Date: 07-APR-2015 

Test: 
--DECLARE @Age INT
SELECT  [dbo].[Fn.UserAge] (335,2)
	

-- @Age Age
	
@Updated By :
Updated Date :
Changed Remarks :
*/


ALTER FUNCTION [dbo].[Fn.UserAge]
(
	@UserId INT
	,@SportsId INT = NULL
)
RETURNS INT
AS
BEGIN
	DECLARE @BirthDate DATE, @V_SportsId INT, @Age INT;
	-- SELECTING BIRTH DATE OF USER
	SELECT @BirthDate = BirthDate 
	FROM 
		[dbo].[UserProfile] 
	WHERE 
		UserId = @UserId;
	
	
	-- IF SPORTSID IS NOT GIVEN TAKE DEFAULT THE BASEBALL AS SPORT
	IF ISNULL(@SportsId ,0) =0
		BEGIN
			SET @v_SportsId = 1;
		END
	ELSE
		BEGIN
			SET @V_SportsId = @SportsId;
		END
		
	DECLARE @BirthDay INT, @BirthMonth INT, @BirthYear INT;
	DECLARE @MonthDay VARCHAR(4),@CurMonthDay VARCHAR(4);
	
	IF ISNULL(CONVERT(VARCHAR(20),@BirthDate,101),'') <> ''
		BEGIN
			SELECT @BirthDay = DATEPART(DD, @BirthDate);
			SELECT @BirthMonth = DATEPART(MM, @BirthDate);
			SELECT @BirthYear = DATEPART(YYYY, @BirthDate);
			
			SET @MonthDay = RIGHT('0'+CAST(@BirthMonth AS VARCHAR(2)),2) + RIGHT('0'+CAST(@BirthDay AS VARCHAR(2)),2); 
			SET @CurMonthDay = RIGHT('0'+CAST(MONTH(GetUTCDate()) AS VARCHAR(2)),2) + RIGHT('0'+CAST(MONTH(GetUTCDate()) AS VARCHAR(2)),2);
			-- FOR BASEBALL
			IF @V_SportsId = (Select SportsId FROM [dbo].[SportsType] WITH (NOLOCK) WHERE DefSportsId = 'baseball')
				BEGIN
					-- FOR BASEBALL 'Apr-30' IS THE BASE MONTH DAY TO CALCULATE THE AGE 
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
			ELSE
				BEGIN
					--SET @Age =datediff(cast(GetDate() as date),) @BirthDate
					IF MONTH(GETUTCDATE()) > @BirthMonth
						SET @Age = Year(GETUTCDATE()) - @BirthYear
					ELSE IF MONTH(GETUTCDATE()) < @BirthMonth
					BEGIN
						SET @Age = Year(GETUTCDATE()) - @BirthYear - 1
					END;
					ELSE IF MONTH(GETUTCDATE()) = @BirthMonth
					BEGIN
						IF DAY(GETUTCDATE()) >= @BirthDay
							SET @Age = Year(GETUTCDATE()) - @BirthYear;
						ELSE IF DAY(GETUTCDATE()) < @BirthDay
							SET @Age = Year(GETUTCDATE()) - @BirthYear - 1
					END;
				END;
		END;
	ELSE
		BEGIN
			SET @Age = 0 ;
		END;
		
	IF SIGN(@Age) = -1
		BEGIN
			SET @Age = 0
		END;
	RETURN (@Age);

END;