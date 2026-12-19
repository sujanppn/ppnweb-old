---================ 19-Jun-2017 ============
sp_rename 'dbo.PlayerLicensePayment','PlayerLicensePayment_old'
ALTER TABLE PlayerLicensePayment_old  DROP  CONSTRAINT FK_PlayerLicensePayment_UserInfo1;

CREATE TABLE PlayerLicensePayment
(
	PlayerLicensePaymentId	INT IDENTITY(1,1) NOT NULL
	,UserId INT NULL
	,BillTotal NUMERIC(12, 2) NULL
	,PaymentStatusId INT NULL
	,PaymentMethodSystemName VARCHAR(20) NULL
	,BillingAddressId INT NULL
	,VatNumber VARCHAR(30) NULL
	,VatBillNumber VARCHAR(30) NULL
	,TaxAmount NUMERIC(12, 2) NULL
	,DiscountAmt NUMERIC(12, 2) NULL
	,CardType NVARCHAR(max) NULL
	,CardName NVARCHAR(max) NULL
	,CardNumber NVARCHAR(max) NULL
	,MaskedCreditCardNumber NVARCHAR(max) NULL
	,CardCvv2 NVARCHAR(max) NULL
	,CardExpirationMonth NVARCHAR(max) NULL
	,CardExpirationYear NVARCHAR(max) NULL
	,AuthorizationTransactionId NVARCHAR(max) NULL
	,AuthorizationTransactionCode NVARCHAR(max) NULL
	,AuthorizationTransactionResult NVARCHAR(max) NULL
	,CaptureTransactionId NVARCHAR(max) NULL
	,CaptureTransactionResult NVARCHAR(max) NULL
	,PaymentGUID UNIQUEIDENTIFIER NULL
	,TransactionFee NUMERIC(12, 2) NULL
	,CreditCardFee NUMERIC(12, 2) NULL
	,CheckOutPrice NUMERIC(12, 2) NULL
	,PaidBy INT NULL
	,PaidDate DATETIME NULL
	,Remarks VARCHAR(max) NULL
	,ReverseId INT NULL
	,IsReversed BIT NULL
	,ReverseRemarks VARCHAR(max) NULL
) ;
ALTER TABLE PlayerLicensePayment ADD CONSTRAINT PK_PlayerLicensePayment PRIMARY KEY (PlayerLicensePaymentId);
ALTER TABLE PlayerLicensePayment  ADD  CONSTRAINT FK_PlayerLicensePayment_UserInfo FOREIGN KEY(UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE PlayerLicensePayment  ADD  CONSTRAINT FK_PlayerLicensePayment_PaymentStatus FOREIGN KEY(PaymentStatusId)
	REFERENCES PaymentStatus (PaymentStatusId)
ALTER TABLE PlayerLicensePayment  ADD  CONSTRAINT FK_PlayerLicensePayment_UserInfo1 FOREIGN KEY(PaidBy)
	REFERENCES UserInfo (UserId);

--======================
CREATE TABLE PlayerLicenseBillDtl
(
	PlayerLicenseBillDtlId	INT IDENTITY
	,PlayerLicenseBillId	INT
	,BillFor				VARCHAR(100)
	,Amount					NUMERIC(12,2)
);
ALTER TABLE PlayerLicenseBillDtl ADD CONSTRAINT PK_PlayerLicenseBillDtl PRIMARY KEY (PlayerLicenseBillDtlId);
ALTER TABLE PlayerLicenseBillDtl ADD CONSTRAINT FK_PlayerLicenseBillDtl_PlayerLicenseBill FOREIGN KEY (PlayerLicenseBillId)
	REFERENCES PlayerLicenseBill (PlayerLicenseBillId);
	
--==========
CREATE TABLE PlayerLicensePaymentDtl
(
	PlayerLicensePaymentDtlId INT IDENTITY
	,PlayerLicensePaymentId		INT
	,PlayerLicenseBillId		INT
	,BillAmount					NUMERIC(12,2)
);
ALTER TABLE PlayerLicensePaymentDtl ADD CONSTRAINT PK_PlayerLicensePaymentDtl PRIMARY KEY(PlayerLicensePaymentDtlId);
ALTER TABLE PlayerLicensePaymentDtl ADD CONSTRAINT FK_PlayerLicensePaymentDtl_PlayerLicensePayment FOREIGN KEY(PlayerLicensePaymentId)
	REFERENCES PlayerLicensePayment(PlayerLicensePaymentId);
ALTER TABLE PlayerLicensePaymentDtl ADD CONSTRAINT FK_PlayerLicensePaymentDtl_PlayerLicenseBill FOREIGN KEY(PlayerLicenseBillId)
	REFERENCES PlayerLicenseBill(PlayerLicenseBillId);	
	
SP_RENAME 'dbo.LicenseTypedtl.PlayerLicenseRate', 'PlayerMonthlyFee', 'COLUMN'
ALTER TABLE LicenseTypedtl ADD PlayerYearlyFee	NUMERIC (12,2);

--============
ALTER TABLE OrgLicenseBill ADD IsNotified BIT;
drop procedure [dbo].[Lc.OrgLicensePaymentTries.Update] ;

ALTER TABLE OrgMembershipBill ADD AutoPaymentTries INT, PayemtnTriesOn DATETIME;

--============== 20-Jun-2017 ==========
ALTER VIEW [dbo].[VWLicenseType] AS
WITH Tmp_license AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LT.LicenseTypeId ORDER BY LTD.EffectiveDate DESC) AS RowNumber
	, LT.LicenseTypeId, LT.EditionCategoryId,LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription, LT.IsIntroductory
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

