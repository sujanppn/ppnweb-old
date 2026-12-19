/* THIS FUNCTION IS USED TO CHECK THE WIN/LOSS OF THE GAME 
Created by:      Manoj Kumar Shrestha
Created Date:    18-Dec-2015

Test: 

	SELECT  [dbo].[GM.GamewinLoss] (2217) AS WIN 
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE Function [dbo].[GM.GamewinLoss]
(
	@GameRosterId	BIGINT
)
RETURNS VARCHAR(1)
AS
BEGIN
	
	DECLARE @Results VARCHAR(1);
	
	--CHECKING DATA IS EXISTS OR NOT
	IF EXISTS (SELECT 1 FROM [dbo].[GMGameStat] WITH (NOLOCK)
				WHERE GameRosterId = @GameRosterId 
				AND DeletedDate IS NULL)
	BEGIN
		DECLARE @TeamScore INT, @OpponentScore INT;
		
		-- SELECTING Team Score and opponent score
		SELECT @TeamScore = TeamScore, @OpponentScore = OpponentScore
		FROM 
			[dbo].[GMGameStat] WITH (NOLOCK)
		WHERE 
			GameRosterId = @GameRosterId 
			AND DeletedDate IS NULL;
			
		-- if any of score is not filled then it is unknown
		IF @TeamScore IS NULL OR @OpponentScore IS NULL
			SET @Results = '-';
		ELSE
		BEGIN
			IF @TeamScore > @OpponentScore
				SET @Results = 'W';
			ELSE IF @TeamScore = @OpponentScore
				SET @Results = 'D';
			ELSE
				SET @Results = 'L';			
		END;
		
		
	END;
	ELSE
		SET @Results = '-';
		
	
	RETURN (@Results);
	
END;