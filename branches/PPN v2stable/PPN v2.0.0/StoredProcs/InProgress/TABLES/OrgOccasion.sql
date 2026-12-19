
GO

/****** Object:  Table [dbo].[OrgOccasion]    Script Date: 9/6/2017 2:42:15 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[OrgOccasion](
	[OrgOccasionId] [int] IDENTITY(1,1) NOT NULL,
	[OccasionName] [varchar](500) NOT NULL,
	[StartDate] [date] NOT NULL,
	[EndDate] [date] NOT NULL,
	[IsHoliday] [bit] NULL,
	[Description] [varchar](500) NULL,
	[ColorCode] [varchar](20) NULL,
	[OrganizationId] [int] NOT NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [int] NULL,
	[UpdatedDate] [datetime] NULL,
	[UpdatedBy] [int] NULL,
	[DeletedDate] [datetime] NULL,
	[DeletedBy] [int] NULL,
 CONSTRAINT [PK_OrgOccasion] PRIMARY KEY CLUSTERED 
(
	[OrgOccasionId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgOccasion]  WITH CHECK ADD  CONSTRAINT [FK_OrganizationInfo_OrgOccasion] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[OrgOccasion] CHECK CONSTRAINT [FK_OrganizationInfo_OrgOccasion]
GO

ALTER TABLE [dbo].[OrgOccasion]  WITH CHECK ADD  CONSTRAINT [FK_OrgOccasion_UserInfo] FOREIGN KEY([CreatedBy])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgOccasion] CHECK CONSTRAINT [FK_OrgOccasion_UserInfo]
GO

ALTER TABLE [dbo].[OrgOccasion]  WITH CHECK ADD  CONSTRAINT [FK_OrgOccasion_UserInfo1] FOREIGN KEY([UpdatedBy])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgOccasion] CHECK CONSTRAINT [FK_OrgOccasion_UserInfo1]
GO

ALTER TABLE [dbo].[OrgOccasion]  WITH CHECK ADD  CONSTRAINT [FK_OrgOccasion_UserInfo2] FOREIGN KEY([DeletedBy])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgOccasion] CHECK CONSTRAINT [FK_OrgOccasion_UserInfo2]
GO