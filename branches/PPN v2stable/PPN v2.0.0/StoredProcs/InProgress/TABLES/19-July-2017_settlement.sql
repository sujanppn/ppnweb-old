USE [DEV_June42015]
GO

/****** Object:  Table [dbo].[Settlement]    Script Date: 7/19/2017 4:22:59 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Settlement](
	[SettlementId] [int] IDENTITY(1,1) NOT NULL,
	[ModuleName] [varchar](100) NOT NULL,
	[OrganizationId] [int] NULL,
	[Amount] [money] NOT NULL,
	[ReferenceFile] [varchar](max) NULL,
	[ReferenceFileCode] [varchar](200) NULL,
	[CreatedDate] [datetime] NULL,
	[CreatedBy] [int] NULL,
	[PaidDate] [datetime] NULL,
	[PaidBy] [int] NULL,
	[ApprovedBy] [int] NULL,
	[ApprovedDate] [datetime] NULL,
	[PaymentType] [varchar](30) NULL,
	[TransactionNo] [varchar](50) NULL,
	[BankName] [varchar](100) NULL,
	[AccountName] [varchar](50) NULL,
	[BankBranchAddress] [varchar](500) NULL,
	[AccountNumber] [varchar](50) NULL,
	[PaymentStatusId] [int] NULL,
	[RefundedAmount] [money] NULL,
 CONSTRAINT [PK_Settlement] PRIMARY KEY CLUSTERED 
(
	[SettlementId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
--========================= SettlementDetail
CREATE TABLE [dbo].[SettlementDetail](
	[SettlementDetailId] [int] IDENTITY(1,1) NOT NULL,
	[SettlementId] [int] NOT NULL,
	[ModulePaymentId] [int] NULL,
	[PaidAmount] [numeric](15, 2) NULL,
 CONSTRAINT [PK_SettlementDetail] PRIMARY KEY CLUSTERED 
(
	[SettlementDetailId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[SettlementDetail]  WITH CHECK ADD  CONSTRAINT [FK_SettlementDetail_Settlement] FOREIGN KEY([SettlementId])
REFERENCES [dbo].[Settlement] ([SettlementId])
GO

ALTER TABLE [dbo].[SettlementDetail] CHECK CONSTRAINT [FK_SettlementDetail_Settlement]
GO