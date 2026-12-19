
/*
-- Author:		Amrit Nepal
-- Create date: 2019-09-10
-- Description:	Get the overall average evaluation score of any particular event of player

Test:
	EXEC [dbo].[sp.GetOverallAverageEvalScore]
	@TryoutId = 0, --831044,
	@MsgType = '',
	@MsgText  = '',
	@OverallAverageEvalScore  =  ''
*/
ALTER PROCEDURE [dbo].[sp.GetOverallAverageEvalScore]
(
	@TryoutId INT = 0,
	@RequestingUserid INT = 0,
	@MsgType VARCHAR(20)='' OUTPUT,
	@MsgText VARCHAR(100)='' OUTPUT,
	@OverallAverageEvalScore VARCHAR(20) = '' OUTPUT
)
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
	DECLARE @CheckTryoutExists BIT = 0;

	IF (@TryoutId = 0 OR @TryoutId IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Tryout Id cannot be zero.'
		SELECT @MsgType as MsgType, @MsgText as MsgText
		RETURN
	END

	SET @CheckTryoutExists = (SELECT 1 FROM Tryouts WHERE TryoutId = @TryoutId)
	
	IF(@CheckTryoutExists = 1)
	BEGIN
	SET @OverallAverageEvalScore = (SELECT CAST(AverageScore as DECIMAL(12,2)) from Tryouts WHERE TryoutId = @TryoutId AND DeletedDate IS NULL)
		SET @MsgType = 'OK'
		SET @MsgText = ''
	END
	ELSE
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Data not found'
	END

	SELECT @OverallAverageEvalScore as OverallAverageEvalScore, @MsgType as MsgType, @MsgText as MsgText
END
GO
