/* This Procedure is used to mark PrivateMessageIndividual as delete by User
Created by: Manoj Kumar Shrestha
Created Date: 23-Aug-2018


Test:
 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)

EXEC [dbo].[sp.PrivateMessageInbox.Delete]
	@GUIDXML = '<Ids> 
					<Id> <GUID> DD16E33B-1CAA-483B-A33B-6F684C0B0E78 </GUID>
					</Id>
				</Ids>'
	,@UserId = 323
	,@MsgType	 =	@MsgType OUTPUT
		,@MsgText	 =	@MsgText OUTPUT
SELECT @MsgType, @MsgText

*/


/*
Updated By: 	
Change Log Date: 
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.PrivateMessageAttachement.Delete]
(
	@MessageGUID VARCHAR(500)
	,@FileGUID 	VARCHAR(500)
	,@RequestingUserId			INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS
BEGIN

	SET NOCOUNT ON;
	
	DECLARE @PrivateMessageId INT,@MessageState CHAR(1);
	
	SELECT @PrivateMessageId = Id, @MessageState = MessageState FROM PrivateMessage
	WHERE
		GUID =@MessageGUID
		AND AuthorId = @RequestingUserId
		AND DeletedDate IS NULL;
		
	IF @PrivateMessageId IS NULL
	BEGIN
		SET @MsgType='ERROR';
		SET @MsgText='Private message not found';		
		RETURN;
	END;
		
	IF @MessageState <> 'D'  
	BEGIN
		SET @MsgType='ERROR';
		SET @MsgText='Only draft message attachment is allowed to delete.';		
		RETURN;
	END;

	BEGIN TRY
		
		DELETE FROM PrivateMessageAttachment 
		WHERE
			FileGuid=@FileGUID
			AND PrivateMessageId = @PrivateMessageId;
			
	END TRY
	BEGIN CATCH
		SET @MsgType='ERROR'
		SET @MsgText='Data Update error in PrivateMessageIndividual.'
		
		RETURN
	END CATCH;
	
	SET @MsgType='OK'
	SET @MsgText='Data Deleted successfully.'
				
END;

