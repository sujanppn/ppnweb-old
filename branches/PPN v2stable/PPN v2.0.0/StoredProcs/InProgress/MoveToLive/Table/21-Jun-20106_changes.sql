select * from LicenseType
select * from LicenseTypeDtl
SELECT * FROM dbo.LicenseSubType

select * from PlayerLicense
select * from PlayerLicenseDtl
select * from PlayerLicenseForOrg

select * from OrgLicense
select * from OrgLicenseDtl
select * from OrgLicenseForPlayer

select * from VWLicense
select * from VWOrgLicenseCurrent
select * from VWPlayerLicenseCurrent
select * from VWPlayerOrgLicense

--========21-Jun-2016
INSERT INTO MeasurementType
(MeasurementName, ShortName, DisplayOrder, IsActive, LookUpName, CreatedBy, CreatedDate)
values
('Blood Pressure','BP', 1, 1, 'bloodpressure',null, getutcdate())
,('Percent','P', 1, 1, 'percent',null, getutcdate())
,('Heart Rate','HR', 1, 1, 'heartrate',null, getutcdate())

INSERT INTO MeasurementUnit
(UnitName, ShortName, DisplayOrder, IsActive,LookUpName, CreatedDate)
values
('bpm', 'bpm', 1, 1, 'bpm', GETUTCDATE())

--=====

update PBActivity
SET
	MeasurementTypeId = (SELECT TypeId FROM MeasurementType WHERE LookUpName = 'weight')
	,MeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'pound')
WHERE
	ActivityName = 'Body Weight'
	AND securityType = 'SY'

update PBActivity
SET
	MeasurementTypeId = (SELECT TypeId FROM MeasurementType WHERE LookUpName = 'bloodpressure')
	,MeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'mmhg')
WHERE
	ActivityName = 'Blood Pressure'
	AND securityType = 'SY'

update PBActivity
SET
	MeasurementTypeId = (SELECT TypeId FROM MeasurementType WHERE LookUpName = 'percent')
	,MeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'percent')
WHERE
	ActivityName = 'Body Fat percentage'
	AND securityType = 'SY'

update PBActivity
SET
	MeasurementTypeId = (SELECT TypeId FROM MeasurementType WHERE LookUpName = 'height')
	,MeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'inches')
WHERE
	ActivityName = 'Height'
	AND securityType = 'SY'

update PBActivity
SET
	MeasurementTypeId = (SELECT TypeId FROM MeasurementType WHERE LookUpName = 'heartrate')
	,MeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'bpm')
WHERE
	ActivityName = 'Heart Rate'
	AND securityType = 'SY'

--== 22-Jun-2016 =====

CREATE VIEW VWEventLocation
AS
SELECT 
	E.EventMetaId, L.OrganizationId, L.LocationName, L.Notes, L.Url, L.Street1, L.Street2, L.City, L.StateId, L.CountryId, L.ZipCode
FROM 
	[dbo].[EventMeta] E WITH (NOLOCK)
INNER JOIN
	[dbo].[EventMetaLocation] EL WITH (NOLOCK)
	ON E.EventMetaId = EL.EventMetaId
INNER JOIN 
	[dbo].[Location] L WITH (NOLOCK)
	ON EL.LocationId = L.LocationId
WHERE
	E.DeletedDate IS NULL
	AND EL.DeletedDate IS NULL
	AND L.DeletedDate IS NULL
	
--========== 23-Jun-2016 ==========
ALTER TABLE LicenseTypeDtl ADD  CutoffDays INT;
ALTER TABLE PlayerLicenseDtl DROP COLUMN  CutoffDays ;
ALTER TABLE OrgLicenseDtl DROP COLUMN  CutoffDays ;

