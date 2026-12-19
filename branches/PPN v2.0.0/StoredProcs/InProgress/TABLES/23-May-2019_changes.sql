--=====23-May-20196 =============

CREATE TABLE OrgLicenseAdvance
(
	OrgLicenseAdvanceId		INT IDENTITY
	,OrgLicenseId			INT
	,LicenseTypeId			INT
	,IsEnterprise			BIT
	,NumberOfPlayers		INT
	,IsPaymentUsingPPN		BIT
	,IsDirectDeposit		BIT
	,PaymentFrequency		VARCHAR(20)
	,HasIntroductoryPlan	BIT
	,HasLifeTimeIntroductoryPlan BIT
	,IntroductoryPlanCnacelDate		DATETIME
	,NumberOfPlayerLicense	INT
	,EnterpriseLicensePrice	NUMERIC(12,2)
	,ChargePerPlayer		BIT
	,WithUnlimitedStorage	BIT
	,CreatedBy				INT
	,CreatedDate			DATETIME
	,UpdatedBy				INT
	,UpdatedDate			DATETIME
	,EffectiveDate			DATE
);
ALTER TABLE OrgLicenseAdvance ADD CONSTRAINT PK_OrgLicenseAdvance PRIMARY KEY (OrgLicenseAdvanceId);
ALTER TABLE OrgLicenseAdvance ADD CONSTRAINT FK_OrgLicenseAdvance_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);	
		

--ALTER TABLE OrgLicense ADD NextLicenseEffectiveDate DATE;


ALTER TABLE OrgLicenseBill ADD IsAdvanceBill BIT;


CREATE TABLE OrgLicenseAdvancePackage
(
	OrgLicenseAdvancePackageId	INT IDENTITY
	,OrgLicenseAdvanceId		INT
	,PPNPackageId				INT
	,CreatedDate				DATETIME
	,UpdatedDate				DATETIME
);
ALTER TABLE OrgLicenseAdvancePackage ADD CONSTRAINT PK_OrgLicenseAdvancePackage PRIMARY KEY (OrgLicenseAdvancePackageId);
ALTER TABLE OrgLicenseAdvancePackage ADD CONSTRAINT FK_OrgLicenseAdvancePackage_OrgLicenseAdvance FOREIGN KEY (OrgLicenseAdvanceId)
	REFERENCES OrgLicenseAdvance(OrgLicenseAdvanceId);
ALTER TABLE OrgLicenseAdvancePackage ADD CONSTRAINT FK_OrgLicenseAdvancePackage_PPNPackage FOREIGN KEY (PPNPackageId)
	REFERENCES PPNPackage(PPNPackageId);
	
--====== 28-May-2019 ==========

CREATE VIEW [dbo].[VWIntroductoryLicenseFeeAdvance] AS
WITH Tmp_license AS
(SELECT
    ROW_NUMBER() OVER(PARTITION BY OL.OrgLicenseAdvanceId ORDER BY  LTD.EffectiveDate DESC) AS RowNumber
    , OL.OrgLicenseId, OL.OrgLicenseAdvanceId, LTD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LTD.YearlyFeePerPlayer 
	,LTD.EffectiveDate, LTD.IntroductoryMonthlyFee, LTD.IntroductoryYearlyFee,LTD.PlayerMonthlyFee, LTD.PlayerYearlyFee
FROM	   
    OrgLicenseAdvance OL
INNER JOIN  
    LicenseTypeDtl LTD
    ON LTD.EffectiveDate <= OL.CreatedDate
INNER JOIN
	LicenseType LT
	ON LTD.LicenseTypeId = LT.LicenseTypeId
WHERE 
    OL.HasIntroductoryPlan = 1
    AND LT.LookupName = 'premium'
)
SELECT * FROM Tmp_license
WHERE RowNumber = 1
GO

--==========
ALTER TABLE OrgLicenseAdvance ADD IsImplemented BIT;

ALTER TABLE OrgLicenseAdvance ADD ImplementDate DATETIME;

ALTER TABLE OrgSeasonTeam ADD CutoffDate DATE;






