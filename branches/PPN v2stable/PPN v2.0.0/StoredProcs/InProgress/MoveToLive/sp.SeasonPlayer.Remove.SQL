
/* THIS PROCEDURE IS USED TO Remove player from selected season
@Created By: Manoj Kumar Shrestha
Created Date: 16-Feb-2016

Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
Exec  [dbo].[sp.SeasonPlayer.Remove]
	@PlayerId = 373
	,@SeasonId = 1
	,@RequestingUserId = 3
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT
	
SELECT @MsgType, @MsgText
	

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/


CREATE PROCEDURE [dbo].[sp.SeasonPlayer.Remove]
(
	@PlayerId			INT
	,@SeasonId		INT
	,@RequestingUserId 	INT
	,@MsgType	VARCHAR(10) = NULL OUTPUT
	,@MsgText	VARCHAR(200) = NULL OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	IF ISNULL(@PlayerId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Player should not be null';
		RETURN;
	END;
	
	IF ISNULL(@SeasonId,0) = 0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'SeasonId should not be null';
		RETURN;
	END;
	
	IF NOT EXISTS (SELECT 1 FROM [dbo].[SeasonPlayer] WITH (NOLOCK)
					WHERE 
						SeasonId = @SeasonId
						AND PlayerId = @PlayerId
						AND DeletedDate IS NULL
						AND ISNULL(IsActive,0) = 1)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Invalid Player';
		RETURN;
	END;
	
	UPDATE 
		[dbo].[SeasonPlayer]
	SET 
		IsActive = 0
	WHERE 
		SeasonId = @SeasonId
		AND PlayerId = @PlayerId
		AND DeletedDate IS NULL
		AND ISNULL(IsActive,0) = 1
		
	SET @MsgType = 'OK'
	SET @MsgText = 'Data updated';
	
END;