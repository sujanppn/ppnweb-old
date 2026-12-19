
--=======

CREATE TABLE [dbo].[LicenseType](
	[LicenseTypeId] [int] IDENTITY(1,1) NOT NULL,
	[EditionCategoryId] [int] NULL,
	[LicenseTypeName] [varchar](60) NULL,
	[LookupName] [varchar](60) NULL,
	[LicenseDescription] [varchar](1000) NULL,
	[CssClass] [varchar](50) NULL,
	[IsFree] [bit] NULL,
	[IsActive] [bit] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
 CONSTRAINT [Pk_LicenseType] PRIMARY KEY CLUSTERED 
(
	[LicenseTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[LicenseType]  WITH CHECK ADD  CONSTRAINT [Fk_LicenseType_EditionCategory] FOREIGN KEY([EditionCategoryId])
REFERENCES [dbo].[EditionCategory] ([EditionCategoryId])
GO

ALTER TABLE [dbo].[LicenseType] CHECK CONSTRAINT [Fk_LicenseType_EditionCategory]

--======== LICENSE SUBTYPE
CREATE TABLE [dbo].[LicenseSubType](
	[LicenseSubTypeId] [int] IDENTITY(1,1) NOT NULL,
	[LicenseSubTypeName] [varchar](100) NULL,
	[LookupName] [varchar](100) NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[IsActive] [bit] NULL,
 CONSTRAINT [PK_LicenseSubType] PRIMARY KEY CLUSTERED 
(
	[LicenseSubTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[LicenseSubType] ADD  DEFAULT ((1)) FOR [IsActive]

---===== LICENSE TYPE DETAIL

CREATE TABLE [dbo].[LicenseTypeDtl](
	[LicenseTypeDtlId] [int] IDENTITY(1,1) NOT NULL,
	[LicenseTypeId] [int] NULL,
	[BasePrice] [money] NULL,
	[PricePerAdditionTeam] [money] NULL,
	[MaxPlayerAllowed] [int] NULL,
	[IsDiscountPercent] [bit] NULL,
	[DiscountValue] [numeric](12, 4) NULL,
	[IsTrialAllowed] [bit] NULL,
	[TrialDays] [int] NULL,
	[EffectiveDate] [datetime] NULL,
	[Remarks] [varchar](500) NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[CutoffDays] [int] NULL,
	[LicenseSubTypeId] [int] NULL,
	[PricePerAdditionPlayer] [money] NULL,
 CONSTRAINT [PK_LicenseTypeDtl] PRIMARY KEY CLUSTERED 
(
	[LicenseTypeDtlId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[LicenseTypeDtl]  WITH CHECK ADD  CONSTRAINT [FK_LicenseTypeDtl_LicenseSubType] FOREIGN KEY([LicenseSubTypeId])
REFERENCES [dbo].[LicenseSubType] ([LicenseSubTypeId])
GO

ALTER TABLE [dbo].[LicenseTypeDtl] CHECK CONSTRAINT [FK_LicenseTypeDtl_LicenseSubType]
GO

ALTER TABLE [dbo].[LicenseTypeDtl]  WITH CHECK ADD  CONSTRAINT [FK_LicenseTypeDtl_LicenseType] FOREIGN KEY([LicenseTypeId])
REFERENCES [dbo].[LicenseType] ([LicenseTypeId])
GO

ALTER TABLE [dbo].[LicenseTypeDtl] CHECK CONSTRAINT [FK_LicenseTypeDtl_LicenseType]
GO

EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'BASE PRICE PER TEAM FOR Organization -- base price per License for Player' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'TABLE',@level1name=N'LicenseTypeDtl', @level2type=N'COLUMN',@level2name=N'BasePrice'

--======== License Module =====
CREATE TABLE LicenseModule
(
	LicenseModuleId		INT IDENTITY
	,ModuleName			VARCHAR(500)
	,LookupName			VARCHAR(300)
	,IsActive			BIT
	,CreatedDate		DATETIME
);
ALTER TABLE LicenseModule ADD CONSTRAINT PK_LicenseModule PRIMARY KEY (LicenseModuleId);

--===== License Module Map =======
	
CREATE TABLE 	LicenseModuleMap
(
	LicenseModuleMapId		INT IDENTITY
	,LicenseTypeId			INT
	,LicenseSubTypeId		INT
	,LicenseModuleId		INT
	,IsActive				BIT
	,CreatedDate			DATETIME
);
ALTER TABLE LicenseModuleMap ADD CONSTRAINT PK_LicenseModuleMap PRIMARY KEY (LicenseModuleMapId);
ALTER TABLE LicenseModuleMap ADD CONSTRAINT FK_LicenseModuleMap_LicenseSubType FOREIGN KEY (LicenseSubTypeId)
	REFERENCES LicenseSubType(LicenseSubTypeId);
ALTER TABLE LicenseModuleMap ADD	CONSTRAINT FK_LicenseModuleMap_LicenseModule FOREIGN KEY (LicenseModuleId)
	REFERENCES LicenseModule(LicenseModuleId);
ALTER TABLE LicenseModuleMap ADD CONSTRAINT FK_LicenseModuleMap_LicenseType FOREIGN KEY(LicenseTypeId)
	REFERENCES LicenseType(LicenseTypeId);
	
--======== License feature =======

CREATE TABLE LicenseFeature
(
	LicenseFeatureId		INT IDENTITY
	,LicenseTypeId		INT
	,LicenseSubTypeId	INT
	,FeatureName		VARCHAR(MAX)
	,IsActive			BIT
	,CreatedDate		DATETIME
);
ALTER TABLE LicenseFeature ADD CONSTRAINT PK_LicenseFeature PRIMARY KEY (LicenseFeatureId);

--==== License Discount Rule =======
CREATE TABLE LicenseDiscountRule
(
	LicenseDiscountRuleId		INT IDENTITY
	,LicenseTypeId			INT
	,LicenseSubTypeId		INT
	,NoOfPlayerFrom			INT
	,NoOfPlayerTo			INT
	,NoOfTeamFrom			INT
	,NoOfTeamTo				INT
	,DiscountPercent		NUMERIC(5,2)
	,DiscountAmount			MONEY
	,IsActive				BIT
    ,CreatedDate			DATETIME
);
ALTER TABLE LicenseDiscountRule ADD	CONSTRAINT PK_LicenseDiscountRule PRIMARY KEY (LicenseDiscountRuleId);
ALTER TABLE LicenseDiscountRule ADD	CONSTRAINT FK_LicenseDiscountRule_LicenseType	FOREIGN KEY (LicenseTypeId)
	REFERENCES LicenseType(LicenseTypeId);
ALTER TABLE LicenseDiscountRule ADD	CONSTRAINT FK_LicenseDiscountRule_LicenseSubType	FOREIGN KEY (LicenseSubTypeId)
	REFERENCES LicenseSubType(LicenseSubTypeId);
	
--======= Org License
DROP TABLE OrgLicense;
CREATE TABLE [dbo].[OrgLicense](
	[OrgLicenseId] [int] IDENTITY(1,1) NOT NULL,
	[OrganizationId] [int] NULL,
	[LicenseTypeId] [int] NULL,
	[IsEnterPrise] [bit] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[LicenseSubTypeId] [int] NULL,
 CONSTRAINT [PK_OrgLicense] PRIMARY KEY CLUSTERED 
(
	[OrgLicenseId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[OrgLicense]  WITH CHECK ADD  CONSTRAINT [FK_OrgLicense_LicenseSubType] FOREIGN KEY([LicenseSubTypeId])
REFERENCES [dbo].[LicenseSubType] ([LicenseSubTypeId])
GO

ALTER TABLE [dbo].[OrgLicense] CHECK CONSTRAINT [FK_OrgLicense_LicenseSubType]
GO

ALTER TABLE [dbo].[OrgLicense]  WITH CHECK ADD  CONSTRAINT [FK_OrgLicense_LicenseType] FOREIGN KEY([LicenseTypeId])
REFERENCES [dbo].[LicenseType] ([LicenseTypeId])
GO

ALTER TABLE [dbo].[OrgLicense] CHECK CONSTRAINT [FK_OrgLicense_LicenseType]
GO

ALTER TABLE [dbo].[OrgLicense]  WITH CHECK ADD  CONSTRAINT [FK_OrgLicense_OrganizationInfo] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[OrgLicense] CHECK CONSTRAINT [FK_OrgLicense_OrganizationInfo]

--====== Org License Dtl

CREATE TABLE [dbo].[OrgLicenseDtl](
	[OrgLicenseDtlId] [int] IDENTITY(1,1) NOT NULL,
	[OrgLicenseId] [int] NULL,
	[NumberOfTeams] [int] NULL,
	[NumberOfPlayerLicense] [int] NULL,
	[LicensePrice] [money] NULL,
	[EffectiveFromDate] [datetime] NULL,
	[EffectiveToDate] [datetime] NULL,
	[Remarks] [varchar](500) NULL,
	[PaidDate] [datetime] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[IsUsedAsTrial] [bit] NULL,
	[TotalPeriodInMonth] [int] NULL,
	[NumberofPlayers] [int] NULL,
 CONSTRAINT [PK_OrgLicenseDtl] PRIMARY KEY CLUSTERED 
(
	[OrgLicenseDtlId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgLicenseDtl]  WITH CHECK ADD  CONSTRAINT [FK_OrgLicenseDtl_OrgLicense] FOREIGN KEY([OrgLicenseId])
REFERENCES [dbo].[OrgLicense] ([OrgLicenseId])
GO

ALTER TABLE [dbo].[OrgLicenseDtl] CHECK CONSTRAINT [FK_OrgLicenseDtl_OrgLicense]

--========= Org License For Player 

CREATE TABLE [dbo].[OrgLicenseForPlayer](
	[OrgLicenseForPlayerId] [int] IDENTITY(1,1) NOT NULL,
	[OrgLicenseId] [int] NULL,
	[UserId] [int] NULL,
	[EffectiveFromDate] [datetime] NULL,
	[EffectiveToDate] [datetime] NULL,
	[Remarks] [varchar](500) NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
 CONSTRAINT [PK_OrgLicenseForPlayer] PRIMARY KEY CLUSTERED 
(
	[OrgLicenseForPlayerId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[OrgLicenseForPlayer]  WITH CHECK ADD  CONSTRAINT [FK_OrgLicenseForPlayer_OrgLicense] FOREIGN KEY([OrgLicenseId])
REFERENCES [dbo].[OrgLicense] ([OrgLicenseId])
GO

ALTER TABLE [dbo].[OrgLicenseForPlayer] CHECK CONSTRAINT [FK_OrgLicenseForPlayer_OrgLicense]
GO

ALTER TABLE [dbo].[OrgLicenseForPlayer]  WITH CHECK ADD  CONSTRAINT [FK_OrgLicenseForPlayer_UserInfo] FOREIGN KEY([UserId])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[OrgLicenseForPlayer] CHECK CONSTRAINT [FK_OrgLicenseForPlayer_UserInfo]

--======== Player License ======

CREATE TABLE [dbo].[PlayerLicense](
	[PlayerLicenseId] [int] IDENTITY(1,1) NOT NULL,
	[LicenseTypeId] [int] NULL,
	[UserId] [int] NULL,
	[PlayerLicenseName] [varchar](200) NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[LicenseSubTypeId] [int] NULL,
 CONSTRAINT [PK_PlayerLicense] PRIMARY KEY CLUSTERED 
(
	[PlayerLicenseId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[PlayerLicense]  WITH CHECK ADD  CONSTRAINT [FK_PlayerLicense_LicenseSubType] FOREIGN KEY([LicenseSubTypeId])
REFERENCES [dbo].[LicenseSubType] ([LicenseSubTypeId])
GO

ALTER TABLE [dbo].[PlayerLicense] CHECK CONSTRAINT [FK_PlayerLicense_LicenseSubType]
GO

ALTER TABLE [dbo].[PlayerLicense]  WITH CHECK ADD  CONSTRAINT [FK_PlayerLicense_LicenseType] FOREIGN KEY([LicenseTypeId])
REFERENCES [dbo].[LicenseType] ([LicenseTypeId])
GO

ALTER TABLE [dbo].[PlayerLicense] CHECK CONSTRAINT [FK_PlayerLicense_LicenseType]
GO

ALTER TABLE [dbo].[PlayerLicense]  WITH CHECK ADD  CONSTRAINT [FK_PlayerLicense_UserInfo] FOREIGN KEY([UserId])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[PlayerLicense] CHECK CONSTRAINT [FK_PlayerLicense_UserInfo]
GO

--========== Player License Dtl ====

CREATE TABLE [dbo].[PlayerLicenseDtl](
	[PlayerLicenseDtlId] [int] IDENTITY(1,1) NOT NULL,
	[PlayerLicenseId] [int] NULL,
	[LicensePrice] [money] NULL,
	[EffectiveFromDate] [datetime] NULL,
	[EffectiveToDate] [datetime] NULL,
	[Remarks] [varchar](500) NULL,
	[PaidDate] [datetime] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[IsUsedAsTrial] [bit] NULL,
	[PaymentStatus] [varchar](20) NULL,
	[PaymentMethodSystemName] [varchar](max) NULL,
	[BillingAddressId] [int] NULL,
	[VatNumber] [varchar](100) NULL,
	[VatBillNumber] [varchar](100) NULL,
	[VatAmount] [money] NULL,
	[DiscountAmt] [money] NULL,
	[CardType] [nvarchar](max) NULL,
	[CardName] [nvarchar](max) NULL,
	[CardNumber] [nvarchar](max) NULL,
	[MaskedCreditCardNumber] [nvarchar](max) NULL,
	[CardCvv2] [nvarchar](max) NULL,
	[CardExpirationMonth] [nvarchar](max) NULL,
	[CardExpirationYear] [nvarchar](max) NULL,
	[AuthorizationTransactionId] [nvarchar](max) NULL,
	[AuthorizationTransactionCode] [nvarchar](max) NULL,
	[AuthorizationTransactionResult] [nvarchar](max) NULL,
	[CaptureTransactionId] [nvarchar](max) NULL,
	[CaptureTransactionResult] [nvarchar](max) NULL,
 CONSTRAINT [PK_PlayerLicenseDtl] PRIMARY KEY CLUSTERED 
(
	[PlayerLicenseDtlId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[PlayerLicenseDtl]  WITH CHECK ADD  CONSTRAINT [FK_PlayerLicenseDtl_PlayerLicense] FOREIGN KEY([PlayerLicenseId])
REFERENCES [dbo].[PlayerLicense] ([PlayerLicenseId])
GO

ALTER TABLE [dbo].[PlayerLicenseDtl] CHECK CONSTRAINT [FK_PlayerLicenseDtl_PlayerLicense]

--======= Player License for Organization ======

CREATE TABLE [dbo].[PlayerLicenseForOrg](
	[PlayerLicenseForOrgId] [int] IDENTITY(1,1) NOT NULL,
	[PlayerLicenseId] [int] NULL,
	[OrganizationId] [int] NULL,
	[EffectiveFromDate] [datetime] NULL,
	[EffectiveToDate] [datetime] NULL,
	[Remarks] [varchar](500) NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
 CONSTRAINT [PK_PlayerLicenseForOrg] PRIMARY KEY CLUSTERED 
(
	[PlayerLicenseForOrgId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[PlayerLicenseForOrg]  WITH CHECK ADD  CONSTRAINT [FK_PlayerLicenseForOrg_OrganizationInfo] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[PlayerLicenseForOrg] CHECK CONSTRAINT [FK_PlayerLicenseForOrg_OrganizationInfo]
GO

ALTER TABLE [dbo].[PlayerLicenseForOrg]  WITH CHECK ADD  CONSTRAINT [FK_PlayerLicenseForOrg_PlayerLicense] FOREIGN KEY([PlayerLicenseId])
REFERENCES [dbo].[PlayerLicense] ([PlayerLicenseId])
GO

ALTER TABLE [dbo].[PlayerLicenseForOrg] CHECK CONSTRAINT [FK_PlayerLicenseForOrg_PlayerLicense]


--======== DATE INSERT INTO TABLES ===========

SET IDENTITY_INSERT [dbo].[LicenseType] ON 

GO
INSERT [dbo].[LicenseType] ([LicenseTypeId], [EditionCategoryId], [LicenseTypeName], [LookupName], [LicenseDescription], [CssClass], [IsFree], [IsActive], [CreatedDate], [UpdatedDate]) VALUES (6, 2, N'Enterprise', N'enterprise', NULL, NULL, 0, 1, CAST(0x0000A62E00CB3E36 AS DateTime), NULL)
GO
INSERT [dbo].[LicenseType] ([LicenseTypeId], [EditionCategoryId], [LicenseTypeName], [LookupName], [LicenseDescription], [CssClass], [IsFree], [IsActive], [CreatedDate], [UpdatedDate]) VALUES (7, 2, N'Premium', N'premium', NULL, NULL, 0, 1, CAST(0x0000A62E00CB3E36 AS DateTime), NULL)
GO
INSERT [dbo].[LicenseType] ([LicenseTypeId], [EditionCategoryId], [LicenseTypeName], [LookupName], [LicenseDescription], [CssClass], [IsFree], [IsActive], [CreatedDate], [UpdatedDate]) VALUES (8, 1, N'Player License', N'playerlicense', NULL, NULL, 0, 1, CAST(0x0000A62E00CB3E36 AS DateTime), NULL)
GO
SET IDENTITY_INSERT [dbo].[LicenseType] OFF
GO
SET IDENTITY_INSERT [dbo].[LicenseSubType] ON 

GO
INSERT [dbo].[LicenseSubType] ([LicenseSubTypeId], [LicenseSubTypeName], [LookupName], [CreatedDate], [UpdatedDate], [IsActive]) VALUES (1, N'Team Admin', N'teamadmin', CAST(0x0000A62E00C90F82 AS DateTime), NULL, 0)
GO
INSERT [dbo].[LicenseSubType] ([LicenseSubTypeId], [LicenseSubTypeName], [LookupName], [CreatedDate], [UpdatedDate], [IsActive]) VALUES (2, N'PPN Only', N'ppnonly', CAST(0x0000A62E00C90F82 AS DateTime), NULL, 0)
GO
INSERT [dbo].[LicenseSubType] ([LicenseSubTypeId], [LicenseSubTypeName], [LookupName], [CreatedDate], [UpdatedDate], [IsActive]) VALUES (3, N'PPN Bundle With Admin', N'ppnbundlewithadmin', CAST(0x0000A62E00C90F82 AS DateTime), NULL, 1)
GO
SET IDENTITY_INSERT [dbo].[LicenseSubType] OFF
GO
SET IDENTITY_INSERT [dbo].[LicenseTypeDtl] ON 

GO
INSERT [dbo].[LicenseTypeDtl] ([LicenseTypeDtlId], [LicenseTypeId], [BasePrice], [PricePerAdditionTeam], [MaxPlayerAllowed], [IsDiscountPercent], [DiscountValue], [IsTrialAllowed], [TrialDays], [EffectiveDate], [Remarks], [CreatedDate], [UpdatedDate], [CutoffDays], [LicenseSubTypeId], [PricePerAdditionPlayer]) VALUES (1, 7, 50.0000, 12.0000, 25, 0, CAST(0.0000 AS Numeric(12, 4)), 0, 0, CAST(0x0000A6330089E878 AS DateTime), NULL, CAST(0x0000A6330089E878 AS DateTime), NULL, 5, 1, 2.0000)
GO
INSERT [dbo].[LicenseTypeDtl] ([LicenseTypeDtlId], [LicenseTypeId], [BasePrice], [PricePerAdditionTeam], [MaxPlayerAllowed], [IsDiscountPercent], [DiscountValue], [IsTrialAllowed], [TrialDays], [EffectiveDate], [Remarks], [CreatedDate], [UpdatedDate], [CutoffDays], [LicenseSubTypeId], [PricePerAdditionPlayer]) VALUES (2, 7, 50.0000, 12.0000, 25, 0, CAST(0.0000 AS Numeric(12, 4)), 0, 0, CAST(0x0000A6330089E878 AS DateTime), NULL, CAST(0x0000A6330089E878 AS DateTime), NULL, 5, 2, 2.0000)
GO
INSERT [dbo].[LicenseTypeDtl] ([LicenseTypeDtlId], [LicenseTypeId], [BasePrice], [PricePerAdditionTeam], [MaxPlayerAllowed], [IsDiscountPercent], [DiscountValue], [IsTrialAllowed], [TrialDays], [EffectiveDate], [Remarks], [CreatedDate], [UpdatedDate], [CutoffDays], [LicenseSubTypeId], [PricePerAdditionPlayer]) VALUES (3, 7, 70.0000, 20.0000, 25, 0, CAST(0.0000 AS Numeric(12, 4)), 0, 0, CAST(0x0000A6330089E878 AS DateTime), NULL, CAST(0x0000A6330089E878 AS DateTime), NULL, 5, 3, 2.0000)
GO
INSERT [dbo].[LicenseTypeDtl] ([LicenseTypeDtlId], [LicenseTypeId], [BasePrice], [PricePerAdditionTeam], [MaxPlayerAllowed], [IsDiscountPercent], [DiscountValue], [IsTrialAllowed], [TrialDays], [EffectiveDate], [Remarks], [CreatedDate], [UpdatedDate], [CutoffDays], [LicenseSubTypeId], [PricePerAdditionPlayer]) VALUES (4, 8, 20.0000, 0.0000, 0, 0, CAST(0.0000 AS Numeric(12, 4)), 0, 0, CAST(0x0000A6330089E878 AS DateTime), NULL, CAST(0x0000A6330089E878 AS DateTime), NULL, 5, NULL, 2.0000)
GO
INSERT [dbo].[LicenseTypeDtl] ([LicenseTypeDtlId], [LicenseTypeId], [BasePrice], [PricePerAdditionTeam], [MaxPlayerAllowed], [IsDiscountPercent], [DiscountValue], [IsTrialAllowed], [TrialDays], [EffectiveDate], [Remarks], [CreatedDate], [UpdatedDate], [CutoffDays], [LicenseSubTypeId], [PricePerAdditionPlayer]) VALUES (5, 6, 70.0000, 20.0000, 25, 0, CAST(0.0000 AS Numeric(12, 4)), 0, 0, CAST(0x0000A6330089E878 AS DateTime), NULL, CAST(0x0000A6330089E878 AS DateTime), NULL, 5, 1, 2.0000)
GO
INSERT [dbo].[LicenseTypeDtl] ([LicenseTypeDtlId], [LicenseTypeId], [BasePrice], [PricePerAdditionTeam], [MaxPlayerAllowed], [IsDiscountPercent], [DiscountValue], [IsTrialAllowed], [TrialDays], [EffectiveDate], [Remarks], [CreatedDate], [UpdatedDate], [CutoffDays], [LicenseSubTypeId], [PricePerAdditionPlayer]) VALUES (6, 6, 70.0000, 20.0000, 25, 0, CAST(0.0000 AS Numeric(12, 4)), 0, 0, CAST(0x0000A63300989D45 AS DateTime), NULL, CAST(0x0000A63300989D45 AS DateTime), NULL, 5, 2, 2.0000)
GO
INSERT [dbo].[LicenseTypeDtl] ([LicenseTypeDtlId], [LicenseTypeId], [BasePrice], [PricePerAdditionTeam], [MaxPlayerAllowed], [IsDiscountPercent], [DiscountValue], [IsTrialAllowed], [TrialDays], [EffectiveDate], [Remarks], [CreatedDate], [UpdatedDate], [CutoffDays], [LicenseSubTypeId], [PricePerAdditionPlayer]) VALUES (7, 6, 70.0000, 20.0000, 25, 0, CAST(0.0000 AS Numeric(12, 4)), 0, 0, CAST(0x0000A63300989D45 AS DateTime), NULL, CAST(0x0000A63300989D45 AS DateTime), NULL, 5, 3, 2.0000)
GO
SET IDENTITY_INSERT [dbo].[LicenseTypeDtl] OFF
GO
SET IDENTITY_INSERT [dbo].[LicenseDiscountRule] ON 

GO
INSERT [dbo].[LicenseDiscountRule] ([LicenseDiscountRuleId], [LicenseTypeId], [LicenseSubTypeId], [NoOfPlayerFrom], [NoOfPlayerTo], [NoOfTeamFrom], [NoOfTeamTo], [DiscountPercent], [DiscountAmount], [IsActive], [CreatedDate]) VALUES (2, 6, 1, 2, 3, 2, 1, CAST(10.00 AS Numeric(5, 2)), 1500.0000, 0, CAST(0x0000000000000000 AS DateTime))
GO
INSERT [dbo].[LicenseDiscountRule] ([LicenseDiscountRuleId], [LicenseTypeId], [LicenseSubTypeId], [NoOfPlayerFrom], [NoOfPlayerTo], [NoOfTeamFrom], [NoOfTeamTo], [DiscountPercent], [DiscountAmount], [IsActive], [CreatedDate]) VALUES (3, 7, 2, 2, 3, 2, 1, CAST(10.00 AS Numeric(5, 2)), 1500.0000, 1, NULL)
GO
SET IDENTITY_INSERT [dbo].[LicenseDiscountRule] OFF
GO
SET IDENTITY_INSERT [dbo].[LicenseModule] ON 

GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (1, N'Player Registration Online', N'playerregistration', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (2, N'Coach Registration Online', N'coachregistration', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (3, N'Calendar', N'calendar', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (4, N'Admin', N'admin', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (5, N'Team Management', N'teammanagement', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (6, N'Game Management', N'gamemanagement', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (7, N'Message and Notification', N'messagenotification', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (8, N'Account and Settings', N'accountsettings', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (9, N'Program Builder', N'programbuilder', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (10, N'KPM', N'kpm', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (11, N'Goal', N'goal', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (12, N'Survey', N'survey', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
INSERT [dbo].[LicenseModule] ([LicenseModuleId], [ModuleName], [LookupName], [IsActive], [CreatedDate]) VALUES (13, N'Reports', N'reports', 1, CAST(0x0000A63B009A861A AS DateTime))
GO
SET IDENTITY_INSERT [dbo].[LicenseModule] OFF
GO

--==========

INSERT INTO dbo.LicenseModuleMap ( LicenseTypeId, LicenseSubTypeId, LicenseModuleId,IsActive , CreatedDate )
VALUES 
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'playerregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'coachregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'calendar')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'programbuilder')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'kpm')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'goal')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'reports')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'playerregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'coachregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'calendar')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'admin')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'teammanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'gamemanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'messagenotification')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'accountsettings')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'reports')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'playerregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'coachregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'calendar')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'programbuilder')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'kpm')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'goal')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'reports')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'admin')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'teammanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'gamemanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'accountsettings')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'messagenotification')
		, 1, GETUTCDATE()),

	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'playerregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'coachregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'calendar')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'programbuilder')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'kpm')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'goal')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'reports')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'playerregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'coachregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'calendar')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'admin')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'teammanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'gamemanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'messagenotification')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'accountsettings')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'reports')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'playerregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'coachregistration')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'calendar')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'programbuilder')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'kpm')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'goal')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'reports')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'admin')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'teammanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'gamemanagement')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'accountsettings')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise')
		,(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'messagenotification')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'playerlicense')
		,NULL
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'programbuilder')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'playerlicense')
		,NULL
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'kpm')
		, 1, GETUTCDATE()),
	((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'playerlicense')
		,NULL
		,(SELECT LicenseModuleId FROM dbo.LicenseModule WHERE LookupName = 'goal')
		, 1, GETUTCDATE())
		
--=========== License Feature ==========

INSERT INTO dbo.LicenseFeature
        ( LicenseTypeId ,
          LicenseSubTypeId ,
          FeatureName ,
          IsActive , CreatedDate
        )
VALUES  
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'Calendar excluding Program Builder related Event',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'All Admin',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'Team Management',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'Game Management',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'Message and Notification',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'Account and Settings',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'Reports other than Program builder related',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'First Team : $50/month',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'teamadmin'),
	'Additional each Team : $12/month',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'Calendar other than Game and Tournament Type Event',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'Program Builder',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'KPM',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'Goals',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'Reports other than Program builder related',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'First Team : $50/month',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'Additional each Team : $12/month',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnonly'),
	'1 Team or 25 Players',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Calendar other than program Builder related',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Admin',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Team Management',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Game Management',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Message and Notification',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Account and Settings',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Program Builder',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'KPM',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Goals',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Reports other than Program builder related',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'First Team : $70/month',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),
	(SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE	LookupName = 'ppnbundlewithadmin'),
	'Additional Each Team: $20/month',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'playerlicense'),
	null,
	' $20/month',
	1, GETUTCDATE()),
