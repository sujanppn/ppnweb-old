--============= 24-Jul-2017 ======
INSERT INTO MeasurementType (MeasurementName, ShortName ,DisplayOrder, IsActive, CreatedDate, LookUpName)
VALUES
('Degree', 'Deg', 1,1,GETUTCDATE(), 'degree'),
('Pain','Pain',1,1,GETUTCDATE(), 'pain'),
('Correct','Correct',1,1,GETUTCDATE(), 'correct')

INSERT INTO MeasurementUnit 
(UnitName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUpName)
VALUES
('Yes','Yes', 1,1,GETUTCDATE(), 'yes'),
('No','No', 1,1,GETUTCDATE(), 'no')


select * from MeasurementMap
WHERE
    MeasurementTypeId  = (select TypeId FROM MeasurementType WHERE LookUpName = 'distance')
    and MeasurementUnitId   = (select MeasurementId FROM MeasurementUnit where LookUpName = 'centimeter')

INSERT INTO MeasurementMap 
(MeasurementTypeId, MeasurementUnitId,IsActive, CreatedDate)
VALUES
((select TypeId FROM MeasurementType WHERE LookUpName = 'distance'), (select MeasurementId FROM MeasurementUnit where LookUpName = 'centimeter'), 1, GETUTCDATE()),
((select TypeId FROM MeasurementType WHERE LookUpName = 'degree'), (select MeasurementId FROM MeasurementUnit where LookUpName = 'numeric'), 1, GETUTCDATE()),
((select TypeId FROM MeasurementType WHERE LookUpName = 'correct'), (select MeasurementId FROM MeasurementUnit where LookUpName = 'yes'), 1, GETUTCDATE()),
((select TypeId FROM MeasurementType WHERE LookUpName = 'correct'), (select MeasurementId FROM MeasurementUnit where LookUpName = 'no'), 1, GETUTCDATE()),
((select TypeId FROM MeasurementType WHERE LookUpName = 'pain'), (select MeasurementId FROM MeasurementUnit where LookUpName = 'yes'), 1, GETUTCDATE()),
((select TypeId FROM MeasurementType WHERE LookUpName = 'pain'), (select MeasurementId FROM MeasurementUnit where LookUpName = 'no'), 1, GETUTCDATE());


--=========== Player License ===========

alter table LicensePayement drop constraint FK_LicensePayment_PlayerLicenseBill
alter table PlayerLicenseBillDtl drop constraint FK_PlayerLicenseBillDtl_PlayerLicenseBill
alter table PlayerLicensePaymentDtl drop constraint FK_PlayerLicensePaymentDtl_PlayerLicenseBill



