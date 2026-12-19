--==== 09-Oct-2017 ============
INSERT INTO EditionCategory 
(EditionCategoryName, IsActive, CreatedBy, CreatedDate, ShortName)
VALUES
('Parent', 1, null, GETUTCDATE(), 'PR');

--======== 10-Oct-2017 ==============
CREATE TABLE [dbo].ParentPlayerMap
(
    MapId	    INT IDENTITY
    ,ParentUserId	    INT
    ,PlayerUserId	    INT
    ,CreatedDate	    DATETIME
);
ALTER TABLE ParentPlayerMap ADD CONSTRAINT PK_ParentPlayerMap PRIMARY KEY (MapId);
ALTER TABLE ParentPlayerMap ADD CONSTRAINT FK_ParentPlayerMap_UserInfoParent FOREIGN KEY (ParentUserId)
    REFERENCES UserInfo(UserId);
ALTER TABLE ParentPlayerMap ADD CONSTRAINT FK_ParentPlayerMap_UserInfoPlayer FOREIGN KEY (PlayerUserId)
    REFERENCES UserInfo(UserId);
	
--=============
CREATE TABLE [dbo].UserNotificationUnsubscribe
(
    UserNotificationUnsubscribeId	INT IDENTITY
    ,OrganizationId	    			INT
    ,UserId		   					INT
    ,ModuleCode	    				VARCHAR(20)
    ,BlockPushNotification   		BIT 
    ,BlockEmail	    				BIT
);
ALTER TABLE UserNotificationUnsubscribe ADD CONSTRAINT Pk_UserNotificationUnsubscribe PRIMARY KEY (UserNotificationUnsubscribeId);
ALTER TABLE UserNotificationUnsubscribe ADD CONSTRAINT Fk_UserNotificationUnsubscribe_OrganizationInfo FOREIGN KEY (OrganizationId)
    REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE UserNotificationUnsubscribe ADD CONSTRAINT Fk_UserNotificationUnsubscribe_UserInfo FOREIGN KEY (UserId)
    REFERENCES UserInfo(UserId);
	
--=====
ALTER TABLE NotificationTemplate ADD NotificationFor VARCHAR(20);
ALTER TABLE MessageTemplate ADD Code VARCHAR(10); -- same code used in NotificationTemplate	

--=========== 11-Oct-2017 ===============
ALTER TABLE MessageTemplate ADD NotificationFor VARCHAR(20);

--========= 24-Oct-2017 =============
CREATE TABLE [dbo].[ReservationPaymentRefund](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[MaxRepayment] [decimal](17, 2) NOT NULL,
	[TotalAmount] [decimal](17, 2) NOT NULL,
	[ReservationPaymentId] [bigint] NOT NULL,
	[RefundedBy] [int] NOT NULL,
	[RefundedDate] [datetime] NOT NULL,
	[DeletedDate] [datetime] NULL,
 CONSTRAINT [PK_ReservationPaymentRefund] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

--==========
CREATE TABLE [dbo].[ReservationPaymentRefundDtl](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[RefundId] [int] NULL,
	[ReservationId] [bigint] NULL,
 CONSTRAINT [PK_ReservationPaymentRefundDtl] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
--=========
ALTER TABLE ReservationPaymentRefund ADD DeletedDate DATETIME;

--===========25-Oct-2017 =========
CREATE TABLE [dbo].[PermissionGroup](
	[GroupId] [int] IDENTITY(1,1) NOT NULL,
	[GroupName] [varchar](100) NOT NULL,
	[OrganizationId] [int] NOT NULL,
	[IsActive] [bit] NULL,
	[CreatedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
 CONSTRAINT [PK_PermissionGroup] PRIMARY KEY CLUSTERED 
(
	[GroupId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

--========= 26-Oct-2017 ============

CREATE TABLE [dbo].[CommissionType](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[Value] [varchar](50) NOT NULL,
	[LookupName] [varchar](50) NOT NULL,
 CONSTRAINT [PK_CommissionType] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

INSERT INTO [CommissionType]
(Value, LookUPName) 
values
('PPN License', 'PPNLicense'),
('Transaction Fee', 'TransactionFee');

--========
CREATE TABLE [dbo].[SalesAgentDtl_V2](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[AgentId] [int] NULL,
	[CommissionTypeId] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
 CONSTRAINT [PK_SalesAgentDtl_V2] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

--====================
CREATE TABLE ParentToPlayerRequest
(
	RequestId		INT IDENTITY
	,RequestGUID 	UNIQUEIDENTIFIER NOT NULL DEFAULT Newid()
	,ParentUserId	INT
	,PlayerUserId	INT
	,Remarks 		VARCHAR(500)
	,RequestedBy	INT
	,RequestedDate	DATETIME
	,RequestStatus			VARCHAR(20)
	,StatusChangedDate	DATETIME
)
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT PK_ParentToPlayerRequest PRIMARY KEY (RequestId);
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT FK_ParentToPlayerRequest_UserInfoParent FOREIGN KEY (ParentUserId)
    REFERENCES UserInfo(UserId);
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT FK_ParentToPlayerRequest_UserInfoPlayer FOREIGN KEY (PlayerUserId)
    REFERENCES UserInfo(UserId);
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT FK_ParentToPlayerRequest_UserInfoRequest FOREIGN KEY (RequestedBy)
    REFERENCES UserInfo(UserId);
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT CHK_ParentToPlayerRequest_RequestStatus CHECK (RequestStatus IN ('accepted','cancelled'));

--===========
CREATE TABLE [dbo].[ModulePermissionMap](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[GroupId] [int] NOT NULL,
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

ALTER TABLE [dbo].[ModulePermissionMap]  WITH CHECK ADD  CONSTRAINT [FK_ModulePermissionMap_UserRole] FOREIGN KEY([GroupId])
REFERENCES [dbo].[UserRole] ([UserRoleId])
GO

ALTER TABLE [dbo].[ModulePermissionMap] CHECK CONSTRAINT [FK_ModulePermissionMap_UserRole]
GO


--=========== 27-Oct-2017 ============== NOT APPLIED IN DEV ==
ALTER TABLE UserProfile drop constraint FkUserProfile8;
ALTER TABLE UserProfile drop column TeamId;

ALTER TABLE UserProfile drop constraint FkUserProfile3;
ALTER TABLE UserProfile drop column UserRoleId;
ALTER TABLE UserProfile drop column GuestPositionId;