((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'playerlicense'),
	null,
	' Program Builder',
	1, GETUTCDATE());

--======== License View ======

CREATE VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId,LD.LicenseSubTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LS.LicenseSubTypeId, LS.LicenseSubTypeName, LS.LookupName AS LicenseSubTypeLookup,
	LD.LicenseTypeDtlId, LD.BasePrice, LD.PricePerAdditionTeam, LD.MaxPlayerAllowed,LD.IsDiscountPercent, LD.DiscountValue
	, LD.IsTrialAllowed, LD.TrialDays, LD.EffectiveDate, LD.Remarks
FROM 
	[dbo].[LicenseType] L WITH (NOLOCK)
INNER JOIN
	[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
	ON L.LicenseTypeId = LD.LicenseTypeId
LEFT JOIN
	[dbo].[LicenseSubType] LS WITH (NOLOCK)
	ON LS.LicenseSubTypeId = LD.LicenseSubTypeId
	AND LS.IsActive = 1
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	LicenseSubTypeId, LicenseSubTypeName, LicenseSubTypeLookup,
	LicenseTypeDtlId, BasePrice, PricePerAdditionTeam, MaxPlayerAllowed,IsDiscountPercent, DiscountValue
	, IsTrialAllowed, TrialDays, EffectiveDate, Remarks
FROM License
WHERE 
	RowNumber = 1
	
--=============
create VIEW  VWOrgLicense
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId, O.IsEnterPrise, SUM(OD.NumberOfTeams) AS NumberOfTeams, SUM(OD.NumberOfPlayerLicense) AS NumberOfPlayerLicense, SUM(OD.NumberOfPlayers) AS NumberOfPlayers
FROM 
	dbo.OrgLicenseDtl OD WITH (NOLOCK)
INNER JOIN
	dbo.OrgLicense O WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OD.EffectiveFromDate AS DATE) AND CAST(OD.EffectiveToDate AS DATE)
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId, O.IsEnterPrise


