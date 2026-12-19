--========= 07-Dec-2015 =========

-- ADDING Parent's Email in UserProfile
ALTER TABLE UserProfile	ADD ParentEmail1 VARCHAR(300), ParentEmail2 VARCHAR(300);
ALTER TABLE UserProfile	ADD ProfileVideoPath VARCHAR(300), ProfileVideoURL VARCHAR(300);

--== BASIC, PROFESSIONAL, ENTERPRISE (THIS IS ONLY FOR COACH) (In Replace of PPNEdition)
CREATE TABLE PPNLicense
(
	PPNLicenseId		INT IDENTITY
	,EditionCategoryId 	INT
	,LicenseTypeName 	VARCHAR(60)
	,LicenseName		VARCHAR(100)
	,LookupName			VARCHAR(50)
	,LicenseDescription	VARCHAR(1000)
	,IsTrailAllowed		BIT
	,IsFree				BIT
	--,IsEnterprise		BIT DEFAULT 0
	,IsActive			BIT
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
	,DeletedDate		DATETIME
);
ALTER TABLE PPNLicense ADD CONSTRAINT Pk_PPNLicense PRIMARY KEY (PPNLicenseId);
ALTER TABLE PPNLicense ADD CONSTRAINT Fk_PPNLicense_EditionCategory FOREIGN KEY (EditionCategoryId)
	REFERENCES EditionCategory(EditionCategoryId);

--====
CREATE TABLE LicensePrice
(
	LicensePriceId		INT IDENTITY
	,PPNLicenseId		INT NOT NULL
	,BasePrice			MONEY
	,IsDiscountPercent	BIT
	,Discount			NUMERIC(10,4)
	,EffectiveDate		DATETIME
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
	,DeletedDate		DATETIME
);
ALTER TABLE LicensePrice ADD CONSTRAINT Pk_LicensePrice PRIMARY KEY (LicensePriceId);
ALTER TABLE LicensePrice ADD CONSTRAINT Fk_LicensePrice_PPNLicense FOREIGN KEY (PPNLicenseId)
	REFERENCES PPNLicense(PPNLicenseId);
	
--==	TRIAL DAYS
CREATE TABLE LicenseTrialDays
(
	LicenseTrialDaysId		INT IDENTITY
	,PPNLicenseId			INT NOT NULL
	,TrialDays				INT
	,EffectiveDate			DATETIME
	,CreatedDate			DATETIME
	,UpdatedDate			DATETIME
	,DeletedDate			DATETIME
);
ALTER TABLE LicenseTrialDays ADD CONSTRAINT Pk_LicenseTrialDays PRIMARY KEY (LicenseTrialDaysId);
ALTER TABLE LicenseTrialDays ADD CONSTRAINT Fk_LicenseTrialDays_PPNLicense FOREIGN KEY (PPNLicenseId)
	REFERENCES PPNLicense(PPNLicenseId);
	
--========= how many free version license user can own  and how many player can import in free version should be maintained (reqd table)
	
--== User License
CREATE TABLE UserLicense
(
	UserLicenseId	INT IDENTITY
	,LicenseCode	UNIQUEIDENTIFIER DEFAULT NEWID()
	,UserId			INT NOT NULL
	,PPNLicenseId	INT NOT NULL
	,CutoffDay		INT				-- Reminder day before expiredate
	--,MaxUserAllowed	INT DEFAULT 0,		-- max user can use the same license (useful for enterprise)
	,ActiveDate		DATETIME
	,ExpireDate		DATETIME
	--,LicensePrice	MONEY
	,IsTrial		BIT			-- IF USER HAS USED AS TRIAL
	,CreatedBy		INT
	,CreatedDate			DATETIME
	,UpdatedBy		INT
	,UpdatedDate			DATETIME
	,DeletedBy	INT
	,DeletedDate			DATETIME
);
ALTER TABLE UserLicense ADD CONSTRAINT Pk_UserLicense PRIMARY KEY (UserLicenseId);
ALTER TABLE UserLicense ADD CONSTRAINT Fk_UserLicense_PPNLicense FOREIGN KEY (PPNLicenseId)
	REFERENCES PPNLicense(PPNLicenseId);
