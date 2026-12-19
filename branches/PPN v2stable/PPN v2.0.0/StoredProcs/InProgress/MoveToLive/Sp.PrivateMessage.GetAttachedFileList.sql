/* THIS PROCEDURE IS USED TO get all the attached file of Private message
Created by:      Manoj Kumar Shrestha
Created Date:    28-Aug-2018
Desc:            get data from [dbo].[PrivateMessage] , PrivateMessageAttachment
Test: 
EXEC [dbo].[Sp.PrivateMessage.GetAttachedFileList]
	@PrivateMessageGUID	= 'F83821A6-9C63-46C8-8125-A8A9E2F313AB'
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
		
	SELECT PrivateMessageAttachmentId, FileGuid, FilePath
	FROM
		dbo.PrivateMessageAttachment
	WHERE
		PrivateMessageId = @PrivateMessageId
		AND @AuthorId = @RequestingUserId;
		
END;