--==== Active Organization License last effective Date
create VIEW  VWActiveOrgLicenseEffectiveDate
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise, MAX(OD.EffectiveFromDate) AS EffectiveFromDate
	,MAX(OD.EffectiveToDate) AS EffectiveToDate
FROM 
	dbo.OrgLicenseDtl OD WITH (NOLOCK)
INNER JOIN
	dbo.OrgLicense O WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OD.EffectiveFromDate AS DATE) AND CAST(OD.EffectiveToDate AS DATE)
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId, O.IsEnterPrise

	
--== to get Organization License last effective date
create VIEW  VWOrgLicenseEffectiveDate
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise, MAX(OD.EffectiveFromDate) AS EffectiveFromDate
	,MAX(OD.EffectiveToDate) AS EffectiveToDate
FROM 
	dbo.OrgLicenseDtl OD WITH (NOLOCK)
INNER JOIN
	dbo.OrgLicense O WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise

--==== Player license ====

ALTER VIEW [dbo].[VWPlayerLicense]
AS
WITH PL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY P.PlayerLicenseId ORDER BY PD.EffectiveFromDate DESC) AS RowNUmber
	,P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName, 
	PD.PlayerLicenseDtlId, PD.LicensePrice, PD.Remarks, PD.PaidDate, PD.IsUsedAsTrial,PD.EffectiveFromDate, PD.EffectiveToDate