CREATE TABLE [dbo].[PlayerLicenseBill](
	[PlayerlicenseBillId] [int] IDENTITY(1,1) NOT NULL,
	[PlayerLicenseId] [int] NULL,
	[BillFromDate] [datetime] NULL,
	[BillToDate] [datetime] NULL,
	[TotalAmount] [numeric](12, 2) NULL,
	[IsTrial] [bit] NULL,
	[IsNextBillGenerated] [bit] NULL,
	[CreatedDate] [datetime] NULL,
	[AutoPaymentTries] [int] NULL,
	[PaymentTriesOn] [datetime] NULL,
 CONSTRAINT [PK_PlayerLicenseBill] PRIMARY KEY CLUSTERED 
(
	[PlayerlicenseBillId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

ALTER TABLE [dbo].[PlayerLicenseBill]  WITH CHECK ADD  CONSTRAINT [FK_PlayerLicenseBill_PlayerLicense] FOREIGN KEY([PlayerLicenseId])
REFERENCES [dbo].[PlayerLicense] ([PlayerLicenseId])
GO

ALTER TABLE [dbo].[PlayerLicenseBill] CHECK CONSTRAINT [FK_PlayerLicenseBill_PlayerLicense]
GO

alter table PlayerLicenseBillDtl add constraint FK_PlayerLicenseBillDtl_PlayerLicenseBill foreign key ([PlayerlicenseBillId])
    REFERENCES [PlayerlicenseBill]([PlayerlicenseBillId]);
alter table PlayerLicensePaymentDtl add constraint FK_PlayerLicensePaymentDtl_PlayerLicenseBill FOREIGN KEY ([PlayerlicenseBillId])
    REFERENCES [PlayerlicenseBill] ([PlayerlicenseBillId]);
	
--======== 25-Jul-2017 =============
ALTER TABLE PlayerCollegeChoice ADD IsCommitted BIT, SportsId INT;

ALTER TABLE PlayerCollegeChoice ADD CONSTRAINT FK_PlayerCollegeChoice_SportsType FOREIGN KEY (SportsId)
    REFERENCES SportsType (SportsId);
	
UPDATE MeasurementUnit
SET
    UnitName = 'Yes/No'
    , ShortName = 'Yes/No'
    , LookUpName = 'yes/no'
WHERE LookUpName = 'yes'

DELETE FROM MeasurementMap
WHERE MeasurementUnitId In (SELECT MeasurementId FROM  MeasurementUnit where LookUpName = 'no')

DELETE FROM MeasurementUnit
WHERE LookUpName = 'no'

--===========
-- EXECUTED IN LIVE ALSO ========
ALTER TABLE PBActivity DROP CONSTRAINT Fk_PBActivity_MeasurementUnit3;
ALTER TABLE PBActivity ADD CONSTRAINT Fk_PBActivity_MeasurementUnit3 FOREIGN KEY (MeasurementUnitId3)
    REFERENCES MeasurementUnit (MeasurementId)
	
---============== 31-Jul-2017 =============
INSERT INTO LicenseType
(EditionCategoryId, LicenseTypeName, LookupName, LicenseDescription, IsFree, IsActive,  CreatedDate)
VALUES
(2, 'Basic', 'coachbasic', 'Free edition', 1, 1, GETUTCDATE()),
(1, 'Basic', 'playerbasic', 'Free edition', 1, 1, GETUTCDATE());

--========== 1-Aug-2017 ==============

ALTER VIEW [dbo].[VWOrgLicenseWithLastBill]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OLB.BillFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.IsEnterPrise,O.NumberOfPlayers,O.NumberOfPlayerLicense
	, O.IsPaymentUsingPPN, O.EnterpriseLicensePrice
	,O.IsDirectDeposit, O.PaymentFrequency, O.IsActive, O.InactivatedDate
	,OLB.OrgLicenseBillId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount, OLB.Istrial
	,OLB.IsNextBillGenerated, OLB.IsNotified
	
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
LEFT JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON O.OrgLicenseId = OLB.OrgLicenseId
WHERE
	ISNULL(InActivatedDate, GETUTCDATE()) >= GETUTCDATE()
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise, NumberOfPlayers,NumberOfPlayerLicense
	, IsPaymentUsingPPN,EnterpriseLicensePrice
	,IsDirectDeposit,PaymentFrequency,IsActive,InactivatedDate
	,OrgLicenseBillId, BillFromDate, BillToDate, TotalAmount, Istrial
	,IsNextBillGenerated,IsNotified
FROM OL
WHERE	
	OL.RowNUmber = 1
	
--=========== 03-AUG-2017 ===============
ALTER TABLE OrgLicense ADD LicenseRefNo	 INT;

SELECT * INTO OrgLicenseLog FROM OrgLicense WHERE 1 = 0
ALTER TABLE OrgLicenseLog DROP COLUMN OrgLicenseId
ALTER TABLE OrgLicenseLog ADD OrgLicenseId INT NOT NULL;
ALTER TABLE OrgLicenseLog ALTER COLUMN LicenseRefNo INT NOT NULL;

ALTER TABLE OrgLicenseLog ADD CONSTRAINT PK_OrgLicenseLog PRIMARY KEY (OrgLicenseId, LicenseRefNo);

ALTER TABLE OrgLicenseBill ADD LicenseRefNo INT;
ALTER TABLE OrgLicense DROP COLUMN InactivatedDate;


DROP TABLE dbo.PlayerLicenseForOrg
DROP VIEW VWPlayerOrgLicense

--============= 04-Aug-2017 ==============
--***************
;WITH CTE AS
( SELECT ROW_NUMBER() OVER(PARTITION BY OrganizationId ORDER BY CreatedDate) AS RowNubmer
    ,OrgLicenseId, OrganizationId
FROM	   
	OrgLicense
)
select * INTO #TmpLicense from CTE order by OrganizationId

UPDATE 
   OL
SET
    OL.LicenseRefNo = T.RowNubmer
FROM	   
    OrgLicense OL
INNER JOIN
    #TmpLicense T
    ON T.OrgLicenseId = OL.OrgLicenseId

drop table #TmpLicense
--****************

UPDATE 
    OLB
SET
    OLB.LicenseRefNo = OL.LicenseRefNo
FROM	
    OrgLicenseBill OLB
INNER JOIN
    OrgLicense OL
    ON OL.OrgLicenseId = OLB.OrgLicenseId

--============ first update orgLicenseId of OrgLicenseBill =========== (new OrgLicenseId replaced by old one)
UPDATE 
    OrgLicenseBill
SET
    OrgLicenseId = 346
WHERE
    OrgLicenseId = 348
	
--===== Organization old License insert into Log table =============
INSERT INTO OrgLicenseLog 
(OrgLicenseId,  OrganizationId, LicenseTypeId, IsEnterPrise, CreatedDate, UpdatedDate, NumberOfPlayers,
       IsPaymentUsingPPN, IsDirectDeposit, PaymentFrequency, IsActive,  InactivatedDate, HasIntroductoryPlan, HasLifeTimeIntroductoryPlan,
       IntroductoryPlanCancelDate, IsTrialUsed, NumberOfPlayerLicense, EnterpriseLicensePrice, LicenseRefNo)
SELECT OrgLicenseId,  OrganizationId, LicenseTypeId, IsEnterPrise, CreatedDate, UpdatedDate, NumberOfPlayers,
       IsPaymentUsingPPN, IsDirectDeposit, PaymentFrequency, IsActive,  InactivatedDate, HasIntroductoryPlan, HasLifeTimeIntroductoryPlan,
       IntroductoryPlanCancelDate, IsTrialUsed, NumberOfPlayerLicense, EnterpriseLicensePrice, LicenseRefNo
FROM OrgLicense
    WHERE
	   OrgLicenseId IN (349, 343, 346);
349 -- 350
343 -- 347
346 -- 348

DELETE FROM OrgLicensePackage WHERE OrgLicenseId IN (350, 347, 348)

--- updating last record in all 
UPDATE OL
SET
     OL.LicenseTypeId = OL1.LicenseTypeId, OL.IsEnterPrise = OL1.IsEnterPrise, OL.CreatedDate = OL1.CreatedDate, OL.UpdatedDate = OL1.UpdatedDate
	, OL.NumberOfPlayers = OL1.NumberOfPlayers,
       OL.IsPaymentUsingPPN = OL1.IsPaymentUsingPPN, OL.IsDirectDeposit = OL1.IsDirectDeposit, OL.PaymentFrequency = OL1.PaymentFrequency
	  , OL.IsActive =OL1.IsActive,  OL.InactivatedDate = OL1.InactivatedDate,OL.HasIntroductoryPlan = OL1.HasIntroductoryPlan
	  , OL.HasLifeTimeIntroductoryPlan = OL1.HasLifeTimeIntroductoryPlan,
       OL.IntroductoryPlanCancelDate = OL1.IntroductoryPlanCancelDate, OL.IsTrialUsed = OL1.IsTrialUsed
	  , OL.NumberOfPlayerLicense = OL1.NumberOfPlayerLicense, OL.EnterpriseLicensePrice = OL1.EnterpriseLicensePrice, OL.LicenseRefNo = OL1.LicenseRefNo
FROM
    OrgLicense OL
INNER  JOIN
(SELECT
    LicenseTypeId, OrganizationId, IsEnterPrise, CreatedDate, UpdatedDate, NumberOfPlayers,
       IsPaymentUsingPPN, IsDirectDeposit, PaymentFrequency, IsActive,  InactivatedDate, HasIntroductoryPlan, HasLifeTimeIntroductoryPlan,
       IntroductoryPlanCancelDate, IsTrialUsed, NumberOfPlayerLicense, EnterpriseLicensePrice, LicenseRefNo
FROM
    OrgLicense
WHERE 
    OrgLicenseId = 348) ol1
  ON ol.OrganizationId = ol1.OrganizationId

  -- deleting the new License record of organization
DELETE FROM OrgLicense WHERE OrgLicenseId IN (350, 347, 348)

--=========== by Sunil ji ======
insert into MessageTemplate (Name,Subject,IsActive,EmailAccountId)
values ('OrgMembershipBillReadyNotify','%OrgName% Membership Invoice is Ready',1,3)

insert into MessageTemplate (Name,Subject,IsActive,EmailAccountId)
values ('OrgMembershipBillDueNotify','%OrgName% membership invoice due.',1,3)

select * from NotificationTemplate
--

insert into NotificationTemplate (Code,TriggerCondition,Title,[Text],SendIN,Sender,CreatedDate,TextMobile,Module)
values ('ORGMEM004','OrgMembershipBillReadyNotify','%OrgName% Membership Invoice is Ready','Your %OrgName%, Membership bill in the amount of %Amount% is available for your review. Please check your account to view your bill.'
,'web','System',GETUTCDATE(),'Your %OrgName%, Membership bill in the amount of %Amount% is available for your review. Please check your account to view your bill.','OrgMembership')

---=================== 07-Aug-2017 ===========
ALTER TABLE OrgLicense ADD CancelledDate DATETIME;
ALTER TABLE  OrgLicenseLog ADD CancelledDate DATETIME;


ALTER VIEW [dbo].[VWOrgLicenseWithLastBill]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OLB.BillFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.IsEnterPrise,O.NumberOfPlayers,O.NumberOfPlayerLicense
	, O.IsPaymentUsingPPN, O.EnterpriseLicensePrice
	,O.IsDirectDeposit, O.PaymentFrequency, O.IsActive, O.InactivatedDate
	,OLB.OrgLicenseBillId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount, OLB.Istrial
	,OLB.IsNextBillGenerated, OLB.IsNotified, O.LicenseRefNo
	
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
LEFT JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON O.OrgLicenseId = OLB.OrgLicenseId
	AND O.LicenseRefNo = OLB.LicenseRefNo
WHERE
	ISNULL(InActivatedDate, GETUTCDATE()) >= GETUTCDATE()
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise, NumberOfPlayers,NumberOfPlayerLicense
	, IsPaymentUsingPPN,EnterpriseLicensePrice
	,IsDirectDeposit,PaymentFrequency,IsActive,InactivatedDate
	,OrgLicenseBillId, BillFromDate, BillToDate, TotalAmount, Istrial
	,IsNextBillGenerated,IsNotified, LicenseRefNo
FROM OL
WHERE	
	OL.RowNUmber = 1
	
--===============
ALTER VIEW [dbo].[VWLicenseType] AS
WITH Tmp_license AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LT.LicenseTypeId ORDER BY LTD.EffectiveDate DESC) AS RowNumber
	, LT.LicenseTypeId, LT.EditionCategoryId,LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription, LT.IsIntroductory, LT.IsFree
	,LTD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LTD.YearlyFeePerPlayer 
	,LTD.EffectiveDate, LTD.IntroductoryMonthlyFee, LTD.IntroductoryYearlyFee,LTD.PlayerMonthlyFee, LTD.PlayerYearlyFee
FROM
	LicenseType LT
LEFT JOIN
	LicenseTypeDtl LTD
	ON LTD.LicenseTypeId = LT.LicenseTypeId
	AND LTD.EffectiveDate <= GETUTCDATE())
SELECT * FROM Tmp_license
WHERE RowNumber = 1

--========
insert into NotificationTemplate (Code,TriggerCondition,Title,[Text],SendIN,Sender,CreatedDate,TextMobile,Module)
values
('ORGMEM005','OrgMembershipBillDueNotify',
'IMPORTANT NOTICE','Your Membership Invoice #%InvoiceNumber% is due for %OrgName%''s  Membership. Please check your account to pay your bill.'
,'web','System',GETUTCDATE(),
'Your Membership Invoice #%InvoiceNumber% is due for %OrgName%''s  Membership. Please check your account to pay your bill.',
'OrgMembership')

--=========== 08-Aug-2017 ===========
insert into MessageTemplate (Name,Subject,IsActive,EmailAccountId)
values ('OrgMembershipBillPaymentFailed','%OrgName% - Unable to Process Payment',1,3)

insert into NotificationTemplate (Code,TriggerCondition,Title,[Text],SendIN,Sender,CreatedDate,TextMobile,Module)
values
('ORGMEM006','OrgMembershipBillPaymentFailed',
'IMPORTANT NOTICE','We attempted to draft your payment for your most recent %OrgName%''s Membership invoice #%InvoiceNumber%, but it looks like the credit/debit card information we have on file for you did not successfully process the transaction. Please log in to your  account and verify your information.'
,'web','System',GETUTCDATE(),
'We attempted to draft your payment for your most recent %OrgName%''s Membership invoice #%InvoiceNumber%, but it looks like the credit/debit card information we have on file for you did not successfully process the transaction. Please log in to your  account and verify your information.',
'OrgMembership');

--=========
DROP TABLE OrgLicenseForPlayer
DROP PROCEDURE [dbo].[Lc.OrgLicenseActivePlayer.Get]
DROP PROCEDURE [dbo].[Lc.OrgLicenseForPlayer.BulkAction]
DROP PROCEDURE [dbo].[Lc.OrgLicenseRenewBill.get]
DROP  PROCEDURE [dbo].[Lc.PlayerLicenseForOrg.Update]
DROP PROCEDURE [dbo].[sp.LicenseDiscountRule.Get]
DROP PROCEDURE [dbo].[sp.LicenseSubTypePlayerRangeFee.Get]
DROP  PROCEDURE [dbo].[sp.LicenseSubTypePlayerRangeFee.Update]
DROP PROCEDURE [dbo].[sp.OrgLicenseForPlayer.Get]
DROP PROCEDURE [dbo].[sp.OrgLicenseForPlayer.IssueTerminate]
DROP  PROCEDURE [dbo].[SP.UserActiveLicense.Get]
DROP PROCEDURE [dbo].[sp.PlayerLicense.Renew]
DROP PROCEDURE [dbo].[Lc.PlayerLicenseBill.GetList]
DROP PROCEDURE [dbo].[Lc.CurrentDueBill.Get]
DROP PROCEDURE [dbo].[Lc.OrgBillUpdate_Admin]
DROP PROCEDURE [dbo].[Lc.OrgCurrentBill.Get]
DROP PROCEDURE [dbo].[LC.ActivePlayerBill.Save_old]
DROP PROCEDURE [dbo].[Lc.BillPayment.Delete]
DROP PROCEDURE [dbo].[Lc.PastDueBill.Get]
DROP PROCEDURE [dbo].[Lc.PlayerLicenseBillPayment.Get]
DROP PROCEDURE [dbo].[Lc.PPNBill_Detail.Get]
DROP PROCEDURE [dbo].[Lc.PPNBillInvoice.GetDetail]
DROP PROCEDURE [dbo].[Lc.PPNBillInvoice.GetList]
drop procedure sp.LicenseDescription.Get
DROP PROCEDURE [dbo].[sp.LicensePayement.Update]


DROP TABLE LicenseDiscountRule_old;
DROP TABLE LicenseFeature_old;
DROP TABLE LicenseModule_old
DROP TABLE LicenseModuleMap_old
DROP TABLE LicenseSubType_old
DROP TABLE LicenseSubTypePlayerRangeFee_old
DROP TABLE OrgLicenseBill_old
DROP TABLE OrgLicensedtl_old
DROP TABLE OrgLicenseExceedBill_old
DROP TABLE OrgLicensePayment_old
DROP TABLE OrgLicensePaymentDtl_old
DROP TABLE OrgLicenseUsages
DROP VIEW [dbo].[VWOrgLicenseForPlayer]
DROP  VIEW [dbo].[VWPlayerLicenseForOrg]
DROP VIEW [dbo].[VWPlayerOrgLicense]
DROP  VIEW [dbo].[VWTotalOrgPlayerLicense]
DROP VIEW [dbo].[VWTotalOrgPlayerLicenseUsed]
DROP VIEW [dbo].[VWPlayerLicenseCurrent]
DROP VIEW [dbo].[VWPlayerLicense]
DROP TABLE OrgLicenseMonthlyperiod
DROP TABLE OrgLicensedtl_old


ALTER VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LD.LicenseTypeDtlId, LD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LD.YearlyFeePerPlayer AS YearlyFeePerPlayer
	,LD.IntroductoryMonthlyFee, LD.IntroductoryYearlyFee
	,LD.IsDiscountPercent, LD.DiscountValue
	, LD.EffectiveDate, LD.Remarks, LD.CutoffDays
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
	,  EffectiveDate, Remarks,CutoffDays
FROM License
WHERE 
	RowNumber = 1
	

UPDATE OrgLicensePayment SET TransactionFee = null, CreditCardFee = Null, CheckOutPrice = NULL

--============ 09-Aug-2017 ===============

CREATE TABLE OrgPublicDoc
(
    OrgPublicDocId	    INT IDENTITY 
    ,OrganizationId	    INT
    ,DocumentTypeId	    INT
    ,DocumentTypeName   VARCHAR(100)
    ,PhysicalDocumentName   VARCHAR(100)
    ,DocumentPath		   VARCHAR(300)
    ,FileType		    VARCHAR(255)
    ,IsActive		    BIT
    ,CreatedBy		    INT
    ,CreatedDate	    DATETIME
    ,UpdatedBy		    INT
    ,UpdatedDate	    DATETIME
)
ALTER TABLE OrgPublicDoc ADD CONSTRAINT PK_OrgPublicDoc PRIMARY KEY (OrgPublicDocId);
ALTER TABLE OrgPublicDoc ADD CONSTRAINT FK_OrgPublicDoc_OrganizationInfo FOREIGN KEY (OrganizationId)
    REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgPublicDoc ADD CONSTRAINT FK_OrgPublicDoc_DocumentType FOREIGN KEY (DocumentTypeId)
    REFERENCES DocumentType (DocumentTypeId);
ALTER TABLE OrgPublicDoc ADD CONSTRAINT FK_OrgPublicDoc_UserInfo1 FOREIGN KEY (CreatedBy)
    REFERENCES UserInfo (UserId);
ALTER TABLE OrgPublicDoc ADD CONSTRAINT FK_OrgPublicDoc_UserInfo2 FOREIGN KEY (UpdatedBy)
    REFERENCES UserInfo (UserId);

ALTER TABLE OrgLicenseBill ALTER COLUMN OrgLicenseId INT NOT NULL;
ALTER TABLE OrgLicenseBill ALTER COLUMN LicenseRefNo INT NOT NULL;
ALTER TABLE OrgLicense ALTER COLUMN LicenseRefNo INT NOT NULL;

insert into MessageTemplate (Name,Subject,IsActive,EmailAccountId)
values ('OrgLicenseBillReadyNotify','PPN License Invoice is Ready',1,3);

insert into MessageTemplate (Name,Subject,IsActive,EmailAccountId)
values ('OrgLicenseBillDueNotify','PPN License Invoice due',1,3);

insert into MessageTemplate (Name,Subject,IsActive,EmailAccountId)
values ('OrgLicenseBillPaymentFailed','PPN Unable to Process Payment',1,3);

--========== 10-Aug-2017 ==========
Insert into NotificationTemplate (Code,TriggerCondition,Title,[Text],SendIN,Sender,CreatedDate,TextMobile,Module)
values
('ORGLIC003','OrgLicensePaymentFailed',
'IMPORTANT NOTICE','We attempted to draft your payment for your most recent %OrgName%''s License invoice #%InvoiceNumber%, but it looks like the credit/debit card information we have on file for you did not successfully process the transaction. Please log in to your  account and verify your information.'
,'web','System',GETUTCDATE(),
'We attempted to draft your payment for your most recent %OrgName%''s License invoice #%InvoiceNumber%, but it looks like the credit/debit card information we have on file for you did not successfully process the transaction. Please log in to your  account and verify your information.',
'OrgLicense');

Insert into NotificationTemplate (Code,TriggerCondition,Title,[Text],SendIN,Sender,CreatedDate,TextMobile,Module)
values
('ORGLIC004','OrgMembershipBillDueNotify',
'IMPORTANT NOTICE',' Your PPN license(%OrgName%)  Invoice #%InvoiceNumber% is due.Please check your account to pay your bill.'
,'web','System',GETUTCDATE(),
' Your PPN license(%OrgName%)  Invoice #%InvoiceNumber% is due.Please check your account to pay your bill.',
'OrgLicense');


ALTER VIEW [dbo].[VWOrgLicenseWithLastBill]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OLB.BillFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.IsEnterPrise,O.NumberOfPlayers,O.NumberOfPlayerLicense
	, O.IsPaymentUsingPPN, O.EnterpriseLicensePrice, O.CreatedDate AS LicenseCreatedDate
	,O.IsDirectDeposit, O.PaymentFrequency, O.IsActive, O.InactivatedDate
	,OLB.OrgLicenseBillId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount, OLB.Istrial
	,OLB.IsNextBillGenerated, OLB.IsNotified, O.LicenseRefNo
	
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
LEFT JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON O.OrgLicenseId = OLB.OrgLicenseId
	AND O.LicenseRefNo = OLB.LicenseRefNo
WHERE
	ISNULL(InActivatedDate, GETUTCDATE()) >= GETUTCDATE()
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise, NumberOfPlayers,NumberOfPlayerLicense
	, IsPaymentUsingPPN,EnterpriseLicensePrice,LicenseCreatedDate
	,IsDirectDeposit,PaymentFrequency,IsActive,InactivatedDate
	,OrgLicenseBillId, BillFromDate, BillToDate, TotalAmount, Istrial
	,IsNextBillGenerated,IsNotified, LicenseRefNo
FROM OL
WHERE	
	OL.RowNUmber = 1
GO
--======== 11-Aug-2017 =========
update NotificationTemplate set Text='Event Reminder !! %EVENTNAME% Event is starting at %REMINDERTIME% .',
TextMobile='Event Reminder !! %EVENTNAME% Event is starting at %REMINDERTIME% .'  where  Code='CAL0018'

