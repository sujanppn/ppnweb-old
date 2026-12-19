ALTER TABLE dbo.Reservation
  ADD [NotificationDate] [DATETIME] NULL, [PaymentProcessCount] [INT] NULL, [PaymentProcessedDate] [DATETIME] NULL, [IsEntireLocation] [BIT] NULL, [IsGroupPayment] [BIT] NULL, [IsWholeDay] [BIT] NULL, [IsBulkPayment] [BIT] NULL

ALTER TABLE ReservationPayment
  ADD [IsAutoPay] [BIT] NULL 

ALTER Table Location
    ADD FeePerThirtyMinutes decimal(17, 2) NULL, FeePerDay decimal(17, 2) NULL

ALTER Table Station
    ADD IsPublic bit NULL

/****** Object:  Table [dbo].[ReservationDiscountDetail]    Script Date: 6/22/2017 3:41:04 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ReservationDiscountDetail](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[HistoryId] [int] NULL,
	[ReservationId] [bigint] NULL,
	[DiscountAmount] [decimal](17, 2) NULL,
 CONSTRAINT [PK_ReservationDiscountDetail] PRIMARY KEY CLUSTERED 
(
	[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

/****** Object:  Table [dbo].[ReservationDiscountHistory]    Script Date: 6/22/2017 3:41:48 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ReservationDiscountHistory](
	[HistoryId] [int] IDENTITY(1,1) NOT NULL,
	[ReservationId] [bigint] NULL,
	[DiscountId] [int] NULL,
	[DiscountAmount] [decimal](17, 2) NULL,
	[CreatedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[GroupId] [uniqueidentifier] NULL,
 CONSTRAINT [PK_ReservationDiscountHistory] PRIMARY KEY CLUSTERED 
(
	[HistoryId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO


SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_PADDING ON
GO
CREATE TABLE [dbo].[ReservationLog](
	[ReservationLogId] [int] IDENTITY(1,1) NOT NULL,
	[ReservationId] [bigint] NULL,
	[Date] [datetime] NULL,
	[Reason] [varchar](2000) NULL,
	[ProcessedBy] [int] NULL,
	[CardNumber] [varchar](100) NULL,
 CONSTRAINT [PK_ReservationLog] PRIMARY KEY CLUSTERED 
(
	[ReservationLogId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

/****** Object:  Table [dbo].[OrgSettings]    Script Date: 6/22/2017 7:23:01 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[OrgSettings](
	[SettingId] [int] IDENTITY(1,1) NOT NULL,
	[Name] [varchar](100) NOT NULL,
	[DisplayName] [varchar](100) NULL,
	[Value] [varchar](100) NOT NULL,
	[OrganizationId] [int] NOT NULL,
	[CreatedBy] [int] NULL,
	[UpdatedBy] [int] NULL,
	[DeletedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[DeletedDate] [datetime] NULL,
 CONSTRAINT [PK_OrgSettings] PRIMARY KEY CLUSTERED 
(
	[SettingId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgSettings]  WITH CHECK ADD  CONSTRAINT [FK_OrgSettings_OrganizationInfo] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[OrgSettings] CHECK CONSTRAINT [FK_OrgSettings_OrganizationInfo]
GO



/****** Object:  Table [dbo].[PaymentFailureLog]    Script Date: 6/22/2017 10:33:24 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[PaymentFailureLog](
	[LogId] [bigint] IDENTITY(1,1) NOT NULL,
	[Module] [varchar](100) NULL,
	[ModuleId] [bigint] NULL,
	[Title] [varchar](100) NULL,
	[CardNumber] [varchar](512) NULL,
	[PaymentAmount] [decimal](17, 2) NULL,
	[IsSystemPay] [bit] NULL,
	[Reason] [varchar](2000) NULL,
	[UserId] [int] NULL,
	[LoggedDate] [datetime] NULL,
 CONSTRAINT [PK_PaymentFailureLog] PRIMARY KEY CLUSTERED 
(
	[LogId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

-- Notification Template

INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (45, N'RES0001', N'Reservation Booked or Reserved', N'Reservation success', N'<p> Reservation successful by "%USERNAME%". </p> <p>Title: %TITLE% </p><p>Activity Area: %STATIONNAME% </p><p>Date: %DATE% </p>', N'web', N'Booker', NULL, CAST(0x0000A76A00C3B413 AS DateTime), N'<p>Your reservation was successful.</p> <p>Title: %TITLE% </p><p>Activity Area: %STATIONNAME%</p><p> Date: %DATE%</p>', N'Reservation successful by "%USERNAME%" titled %TITLE%.', N'Reservation', NULL)
INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (46, N'RES0002', N'Reservation Modification', N'Reservation detail modified', N'<p>Reservation detail was modified by "%USERNAME%" successfully.</p> <p>Title: %TITLE% </p><p>Activity Area: %STATIONNAME% </p><p>Date: %DATE% </p>', N'web', N'Booker', NULL, CAST(0x0000A76A00C3E836 AS DateTime), N'<p>Reservation detail was modified successfully.</p> <p>Title: %TITLE% </p><p>Activity Area: %STATIONNAME%</p><p> Date: %DATE%</p>', N'Reservation detail was modified successfully.', N'Reservation', NULL)
INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (47, N'RES0003', N'Reservation Before 26 Hour', N'Reservation Remainder', NULL, N'web', N'Booker', NULL, CAST(0x0000A76A00C412F3 AS DateTime), N'<p>You have an upcoming reservation.</p> <p>Title: %TITLE% </p><p>Activity Area: %STATIONNAME%</p><p> Date: %DATE%</p>', N'You have an upcoming reservation titled %TITLE% on %DATE%.', N'Reservation', NULL)
INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (48, N'RES0004', N'Reservation Before 24 hour', N'Reservation Payment Successful', N'<p>%AMOUNT% amount was charged for your reservation.</p><p>Activity Area: %STATION%</p><p>Title: %TITLE%</p><p>Date: %DATE%</p>', N'web', N'Booker', NULL, CAST(0x0000A76A00C42815 AS DateTime), NULL, N'%AMOUNT% amount was charged for your reservation titled %TITLE%.', N'Reservation', NULL)
INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (49, N'RES0005', N'Reservation Request', N'Reservation request received', N'Reservation request was received titled "%TITLE%" organised on %DATE% at %STATIONNAME%.', N'web', N'Booker', NULL, CAST(0x0000A77400C318DD AS DateTime), NULL, N'Reservation request was received titled "%TITLE%" organised on %DATE% at %STATIONNAME%.', N'Reservation', NULL)
INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (50, N'RES0006', N'Reservation accept/reject', N'Reservation for "%TITLE%" has been %ACTION%', N'Your reservation has been %ACTION%. <p>Activity Area: %STATIONNAME%</p><p>Title: %TITLE%</p><p>Date: %DATE%</p>', N'web', N'Booker', NULL, CAST(0x0000A77400C318DD AS DateTime), NULL, N'Your reservation has been %ACTION% scheduled on %DATE% at %STATIONNAME%.', N'Reservation', NULL)
INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (51, N'RES0007', N'Reservation Payment Success', N'Reservation Payment Success', N'<p>%USERNAME% has paid for the following reservation successfully.</p><p>Activity Area: %STATIONNAME%</p><p>Title: %TITLE%</p><p>Date: %DATE%</p>', N'web', N'Booker', NULL, CAST(0x0000A77600548F28 AS DateTime), N'<p>Thank you for your reservation.</p><p> Activity Area: %STATIONNAME%</p><p>Title: %TITLE%</p><p>Date: %DATE%</p>', N'%USERNAME% has paid for the following reservation successfully. Activity Area: %STATIONNAME% Title: %TITLE% Date: %DATE%  Amount: %AMOUNT%', N'Reservation', NULL)
INSERT [dbo].[NotificationTemplate] ([NotificationTemplateId], [Code], [TriggerCondition], [Title], [Text], [SendIN], [Sender], [ActionRequired], [CreatedDate], [SelfText], [TextMobile], [Module], [Action]) VALUES (58, N'RES0008', N'Reservation Cancelled', N'Reservation Cancelled', N'<p> Reservation cancelled by "%USERNAME%". </p> <p>Title: %TITLE% </p><p>Activity Area: %STATIONNAME% </p><p>Date: %DATE% </p>', N'web', N'Booker', NULL, CAST(0x0000A79900BE02B2 AS DateTime), N'<p>Your reservation was cancelled.</p> <p>Title: %TITLE% </p><p>Activity Area: %STATIONNAME%</p><p> Date: %DATE%</p>', N'Reservation titled %TITLE% was cancelled.', N'Reservation', NULL)

-- Email Template
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationPaymentSuccess', NULL, N'Reservation Payment Successful',NULL, 1, 1)
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationSuccess', NULL, N'Reservation Successful', NULL, 1, 1)
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationUpdated', NULL, N'Reservation Updated', NULL, 1, 1)
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationPaymentFailed', NULL, N'Reservation Payment Failed', NULL, 1, 1)
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationRequestReceived', NULL, N'Reservation Request Received', NULL, 1, 1)
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationRequestApproval', NULL, N'Reservation Request %APPROVEREJECT%', NULL, 1, 1)
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationConfirmation26hr', NULL, N'Reservation Confirmation', NULL, 1, 1)
INSERT [dbo].[MessageTemplate] ([Name], [BccEmailAddresses], [Subject], [Body], [IsActive], [EmailAccountId]) VALUES (N'ReservationCancel', NULL, N'Reservation Cancelled', NULL, 1, 1)


-- Lookup

SET IDENTITY_INSERT [dbo].[ReservationType] ON 

INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (1, N'Ad-hoc', N'adhoc', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (2, N'Game', N'game', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (3, N'Tournament', N'tournament', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (4, N'Training', N'training', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (5, N'Practice', N'practice', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (6, N'Meeting', N'meeting', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (7, N'Individual', N'individual', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (8, N'Lessons', N'lessons', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (9, N'Class', N'class', 1)
INSERT [dbo].[ReservationType] ([ReservationTypeId], [ReservationTypeName], [LookUpName], [IsActive]) VALUES (10, N'Other', N'other', 1)
SET IDENTITY_INSERT [dbo].[ReservationType] OFF
SET IDENTITY_INSERT [dbo].[StationType] ON 

INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (1, N'Batting Station', N'battingstation', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (2, N'Practice Tunnel', N'practicetunnel', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (3, N'Gymnastic Hall', N'gymnastichall', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (4, N'Yoga Hall', N'yogahall', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (5, N'Gym', N'gym', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (6, N'Training Equipment', N'trainingequipment', 0, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (7, N'Field', N'field', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (8, N'Lane', N'lane', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (9, N'Area', N'area', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (10, N'Track', N'track', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (12, N'Fitness room', N'fitnessroom', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (13, N'Class room', N'classroom', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (14, N'Conference room', N'conferenceroom', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (15, N'Equipment', N'equipment', 0, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (16, N'Range', N'range', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (17, N'Rink', N'rink', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (18, N'Pool', N'pool', 1, 11)
INSERT [dbo].[StationType] ([StationTypeId], [StationTypeName], [LookupName], [IsActive], [OrganizationTypeId]) VALUES (19, N'Complex', N'complex', 1, 11)
SET IDENTITY_INSERT [dbo].[StationType] OFF


insert into DiscountType(DiscountTypeName, IsSystem, IsActive, LookupName, CreatedBy, CreatedDate) 
values('Reservation', 0, 1, 'reservation', NULL, GETUTCDATE())
