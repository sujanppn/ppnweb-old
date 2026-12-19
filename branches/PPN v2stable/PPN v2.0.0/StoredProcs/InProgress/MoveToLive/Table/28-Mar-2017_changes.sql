--========== 28-Mar-2017 ========
--=========== AUDIT TABLE FOR PAYMENTS ===========
CREATE TABLE [dbo].[EventPaymentAudit]
(
	EventPaymentAuditId		INT IDENTITY,
	ActionType		VARCHAR(30),
	[EventPaymentId] [int] ,
	[EventMetaId] [bigint] NULL,
	[EventFee] [numeric](17, 2) NULL,
	[PaidDate] [datetime] NULL,
	[PaidBy] [int] NULL,
	[Remarks] [varchar](500) NULL,
	[PaymentStatusId] [int] NULL,
	[PaymentMethodSystemName] [varchar](max) NULL,
	[BillingAddressId] [int] NULL,
	[VatNumber] [varchar](30) NULL,
	[VatBillNumber] [varchar](30) NULL,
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
	[IsSettled] [bit] NULL
	,ChangedBy		INT
	,ChangedDate	DATETIME
);
ALTER TABLE EventPaymentAudit ADD CONSTRAINT PK_EventPaymentAudit PRIMARY KEY (EventPaymentAuditId);

--============

CREATE TABLE [dbo].[EventPaymentDtlAudit](
	EventPaymentDtlAuditId INT IDENTITY
	,ActionType			VARCHAR(30)
	,[EventPaymentDtlId] [int] ,
	[EventPaymentId] [int] NULL,
	[EventMetaId] [bigint] NULL,
	[EventFee] [numeric](17, 2) NULL
	,ChangedBy		INT
	,ChangedDate	DATETIME
) 
ALTER TABLE EventPaymentDtlAudit ADD CONSTRAINT PK_EventPaymentDtlAudit PRIMARY KEY (EventPaymentDtlAuditId);

--=================

CREATE TABLE [dbo].[OrgPaymentAudit]
(
	OrgPaymentAuditId	INT IDENTITY,
	ActionType		VARCHAR(30),
	[OrgPaymentId] [int] ,
	[OrganizationId] [int] NULL,
	[Amount] [money] NULL,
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
	[RefundedAmount] [money] NULL
	,ChangedBy		INT
	,ChangedDate	DATETIME
 );
 ALTER TABLE OrgPaymentAudit ADD CONSTRAINT PK_OrgPaymentAudit PRIMARY KEY (OrgPaymentAuditId);
 
 --====================
 
CREATE TABLE [dbo].[OrgPaymentDtlAudit]
(
	OrgPaymentDtlAuditId	INT IDENTITY,
	ActionType			VARCHAR(30),
	[OrgPaymentDtlId] [int] ,
	[OrgPaymentId] [int] NULL,
	[EventPaymentId] [int] NULL,
	[PaidAmount] [numeric](15, 2) NULL
	,ChangedBy		INT
	,ChangedDate	DATETIME
);
ALTER TABLE OrgPaymentDtlAudit ADD CONSTRAINT PK_OrgPaymentDtlAudit PRIMARY KEY (OrgPaymentDtlAuditId);

--==================

ALTER TABLE PlayerActivityMeasurement ADD EvaluationPoint INT;

UPDATE b	
	set b.EvaluationPoint = a.EvaluationPoint
FROM 
PlayerActivityMeasurement b
INNER JOIN
	PlayerActivityAccuracy a
	on a.tryoutId = b.tryoutid
	and a.pbTemplateActivityId = B.pbTemplateActivityId
	

--======== 29-Mar-2017 =============
CREATE TABLE InjuryStatus
(
	InjuryStatusId	INT IDENTITY
	,InjuryStatusName	VARCHAR(40)
	,SportsId			INT
	,Color			VARCHAR(10)
	,LookUpName		VARCHAR(40)
);
ALTER TABLE InjuryStatus ADD CONSTRAINT PK_InjuryStatus PRIMARY KEY (InjuryStatusId);
ALTER TABLE InjuryStatus ADD CONSTRAINT FK_InjuryStatus_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);


