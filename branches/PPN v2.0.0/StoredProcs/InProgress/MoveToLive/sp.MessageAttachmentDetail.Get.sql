/*get detail of Private Message attached file.
Created by:      Manoj Kumar Shrestha
Created Date:   30-May-2018

Test:

	DECLARE @MsgText VARCHAR(100), @MsgType VARCHAR(10)
	EXEC [dbo].[sp.MessageAttachmentDetail.Get]
	@AttachmentGuid = '2925CC07-0633-43A6-817A-A12FF3E718F7'
	,@RequestingUserId = 335
	,@MsgType =	@MsgType  OUTPUT
	,@MsgText =	@MsgText OUTPUT
	
SELECT @MsgType As MsgType, @MsgText AS MsgText

*/
/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.MessageAttachmentDetail.Get]
(
	@AttachmentGuid		UNIQUEIDENTIFIER
	,@RequestingUserId	INT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
)
AS

BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @SecurityType VARCHAR(2), @OwnerUserId INT, @OrganizationId INT, @PBActivityId INT;
	
	IF NOT EXISTS ( SELECT 1 FROM 
							[dbo].[PrivateMessageAttachment] PMA WITH (NOLOCK)
						INNER JOIN
							dbo.PrivateMessage PM 
							ON PM.Id = PMA.PrivateMessageId
						WHERE 
							PMA.FileGuid = @AttachmentGuid
							)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'File does not exists';
		RETURN
	END;
	
	-- CHECK THE ATHORITY TO ACCESS THE FILE DETAIL
	IF EXISTS (SELECT 1
				FROM	   
					PrivateMessage PM
				INNER JOIN
					PrivateMessageAttachment PAM
					ON PM.Id = PAM.PrivateMessageId
				INNER JOIN
					PrivateMessageIndividual PMI
					ON PM.Id = PMI.PrivateMessageId
				WHERE
					PAM.FileGuid = @AttachmentGuid
					AND PMI.UserId = @RequestingUserId
					AND PMI.IsDeletedByReceiver IS NULL) -- FOR Individual message receiver
	OR
		EXISTS (SELECT 1
				FROM	   
					PrivateMessage PM
				INNER JOIN
					PrivateMessageAttachment PAM
					ON PM.Id = PAM.PrivateMessageId
				WHERE 
					PAM.FileGuid = @AttachmentGuid
					AND PM.AuthorId = @RequestingUserId) -- For Author of Message
	OR
		EXISTS (SELECT 1
				FROM	   
					PrivateMessage PM
				INNER JOIN
					PrivateMessageAttachment PAM
					ON PM.Id = PAM.PrivateMessageId
				INNER JOIN
					PrivateMessageTeamGroup PMT
					ON PM.Id = PMT.PrivateMessageId
				INNER JOIN
					OrgSeasonTeamRoster OSTR
					ON OSTR.SeasonTeamId = PMT.TeamGroupId
				INNER JOIN
					dbo.OrgPlayer OP
					ON OP.PlayerId = OSTR.PlayerId   
				WHERE
					PAM.FileGuid = @AttachmentGuid
					AND PMT.TeamGroupType = 'T' 
					AND OP.UserId = @RequestingUserId
					AND OP.DeletedDate  IS NULL
					AND OSTR.DeletedDate IS NULL)
	BEGIN
		SELECT 
			PM.Id AS PrivateMessageId,
			PM.Subject,
			PMA.FileName, PMA.FileType, PMA.FileExtension
			, PMA.MimeType, PMA.FilePath, PMA.FileSizeInBytes
		FROM
			dbo.PrivateMessageAttachment PMA
		INNER JOIN
			dbo.PrivateMessage PM 
			ON PM.Id = PMA.PrivateMessageId
		WHERE 
			PMA.FileGuid = @AttachmentGuid;
	
	END;
	
	SET @MsgType = 'OK'
	SET @MsgText = 'OK';
END;
