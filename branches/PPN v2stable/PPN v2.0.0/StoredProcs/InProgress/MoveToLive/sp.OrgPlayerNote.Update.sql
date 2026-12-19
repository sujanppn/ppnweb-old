
/*
Created by:      Manoj Kumar Shrestha
Created Date:    12-May-2017
Desc:            Update Data to [dbo].[OrgPlayerNote] 
Test: 

DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.OrgPlayerNote.Update]
	@ActionType  = 'ADD'
	,@OrgPlayerNoteId = 0
	,@PlayerId = 0
	,@Note = ''
	,@RequestingUserId = 0
	,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgPlayerNote.Update]
(
	@ActionType VARCHAR(10)=''
	,@OrgPlayerNoteId INT = 0
	,@PlayerId INT = 0
	,@Note VARCHAR(500) = ''
	,@RequestingUserId INT = 0
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	IF (
		(@ActionType = 'DELETE')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[OrgPlayerNote] WHERE [OrgPlayerNoteId] = @OrgPlayerNoteId)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		
		INSERT INTO [dbo].[OrgPlayerNote]
		(
			[PlayerId]
			,[Note]
			,[CreatedBy]
			,[CreatedDate]
		)
		VALUES
		(
			@PlayerId
			,@Note
			,@RequestingUserId
			,@CurDate
		)

		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@@IDENTITY)
		SET @MsgType='OK'
		SET @MsgText='Data added successfully.'
			
	END
	ELSE
	BEGIN
		DELETE FROM [dbo].[OrgPlayerNote]
		WHERE OrgPlayerNoteId = @OrgPlayerNoteId
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@OrgPlayerNoteId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