CREATE TABLE InjuryType
(
	InjuryTypeId	INT IDENTITY
	,InjuryTypeName	VARCHAR(100)
	,SportsId		INT
	,LookUpName		VARCHAR(100)
);
ALTER TABLE InjuryType ADD CONSTRAINT PK_InjuryType PRIMARY KEY (InjuryTypeId);
ALTER TABLE InjuryType ADD CONSTRAINT FK_InjuryType_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);

--===========
ALTER TABLE UserUnavailableNote ADD InjuryStatusId INT, InjuryTypeId INT;

ALTER TABLE UserUnavailableNote ADD CONSTRAINT FK_UserUnavailableNote_InjuryStatus FOREIGN KEY (InjuryStatusId)
	REFERENCES InjuryStatus(InjuryStatusId);

ALTER TABLE UserUnavailableNote ADD CONSTRAINT FK_UserUnavailableNote_InjuryType FOREIGN KEY (InjuryTypeId)
	REFERENCES InjuryType(InjuryTypeId);

--=========== 31-Mar-2017 =======

INSERT INTO InjuryStatus
(InjuryStatusName, SportsId, Color, LookupName)
VALUES
('Available',null,'#009900','available')
,('Caution',null,'#e6e600','caution')
,('Unavailable',null,'#ff0000','unavailable')
,('Returning',null,'#0000cc','returning')
,('Absent',null,'#b33c00','absent')
,('On Loan',null,'#999966','onloan');

INSERT INTO InjuryType
(InjuryTypeName, SportsId, LookupName)
VALUES
('Soft Tissue',null, 'softtissue')
,('Other Contact',null, 'othercontact')
,('Other Non Contact',null, 'othernoncontact');

ALTER TABLE UserUnavailableNote ADD SportsId INT;
ALTER TABLE UserUnavailableNote ADD CONSTRAINT FK_UserUnavailableNote_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);
	
ALTER TABLE UserUnavailableNote ADD OrganizationId INT;
ALTER TABLE UserUnavailableNote ADD CONSTRAINT FK_UserUnavailableNote_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
	
--========= 03-Apr-2017 ============
ALTER TABLE AvailableState ADD LookupName VARCHAR(50);
UPDATE AvailableState set LookupName = lower(replace(AvailState,' ',''));

ALTER TABLE OrgMembershipPayment ADD IsSettled BIT;

--ALTER TABLE OrgManagementSettings ADD EnableCashnCheque BIT, EnableStationReservation BIT;

CREATE TABLE OrgPaymentSettingByPPN
(
	OrgPaymentSettingByPPNId INT IDENTITY
	,OrganizationId INT
	,EnableLicenseFee BIT
	,EnableOrgMembershipFee BIT
	,EnableEventFee BIT
	,EnableStationReservation BIT
	,EnableCashNCheque	BIT
	,CreatedBy		INT
	,CreatedDate	DATETIME
);
ALTER TABLE OrgPaymentSettingByPPN ADD CONSTRAINT PK_OrgPaymentSettingByPPN PRIMARY KEY (OrgPaymentSettingByPPNId);
ALTER TABLE OrgPaymentSettingByPPN ADD CONSTRAINT FK_OrgPaymentSettingByPPN_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);

ALTER TABLE OrgManagementSettings DROP COLUMN EnableLicenseFee, EnableEventFee,EnableOrgMembership;

--===============

ALTER TABLE AvailableState ADD Color VARCHAR(10);

UPDATE AvailableState
SET
	Color = '#c2c2a3'
	
--==============
ALTER TABLE EventMeta DROP COLUMN PayIndividually;
ALTER TABLE EventMeta ADD EventDocumentName VARCHAR(500), SingleFeeForGroupEvent BIT;

