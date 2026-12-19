--====== 15-Aug-2016 ==========
INSERT INTO DocumentType
(DocumentName, DisplayOrder, IsActive, CreatedDate)
VALUES
('Player Evaluation', 1,1,GETUTCDATE());

Alter Table DocumentType ADD LookUpName VARCHAR(60);

UPDATE DocumentType
SET
	LookUpName = lower(replace(DocumentName,' ',''))
	
--=====
ALTER TABLE OrganizationInfo ADD BrandImage VARCHAR(MAX);

ALTER TABLE OrganizationInfo ADD OrgIntroduction VARCHAR(MAX);

--=======

CREATE TABLE AdvancePayment
(
	AdvancePaymentId	INT IDENTITY
	,BillPaymentId	INT
	,AdvanceAmount			MONEY
	,AdvanceRemainingAmt	MONEY
);
ALTER TABLE AdvancePayment ADD CONSTRAINT PK_AdvancePayment	PRIMARY KEY(AdvancePaymentId);
ALTER TABLE AdvancePayment ADD CONSTRAINT FK_AdvancePayment_BillPayment FOREIGN KEY (BillPaymentId)
	REFERENCES	BillPayment(BillPaymentId);

	

ALTER TABLE OrgLicenseBill ADD AdvancePaymentId INT, AdvancePaidAmount MONEY;
ALTER TABLE OrgLicenseExceedBill ADD AdvancePaymentId INT, AdvancePaidAmount MONEY;
ALTER TABLE PlayerLicenseBill  ADD AdvancePaymentId INT, AdvancePaidAmount MONEY;

ALTER TABLE OrgLicenseBill ADD CONSTRAINT FK_OrgLicenseBill_AdvancePayment FOREIGN KEY (AdvancePaymentId)
	REFERENCES AdvancePayment(AdvancePaymentId);

ALTER TABLE OrgLicenseExceedBill ADD CONSTRAINT FK_OrgLicenseExceedBill_AdvancePayment FOREIGN KEY (AdvancePaymentId)
	REFERENCES AdvancePayment(AdvancePaymentId);

ALTER TABLE PlayerLicenseBill ADD CONSTRAINT FK_PlayerLicenseBill_AdvancePayment FOREIGN KEY (AdvancePaymentId)
	REFERENCES AdvancePayment(AdvancePaymentId);
	
--========

CREATE TABLE PlayerLicensePayment
(
	PlayerLicensePaymentId		INT IDENTITY
	,UserId					INT
	,TotalAmount				MONEY
	,PaidDate				DATETIME
	,PaidBy					INT
	,Remarks				VARCHAR(500)
	,PaymentStatus			varchar(20) NULL
	,PaymentMethodSystemName	varchar(max) NULL
	,BillingAddressId		int NULL
	,VatNumber				varchar(30) NULL
	,VatBillNumber			varchar(30) NULL
	,VatAmount				money NULL
	,DiscountAmt			money NULL
	,CardType				nvarchar(max) NULL
	,CardName				nvarchar(max) NULL
	,CardNumber				nvarchar(max) NULL
	,MaskedCreditCardNumber nvarchar(max) NULL
	,CardCvv2				nvarchar(max) NULL
	,CardExpirationMonth	nvarchar(max) NULL
	,CardExpirationYear		nvarchar(max) NULL
	,AuthorizationTransactionId		nvarchar(max) NULL
	,AuthorizationTransactionCode	nvarchar(max) NULL
	,AuthorizationTransactionResult nvarchar(max) NULL
	,CaptureTransactionId			nvarchar(max) NULL
	,CaptureTransactionResult	nvarchar(max) NULL
)
ALTER TABLE PlayerLicensePayment ADD CONSTRAINT PK_PlayerLicensePayment PRIMARY KEY (PlayerLicensePaymentId);
ALTER TABLE PlayerLicensePayment ADD CONSTRAINT FK_PlayerLicensePayment_UserInfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE PlayerLicensePayment ADD CONSTRAINT FK_PlayerLicensePayment_UserInfo2 FOREIGN KEY (PaidBy)
	REFERENCES UserInfo(UserId);
	
	
--============== 16-Aug-2016 =========


CREATE TABLE AdvancePayment
(
	AdvancePaymentId	INT IDENTITY
	,BillPaymentId	INT
	,AdvanceAmount			MONEY
	,AdvanceRemainingAmt	MONEY
);
ALTER TABLE AdvancePayment ADD CONSTRAINT PK_AdvancePayment	PRIMARY KEY(AdvancePaymentId);
ALTER TABLE AdvancePayment ADD CONSTRAINT FK_AdvancePayment_BillPayment FOREIGN KEY (BillPaymentId)
	REFERENCES	BillPayment(BillPaymentId);
	
--DROP TABLE  OrgLicenseBill;
--DROP TABLE  OrgLicenseExceedBill;
--DROP TABLE  PlayerLicenseBill;
--DROP TABLE OrgLicensePayment;
--DROP TABLE orgLicensePaymentDtl;
--DROP TABLE PlayerLicensePayment;