/*
INSERT INTO LicenseType 
(EditionCategoryId, LicenseTypeName, LookUpName, LicenseDescription, CssClass, IsFree, IsActive, CreatedDate)
VALUES
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'PL'), 'Player License', 'playerlicense', null, null, 0, 1, GETUTCDATE()),
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'CO'), 'Team Admin', 'teamadmin', null, null, 0, 1, GETUTCDATE()),
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'CO'), 'PPN only', 'ppnonly', null, null, 0, 1, GETUTCDATE()),
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'CO'), 'PPN Bundle with Admin', 'ppnbundlewithadmin', null, null, 0, 1, GETUTCDATE()),
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'CO'), 'Enterprise', 'enterprise', null, null, 0, 1, GETUTCDATE());

--===== For License type detail
INSERT INTO LicenseTypeDtl
(LicenseTypeId, BasePrice, PricePerAdditionTeam, MaxPlayerAllowed, IsDiscountPercent, DiscountValue, IsTrialAllowed, TrialDays, effectiveDate, Remarks, CreatedDate, CutoffDays)
VALUES
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'teamadmin'), 50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5),
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'ppnonly'), 50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE()), 5,
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'ppnbundlewithadmin'), 50, 20, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5),
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'playerlicense'), 20, 0, 0, 0, 0, 0, 0, GETUTCDATE(), '', GETUTCDATE(), 5),
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'enterprise'), 0, 0, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5);
*/
ALTER TABLE PlayerLicenseDtl ADD IsUsedAsTrial BIT;
ALTER TABLE OrgLicenseDtl ADD IsUsedAsTrial BIT;

--== to map module with the licenseType
/*CREATE TABLE LicenseSubTypeModuleMap
(
	LicenseSubTypeModuleMapId	INT IDENTITY
	,LicenseTypeId			INT
	,ModuleName				VARCHAR(200)
	,IsActive				BIT
	,CreatedDate			DATETIME
);
ALTER TABLE LicenseSubTypeModuleMap ADD CONSTRAINT PK_LicenseTypeModuleMap PRIMARY KEY (LicenseTypeModuleMapId);
ALTER TABLE LicenseSubTypeModuleMap ADD CONSTRAINT FK_LicenseTypeModuleMap_LicenseType FOREIGN KEY (LicenseTypeId)
	REFERENCES LicenseType(LicenseTypeId);
	*/

--==== License Sub Type
CREATE TABLE LicenseSubType
(
	LicenseSubTypeId	INT IDENTITY
	,LicenseSubTypeName VARCHAR(100)
	,LookupName			VARCHAR(100)
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
)
ALTER TABLE LicenseSubType ADD CONSTRAINT PK_LicenseSubType PRIMARY KEY (LicenseSubTypeId);
 
INSERT INTO LicenseSubType
( LicenseSubTypeName, LookupName, CreatedDate)
VALUES
('Team Admin', 'teamadmin', GETUTCDATE()),
('PPN Only', 'ppnonly', GETUTCDATE()),
('PPN Bundle With Admin', 'ppnbundlewithadmin', GETUTCDATE())

--insert into LicenseType
INSERT INTO LicenseType 
(EditionCategoryId, LicenseTypeName, LookUpName, LicenseDescription, CssClass, IsFree, IsActive, CreatedDate)
VALUES
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'CO'), 'Enterprise', 'enterprise', null, null, 0, 1, GETUTCDATE()),
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'CO'), 'Premium', 'premium', null, null, 0, 1, GETUTCDATE()),
((SELECT EditionCategoryId FROM EditionCategory where ShortName = 'PL'), 'Player License', 'playerlicense', null, null, 0, 1, GETUTCDATE())

--== add license Sub type in License detail table
ALTER TABLE LicenseTypeDtl ADD LicenseSubTypeId INT ;
ALTER TABLE LicenseTypeDtl ADD CONSTRAINT FK_LicenseTypeDtl_LicenseSubType FOREIGN KEY (LicenseSubTypeId)
	REFERENCES LicenseSubType(LicenseSubTypeId);

