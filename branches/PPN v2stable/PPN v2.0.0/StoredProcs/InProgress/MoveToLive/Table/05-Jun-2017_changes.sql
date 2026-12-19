--======== 05-Jun-2017 ===========
ALTER TABLE OrgLicense ADD IsActive BIT, InactivatedDate DATETIME;

-- License type view with Price 
ALTER VIEW VWLicenseType AS
WITH Tmp_license AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LT.LicenseTypeId ORDER BY LTD.EffectiveDate DESC) AS RowNumber
	, LT.LicenseTypeId, LT.EditionCategoryId,LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription
	,LTD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LTD.YearlyFeePerPlayer 
	,LTD.EffectiveDate
FROM
	LicenseType LT
INNER JOIN
	LicenseTypeDtl LTD
	ON LTD.LicenseTypeId = LT.LicenseTypeId
WHERE	
	LTD.EffectiveDate <= GETUTCDATE())
SELECT * FROM Tmp_license
WHERE RowNumber = 1


ALTER TABLE OrgLicenseBill ADD IsNextBillGenerated BIT;

--==============
ALTER VIEW [dbo].[VWOrgLicenseWithLastBill]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OLB.BillFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.IsEnterPrise,O.NumberOfPlayers, O.IsPaymentUsingPPN
	,O.IsDirectDeposit, O.PaymentFrequency, O.IsActive, O.InactivatedDate
	,OLB.OrgLicenseBillId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount, OLB.Istrial
	,OLB.IsNextBillGenerated	
	
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
LEFT JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON O.OrgLicenseId = OLB.OrgLicenseId
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise, NumberOfPlayers, IsPaymentUsingPPN
	,IsDirectDeposit,PaymentFrequency,IsActive,InactivatedDate
	,OrgLicenseBillId, BillFromDate, BillToDate, TotalAmount, Istrial
	,IsNextBillGenerated
FROM OL
WHERE	
	OL.RowNUmber = 1
	
drop procedure [dbo].[Lc.OrgLicenseRenewBill.Save] ;


-- get Player's Active license used for organization
ALTER VIEW [dbo].[VWPlayerOrgLicense]
AS
SELECT PL.PlayerLicenseId AS LicenseId, PL.UserId As UserId, PL.LicenseTypeId As LicenseTypeId
, PLO.PlayerLicenseForOrgId AS PlayerOrgLicenseId, PLO.OrganizationId AS OrganizationId, PLO.Remarks, CAST(0 AS BIT) IsOwnedByOrg
, CAST((CASE WHEN VL.PlayerLicenseId IS NOT NULL THEN 1 ELSE 0 END) AS BIT) AS IsLicenseActive, VL.EffectiveToDate AS LicenseExpireDate
FROM
	[dbo].[PlayerLicense] PL WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseForOrg] PLO WITH (NOLOCK)
	ON PL.PlayerLicenseId = PLO.PlayerLicenseId
LEFT JOIN
	[VWPlayerLicense] VL
	ON PL.PlayerLicenseId = VL.PlayerLicenseId
	AND GETUTCDATE()  BETWEEN VL.EffectiveFromDate  AND ISNULL(VL.EffectiveToDate, GETUTCDATE())
WHERE
	GETUTCDATE()  BETWEEN PLO.EffectiveFromDate  AND ISNULL(PLO.EffectiveToDate, GETUTCDATE())
UNION ALL
SELECT OL.OrgLicenseId AS LicenseId, OLP.UserId As UserId, OL.LicenseTypeId As LicenseTypeId
,OLP.OrgLicenseForPlayerId AS PlayerOrgLicenseId, OL.OrganizationId As OrganizationId, OLP.Remarks, CAST(1 AS BIT) IsOwnedByOrg
, CAST((CASE WHEN VL.OrgLicenseId IS NOT NULL THEN 1 ELSE 0 END) AS BIT) AS IsLicenseActive, VL.BillToDate AS LicenseExpireDate
FROM 
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	ON OL.OrgLicenseId = OLP.OrgLicenseId
LEFT JOIN
	[VWOrgLicenseWithLastBill] VL
	ON OL.OrgLicenseId = VL.OrgLicenseId
	AND GETUTCDATE() BETWEEN VL.BillFromDate AND ISNULL(VL.BillToDate, GETUTCDATE()) 
