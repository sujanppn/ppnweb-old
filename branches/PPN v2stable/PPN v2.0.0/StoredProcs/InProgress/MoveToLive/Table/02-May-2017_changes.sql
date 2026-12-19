--========= 2-May-2017 ========
ALTER TABLE OrgMembershipPayment ADD NetPayAmt NUMERIC(12,2), CreditCardFeesByInvitee BIT, TransactionFeesByInvitee BIT;

--====== 03-May-2017 ==============


ALTER  VIEW [dbo].[VWLatestOrgMembershipPaidBill] AS
WITH paidbill
AS(
SELECT ROW_NUMBER() OVER(PARTITION BY MR.OrgMembershipRegistrationId ORDER BY OMB.FromDate DESC) AS RowNumber
	,MR.OrganizationId, Mr.UserId, MR.OrgMembershipRegistrationId, OMB.OrgMembershipBillId, OMB.FromDate, OMB.ToDate
	,OMB.MembershipFee, OMB.DiscountAmt, OMB.TaxAmt, OMB.TotalAmt
FROM
	[dbo].[OrgMembershipRegistration] MR WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
	ON OMB.OrgMembershipRegistrationId = MR.OrgMembershipRegistrationId
INNER JOIN
	[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
INNER JOIN
	[dbo].[PaymentStatus] PS WITH (NOLOCK)
	ON PS.PaymentStatusId = OMP.PaymentStatusId
WHERE
	PS.LookupName <> 'cancel'
)
SELECT * FROM paidbill
WHERE RowNumber = 1;


--================= 05-May-2017 =========
ALTER TABLE OrgMembershipRegistration ADD AutoCancelMembership BIT, CancelBy INT , CancelledDate DateTime, CancelFrom DateTime;
ALTER TABLE OrgPaymentSetting ADD OrgMembershipCreditcardfeeByUser BIT, OrgMembershipTransactionfeeByUser BIT;

--==========
CREATE TABLE [dbo].[CardNumber](
[Id] [int] NOT NULL IDENTITY,
[CardType] [varchar](50) NULL,
[CardName] [nvarchar](512) NULL,
[CardNumber] [varchar](50) NULL,
[MaskedCreditCardNumber] [varchar](50) NULL,
[CardCvv2] [varchar](10) NULL,
[CardExpirationMonth] [varchar](10) NULL,
[CardExpirationYear] [varchar](10) NULL,
[UserId] [int] NOT NULL,
[CreatedOnUtc] [datetime] NULL,
[UpdateOnUtc] [datetime] NULL,
[OrganizationId] [int] NULL,
CONSTRAINT [PK_CardNumber] PRIMARY KEY CLUSTERED
(
[Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

ALTER TABLE [dbo].[CardNumber]  WITH CHECK ADD  CONSTRAINT [FK_CardNumber_OrganizationInfo] FOREIGN KEY([OrganizationId])
REFERENCES [dbo].[OrganizationInfo] ([OrganizationId])
GO

ALTER TABLE [dbo].[CardNumber] CHECK CONSTRAINT [FK_CardNumber_OrganizationInfo]
GO

ALTER TABLE [dbo].[CardNumber]  WITH CHECK ADD  CONSTRAINT [FK_CardNumber_UserInfo] FOREIGN KEY([UserId])
REFERENCES [dbo].[UserInfo] ([UserId])
GO

ALTER TABLE [dbo].[CardNumber] CHECK CONSTRAINT [FK_CardNumber_UserInfo]
GO

--===========
UPDATE MeasurementUnit
SET ShortName = ''
WHERE 
	SHORTNAME = 'nos'