-- DROP PROCEDURE [Lc.PlayerLicensePayement.Update];
-- DROP PROCEDURE [Lc.OrgLicensePayement.Update_v2];
-- DROP PROCEDURE [Lc.PlayerLicensePayement.Update];
-- DROP PROCEDURE [Lc.PlayerLicensePayement.Update];

CREATE TABLE PPNBill
(
	PPNBillId		INT IDENTITY
	,BillNumber		VARCHAR(12)
	,BillFor		VARCHAR(20)		-- 'Player', 'Organization'
	,BillType		VARCHAR(30)		-- ActivePlayer, OrgLicense, PlayerLicense
	,OrganizationId		INT			-- if BillFor = 'Organization', orgnizationId should not be null
	,UserId				INT			-- IF BillFor = 'Player' , UserId should not be null
	,EffectiveFromDate	DATETIME
	,TotalMonth		INT
	,EffectiveToDate	DATETIME
	,TotalAmount		MONEY
	,VatAmount			MONEY
	,BillDate			DATETIME
	,BillBy				INT
	,Remarks			VARCHAR(500)
	,BillState			VARCHAR(20)		-- 'PAID', 'PARTIAL PAID'
	,RemainingAmount	MONEY
	,AdvancePaymentId	INT
	,AdvanceAmt			MONEY
);
ALTER TABLE PPNBill ADD CONSTRAINT PK_PPNBill PRIMARY KEY (PPNBillId);
ALTER TABLE PPNBill ADD CONSTRAINT FK_PPNBill_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE PPNBill ADD CONSTRAINT FK_PPNBill_UserInfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE PPNBill ADD CONSTRAINT FK_PPNBill_AdvancePayment FOREIGN KEY (AdvancePaymentId)
	REFERENCES AdvancePayment (AdvancePaymentId);


CREATE TABlE PPNBillDtl
(
	PPNBillDtlId		INT IDENTITY
	,PPNBillId			INT
	,ItemName			VARCHAR(60)
	,Quantity			INT
	,Rate				MONEY
	,TotalAmt			MONEY
);
ALTER TABLE PPNBillDtl ADD CONSTRAINT PK_PPNBillDtl PRIMARY KEY (PPNBillDtlId);
ALTER TABLE PPNBillDtl ADD CONSTRAINT FK_PPNBillDtl_PPNBill FOREIGN KEY (PPNBillId)
	REFERENCES PPNBill(PPNBillId);
	

CREATE TABLE BillPayment
(
	BillPaymentId		INT IDENTITY
	,PaidFor			VARCHAR(20)		-- 'Player', 'Organization'
	,OrganizationId		INT			-- if PaidFor = 'Organization', orgnizationId should not be null
	,UserId				INT			-- IF PaidFor = 'Player' , UserId should not be null
	,TotalAmount			MONEY
	,PaidDate				DATETIME
	,PaidBy					INT
	,Remarks				VARCHAR(500)
	,PaymentStatus			varchar(20) NULL
	,PaymentMethodSystemName	varchar(max) NULL
	,BillingAddressId		int NULL
	,VatNumber				varchar(30) NULL
	,VatBillNumber			varchar(30) NULL
	,VatAmount				money NULL
	,DiscountAmt			money NULL
	,CardType				nvarchar(max) NULL
	,CardName				nvarchar(max) NULL
	,CardNumber				nvarchar(max) NULL
	,MaskedCreditCardNumber nvarchar(max) NULL
	,CardCvv2				nvarchar(max) NULL
	,CardExpirationMonth	nvarchar(max) NULL
	,CardExpirationYear		nvarchar(max) NULL
	,AuthorizationTransactionId		nvarchar(max) NULL
	,AuthorizationTransactionCode	nvarchar(max) NULL
	,AuthorizationTransactionResult nvarchar(max) NULL
	,CaptureTransactionId			nvarchar(max) NULL
	,CaptureTransactionResult	nvarchar(max) NULL
);
ALTER TABLE BillPayment ADD CONSTRAINT PK_BillPayment PRIMARY KEY (BillPaymentId);
ALTER TABLE BillPayment ADD CONSTRAINT FK_BillPayment_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE BillPayment ADD CONSTRAINT FK_BillPayment_UserInfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE BillPayment ADD CONSTRAINT FK_BillPayment_UserInfo2 FOREIGN KEY (PaidBy)
	REFERENCES UserInfo(UserId);
	

CREATE TABLE BillPaymentDtl
(
	BillPaymentDtlId	INT IDENTITY
	,BillPaymentId		INT
	,PPNBillId			INT
	,PaidAmount			MONEY
	,Remarks			VARCHAR(500)
);
ALTER TABLE BillPaymentDtl ADD CONSTRAINT PK_BillPaymentDtl PRIMARY KEY (BillPaymentDtlId);
ALTER TABLE BillPaymentDtl ADD CONSTRAINT FK_BillPaymentDtl_BillPayment FOREIGN KEY (BillPaymentId)
	REFERENCES BillPayment(BillPaymentId);
