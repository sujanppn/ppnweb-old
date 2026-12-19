--======= 21-MAR-2018 ================

CREATE TABLE PrivateMessageAttachment
(
	PrivateMessageAttachmentId	INT IDENTITY
	,PrivateMessageId			INT
	,FileName					VARCHAR(200)
	,FileType					CHAR(1)
	,FileExtension				VARCHAR(10)
	,MimeType					VARCHAR(100)
	,Codec						VARCHAR(100)
	,FilePath					VARCHAR(MAX)
	,FileSizeInBytes			BIGINT
	,FileGuid					UNIQUEIDENTIFIER DEFAULT NewId()
);
ALTER TABLE PrivateMessageAttachment ADD CONSTRAINT PK_PrivateMessageAttachment PRIMARY KEY (PrivateMessageAttachmentId);
ALTER TABLE PrivateMessageAttachment ADD CONSTRAINT FK_PrivateMessageAttachment_PrivateMessage FOREIGN KEY (PrivateMessageId)
	REFERENCES PrivateMessage(Id);
	
CREATE TYPE PrivateMessageAttachmentType AS TABLE
(
	FileName					VARCHAR(200)
	,FileType					CHAR(1)
	,FileExtension				VARCHAR(10)
	,MimeType					VARCHAR(100)
	,Codec						VARCHAR(100)
	,FilePath					VARCHAR(MAX)
	,FileSizeInBytes			BIGINT
);

--========= 23-Mar-2018 ============

ALTER TABLE OrgLicense ADD CreatedBy INT, UpdatedBy INT, CancelledBy INT;
ALTER TABLE OrgLicenseLog ADD CreatedBy INT, UpdatedBy INT, CancelledBy INT;