WHERE 
	GETUTCDATE()  BETWEEN OLP.EffectiveFromDate AND ISNULL(OLP.EffectiveToDate, GETUTCDATE());

--============ 05-Jun-2017 =======
update   InviteesAttendance set IsSignUped = 0  where EventMetaId = 11109 and UserId = 7757	

--======== EventPayment correction on ss softball =======
INSERT INTO OrgPaymentDtl
(OrgPaymentId, EventPaymentId, PaidAmount)
VALUES
(18,1475, 196.4),
(18,1458,196.4),
(18,1468, 196.4),
(18,1469,196.4),
(18,1470,196.4);


Update
	EventPayment
set IsSettled = 1
where EventPaymentId in (1457,1458,1468,1469,1470);

--=========07-Jun-2017 =======
--DELETE FROM EventPayment WHERE EventPaymentId = 2789

--update InviteesAttendance
--set IsSignUped = 0
-- where EventMetaId = 11109 AND userId = 7757

ALTER TABLE LicenseType ADD IsIntroductory BIT;

/*ALTER TABLE LicenseTypeDtl ADD IntroductoryPeriodInMonth INT;

INSERT INTO LicenseType
(EditionCategoryId, LicenseTypeName, LookupName, LicenseDescription, IsFree, IsActive, CreatedDate, IsIntroductory)
VALUES
(2, 'Introductory', 'coachintroductory', NULL, 0, 1, GETUTCDATE(), 1)
,(1, 'Introductory', 'Playerintroductory', NULL, 0, 1, GETUTCDATE(), 1);*/

ALTER TABLE LicenseTypeDtl Add IntroductoryMonthlyFee NUMERIC(12,2), IntroductoryYearlyFee NUMERIC(12,2);

/*INSERT INTO LicenseTypeDtl
(LicenseTypeId, EffectiveDate, CreatedDate, IntroductoryMonthlyFee, IntroductoryYearlyFee,IntroductoryPeriodInMonth)
VALUES
((SELECT LicenseTypeId FROM Licensetype WHERE LookUpName = 'coachintroductory'), GETUTCDATE(), GETUTCDATE(), 99, 99*12, 6)
,((SELECT LicenseTypeId FROM Licensetype WHERE LookUpName = 'playerintroductory'), GETUTCDATE(), GETUTCDATE(), 5, 5*12,6);
*/
UPDATE
	LicenseTypeDtl
SET 
	IntroductoryMonthlyFee = 99
	,IntroductoryYearlyFee = 99*12
WHERE
	LicenseTypeId = --coach license
	
UPDATE
	LicenseTypeDtl
SET 
	IntroductoryMonthlyFee =5
	,IntroductoryYearlyFee = 5*12
WHERE
	LicenseTypeId =--Player license
--===============
ALTER VIEW [dbo].[VWLicenseType] AS
WITH Tmp_license AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LT.LicenseTypeId ORDER BY LTD.EffectiveDate DESC) AS RowNumber
	, LT.LicenseTypeId, LT.EditionCategoryId,LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription, LT.IsIntroductory
	,LTD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LTD.YearlyFeePerPlayer 
	,LTD.EffectiveDate, LTD.IntroductoryMonthlyFee, LTD.IntroductoryYearlyFee
FROM
	LicenseType LT
INNER JOIN
	LicenseTypeDtl LTD
	ON LTD.LicenseTypeId = LT.LicenseTypeId
WHERE	
	LTD.EffectiveDate <= GETUTCDATE())
SELECT * FROM Tmp_license
WHERE RowNumber = 1