--=========== 21-JUN-2017 =========
ALTER TABLE OrgLicenseBill ADD DiscountAmount NUMERIC(12,2);

ALTER TABLE OrgLicenseBill ADD RefOrgLicenseBillId INT;
-- If any module is added after bill is generated for period, this refBillId denotes new billId is attached with this one.
ALTER TABLE OrgLicenseBill ADD CONSTRAINT FK_OrgLicenseBill_OrgLicenseBill1 FOREIGN KEY (RefOrgLicenseBillId)
	REFERENCES OrgLicenseBill(OrgLicenseBillId)
	
--======== 23-Jun-2017 =============
ALTER TABLE OrgLicense ADD NumberOfPlayerLicense INT,;
ALTER TABLE OrgLicense ADD EnterpriseLicensePrice NUMERIC(12,2);

--==========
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
	,OLB.IsNextBillGenerated	
	
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
LEFT JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON O.OrgLicenseId = OLB.OrgLicenseId
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise, NumberOfPlayers,NumberOfPlayerLicense
	, IsPaymentUsingPPN,EnterpriseLicensePrice
	,IsDirectDeposit,PaymentFrequency,IsActive,InactivatedDate
	,OrgLicenseBillId, BillFromDate, BillToDate, TotalAmount, Istrial
	,IsNextBillGenerated
FROM OL
WHERE	
	OL.RowNUmber = 1
GO

--==========26-Jun-2017 ==========
ALTER TABLE EventPayment ADD CreatedBy INT;

--===== 27-Jun-2017 ==========

CREATE VIEW  VWOrgLicensePendingBillSummary AS
SELECT OI.OrganizationId, OI.OrganizationName, COUNT(OLB.OrgLicenseBillId) AS NumberofBills
	,SUM(TotalAmount) AS TotalBillAmount
FROM
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrganizationInfo] OI WITH (NOLOCK)
	ON OI.OrganizationId = OL.OrganizationId
INNER JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON OLB.OrgLicenseId = OL.OrgLicenseId
LEFT JOIN
	[dbo].[OrgLicensePaymentDtl] OLPD WITH (NOLOCK)
	ON OLPD.OrgLicenseBillId = OLB.OrgLicenseBillId
LEFT JOIN
	[dbo].[OrgLicensePayment] OLP WITH (NOLOCK)
	ON OLP.OrgLicensePaymentId = OLPD.OrgLicensePaymentId
LEFT JOIN
	[dbo].[PaymentStatus] PS WITH (NOLOCK)
	ON PS.PaymentStatusId = OLP.PaymentStatusId
