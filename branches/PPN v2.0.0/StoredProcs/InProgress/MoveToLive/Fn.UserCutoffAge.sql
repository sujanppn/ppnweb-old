/* THIS FUNCTION IS USED TO CALCULATE THE AGE BASED ON cut off month day provided
@Created By: Manoj Kumar Shrestha
Created Date: 12-Mar-2019 

Test: 
--DECLARE @Age INT
SELECT  [dbo].[Fn.UserCutoffAge] (335,6,1)

SELECT BirthDate 
	FROM 
		[dbo].[UserProfile] 
	WHERE 
		UserId =335;
	

-- @Age Age
	
@Updated By :
Updated Date :
Changed Remarks :
*/


ALTER FUNCTION [dbo].[Fn.UserCutoffAge]
(
	@UserId INT
	,@CutoffMonth INT = NULL
	,@CutoffDay	INT = NULL
)
RETURNS INT
AS
BEGIN
	DECLARE @BirthDate DATE,  @Age INT;
	-- SELECTING BIRTH DATE OF USER
	SELECT @BirthDate = BirthDate 
	FROM 
		[dbo].[UserProfile] 
	WHERE 
		UserId = @UserId;
		
	DECLARE @BirthDay INT, @BirthMonth INT, @BirthYear INT;
	DECLARE @MonthDay VARCHAR(4), @CutoffMonthDay VARCHAR(4),@CurMonthDay VARCHAR(4);
	
	IF ISNULL(CONVERT(VARCHAR(20),@BirthDate,101),'') <> ''
	BEGIN
		SELECT @BirthDay = DATEPART(DD, @BirthDate);
		SELECT @BirthMonth = DATEPART(MM, @BirthDate);
		SELECT @BirthYear = DATEPART(YYYY, @BirthDate);
		
		SET @MonthDay = RIGHT('0'+CAST(@BirthMonth AS VARCHAR(2)),2) + RIGHT('0'+CAST(@BirthDay AS VARCHAR(2)),2); 
		SET @CurMonthDay = RIGHT('0'+CAST(MONTH(GetUTCDate()) AS VARCHAR(2)),2) + RIGHT('0'+CAST(MONTH(GetUTCDate()) AS VARCHAR(2)),2);
		
		IF @CutoffMonth IS NOT NULL AND @CutoffDay IS NOT NULL
		BEGIN
			SET @CutoffMonthDay = RIGHT('0'+CAST(@CutoffMonth AS VARCHAR(2)),2) + RIGHT('0'+CAST(@CutoffDay AS VARCHAR(2)),2);
			
			
			IF CAST(@MonthDay AS INT) >= CAST(@CutoffMonthDay AS INT) AND CAST(@CurMonthDay AS INT) < CAST(@CutoffMonthDay AS INT)
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear - 1
			END;
			ELSE IF CAST(@MonthDay AS INT) >= CAST(@CutoffMonthDay AS INT) AND CAST(@CurMonthDay AS INT) >= CAST(@CutoffMonthDay AS INT)
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear
			END;
			ELSE IF CAST(@MonthDay AS INT) < CAST(@CutoffMonthDay AS INT) AND CAST(@CurMonthDay AS INT) < CAST(@CutoffMonthDay AS INT)
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear
			END;
			ELSE IF CAST(@MonthDay AS INT) < CAST(@CutoffMonthDay AS INT) AND CAST(@CurMonthDay AS INT) >= CAST(@CutoffMonthDay AS INT)
			BEGIN
				SET @Age = Year(GetUTCDate()) - @BirthYear + 1
			END;
			
			/*IF CAST(@MonthDay AS INT) >= CAST(@CutoffMonthDay AS INT)
			BEGIN
				SET @Age = Year(GetDate()) - @BirthYear - 1
			END;
			ELSE
			BEGIN
				SET @Age = Year(GetDate()) - @BirthYear
			END;*/
		END;
		ELSE
		BEGIN
			SET @Age = 0 ;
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