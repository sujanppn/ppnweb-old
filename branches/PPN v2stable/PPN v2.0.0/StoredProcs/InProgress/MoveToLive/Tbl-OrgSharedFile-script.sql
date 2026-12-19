CREATE TABLE [dbo].[OrgSharedFile](
	[FileId] [int] NOT NULL,
	[OrganizationId] [int] NOT NULL,
	[DocumentTypeId] [int] NOT NULL,
	[DocumentTypeName] [varchar](100) NULL,
	[Filename] [varchar](250) NOT NULL,
	[FileExtension] [varchar](5) NULL,
	[FileLocation] [varchar](800) NOT NULL,
	[UploadedBy] [int] NULL,
	[UploadedDate] [datetime] NULL,
	[ModifiedBy] [datetime] NULL,
	[ModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_OrgSharedFile] PRIMARY KEY CLUSTERED 
(
	[FileId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgSharedFile]  WITH CHECK ADD  CONSTRAINT [FK_OrgSharedFile_OrganizationInfo] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[OrgSharedFile] CHECK CONSTRAINT [FK_OrgSharedFile_OrganizationInfo]
GO