FROM 
	[dbo].[PlayerLicense] P WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
	ON P.PlayerLicenseId = PD.PlayerLicenseId
)
SELECT PlayerLicenseId, LicenseTypeId, UserId, PlayerLicenseName, 
	PlayerLicenseDtlId, LicensePrice, Remarks, PaidDate, IsUsedAsTrial,EffectiveFromDate, EffectiveToDate
FROM PL
WHERE	
	PL.RowNUmber = 1
	
--=============


CREATE VIEW [dbo].[VWPlayerLicenseCurrent]
AS
SELECT P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName, 
	PD.PlayerLicenseDtlId, PD.LicensePrice, PD.Remarks, PD.PaidDate, PD.IsUsedAsTrial,PD.EffectiveFromDate, PD.EffectiveToDate
FROM 
	[dbo].[PlayerLicense] P WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
	ON P.PlayerLicenseId = PD.PlayerLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(PD.EffectiveFromDate AS DATE) AND CAST(PD.EffectiveToDate AS DATE)

--================

ALTER VIEW [dbo].[VWPlayerLicenseForOrg]
AS
WITH PLO 
AS
(
	SELECT ROW_NUMBER() OVER(PARTITION BY PL.OrganizationId ORDER BY PL.EffectiveFromDate) AS RowNumber
	,P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName
	,PL.PlayerLicenseForOrgId, PL.OrganizationId, PL.EffectiveFromDate, PL.EffectiveToDate, PL.Remarks
	FROM
		[dbo].[PlayerLicense] P WITH (NOLOCK)
	INNER JOIN
		[dbo].[PlayerLicenseForOrg] PL WITH (NOLOCK)
		ON P.PlayerLicenseId = PL.PlayerLicenseId
)
SELECT PlayerLicenseId, LicenseTypeId,UserId, PlayerLicenseName
	,PlayerLicenseForOrgId, OrganizationId, EffectiveFromDate, EffectiveToDate, Remarks