WHERE
	OLB.TotalAmount <> 0 
	AND (OLPD.OrgLicensePaymentDtlId IS NULL OR PS.LookupName IN ('cancel'))
GROUP BY 
	OI.OrganizationId, OI.OrganizationName;
	
--===== Table have to created ***********
CREATE TABLE PBActivityEvaluationMap
(
	PBActivityEvaluationMapId		INT IDENTITY
	,OrganizationId					INT
	,PBActivityId					INT
	,MeasurementUnitId				INT
	,ValueFrom						NUMERIC(8,2)
	,ValueTo						NUMERIC(8,2)
	,EvaluationPoint				INT
);
ALTER TABLE PBActivityEvaluationMap ADD CONSTRAINT PK_PBActivityEvaluationMap PRIMARY KEY (PBActivityEvaluationMapId);
ALTER TABLE PBActivityEvaluationMap ADD CONSTRAINT FK_PBActivityEvaluationMap_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE PBActivityEvaluationMap ADD CONSTRAINT FK_PBActivityEvaluationMap_PBActivity FOREIGN KEY (PBActivityId)
	REFERENCES PBActivity (PBActivityId);
ALTER TABLE PBActivityEvaluationMap ADD CONSTRAINT FK_PBActivityEvaluationMap_MeasurementUnit FOREIGN KEY (MeasurementUnitId)
	REFERENCES MeasurementUnit (MeasurementId);
	
--=========== 28-Jul-2017 ======================
ALTER TABLE OrganizationType ADD LookUpName VARCHAR(100) NULL;
UPDATE OrganizationType SET LookUpName =  RTRIM(LTRIM(REPLACE(REPLACE(LOWER(OrgTypeName),' ' , ''),'/' , '')));


-- DROP TABLE AND PROC LATER ON DEMO AND LIVE 
DROP TABLE OrganizationAns;
DROP TABLE OrganizationQuestion

DROP TABLE PlayerEligibleTeam

drop procedure [sp.PlayerTrackerRoster.Get]
drop procedure [sp.PlayerTrackerRoster.Update] 

DROP TABLE PaymentInfo;
DROP TABLE UserMeasurement;
DROP TABLE OrgKPMBase
DROP TABLE SportsClassification
DROP TABLE SportsActivity

drop procedure [sp.OrgKPMBase.Get]

DROP TABLE PPNReason


--============ 29-Jun-2017 ============
ALTER TABLE AvailableState ADD DisplayOrder INT;

update AvailableState set DisplayOrder = 100 WHERE LookupName = 'other'


ALTER TABLE OrgMembershipRegistration ADD  NumberOfInstallment INT;

--========= 30-Jun-2017 =============

ALTER VIEW VW_UserProfile
AS
SELECT UI.UserId , firstname , LastName
	,(UPPER(UI.LastName) + ', ' + CASE WHEN ISNULL(UI.FirstName,'') = ''  THEN '' ELSE UPPER(LEFT(UI.FirstName, 1)) + RIGHT(UI.FirstName,  LEN(UI.FirstName) - 1)END)  AS fullName
    , UI.UserEmail, UI.EditionCategoryId, UP.BirthDate, UP.UserProfileImage, UP.SportsId, UP.Height, UP.Weight, UP.WeightUnitId
    ,UP.PhoneNumber, UP.CellNumber, UP.HighSchoolGraduation
FROM	   
    [dbo].[UserInfo] UI WITH (NOLOCK)
LEFT JOIN
    [dbo].[UserProfile] UP WITH (NOLOCK)
    ON UP.UserId = UI.UserId
	AND UP.DeletedDate IS NULL
WHERE
	UI.DeletedDate IS NULL

	
drop PROCEDURE [dbo].[Lc.BillPayment.GetList];
DROP PROCEDURE [dbo].[Lc.PlayerCurrentBill.Get]
DROP PROCEDURE [dbo].[Lc.PlayerLicenseBill.Save]
DROP PROCEDURE [dbo].[Lc.PPNBill_Detail.Get]




