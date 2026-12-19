/*
CALCULATE PLAYER EVALUATION TOTAL FOR AN EVENT
@AUTHOR :ANJANA
*/
/*
	
		
	SELECT [dbo].[Fn.CalculatePlayerEvaluationTotal] (8,2,4);
*/
ALTER FUNCTION [dbo].[Fn.CalculatePlayerEvaluationTotal]
(
	@Best DECIMAL(5,2),
	@Worst DECIMAL(5,2),
	@Obtained NUMERIC(5,2)
)
RETURNS DECIMAL(5,2)
AS
BEGIN
	/*DECLARE @tempTotal DECIMAL = CAST((ISNULL(@Best,0) - ISNULL(@Worst,0)) AS DECIMAL);
	DECLARE @percentage DECIMAL (5,2) = 0
	
	
	
	IF (ISNULL(@Best,0) = ISNULL(@Worst,0))
		SET @percentage = 0 
	ELSE IF (ISNULL(@Best,0)  > ISNULL(@Worst,0))
		IF @
		SET @percentage = ROUND(((@tempTotal - @Obtained) / @tempTotal) * 100, 2)
	ELSE IF (ISNULL(@Worst,0) > ISNULL(@Best,0) )
		SET @percentage = ROUND(100 - (((@tempTotal - @Obtained) / @tempTotal) * 100), 2)

	RETURN @percentage*/
	
	DECLARE @ScoreRange DECIMAL(5,2) ;
	DECLARE @percentage DECIMAL (5,2) = 0
	
	IF ISNULL(@Obtained,0) = 0
	BEGIN
		SET @percentage = 0
	END;
	ELSE
	BEGIN
		IF @Best IS NULL OR @Worst IS NULL 
			SET @percentage = 0
		ELSE
		BEGIN
			IF @Best = @Worst
				SET @percentage = 0
			ELSE IF @Best > @Worst
			BEGIN
				SET @ScoreRange = @Best - @Worst
				SET @percentage = ROUND(((@ScoreRange - (@Best - @Obtained ))/@ScoreRange ) * 100, 2);				
			END;
			ELSE IF @Best < @Worst
			BEGIN
				SET @ScoreRange = @Worst - @Best
				SET @percentage =  ROUND(((@ScoreRange - (@Obtained - @Best))/@ScoreRange ) * 100, 2);		
			END;
		END;
	
	END;
	
	RETURN @percentage;
END;