--========
CREATE TABLE [dbo].[EventReminderLog](
	[ReminderLogId] [bigint] IDENTITY(1,1) NOT NULL,
	[EventMetaId] [bigint] NOT NULL,
	[ReminderDate] [datetime] NOT NULL,
	[Status] [varchar](1) NULL,
PRIMARY KEY CLUSTERED 
(
	[ReminderLogId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]


ALTER TABLE [dbo].[EventReminderLog]  WITH CHECK ADD  CONSTRAINT [FK_ReminderLog_EventMeta] FOREIGN KEY([EventMetaId])
REFERENCES [dbo].[EventMeta] ([EventMetaId])
GO

ALTER TABLE [dbo].[EventReminderLog] CHECK CONSTRAINT [FK_ReminderLog_EventMeta]
GO

ALTER TABLE OrgLicense ADD IsTrialUsed BIT;
--========= 08-Jul-2017 ============

EXEC sp_rename 'dbo.ppnbill', 'ppnbill_old';
EXEC sp_rename 'dbo.PPNBillDtl', 'PPNBillDtl_old';
EXEC sp_rename 'dbo.BillPayment', 'BillPayment_old';
EXEC sp_rename 'dbo.BillPaymentDtl', 'BillPaymentDtl_old';
EXEC sp_rename 'dbo.OrgLicenseExceedBill', 'OrgLicenseExceedBill_old';
EXEC sp_rename 'dbo.OrgLicensedtl', 'OrgLicensedtl_old';


--============ 09-Jul-2017 ==========
EXEC sp_rename 'dbo.OrgLicensePaymentDtl', 'OrgLicensePaymentDtl_old';
EXEC sp_rename 'dbo.OrgLicensePayment', 'OrgLicensePayment_old';

ALTER TABLE OrgLicensePaymentDtl_OLD DROP CONSTRAINT PK_OrgLicensePaymentDtl;
ALTER TABLE OrgLicensePaymentDtl_Old DROP CONSTRAINT FK_OrgLicensePaymentDtl_OrgLicensePayment;

CREATE TABLE OrgLicensePayment
(
	OrgLicensePaymentId		INT IDENTITY
	,OrgLicenseId			INT	
	,BillTotal				NUMERIC(12,2)
	,PaymentStatusId		INT
	,PaymentMethodSystemName	VARCHAR(20)
	,BillingAddressId		INT
	,VatNumber				VARCHAR(30)
	,VatBillNumber			VARCHAR(30) 
	,TaxAmount				NUMERIC(12,2)
	,DiscountAmt			NUMERIC(12,2)
	,CardType				NVARCHAR(MAX)
	,CardName				NVARCHAR(MAX)
	,CardNumber				NVARCHAR(MAX)
	,MaskedCreditCardNumber NVARCHAR(MAX)
	,CardCvv2				NVARCHAR(MAX)
	,CardExpirationMonth	NVARCHAR(MAX)
	,CardExpirationYear		NVARCHAR(MAX)
	,AuthorizationTransactionId	NVARCHAR(MAX)
	,AuthorizationTransactionCode NVARCHAR(MAX)
	,AuthorizationTransactionResult	NVARCHAR(MAX)
	,CaptureTransactionId	NVARCHAR(MAX)
	,CaptureTransactionResult	NVARCHAR(MAX)
	,PaymentGUID			UNIQUEIDENTIFIER DEFAULT NEWID()
	,TransactionFee			NUMERIC(12,2)
	,CreditCardFee			NUMERIC(12,2)
	,CheckOutPrice			NUMERIC(12,2)
	,PaidBy					INT
	,PaidDate				DATETIME
	,Remarks				VARCHAR(MAX)
	,ReverseId				INT
	,IsReversed				BIT
	,ReverseRemarks			VARCHAR(MAX)
)
ALTER TABLE OrgLicensePayment ADD CONSTRAINT PK_OrgLicensePayment PRIMARY KEY (OrgLicensePaymentId);
ALTER TABLE OrgLicensePayment ADD CONSTRAINT FK_OrgLicensePayment_PaymentStatus FOREIGN KEY (PaymentStatusId)
	REFERENCES PaymentStatus(PaymentStatusId);
ALTER TABLE OrgLicensePayment ADD CONSTRAINT FK_OrgLicensePayment_UserInfo FOREIGN KEY (PaidBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE OrgLicensePayment ADD CONSTRAINT FK_OrgLicensePayment_OrgLicensePayment1 FOREIGN KEY (ReverseId)
	REFERENCES OrgLicensePayment(OrgLicensePaymentId);
ALTER TABLE OrgLicensePayment ADD CONSTRAINT FK_OrgLicensePayment_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);
	
CREATE TABLE OrgLicensePaymentDtl
(
	OrgLicensePaymentDtlId		INT IDENTITY
	,OrgLicensePaymentId		INT
	,OrgLicenseBillId			INT
	,BillAmount					NUMERIC(12,2)
);
ALTER TABLE OrgLicensePaymentDtl ADD CONSTRAINT PK_OrgLicensePaymentDtl PRIMARY KEY (OrgLicensePaymentDtlId);
ALTER TABLE OrgLicensePaymentDtl ADD CONSTRAINT FK_OrgLicensePaymentDtl_OrgLicensePayment FOREIGN KEY (OrgLicensePaymentId)
	REFERENCES OrgLicensePayment(OrgLicensePaymentId);
ALTER TABLE OrgLicensePaymentDtl ADD CONSTRAINT FK_OrgLicensePaymentDtl_OrgLicenseBill FOREIGN KEY (OrgLicenseBillId)
	REFERENCES OrgLicenseBill(OrgLicenseBillId);
	

ALTER TABLE LicenseTypedtl DROP COLUMN BasePrice, PricePerAdditionTeam, MaxPlayerAllowed;

UPDATE LicenseType set LicenseTypeName = 'Professional', LicenseDescription = 'Player Development & Administration' WHERE LookupName = 'premium'

UPDATE LicenseType set IsIntroductory = 1
UPDATE LicenseType  SET EditionCategoryId = null where LookupName = 'enterprise'


ALTER VIEW [dbo].[VWLicenseType] AS
WITH Tmp_license AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LT.LicenseTypeId ORDER BY LTD.EffectiveDate DESC) AS RowNumber
	, LT.LicenseTypeId, LT.EditionCategoryId,LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription, LT.IsIntroductory
	,LTD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LTD.YearlyFeePerPlayer 
	,LTD.EffectiveDate, LTD.IntroductoryMonthlyFee, LTD.IntroductoryYearlyFee
FROM
	LicenseType LT
LEFT JOIN
	LicenseTypeDtl LTD
	ON LTD.LicenseTypeId = LT.LicenseTypeId
	AND LTD.EffectiveDate <= GETUTCDATE())
