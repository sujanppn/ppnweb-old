CREATE TABLE [dbo].[PPNModule](
	[Id] [int] NOT NULL,
	[Name] [varchar](80) NOT NULL,
	[LookupName] [varchar](80) NULL,
	[IsActive] [bit] NOT NULL,
 CONSTRAINT [PK_PPNModule] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


---------------------------------------------------------------------------------------------


CREATE TABLE [dbo].[Permission](
	[Id] [int] NOT NULL,
	[Name] [varchar](80) NOT NULL,
	[LookupName] [varchar](80) NULL,
	[IsActive] [bit] NOT NULL,
 CONSTRAINT [PK_Permission] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]


-------------------------------------------------------------------------------------------------------------------------

CREATE TABLE [dbo].[ModulePermissionMap](
	[Id] [int] NOT NULL,
	[UserRoleId] [smallint] NOT NULL,
	[PermissionId] [int] NOT NULL,
	[ModuleId] [int] NOT NULL,
	[LastModifiedBy] [int] NULL,
	[LastModifiedDate] [datetime] NULL,
 CONSTRAINT [PK_RolePermissionMap] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[ModulePermissionMap]  WITH CHECK ADD  CONSTRAINT [FK_ModulePermissionMap_Permission] FOREIGN KEY([PermissionId])
REFERENCES [dbo].[Permission] ([Id])
GO

ALTER TABLE [dbo].[ModulePermissionMap] CHECK CONSTRAINT [FK_ModulePermissionMap_Permission]
GO

ALTER TABLE [dbo].[ModulePermissionMap]  WITH CHECK ADD  CONSTRAINT [FK_ModulePermissionMap_PPNModule] FOREIGN KEY([ModuleId])
REFERENCES [dbo].[PPNModule] ([Id])
GO

ALTER TABLE [dbo].[ModulePermissionMap] CHECK CONSTRAINT [FK_ModulePermissionMap_PPNModule]
GO

ALTER TABLE [dbo].[ModulePermissionMap]  WITH CHECK ADD  CONSTRAINT [FK_ModulePermissionMap_UserRole] FOREIGN KEY([UserRoleId])
REFERENCES [dbo].[UserRole] ([UserRoleId])
GO

ALTER TABLE [dbo].[ModulePermissionMap] CHECK CONSTRAINT [FK_ModulePermissionMap_UserRole]
GO