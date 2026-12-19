/* This procedure is used write notes for Player by coach
Created by:      Manoj Kumar Shrestha
Created Date:    20-Jul-2016
Desc:            update notes of player  [dbo].[OrgPlayer]
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
EXEC [dbo].[sp.OrgPlayerNotes.Update]
	@PlayerId		= 335
	,@Notes			= 'Very Good'
	,@RequestingUserId		 = 0
	,@MsgType	=	@MsgType OUTPUT
	,@MsgText	=	@MsgText OUTPUT	

SELECT @MsgType, @MsgText

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerNotes.Update]
(
	@PlayerId			INT 
	,@Notes		VARCHAR(1024) = ''
	,@RequestingUserId		INT = 0
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT	
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	UPDATE 
		[dbo].[OrgPlayer]
	SET
		Notes = @Notes
		,UpdatedDate= @CurDate
	WHERE
		PlayerId = @PlayerId
		AND DeletedDate IS NULL;
		
	SET @MsgType = 'OK'
	SET @MsgText = 'Transaction Successful'
	
	
END;