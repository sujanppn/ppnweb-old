
/* THIS PROCEDURE IS USED TO get all the attached file of Private message
Created by:      Manoj Kumar Shrestha
Created Date:    28-Aug-2018
Desc:            get data from [dbo].[PrivateMessage] , PrivateMessageAttachment
Test: 
EXEC [dbo].[Sp.PrivateMessage.GetAttachedFileList]
	@PrivateMessageGUID	= '55207C32-8709-4CFB-8032-BC73C6EE6177'
	,@RequestingUserId	= 1517


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Sp.PrivateMessage.GetAttachedFileList]
(
	@PrivateMessageGUID	VARCHAR(MAX) = ''
	,@RequestingUserId	INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @PrivateMessageId INT, @AuthorId INT;
	
	SELECT @PrivateMessageId = Id, @AuthorId = AuthorId
	FROM
		dbo.PrivateMessage
	WHERE
		GUID = @PrivateMessageGUID;
		
	SELECT PrivateMessageAttachmentId, FileGuid, FilePath, [FileName]
	FROM
		dbo.PrivateMessageAttachment
	WHERE
		PrivateMessageId = @PrivateMessageId
		AND @AuthorId = @RequestingUserId;
		
END;