--======= 24-Jun-2016 ========
/*INSERT INTO LicenseTypeDtl
(LicenseTypeId, LicenseSubTypeId, BasePrice, PricePerAdditionTeam, MaxPlayerAllowed, IsDiscountPercent, DiscountValue, IsTrialAllowed, TrialDays, effectiveDate, Remarks, CreatedDate, CutoffDays)
VALUES
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'premium')
	,(SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName =  'teamadmin')
	, 50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5),
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'premium')
	,(SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName =  'ppnonly')
	, 50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5),
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'premium')
	,(SELECT LicenseSubTypeId FROM LicenseSubType WHERE LookupName =  'ppnbundlewithadmin')
	, 50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5),
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'enterprise')
	,Null
	, 50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5),
((SELECT LicenseTypeId FROM LicenseType WHERE LookupName = 'playerlicense')
	,null
	, 50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), 'Per Team Max allowed Player check', GETUTCDATE(), 5)
*/	
--======
ALTER TABLE PBActivity ADD LookupName VARCHAR(100);

UPDATE PBActivity 
SET LookUpName = REPLACE(LOWER(ActivityName),' ','')


-- LATEST VALUE FROM BIOMEASUREMENT FOR EVERY USER AND EACH BIOCATEGORY
CREATE VIEW VWBioMeasurementLatest
AS
WITH BioMeasure
AS
(
SELECT 
	ROW_NUMBER() OVER (PARTITION BY BM.UserId, B.LookUpName ORDER BY BM.MeasurementDate DESC) RowNumber
	,BM.UserId, B.LookUpName AS BioCategory, BMD.MeasurementValue AS MeasuredValue ,BM.MeasurementDate AS MeasuredDate
FROM 
	dbo.BioMeasurement BM WITH(NOLOCK)
INNER JOIN
	dbo.BioMeasurementDetails BMD WITH(NOLOCK)
	ON BM.BioMeasurementId = BMD.BioMeasurementId
INNER JOIN
	dbo.BioCategory B WITH (NOLOCK)
	ON B.BioCategoryId = BMD.BioCategoryId
WHERE
	ISNULL(BMD.MeasurementValue,0) > 0
	AND BM.DeletedDate IS NULL
	AND B.DeletedDate IS NULL
)
SELECT UserId, BioCategory, MeasuredValue, MeasuredDate
FROM 
	BioMeasure
WHERE
	RowNumber = 1

--== LATEST BIOACTIVITY MEASUREMENT FOR EVERY USER AND EACH BIOCATEGORY
CREATE VIEW VWActivityBioMeasurementLatest
AS
WITH tmp AS 
(
SELECT 
	ROW_NUMBER() OVER(PARTITION BY  T.UserId, PA.LookupName ORDER BY E.StartDate desc) AS RowNumber
	,T.UserId,PA.LookUpName AS BioCategory , PAM.MeasuredValue, E.StartDate MeasuredDate
FROM 
	dbo.PBActivity PA WITH (NOLOCK)
INNER JOIN
	dbo.PBTemplateCategory PTC WITH (NOLOCK)
	ON PA.PBTemplateCategoryId = PTC.PBTemplateCategoryId
INNER JOIN
	dbo.PBTemplateActivity  PTA WITH (NOLOCK)
	ON PA.PBActivityId = PTA.PBActivityId
INNER JOIN
	dbo.PlayerActivityMeasurement PAM WITH (NOLOCK)
	ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
INNER JOIN
	dbo.Tryouts T WITH (NOLOCK)
	ON PAM.TryoutId = T.TryoutId
INNER JOIN
	dbo.EventMeta E
	ON E.EventMetaId = T.EventMetaId
WHERE ptC.LookupName = 'biometric' 
AND	PAM.MeasuredValue > 0
AND PA.DeletedDate IS NULL
AND PTC.DeletedDate IS NULL
AND PTA.DeletedDate IS NULL
AND PAM.DeletedDate IS NULL
AND T.DeletedDate IS NULL
AND E.DeletedDate IS NULL
)
SELECT 
	UserId, BioCategory , MeasuredValue,  MeasuredDate
FROM 
	tmp
WHERE
	tmp.RowNumber = 1
	