ALTER TABLE BillPaymentDtl ADD CONSTRAINT FK_BillPaymentDtl_PPNBillId FOREIGN KEY (PPNBillId)
	REFERENCES PPNBill(PPNBillId);

--======= 17-Aug-2016 ========
CREATE TABLE PPNSettings
(
	SettingName		VARCHAR(60) NOT NULL
	,SettingValue	NUMERIC(5,2)
);
ALTER TABLE PPNSettings ADD CONSTRAINT PK_PPNSettings PRIMARY KEY (SettingName);

INSERT INTO PPNSettings
(SettingName, SettingValue)
VALUES
('VAT',8.25);

--========== 18-Aug-2016 ===========

CREATE TABLE BillPaidFromAdv
(
	BillPaidFromAdvId	INT IDENTITY
	,AdvancePaymentId	INT
	,PPNBillId			INT
	,PaidAmount			MONEY
);
ALTER TABLE BillPaidFromAdv ADD CONSTRAINT PK_BillPaidFromAdv PRIMARY KEY (BillPaidFromAdvId);
ALTER TABLE BillPaidFromAdv ADD CONSTRAINT FK_BillPaidFromAdv_AdvancePayment FOREIGN KEY (AdvancePaymentId)
	REFERENCES AdvancePayment(AdvancePaymentId);
ALTER TABLE BillPaidFromAdv ADD CONSTRAINT FK_BillPaidFromAdv_PPNBill FOREIGN KEY (PPNBillId)
	REFERENCES PPNBill(PPNBillId);


ALTER TABLE PPNBill DROP CONSTRAINT FK_PPNBill_AdvancePayment;

ALTER TABLE PPNBill DROP COLUMN AdvancePaymentId, AdvanceAmt;

--=========== 19-Aug-2016 ================

ALTER TABLE PlayerLicenseDtl ADD IsNextBillGenerated BIT, CutoffDays INT;
ALTER TABLE OrgLicenseDtl ADD IsNextBillGenerated BIT, CutoffDays INT;

-- cutoffdays and isnextBillgenerated field is selected
ALTER VIEW [dbo].[VWPlayerLicense]
AS
WITH PL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY P.PlayerLicenseId ORDER BY PD.EffectiveFromDate DESC) AS RowNUmber
	,P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName, 
	PD.PlayerLicenseDtlId, PD.LicensePrice, PD.Remarks, PD.PaidDate, PD.IsUsedAsTrial,PD.EffectiveFromDate, PD.EffectiveToDate, PD.CutoffDays
	,PD.IsNextBillGenerated
FROM 
	[dbo].[PlayerLicense] P WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
	ON P.PlayerLicenseId = PD.PlayerLicenseId
)
SELECT PlayerLicenseId, LicenseTypeId, UserId, PlayerLicenseName, 
	PlayerLicenseDtlId, LicensePrice, Remarks, PaidDate, IsUsedAsTrial,EffectiveFromDate, EffectiveToDate
	,CutoffDays, IsNextBillGenerated
FROM PL
WHERE	
	PL.RowNUmber = 1
	

	
DROP VIEW VWOrgLicenseEffectiveDate;
DROP VIEW VWActiveOrgLicenseEffectiveDate;

ALTER VIEW [dbo].[VWOrgLicense]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OD.EffectiveFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.LicenseSubTypeId, O.IsEnterPrise
	,OD.OrgLicenseDtlId, OD.NumberOfTeams, OD.NumberOfPlayerLicense, OD.NumberOfPlayers, OD.LicensePrice, OD.Remarks
	, OD.IsUsedAsTrial,OD.EffectiveFromDate, OD.EffectiveToDate, OD.CutoffDays
	,OD.IsNextBillGenerated
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseDtl] OD WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, LicenseSubTypeId, IsEnterPrise
	,OrgLicenseDtlId, NumberOfTeams, NumberOfPlayerLicense, NumberOfPlayers, LicensePrice, Remarks
	, IsUsedAsTrial,EffectiveFromDate, EffectiveToDate, CutoffDays
	,IsNextBillGenerated
FROM OL
WHERE	
	OL.RowNUmber = 1;
	
	

CREATE TABLE OrgLicenseMonthlyperiod
(
	OrgLicenseMonthlyPeriodId	INT IDENTITY
	,OrgLicenseId				INT
	,OrgLicenseDtlId			INT
	,EffectiveFromDate			DATETIME
	,EffectiveToDate			DATETIME
	,IsBillGenerated			BIT
);
ALTER TABLE OrgLicenseMonthlyperiod ADD CONSTRAINT PK_OrgLicenseMonthlyperiod PRIMARY KEY (OrgLicenseMonthlyperiodId);
ALTER TABLE OrgLicenseMonthlyperiod ADD CONSTRAINT FK_OrgLicenseMonthlyperiod_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);
ALTER TABLE OrgLicenseMonthlyperiod ADD CONSTRAINT FK_OrgLicenseMonthlyperiod_OrgLicenseDtl FOREIGN KEY (OrgLicenseDtlId)
	REFERENCES OrgLicenseDtl(OrgLicenseDtlId);


ALTER TABLE PPNBillDtl ADD TotalMonth INT;


	