SELECT * FROM Tmp_license
WHERE RowNumber = 1

DROP PROCEDURE [dbo].[sp.LicenseDescription.Get];

UPDATE LicenseTypeDtl  SET IntroductoryMonthlyFee = 99, IntroductoryYearlyFee = 99*11 where LicenseTypeId = 7

UPDATE LicenseTypeDtl  SET IntroductoryMonthlyFee = 5, IntroductoryYearlyFee = 5*11 where LicenseTypeId = 8

--====== 12-Jun-2017 ===========
ALTER TABLE OrgLicense ADD HasIntroductoryPlan BIT, HasLifeTimeIntroductoryPlan BIT, IntroductoryPlanCancelDate DATETIME, IsTrialUsed BIT;

insert into NotificationTemplate
(Code,TriggerCondition,Title,[Text],SelfText,SendIN,Sender,ActionRequired,CreatedDate,TextMobile,Module,[Action])
values
('ORGLIC001','OrgLicenseBILLReady','PPN Invoice is Ready','Your PPN bill in the amount of %BILLAMOUNT% is available for your review. Please sign in to your account to view your bill.','','web','Coach',NULL,GETUTCDATE(),'Your PPN bill in the amount of %BILLAMOUNT% is available for your review. Please sign in to your account to view your bill.','OrgLicenseBILL',NULL);

