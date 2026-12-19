/****** Object:  Table [dbo].[StationType]    Script Date: 5/9/2017 5:54:43 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[StationType](
	[StationTypeId] [int] IDENTITY(1,1) NOT NULL,
	[StationTypeName] [varchar](60) NOT NULL,
	[LookupName] [varchar](60) NULL,
	[IsActive] [bit] NULL,
	[OrganizationTypeId] [int] NULL,
 CONSTRAINT [PK_StationType] PRIMARY KEY CLUSTERED 
(
	[StationTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[StationType]  WITH CHECK ADD FOREIGN KEY([OrganizationTypeId])
REFERENCES [dbo].[OrganizationType] ([OrganizationTypeId])
GO


/****** Object:  Table [dbo].[Station]    Script Date: 5/9/2017 5:54:31 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Station](
	[StationId] [bigint] IDENTITY(1,1) NOT NULL,
	[StationName] [nvarchar](255) NOT NULL,
	[LocationId] [bigint] NULL,
	[OpeningHour] [time](7) NULL,
	[ClosingHour] [time](7) NULL,
	[StationTypeId] [int] NULL,
	[FeePerThirtyMinutes] [decimal](18, 2) NULL,
	[Description] [varchar](max) NULL,
	[IsActive] [bit] NULL,
	[ImagePath] [varchar](500) NULL,
	[ThumbnailPath] [varchar](500) NULL,
	[OrganizationId] [int] NOT NULL,
	[StationTimeZone] [varchar](100) NULL,
	[CreatedBy] [int] NULL,
	[UpdatedBy] [int] NULL,
	[DeletedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[DeletedDate] [datetime] NULL,
 CONSTRAINT [PK_Station] PRIMARY KEY CLUSTERED 
(
	[StationId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Station]  WITH CHECK ADD  CONSTRAINT [FK_Station_Location] FOREIGN KEY([LocationId])
REFERENCES [dbo].[Location] ([LocationId])
GO

ALTER TABLE [dbo].[Station] CHECK CONSTRAINT [FK_Station_Location]
GO

ALTER TABLE [dbo].[Station]  WITH CHECK ADD  CONSTRAINT [FK_Station_OrganizationInfo] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[Station] CHECK CONSTRAINT [FK_Station_OrganizationInfo]
GO

ALTER TABLE [dbo].[Station]  WITH CHECK ADD  CONSTRAINT [FK_Station_StationType] FOREIGN KEY([StationTypeId])
REFERENCES [dbo].[StationType] ([StationTypeId])
GO

ALTER TABLE [dbo].[Station] CHECK CONSTRAINT [FK_Station_StationType]
GO


/****** Object:  Table [dbo].[ReservationType]    Script Date: 5/9/2017 5:53:59 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[ReservationType](
	[ReservationTypeId] [int] IDENTITY(1,1) NOT NULL,
	[ReservationTypeName] [varchar](60) NOT NULL,
	[LookUpName] [varchar](60) NULL,
	[IsActive] [bit] NULL,
 CONSTRAINT [PK_ReservationType] PRIMARY KEY CLUSTERED 
(
	[ReservationTypeId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO



/****** Object:  Table [dbo].[ReservationRequest]    Script Date: 5/9/2017 5:53:35 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[ReservationRequest](
	[RequestId] [int] IDENTITY(1,1) NOT NULL,
	[RequestStatus] [tinyint] NULL,
	[OrganizationId] [int] NOT NULL,
	[StationId] [bigint] NOT NULL,
	[Timezone] [varchar](100) NOT NULL,
	[ReservationTypeId] [int] NULL,
	[Title] [nchar](100) NOT NULL,
	[Description] [nchar](500) NULL,
	[StartDate] [datetime] NOT NULL,
	[EndDate] [datetime] NOT NULL,
	[ReservedBy] [int] NULL,
	[ReservationFee] [decimal](17, 2) NULL,
	[GroupId] [varchar](50) NULL,
	[ApprovedBy] [int] NULL,
	[CreatedBy] [int] NULL,
	[UpdatedBy] [int] NULL,
	[DeletedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[DeletedDate] [datetime] NULL,
 CONSTRAINT [PK_ReservationRequest] PRIMARY KEY CLUSTERED 
(
	[RequestId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[ReservationRequest]  WITH CHECK ADD  CONSTRAINT [FK_ReservationRequest_OrganizationInfo] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[ReservationRequest] CHECK CONSTRAINT [FK_ReservationRequest_OrganizationInfo]
GO

ALTER TABLE [dbo].[ReservationRequest]  WITH CHECK ADD  CONSTRAINT [FK_ReservationRequest_ReservationType] FOREIGN KEY([ReservationTypeId])
REFERENCES [dbo].[ReservationType] ([ReservationTypeId])
GO

ALTER TABLE [dbo].[ReservationRequest] CHECK CONSTRAINT [FK_ReservationRequest_ReservationType]
GO

ALTER TABLE [dbo].[ReservationRequest]  WITH CHECK ADD  CONSTRAINT [FK_ReservationRequest_Station] FOREIGN KEY([StationId])
REFERENCES [dbo].[Station] ([StationId])
GO

ALTER TABLE [dbo].[ReservationRequest] CHECK CONSTRAINT [FK_ReservationRequest_Station]
GO


/****** Object:  Table [dbo].[Reservation]    Script Date: 5/9/2017 5:46:55 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[Reservation](
	[ReservationId] [bigint] IDENTITY(1,1) NOT NULL,
	[StationId] [bigint] NOT NULL,
	[OrganizationId] [int] NULL,
	[ReservedBy] [int] NOT NULL,
	[ReservationTypeId] [int] NULL,
	[Title] [varchar](60) NOT NULL,
	[Description] [varchar](2000) NULL,
	[StartDate] [datetime] NULL,
	[EndDate] [datetime] NULL,
	[TimeZone] [varchar](150) NULL,
	[Amount] [decimal](18, 2) NULL,
	[IsPaid] [bit] NULL,
	[GroupId] [uniqueidentifier] NULL,
	[RequestId] [int] NULL,
	[CreatedBy] [int] NULL,
	[UpdatedBy] [int] NULL,
	[DeletedBy] [int] NULL,
	[CreatedDate] [datetime] NULL,
	[UpdatedDate] [datetime] NULL,
	[DeletedDate] [datetime] NULL,
 CONSTRAINT [PK_Reservation] PRIMARY KEY CLUSTERED 
(
	[ReservationId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[Reservation]  WITH CHECK ADD  CONSTRAINT [FK_Reservation_ReservationRequest] FOREIGN KEY([RequestId])
REFERENCES [dbo].[ReservationRequest] ([RequestId])
GO

ALTER TABLE [dbo].[Reservation] CHECK CONSTRAINT [FK_Reservation_ReservationRequest]
GO

ALTER TABLE [dbo].[Reservation]  WITH CHECK ADD  CONSTRAINT [FK_Reservation_ReservationType] FOREIGN KEY([ReservationTypeId])
REFERENCES [dbo].[ReservationType] ([ReservationTypeId])
GO

ALTER TABLE [dbo].[Reservation] CHECK CONSTRAINT [FK_Reservation_ReservationType]
GO

ALTER TABLE [dbo].[Reservation]  WITH CHECK ADD  CONSTRAINT [FK_Reservation_Station] FOREIGN KEY([StationId])
REFERENCES [dbo].[Station] ([StationId])
GO

ALTER TABLE [dbo].[Reservation] CHECK CONSTRAINT [FK_Reservation_Station]
GO


/****** Object:  Table [dbo].[ReservationPayment]    Script Date: 5/9/2017 5:52:54 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

SET ANSI_PADDING ON
GO

CREATE TABLE [dbo].[ReservationPayment](
	[ReservationPaymentId] [bigint] IDENTITY(1,1) NOT NULL,
	[ReservationId] [bigint] NULL,
	[ReservationFee] [numeric](17, 2) NULL,
	[PaidDate] [datetime] NULL,
	[PaidBy] [int] NULL,
	[Remarks] [varchar](500) NULL,
	[PaymentStatusId] [int] NULL,
	[PaymentMethodSystemName] [varchar](20) NULL,
	[BillingAddressId] [int] NULL,
	[VatNumber] [varchar](50) NULL,
	[VatBillNumber] [varchar](50) NULL,
	[VatAmount] [money] NULL,
	[CardType] [varchar](max) NULL,
	[CardName] [varchar](max) NULL,
	[CardNumber] [varchar](max) NULL,
	[MaskedCreditCardNumber] [varchar](max) NULL,
	[CardCvv2] [varchar](max) NULL,
	[CardExpirationMonth] [varchar](max) NULL,
	[CardExpirationYear] [varchar](max) NULL,
	[AuthorizationTransactionId] [varchar](max) NULL,
	[AuthorizationTransactionCode] [varchar](max) NULL,
	[AuthorizationTransactionResult] [varchar](max) NULL,
	[CaptureTransactionId] [varchar](max) NULL,
	[CaptureTransactionResult] [varchar](max) NULL,
	[PaymentGUID] [uniqueidentifier] NULL,
	[TransactionFee] [numeric](12, 2) NULL,
	[CreditCardFee] [numeric](12, 2) NULL,
	[CheckOutPrice] [numeric](17, 2) NULL,
	[NetPayAmt] [numeric](17, 2) NULL,
	[OrgCommission] [numeric](12, 2) NULL,
	[CreditCardFeesByInvitee] [bit] NULL,
	[TransactionFeesByInvitee] [bit] NULL,
	[RefundedAmount] [numeric](17, 2) NULL,
	[ChequeNumber] [varchar](50) NULL,
	[DiscountAmount] [numeric](17, 2) NULL,
	[IsGroupPayment] [bit] NULL,
	[IsSettled] [bit] NULL,
 CONSTRAINT [PK_ReservationPayment] PRIMARY KEY CLUSTERED 
(
	[ReservationPaymentId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[ReservationPayment]  WITH CHECK ADD  CONSTRAINT [FK_ReservationPayment_Reservation] FOREIGN KEY([ReservationId])
REFERENCES [dbo].[Reservation] ([ReservationId])
GO

ALTER TABLE [dbo].[ReservationPayment] CHECK CONSTRAINT [FK_ReservationPayment_Reservation]
GO


/****** Object:  Table [dbo].[ReservationPaymentDetail]    Script Date: 5/9/2017 5:53:16 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ReservationPaymentDetail](
	[ReservationPaymentDetailId] [bigint] IDENTITY(1,1) NOT NULL,
	[ReservationPaymentId] [bigint] NULL,
	[ReservationId] [bigint] NULL,
	[ReservationFee] [numeric](17, 2) NULL,
 CONSTRAINT [PK_ReservationPaymentDetail] PRIMARY KEY CLUSTERED 
(
	[ReservationPaymentDetailId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[ReservationPaymentDetail]  WITH CHECK ADD  CONSTRAINT [FK_ReservationPaymentDetail_Reservation] FOREIGN KEY([ReservationId])
REFERENCES [dbo].[Reservation] ([ReservationId])
GO

ALTER TABLE [dbo].[ReservationPaymentDetail] CHECK CONSTRAINT [FK_ReservationPaymentDetail_Reservation]
GO

ALTER TABLE [dbo].[ReservationPaymentDetail]  WITH CHECK ADD  CONSTRAINT [FK_ReservationPaymentDetail_ReservationPayment] FOREIGN KEY([ReservationPaymentId])
REFERENCES [dbo].[ReservationPayment] ([ReservationPaymentId])
GO

ALTER TABLE [dbo].[ReservationPaymentDetail] CHECK CONSTRAINT [FK_ReservationPaymentDetail_ReservationPayment]
GO

--=============
ALTER TABLE EventMeta
ADD CONSTRAINT FK_EventMeta_Reservation FOREIGN KEY (ReservationId) REFERENCES Reservation (ReservationId);




