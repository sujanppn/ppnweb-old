/* GET Current period start date or current period END DATE
Created by:    	Manoj Kumar Shrestha
Created Date:   06-Jul-2017
Desc:           To Get Data From [dbo].[OrgMembershipRegistration] 
Test: 
SELECT [dbo].[Fn.CurrentPeriod.Get] (292, 'START');

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER FUNCTION [dbo].[Fn.CurrentPeriod.Get]
(
	@OrgMembershipRegistrationId INT
	,@ReturnDateOf VARCHAR(20) = 'START'		-- 'START' RETURNS START DATE OF PERIOD, 'END' RETURNS END DATE OF PERIOD
)
RETURNS DATE
AS
BEGIN
	DECLARE @CurDate DATE = GETUTCDATE(), @EffectiveDate DATE, @EffectiveToDate DATE
	,@EffectiveYear INT , @EffectiveMMDD VARCHAR(4), @CurYear INT , @CurMMDD VARCHAR(4), @EffectiveToMMDD VARCHAR(4)
	,@RunningYear INT, @NewPeriodFrom DATE, @NewPeriodTo DATE,@ReturnPeriod DATE

	SELECT @EffectiveDate = EffectiveDate, @EffectiveToDate = EffectiveToDate  
	FROM 
		OrgMembershipRegistration 
	WHERE 
		OrgMembershipRegistrationId = @OrgMembershipRegistrationId;

	SET @EffectiveYear = YEAR(@EffectiveDate);
	SET @EffectiveMMDD = FORMAT(MONTH(@EffectiveDate),'00') + FORMAT(DAY(@EffectiveDate),'00');
	SET @EffectiveToMMDD = FORMAT(MONTH(@EffectiveToDate),'00') + FORMAT(DAY(@EffectiveToDate),'00');

	SET @CurYear = YEAR(@CurDate)
	SET @CurMMDD = FORMAT(MONTH(@CurDate),'00') + FORMAT(DAY(@CurDate),'00');

	--SELECT @EffectiveYear, @EffectiveMMDD, @CurYear, @CurMMDD

	-- current month day is greater than Effective to Month day, start new current period using current year
	IF @CurMMDD > @EffectiveToMMDD
	BEGIN
		SET @RunningYear = @CurYear;
	END;
	ELSE
	BEGIN
		IF @CurDate <= @EffectiveDate
		BEGIN
			SET @RunningYear = @EffectiveYear;
		END;
		ELSE
		BEGIN
			-- yearly period starts from jan first
			IF @EffectiveMMDD = '0101'
			BEGIN
				SET @RunningYear = @CurYear
			END;
			ELSE
			BEGIN
				SET @RunningYear = @CurYear - 1;
			END;
		END;
	END;

	-- GET THE CURRENT PERIOD
	-- TO consider leap year
	IF @EffectiveMMDD IN ('0228','0229')
	BEGIN
		SET @NewPeriodFrom = CONVERT(DATE, CAST(@RunningYear AS VARCHAR(4)) + '0228');
	END;
	ELSE
	BEGIN
		SET @NewPeriodFrom = CONVERT(DATE, CAST(@RunningYear AS VARCHAR(4)) + @EffectiveMMDD);
	END;

	SET @NewPeriodTo = DATEADD(DAY, - 1, DATEADD(YEAR,1, @NewPeriodFrom));

	--SELECT @EffectiveYear, @EffectiveMMDD EffectiveMMDD, @CurYear, @CurMMDD, @NewPeriodFrom NewPeriodFrom, @NewPeriodTo  NewPeriodTo
	IF @ReturnDateOf = 'START'
		SET @ReturnPeriod = @NewPeriodFrom
	ELSE IF @ReturnDateOf = 'END'
		SET @ReturnPeriod = @NewPeriodTo
		
	RETURN(@ReturnPeriod)
END 