ALTER TABLE UserLicense ADD CONSTRAINT Fk_UserLicense_UserInfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId)
ALTER TABLE UserLicense ADD CONSTRAINT Fk_UserLicense_UserInfo2 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE UserLicense ADD CONSTRAINT Fk_UserLicense_UserInfo3 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE UserLicense ADD CONSTRAINT Fk_UserLicense_UserInfo4 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
--======= To Keep License Renewal History ==========
CREATE TABLE UserLicenseRenewal
(
	UserLicenseRenewalId 	INT IDENTITY
	,UserLicenseId			INT NOT NULL
	,CoachLicense			INT		-- No. of CoachLicense in Enterprise
	,PlayerLicense			INT		-- No. Of Player License in Enterprise
	,LicenseAmount			MONEY
	,PayDate			DATETIME
	,EffectiveFrom		DATETIME
	,EffectiveTo		DATETIME
	,CreatedBy		INT
	,CreatedDate			DATETIME
	,UpdatedBy		INT
	,UpdatedDate			DATETIME
	,DeletedBy		INT
	,DeletedDate			DATETIME
);
ALTER TABLE UserLicenseRenewal ADD CONSTRAINT Pk_UserLicenseRenewal PRIMARY KEY (UserLicenseRenewalId);
ALTER TABLE UserLicenseRenewal ADD CONSTRAINT Fk_UserLicenseRenewal_UserLicense FOREIGN KEY (UserLicenseId)
	REFERENCES UserLicense(UserLicenseId);
ALTER TABLE UserLicenseRenewal ADD CONSTRAINT Fk_UserLicenseRenewal_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE UserLicenseRenewal ADD CONSTRAINT Fk_UserLicenseRenewal_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE UserLicenseRenewal ADD CONSTRAINT Fk_UserLicenseRenewal_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
-- License-Organization mapping
CREATE TABLE UserLicenseOrgMap
(
	UserLicenseOrgMapId	INT IDENTITY
	,UserLicenseId		INT NOT NULL
	,OrganizationId		INT NOT NULL
	,FromDate			DATETIME
	,ToDate				DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE UserLicenseOrgMap ADD CONSTRAINT Pk_UserLicenseOrgMap PRIMARY KEY (UserLicenseOrgMapId);
ALTER TABLE UserLicenseOrgMap ADD CONSTRAINT Fk_UserLicenseOrgMap_UserLicense FOREIGN KEY (UserLicenseId)
	REFERENCES UserLicense(UserLicenseId);
ALTER TABLE UserLicenseOrgMap ADD CONSTRAINT Fk_UserLicenseOrgMap_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE UserLicenseOrgMap ADD CONSTRAINT Fk_UserLicenseOrgMap_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE UserLicenseOrgMap ADD CONSTRAINT Fk_UserLicenseOrgMap_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE UserLicenseOrgMap ADD CONSTRAINT Fk_UserLicenseOrgMap_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);
	
--======== Enterprise License distribute to the organization Player ===========
CREATE TABLE OrgDistributedLicense
(
	OrgDistributedLicenseId INT IDENTITY
	,UserLicenseOrgMapId	INT NOT NULL
	,PlayerId				INT
	,CoachId				INT
	,EffectiveFrom			DATETIME
	,ReleasedDate		DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE OrgDistributedLicense ADD CONSTRAINT Pk_OrgDistributedLicense PRIMARY KEY (OrgDistributedLicense);
ALTER TABLE OrgDistributedLicense ADD CONSTRAINT Fk_OrgDistributedLicense_UserLicenseOrgMap FOREIGN KEY (UserLicenseOrgMapId)
	REFERENCES UserLicenseOrgMap(UserLicenseOrgMapId);
ALTER TABLE OrgDistributedLicense ADD CONSTRAINT Fk_OrgDistributedLicense_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer(PlayerId);
ALTER TABLE OrgDistributedLicense ADD CONSTRAINT Fk_OrgDistributedLicense_OrganizationCoach FOREIGN KEY (CoachId)
	REFERENCES OrganizationCoach(CoachId);
ALTER TABLE OrgDistributedLicense ADD CONSTRAINT Fk_OrgDistributedLicense_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE OrgDistributedLicense ADD CONSTRAINT Fk_OrgDistributedLicense_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo(UserId)
ALTER TABLE OrgDistributedLicense ADD CONSTRAINT Fk_OrgDistributedLicense_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo(UserId);

	

	