--======== User latest bio measurement for each biocategory
CREATE VIEW VWUserLatestBioMeasurement
AS
WITH BioMeasure
AS
(
SELECT  ROW_NUMBER() OVER ( PARTITION BY UserId, BioCategory ORDER BY  MeasuredDate DESC) AS RowNubmer
	,UserId, BioCategory , MeasuredValue,  MeasuredDate FROM	
(SELECT UserId, BioCategory , MeasuredValue,  MeasuredDate FROM VWActivityBioMeasurementLatest
UNION ALL
SELECT  UserId, BioCategory , MeasuredValue,  MeasuredDate FROM VWBioMeasurementLatest) A )
SELECT  UserId, BioCategory , MeasuredValue,  MeasuredDate
FROM BioMeasure
WHERE
	RowNubmer = 1

--===== 28-Jun-2014 ========
--If Lowest measurement is best then sort from lowest value (for each measurementType)
ALTER TABLE dbo.PBActivity ADD IsLowestBest1 BIT, IsLowestBest2 BIT,IsLowestBest3 BIT;

UPDATE dbo.PBActivity SET IsLowestBest1 = 0, IsLowestBest2 = 0, IsLowestBest3 = 0

--===== COACH TITLE ADDED

INSERT INTO dbo.CoachTitle ( CoachTitle ,ShortName , Remarks ,  IsActive ,CreatedBy ,CreatedDate)
VALUES  ( 'Director' , -- CoachTitle - varchar(50)
          'Dir' , -- ShortName - varchar(8)
          '' , -- Remarks - varchar(200)
          1 , -- IsActive - bit
          null, -- CreatedBy - int
          GETDATE() 
        ),
		 ( 'Administrator' , -- CoachTitle - varchar(50)
          'Admin' , -- ShortName - varchar(8)
          '' , -- Remarks - varchar(200)
          1 , -- IsActive - bit
          null , -- CreatedBy - int
          GETDATE() 
        )
		

-- inserting detail of license type
INSERT INTO dbo.LicenseTypeDtl
        ( LicenseTypeId ,LicenseSubTypeId, BasePrice ,PricePerAdditionTeam , MaxPlayerAllowed , IsDiscountPercent ,DiscountValue ,
          IsTrialAllowed ,  TrialDays , EffectiveDate , Remarks ,CreatedDate ,UpdatedDate , CutoffDays )