FROM
	PLO
WHERE 
	RowNumber = 1
	
--=======================

ALTER VIEW [dbo].[VWPlayerOrgLicense]
AS
SELECT PL.PlayerLicenseId AS LicenseId, PL.UserId As UserId, PL.LicenseTypeId As LicenseTypeId
, PLO.PlayerLicenseForOrgId AS PlayerOrgLicenseId, PLO.OrganizationId AS OrganizationId, PLO.Remarks, CAST(0 AS BIT) IsOwnedByOrg
FROM
	[dbo].[PlayerLicense] PL WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseForOrg] PLO WITH (NOLOCK)
	ON PL.PlayerLicenseId = PLO.PlayerLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(PLO.EffectiveFromDate AS DATE) AND CAST(PLO.EffectiveToDate AS DATE)
UNION ALL
SELECT OL.OrgLicenseId AS LicenseId, OLP.UserId As UserId, OL.LicenseTypeId As LicenseTypeId
,OLP.OrgLicenseForPlayerId AS PlayerOrgLicenseId, OL.OrganizationId As OrganizationId, OLP.Remarks, CAST(1 AS BIT) IsOwnedByOrg
FROM 
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	ON OL.OrgLicenseId = OLP.OrgLicenseId
WHERE 
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OLP.EffectiveFromDate AS DATE) AND CAST(OLP.EffectiveToDate AS DATE)
	
