
/****** Object:  Table [dbo].[ExternalLogin]    Script Date: 1/16/2018 10:49:41 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[ExternalLogin](
	[ExternalLoginId] [int] IDENTITY(1,1) NOT NULL,
	[ExternalIdentifier] [varchar](200) NOT NULL,
	[DisplayIdentifier] [varchar](200) NULL,
	[Email] [varchar](200) NULL,
	[OAuthAccessToken] [varchar](max) NULL,
	[OAuthToken] [varchar](max) NULL,
	[ProviderName] [varchar](100) NULL,
	[UserId] [int] NOT NULL,
 CONSTRAINT [PK_ExternalLogin] PRIMARY KEY CLUSTERED 
(
	[ExternalLoginId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[ExternalLogin]  WITH CHECK ADD  CONSTRAINT [FK_ExternalLogin_ExternalLogin] FOREIGN KEY([UserId])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[ExternalLogin] CHECK CONSTRAINT [FK_ExternalLogin_ExternalLogin]
GO