VALUES ((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),  (SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), NULL, GETUTCDATE(), NULL, 5 ),
		((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),  (SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,50, 12, 25, 0, 0, 0, 0, GETUTCDATE(), NULL, GETUTCDATE(), NULL, 5 ),
		((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'premium'),  (SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
		,70, 20, 25, 0, 0, 0, 0, GETUTCDATE(), NULL, GETUTCDATE(), NULL, 5 ),
		((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'playerlicense'),  null
		,20, 0, 0, 0, 0, 0, 0, GETUTCDATE(), NULL, GETUTCDATE(), NULL, 5 ),
		((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise'),  (SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
		,70, 20, 25, 0, 0, 0, 0, GETUTCDATE(), NULL, GETUTCDATE(), NULL, 5 ),
		((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise'),  (SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
		,70, 20, 25, 0, 0, 0, 0, GETUTCDATE(), NULL, GETUTCDATE(), NULL, 5 ),
		((SELECT LicenseTypeId FROM dbo.LicenseType WHERE LookupName = 'enterprise'),  (SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
				,70, 20, 25, 0, 0, 0, 0, GETUTCDATE(), NULL, GETUTCDATE(), NULL, 5 )
				
--===
DROP TABLE LicenseTypeModuleMap

/*ALTER TABLE dbo.LicenseTypeModuleMap ADD LicenseSubTypeId INT;
ALTER TABLE dbo.LicenseTypeModuleMap ADD CONSTRAINT FK_LicenseTypeModuleMap_LicenseSubType FOREIGN KEY (LicenseSubTypeId)
	REFERENCES dbo.LicenseSubType (LicenseSubTypeId)*/

CREATE TABLE 	
(
	LicenseSubTypeModuleMapId	INT IDENTITY
	,LicenseSubTypeId			INT
	,ModuleName				VARCHAR(200)
	,IsActive				BIT
	,CreatedDate			DATETIME
);
ALTER TABLE LicenseSubTypeModuleMap ADD CONSTRAINT PK_LicenseSubTypeModuleMap PRIMARY KEY (LicenseSubTypeModuleMapId);
ALTER TABLE LicenseSubTypeModuleMap ADD CONSTRAINT FK_LicenseSubTypeModuleMap_LicenseSubType FOREIGN KEY (LicenseSubTypeId)
	REFERENCES LicenseSubType(LicenseSubTypeId);
	

INSERT INTO dbo.LicenseSubTypeModuleMap ( LicenseSubTypeId, ModuleName ,IsActive , CreatedDate )
VALUES 
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
	,'PlayerRegistration', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
	,'CoachRegistration', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
	,'Calendar', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
	,'ProgramBuilder', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
	,'KPM', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnonly')
	,'Goals', 1, GETUTCDATE()),

	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'PlayerRegistration', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'CoachRegistration', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'Calendar', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'Admin', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'TeamManagement', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'GameManagement', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'Message&Notification', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'teamadmin')
	,'Account&Settings', 1, GETUTCDATE()),

	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'PlayerRegistration', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'CoachRegistration', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'Calendar', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'Admin', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'TeamManagement', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'GameManagement', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'Message&Notification', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'Account&Settings', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'ProgramBuilder', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'KPM', 1, GETUTCDATE()),
	((SELECT LicenseSubTypeId FROM dbo.LicenseSubType WHERE LookupName = 'ppnbundlewithadmin')
	,'Goals', 1, GETUTCDATE())
	
--=============
/*INSERT INTO dbo.MeasurementType
        ( MeasurementName , ShortName ,DisplayOrder , IsActive ,CreatedBy ,CreatedDate , LookUpName)
VALUES ('Body Fat Percentage', 'BFP', 1, 1, NULL, GETUTCDATE(), 'bodyfatpercentage');*/

INSERT INTO dbo.MeasurementMap
        ( MeasurementTypeId , MeasurementUnitId ,IsActive , CreatedBy ,CreatedDate)
VALUES
	((SELECT TypeId FROM dbo.MeasurementType WHERE	LookUpName = 'bodyfatpercentage'), (SELECT MeasurementId FROM	dbo.MeasurementUnit WHERE LookUpName = 'percent')
		,1, NULL, GETUTCDATE()),
	((SELECT TypeId FROM dbo.MeasurementType WHERE	LookUpName = 'bloodpressure'), (SELECT MeasurementId FROM	dbo.MeasurementUnit WHERE LookUpName = 'mmhg')
		,1, NULL, GETUTCDATE()),
	((SELECT TypeId FROM dbo.MeasurementType WHERE	LookUpName = 'heartrate'), (SELECT MeasurementId FROM	dbo.MeasurementUnit WHERE LookUpName = 'bpm')
		,1, NULL, GETUTCDATE())
		
--=====
ALTER TABLE dbo.PlayerLicense ADD LicenseSubTypeId INT;
ALTER TABLE dbo.OrgLicense ADD LicenseSubTypeId INT;

ALTER TABLE dbo.PlayerLicense ADD CONSTRAINT FK_PlayerLicense_LicenseSubType FOREIGN KEY (LicenseSubTypeId)
	REFERENCES LicenseSubType(LicenseSubTypeId);
ALTER TABLE dbo.OrgLicense ADD CONSTRAINT FK_OrgLicense_LicenseSubType FOREIGN KEY (LicenseSubTypeId)
	REFERENCES LicenseSubType (LicenseSubTypeId);

--======= 29-Jun-2016 ===========
ALTER TABLE BodyParts ADD BodyPartType VARCHAR(60);

UPDATE dbo.BodyParts
SET	BodypartType = 'muscle'
WHERE LookupName IN ('midback','lefthamstring','leftchest','leftbicep','leftshoulders','leftlats','wholebody','leftquadriceps'
	,'lefttriceps','neck','leftoblique','lefthipsthighs','leftgroin','abdominal','leftankle','leftshin','top','lefteyes','leftears','nose'
	,'leftforearm','leftfinger','ribs','upperback','lowerback','leftgluteus','leftadductor','leftcalf','lefttoes','rightchest','rightshoulders'
	,'rightlats','rightquadriceps','righttriceps','rightoblique','righthipsthighs','rightgroin','righteyes','rightears','rightforearm'
	,'rightfinger','rightgluteus','rightadductor','rightcalf','righttoes','leftouterback','rightouterback','rightbicep','righthamstring','rightshin')

UPDATE dbo.BodyParts
SET	BodypartType = 'joint'
WHERE LookupName IN ('leftelbow','leftwrist','leftknee','ankle','rightankle','rightelbow','rightwrist','rightknee','rightcalf','righttoes')


INSERT INTO dbo.MeasurementType
        ( MeasurementName , ShortName , DisplayOrder , IsActive , CreatedBy , CreatedDate ,LookUpName)
VALUES ('Attempts','Attempts',1, 1, NULL, GETUTCDATE(), 'attemps'),
('Make','Make',1, 1, NULL, GETUTCDATE(), 'make'),
('Miss','Miss',1, 1, NULL, GETUTCDATE(), 'miss')


INSERT INTO	dbo.MeasurementMap
        ( MeasurementTypeId , MeasurementUnitId , IsActive ,CreatedBy , CreatedDate )
VALUES
	((SELECT TypeId FROM dbo.MeasurementType WHERE LookUpName = 'attemps'), (SELECT MeasurementId FROM dbo.MeasurementUnit WHERE LookUpName = 'number')
		,1, NULL, GETUTCDATE()),
	((SELECT TypeId FROM dbo.MeasurementType WHERE LookUpName = 'make'), (SELECT MeasurementId FROM dbo.MeasurementUnit WHERE LookUpName = 'number')
		,1, NULL, GETUTCDATE()),
	((SELECT TypeId FROM dbo.MeasurementType WHERE LookUpName = 'miss'), (SELECT MeasurementId FROM dbo.MeasurementUnit WHERE LookUpName = 'number')
		,1, NULL, GETUTCDATE())
		
--=== Change on view of License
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
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	LicenseSubTypeId, LicenseSubTypeName, LicenseSubTypeLookup
	LicenseTypeDtlId, BasePrice, PricePerAdditionTeam, MaxPlayerAllowed,IsDiscountPercent, DiscountValue
	, IsTrialAllowed, TrialDays, EffectiveDate, Remarks
FROM License
WHERE 
	RowNumber = 1

--========== 29-Jun-2016 ==========

Update NotificationTemplate Set Text = '%EVENTSTATUSCHANGEDNOTE% Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed. <p>Title : %EVENTNAME% </p><p>Datetime : from %FROMDATE% to %TODATE%</p><p>Location : %EVENTLOCATION%</p>',TextMobile = '%EVENTSTATUSCHANGEDNOTE% Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed. Title : %EVENTNAME%. Datetime : from %FROMDATE% to %TODATE%. Location : %EVENTLOCATION%.' where Code = 'CAL0010'

Update MessageTemplate Set Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi,</p>%EVENTSTATUSCHANGEDNOTE%<p>Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed.<p> <p>Title : %EVENTNAME% </p><p>Datetime : from %FROMDATE% to %TODATE%</p><p>Location : %EVENTLOCATION%</p> %CUSTOMMESSAGE% <br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>' Where Name = 'EventChangedNotifyMail'

Create Table EventMetaHistory
(
	EventMetaHistoryId BIGINT IDENTITY,
	EventMetaId BIGINT CONSTRAINT Fk_EventMetaHistory_EventMeta Foreign Key references EventMeta(EventMetaId),
	EventTitle VARCHAR(100) NOT NULL,
	EventStatusId INT,
	EventTypeId INT,
	StartDate DATETIME,
	EndDate DATETIME,
	AllDayFlag BIT,
	IsTeamEvent BIT,
	IsOrganizationEvent BIT,
	SeasonTeamId INT,
	ProgramTemplateId INT,
	SurveyId INT,
	CreatedBy int constraint Fk_EventMetaHistory_UserInfo1 Foreign Key references UserInfo(UserId),
	CreatedDate datetime,		
	UpdatedBy int constraint Fk_EventMetaHistory_UserInfo2 Foreign Key references UserInfo(UserId),
	UpdatedDate datetime,		
	DeletedBy int constraint Fk_EventMetaHistory_UserInfo3 Foreign Key references UserInfo(UserId),
	DeletedDate datetime
)

Alter Table EventMetaHistory
Add Constraint Pk_EventMetaHistory PRIMARY KEY (EventMetaHistoryId)
Go

/*CREATE TRIGGER [dbo].[EventMetaInsertUpdate] ON EventMeta
AFTER INSERT, UPDATE
AS
BEGIN
	INSERT INTO EventMetaHistory(EventMetaId, EventTitle, EventStatusId, EventTypeId, StartDate, EndDate, AllDayFlag, IsTeamEvent, IsOrganizationEvent, SeasonTeamId, ProgramTemplateId, SurveyId, CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate)
	Select EventMetaId, EventTitle, EventStatusId, EventTypeId, StartDate, EndDate, AllDayFlag, IsTeamEvent, IsOrganizationEvent, SeasonTeamId, ProgramTemplateId, SurveyId, CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate From inserted
END*/

Update NotificationTemplate Set Text = 'Calendar Invitation for "%EVENTNAME%". <p>Datetime : from %FROMDATE% to %TODATE%</p><p>Location : %EVENTLOCATION%</p> <br/> <a href="%EventUrl%">Click here to join event</a>' Where Code = 'CAL0001'

Update NotificationTemplate Set Text = 'Event %EVENTNAME% has been %EVENTSTATUS%. ', TextMobile = 'Event %EVENTNAME% has been %EVENTSTATUS%. ' Where Code = 'CAL0002'


Update MessageTemplate Set Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi,</p>

<p>Event %EVENTNAME% has been %EVENTSTATUS%</p>
<p>%CUSTOMMESSAGE%</p>
<p>%ORGNAME%</p>
<br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>'
Where Name = 'EventStatusChangedNotifyMail'

--==== 30-Jun-2016 ========
--========== TRIGGER TO KEEP LOG OF EVENTMETA

ALTER TABLE dbo.EventMetaHistory ADD ActionType VARCHAR(20), ChangedBy INT, ChangedDate DATETIME;


UPDATE dbo.EventMetaHistory
SET
	changedby = CASE WHEN DeletedBy IS NOT NULL THEN DeletedBy WHEN UpdatedBy IS NOT NULL THEN UpdatedBy ELSE CreatedBy END
	,changedDate = CASE WHEN DeletedDate IS NOT NULL THEN DeletedDate WHEN UpdatedDate IS NOT NULL THEN UpdatedDate ELSE CreatedDate END
	,ActionType = CASE WHEN DeletedDate IS NOT NULL THEN 'DELETE' WHEN UpdatedDate IS NOT NULL THEN 'UPDATE' ELSE 'INSERT' END

CREATE TRIGGER tr_EventMeta_ForUpdate ON EventMeta
AFTER  UPDATE
AS
BEGIN
	IF EXISTS (SELECT 1 FROM Inserted WHERE DeletedDate IS NOT NULL)
	BEGIN
		INSERT INTO [dbo].[EventMetaHistory]
		(EventMetaId, EventTitle, EventStatusId, EventTypeId, StartDate, EndDate, AllDayFlag, IsTeamEvent, IsOrganizationEvent, SeasonTeamId
		, ProgramTemplateId, SurveyId, EventTimeZone, ActionType, ChangedBy, ChangedDate)
		Select i.EventMetaId, i.EventTitle, i.EventStatusId, i.EventTypeId, i.StartDate, i.EndDate, i.AllDayFlag, i.IsTeamEvent, i.IsOrganizationEvent, i.SeasonTeamId
		, i.ProgramTemplateId, i.SurveyId, i.EventTimeZone, 'DELETE', i.DeletedBy, i.DeletedBy
		FROM 
			inserted i;
	END;
	ELSE
	BEGIN
		INSERT INTO [dbo].[EventMetaHistory]
		(EventMetaId, EventTitle, EventStatusId, EventTypeId, StartDate, EndDate, AllDayFlag, IsTeamEvent, IsOrganizationEvent, SeasonTeamId
		, ProgramTemplateId, SurveyId, EventTimeZone, ActionType, ChangedBy, ChangedDate)
		Select i.EventMetaId, i.EventTitle, i.EventStatusId, i.EventTypeId, i.StartDate, i.EndDate, i.AllDayFlag, i.IsTeamEvent, i.IsOrganizationEvent, i.SeasonTeamId
		, i.ProgramTemplateId, i.SurveyId, i.EventTimeZone, 'UPDATE', i.UpdatedBy, i.UpdatedDate
		FROM 
			inserted i;
	END;
END


CREATE TRIGGER Tr_EventMeta_ForInsert
ON EventMeta
FOR INSERT
AS 
BEGIN
	INSERT INTO [dbo].[EventMetaHistory]
		(EventMetaId, EventTitle, EventStatusId, EventTypeId, StartDate, EndDate, AllDayFlag, IsTeamEvent, IsOrganizationEvent, SeasonTeamId
		, ProgramTemplateId, SurveyId, EventTimeZone, ActionType, ChangedBy, ChangedDate)
		Select i.EventMetaId, i.EventTitle, i.EventStatusId, i.EventTypeId, i.StartDate, i.EndDate, i.AllDayFlag, i.IsTeamEvent, i.IsOrganizationEvent, i.SeasonTeamId
		, i.ProgramTemplateId, i.SurveyId, i.EventTimeZone, 'INSERT', i.CreatedBy, i.CreatedDate
		FROM 
			inserted i;

END;

--========== 4-Jul-2016 ==========

Update NotificationTemplate Set Text = '%EVENTSTATUSCHANGEDNOTE% Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed. <p>Title : %EVENTNAME% </p><p>Datetime : %EVENTDATE%</p><p>Location : %EVENTLOCATION%</p>', TextMobile = '%EVENTSTATUSCHANGEDNOTE% Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed. Title : %EVENTNAME%. Datetime : %EVENTDATE%. Location : %EVENTLOCATION%.' Where Code = 'CAL0010'

--========== 5-Jul-2016 ==========

Update MessageTemplate
SET Body = '<p>Do not reply to this message. Your message will not be received.</p><p>Hi,</p>%EVENTSTATUSCHANGEDNOTE%<p>Event "%EVENTPREVIOUSNAME%" %INFORMATION% has changed.<p> <p>Title : %EVENTNAME% </p><p>Datetime : %EVENTDATE%</p><p>Location : %EVENTLOCATION%</p> %CUSTOMMESSAGE% <br/><br/><p>Don''t want to receive email from us? <a href="%WEBURL%/Unsubscribe?id=%UnsubEmail%">Unsubscribe</a></p>'
Where Name = 'EventChangedNotifyMail'

Update NotificationTemplate Set Text = 'Calendar Invitation for "%EVENTNAME%". <p>Datetime : %EVENTDATE%.</p><p>Location : %EVENTLOCATION%.</p> <br/> <a href="%EventUrl%">Click here to join event</a>', TextMobile = 'Calendar Invitation for "%EVENTNAME%". Datetime : %EVENTDATE%. Location : %EVENTLOCATION%.' Where Code = 'CAL0001'