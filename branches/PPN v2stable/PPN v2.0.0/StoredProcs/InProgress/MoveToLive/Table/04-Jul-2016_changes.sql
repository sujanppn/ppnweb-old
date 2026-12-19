

-- view to get every player license with latest effective date
CREATE VIEW VWPlayerLicense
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
	
--=== View to get Player license for Organization with latest effective date (Organizationwise)
CREATE VIEW VWPlayerLicenseForOrg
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

--====== cutoffdays removed and isusedAsTrial is added
ALTER VIEW [dbo].[VWPlayerLicenseCurrent]
AS
SELECT P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName, 
	PD.PlayerLicenseDtlId, PD.LicensePrice, PD.Remarks, PD.PaidDate, PD.IsUsedAsTrial
FROM 
	[dbo].[PlayerLicense] P WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
	ON P.PlayerLicenseId = PD.PlayerLicenseId
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(PD.EffectiveFromDate AS DATE) AND CAST(PD.EffectiveToDate AS DATE)

--======= 06-Jul-2016 =====

ALTER TABLE PlayerLicenseDtl ADD PaymentStatus VARCHAR(20), PaymentMethodSystemName VARCHAR(MAX), BillingAddressId INT, VatNumber VARCHAR(100), VatBillNumber VARCHAR(100),
	VatAmount MONEY, DiscountAmt MONEY;

ALTER TABLE PlayerLicenseDtl ADD
[CardType] [NVARCHAR](MAX),[CardName] [NVARCHAR](MAX) ,[CardNumber] [NVARCHAR](MAX) ,[MaskedCreditCardNumber] [NVARCHAR](MAX) ,
[CardCvv2] [NVARCHAR](MAX) ,[CardExpirationMonth] [NVARCHAR](MAX) ,[CardExpirationYear] [NVARCHAR](MAX) ,
[AuthorizationTransactionId] [NVARCHAR](MAX) ,[AuthorizationTransactionCode] [NVARCHAR](MAX) 
,[AuthorizationTransactionResult] [NVARCHAR](MAX) ,[CaptureTransactionId] [NVARCHAR](MAX) ,[CaptureTransactionResult] [NVARCHAR](MAX) ;

--== list out all the modules in this table
CREATE TABLE LicenseModule
(
	LicenseModuleId		INT IDENTITY
	,ModuleName			VARCHAR(500)
	,LookupName			VARCHAR(300)
	,IsActive			BIT
	,CreatedDate		DATETIME
);
ALTER TABLE LicenseModule ADD CONSTRAINT PK_LicenseModule PRIMARY KEY (LicenseModuleId);

INSERT INTO LicenseModule
(ModuleName, LookupName, IsActive, CreatedDate)
VALUES
('Player Registration Online', 'playerregistration', 1, GETUTCDATE()),
('Coach Registration Online', 'coachregistration', 1, GETUTCDATE()),
('Calendar', 'calendar', 1, GETUTCDATE()),
('Admin', 'admin', 1, GETUTCDATE()),
('Team Management', 'teammanagement', 1, GETUTCDATE()),
('Game Management', 'gamemanagement', 1, GETUTCDATE()),
('Message and Notification', 'messagenotification', 1, GETUTCDATE()),
('Account and Settings', 'accountsettings', 1, GETUTCDATE()),
('Program Builder', 'programbuilder', 1, GETUTCDATE()),
('KPM', 'kpm', 1, GETUTCDATE()),
('Goal', 'goal', 1, GETUTCDATE()),
('Survey', 'survey', 1, GETUTCDATE()),
('Reports', 'reports', 1, GETUTCDATE());

--======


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
	

ALTER TABLE dbo.LicenseSubTypeModuleMap ADD LicenseModuleId INT;
ALTER TABLE dbo.LicenseSubTypeModuleMap ADD	CONSTRAINT FK_LicenseSubTypeModuleMap_LicenseModule FOREIGN KEY (LicenseModuleId)
	REFERENCES LicenseModule(LicenseModuleId);
	