insert into NotificationTemplate
(Code,TriggerCondition,Title,[Text],SelfText,SendIN,Sender,ActionRequired,CreatedDate,TextMobile,Module,[Action])
values
('ORGLIC002','OrgLicensePaymentConfirmation','Payment Confirmation','We wanted to let you know that we''ve posted a payment to your account in the amount of %PAIDAMOUNT%.','','web','Coach',NULL,GETUTCDATE(),'We wanted to let you know that we''ve posted a payment to your account in the amount of %PAIDAMOUNT%.','OrgLicenseBILL',NULL)


--=============== 13-Jun-2017 =================
ALTER TABLE OrgLicensePayment DROP CONSTRAINT FK_OrgLicensePayment_OrgLicense;
SP_RENAME 'dbo.OrgLicensePayment.OrgLicenseId', 'OrganizationId', 'COLUMN'
ALTER TABLE OrgLicensePayment_OLD DROP CONSTRAINT FK_OrgLicensePayment_OrganizationInfo;
ALTER TABLE OrgLicensePayment ADD CONSTRAINT FK_OrgLicensePayment_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
	
DROP  Procedure [dbo].[Lc.BillPayment.CardDetail]

--===== 14-Jun-2017 ============
ALTER TABLE OrgLicenseBill ADD AutoPaymentTries INT,PaymentTriesOn	DATETIME;


ALTER VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LD.LicenseTypeDtlId, LD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LD.YearlyFeePerPlayer AS YearlyFeePerPlayer
	,LD.IntroductoryMonthlyFee, LD.IntroductoryYearlyFee
	,LD.IsDiscountPercent, LD.DiscountValue
	, LD.EffectiveDate, LD.Remarks, LD.PlayerLicenseRate, LD.CutoffDays
FROM 
	[dbo].[LicenseType] L WITH (NOLOCK)
INNER JOIN
	[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
	ON L.LicenseTypeId = LD.LicenseTypeId
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	
	LicenseTypeDtlId, MonthlyFeePerPlayer, YearlyFeePerPlayer, IntroductoryMonthlyFee, IntroductoryYearlyFee,IsDiscountPercent, DiscountValue
	,  EffectiveDate, Remarks,PlayerLicenseRate, CutoffDays
FROM License
WHERE 
	RowNumber = 1
	
--============= 15-Jun-2017 =========

ALTER TABLE PlayerLicense DROP CONSTRAINT FK_PlayerLicense_LicenseSubType;
ALTER TABLE PlayerLicense DROP COLUMN LicenseSubTypeId;


ALTER TABLE PlayerLicense ADD ForOrganizationId INT, OrgLicenseId INT, PaymentFrequency VARCHAR(20), IsActive BIT, InActivatedDate DATETIME
	,HasIntroductoryPlan BIT, IntroductoryPlanCancelDate DATETIME, IsTrialUsed BIT;
	
ALTER TABLE PlayerLicense ADD CONSTRAINT FK_PlayerLicense_OrganizationInfo FOREIGN KEY (ForOrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE PlayerLicense ADD CONSTRAINT FK_PlayerLicense_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);
	
ALTER TABLE OrgLicensePayment_old DROP CONSTRAINT FK_LicensePayment_PlayerLicenseBill;
-- DROP THE OLD PlayerLicense Bill
DROP TABLE PlayerLicenseBill;

--create New 	
CREATE TABLE PlayerLicenseBill
(
	PlayerlicenseBillId		INT IDENTITY
	,PlayerLicenseId		INT
	,BillFromDate			DATETIME
	,BillToDate				DATETIME
	,TotalAmount			NUMERIC(12,2)
	,IsTrial				BIT
	,IsNextBillGenerated	BIT
	,CreatedDate			DATETIME
	,AutoPaymentTries		INT
	,PaymentTriesOn			DATETIME
);
ALTER TABLE PlayerLicenseBill ADD CONSTRAINT PK_PlayerLicenseBill PRIMARY KEY (PlayerlicenseBillId);
ALTER TABLE PlayerLicenseBill ADD CONSTRAINT FK_PlayerLicenseBill_PlayerLicense FOREIGN KEY (PlayerLicenseId)
	REFERENCES PlayerLicense(PlayerLicenseId);
	


	