--==== 13-Jul-2016 ==========

ALTER VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId,LD.LicenseSubTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LS.LicenseSubTypeId, LS.LicenseSubTypeName, LS.LookupName AS LicenseSubTypeLookup,
	LD.LicenseTypeDtlId, LD.BasePrice, LD.PricePerAdditionTeam,LD.PricePerAdditionPlayer, LD.MaxPlayerAllowed,LD.IsDiscountPercent, LD.DiscountValue
	, LD.IsTrialAllowed, LD.TrialDays, LD.EffectiveDate, LD.Remarks
FROM 
	[dbo].[LicenseType] L WITH (NOLOCK)
INNER JOIN
	[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
	ON L.LicenseTypeId = LD.LicenseTypeId
LEFT JOIN
	[dbo].[LicenseSubType] LS WITH (NOLOCK)
	ON LS.LicenseSubTypeId = LD.LicenseSubTypeId
	AND LS.IsActive = 1
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	LicenseSubTypeId, LicenseSubTypeName, LicenseSubTypeLookup,
	LicenseTypeDtlId, BasePrice, PricePerAdditionTeam, PricePerAdditionPlayer, MaxPlayerAllowed,IsDiscountPercent, DiscountValue
	, IsTrialAllowed, TrialDays, EffectiveDate, Remarks
FROM License
WHERE 
	RowNumber = 1
GO