UPDATE dbo.LicenseSubTypeModuleMap
SET  ModuleName = 'Goal'
WHERE	
	ModuleName = 'Goals'
	

UPDATE a
SET	
	a.LicenseModuleId = b.licenseModuleId
FROM 
	dbo.LicenseSubTypeModuleMap A
INNER JOIN
	LicenseModule b
	ON A.ModuleName = b.lookupName
	

UPDATE dbo.LicenseSubTypeModuleMap
SET
	LicenseModuleId = (SELECT LicenseModuleId FROM LicenseModule WHERE lookupName = 'accountsettings')
WHERE ModuleName = 'Account&Settings'

--==== 07-Jul-2016 ========

ALTER VIEW [dbo].[VWLicense]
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

--===== to get number of current Teams and PlayerLicense can organization Use
ALTER VIEW  VWOrgLicense
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId, O.LicenseSubTypeId, O.IsEnterPrise, SUM(OD.NumberOfTeams) AS NumberOfTeams, SUM(OD.NumberOfPlayerLicense) AS NumberOfPlayerLicense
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
ALTER VIEW  VWActiveOrgLicenseEffectiveDate
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise, MIN(OD.EffectiveFromDate) AS EffectiveFromDate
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
ALTER VIEW  VWOrgLicenseEffectiveDate
AS
SELECT 
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise, MIN(OD.EffectiveFromDate) AS EffectiveFromDate
	,MAX(OD.EffectiveToDate) AS EffectiveToDate
FROM 
	dbo.OrgLicenseDtl OD WITH (NOLOCK)
INNER JOIN
	dbo.OrgLicense O WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
GROUP BY
	O.OrgLicenseId,O.OrganizationId, O.LicenseTypeId,O.LicenseSubTypeId, O.IsEnterPrise

Update Notification Set MessageDetail = Replace (MessageDetail, '/user-c','/admin-c/') Where MessageCategory = 'Invitation  Notification' AND MessageDetail like '%/user-c%'

ALTER TABLE dbo.OrgLicenseDtl ADD TotalPeriodInMonth INT;

--======== 08-Jul-2016 ============
ALTER TABLE dbo.LicenseTypeDtl ADD	PricePerAdditionPlayer	MONEY;	

UPDATE dbo.LicenseTypeDtl SET priceperadditionPlayer = 2

ALTER TABLE dbo.LicenseSubType ADD IsActive BIT DEFAULT 1;

UPDATE dbo.LicenseSubType SET IsActive = 0 WHERE LookupName IN ('teamadmin','ppnonly')
UPDATE dbo.LicenseSubType SET IsActive = 0 WHERE LookupName IN ('ppnbundlewithadmin')

--=====License Discount Rule ========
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


ALTER TABLE dbo.OrgLicenseDtl ADD NumberofPlayers INT;

ALTER TABLE LicenseSubTypeModuleMap DROP COLUMN ModuleName

/*ALTER TABLE LicenseSubTypeModuleMap ADD LicenseTypeId INT;
ALTER TABLE LicenseSubTypeModuleMap ADD CONSTRAINT FK_LicenseSubTypeModuleMap_LicenseType FOREIGN KEY(LicenseTypeId)
	REFERENCES LicenseType(LicenseTypeId);*/
DROP TABLE 	LicenseSubTypeModuleMap;
	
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

--====================== 11-Jul-2016 ================================================

Alter Table Relation
Add CanReceiveNotification BIT
GO
Alter Table FamilyInfo
Add ReceiveNotification BIT
GO
Update Relation Set CanReceiveNotification = 1 Where RelationShip IN ('Mother','Father','Step Father','Step Mother')
GO

--====================== 14-Jul-2016 ================================================
Alter Table EventEmailInvitation
Add UserId INT
Go
Alter Table EventEmailInvitation
Add Constraint Fk_EventEmailInvitation_UserInfo_UserId FOREIGN KEY (UserId) References UserInfo(UserId)
GO