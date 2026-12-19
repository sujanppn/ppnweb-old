--========15-Jan-2019 ===========
CREATE TABLE FileCategory
(
	FileCategoryId	INT IDENTITY
	,SportsId		INT
	,FileCategoryName	VARCHAR(200)
	,LookupName 		VARCHAR(200)
	,CreatedDate		DATETIME
);
ALTER TABLE FileCategory ADD CONSTRAINT PK_FileCategory PRIMARY KEY (FileCategoryId);
ALTER TABLE FileCategory ADD CONSTRAINT FK_FileCategory_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType (SportsId);
	
--===========	
ALTER TABLE UserLibrary  ADD  FileCategoryId INT;
ALTER TABLE UserLibrary  ADD CONSTRAINT FK_UserLibrary_FileCategory FOREIGN KEY (FileCategoryId)
	REFERENCES FileCategory (FileCategoryId);
	
	
INSERT INTO FileCategory
(SportsId, FileCategoryName,LookupName, CreatedDate)
VALUES
(NULL, 'Skilled','skilled', GETUTCDATE()),
(NULL, 'Other','other', GETUTCDATE());

--========= 17-Jan-2019 ==========
DROP TABLE HitterHandicap
DROP TABLE HitterHandicapPlayers

CREATE TABLE HitterHandiCapRetake
(
	RetakeId		INT IDENTITY
	,EventMetaId 	BIGINT
	,RetakeNo		SMALLINT
	,RetakeDate		DATETIME
	,CreatedDate	DATETIME
	,CreatedBy		INT
);
ALTER TABLE HitterHandiCapRetake ADD CONSTRAINT PK_HitterHandiCapRetake PRIMARY KEY (RetakeId);
ALTER TABLE HitterHandiCapRetake ADD CONSTRAINT FK_HitterHandiCapRetake_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta (EventMetaId);

CREATE TABLE HitterHandicap
(
	HitterHandicapId 	INT IDENTITY
	,EventMetaId		BIGINT
	,UserId				INT
	,HitterRound		SMALLINT
	,SerialNo			SMALLINT
	,Score				INT
	,ReTakeId			INT
	,CreatedDate	DATETIME
	,CreatedBy		INT
);
ALTER TABLE HitterHandicap ADD CONSTRAINT PK_HitterHandicap PRIMARY KEY (HitterHandicapId);
ALTER TABLE HitterHandicap ADD CONSTRAINT PK_HitterHandicap_HitterHandiCapRetake FOREIGN KEY (ReTakeId)
	REFERENCES HitterHandiCapRetake(ReTakeId);
ALTER TABLE HitterHandicap ADD CONSTRAINT FK_HitterHandicap_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta (EventMetaId);
ALTER TABLE HitterHandicap ADD CONSTRAINT FK_HitterHandicap_UserId FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
	
--=========

INSERT INTO EventType
(EventTypeName, ShortName, DisplayOrder, IsActive, CreatedDate, Color, LookUpName,IsForPlayer, IsForCoach)
VALUES
('HitterHandicap','HH',2,1,GETUTCDATE(), '#344e4f', 'hitterhandicap', NULL, 1);

--========25-Jan-2019 ===========
-- hitterhandicap is used for baseball and softball only === to fullfil this need eventTypeSports table is created
CREATE TABLE EventTypeSports
(
	EventTypeSportsId		INT IDENTITY
	,EventTypeId			INT
	,SportsId				INT
	,CreatedDate			DATETIME
)
ALTER TABLE EventTypeSports ADD CONSTRAINT PK_EventTypeSports PRIMARY KEY (EventTypeSportsId);
ALTER TABLE EventTypeSports ADD CONSTRAINT FK_EventTypeSports_EventType FOREIGN KEY (EventTypeId)
	REFERENCES EventType(EventTypeId);
ALTER TABLE EventTypeSports ADD CONSTRAINT FK_EventTypeSports_SportsType FOREIGN KEY (SportsId)
	REFERENCES SportsType(SportsId);
	

INSERT INTO EventTypeSports
(EventTypeId	,SportsId,CreatedDate)
VALUES
((SELECT EventTypeId FROM EventType where LookUpName = 'hitterhandicap')
	, (SELECT SportsId FROM SportsType WHERE DefSportsId = 'baseball'), GETUTCDATE()),
((SELECT EventTypeId FROM EventType where LookUpName = 'hitterhandicap')
	, (SELECT SportsId FROM SportsType WHERE DefSportsId = 'softball'), GETUTCDATE());
	

CREATE VIEW VW_EventTypeSports
AS
 SELECT ET.EventTypeId, ET.EventTypeName, ET.ShortName, ET.DisplayOrder, ET.IsActive, ET.CreatedDate
 , ET.DeletedDate, ET.Color, ET.LookUpName, ET.IsForPlayer, ET.IsForCoach, ETS.SportsId
FROM
	EventType ET
LEFT JOIN
	EventTypeSports ETS
	ON ET.EventTypeId = ETS.EventTypeId
	
--=========
CREATE Type UT_HitterHandicap AS TABLE
(
	HitterRound		SMALLINT
	,SerialNo		SMALLINT
	,Score			INT
);

ALTER TABLE HitterHandicap ALTER COLUMN EventMetaId BIGINT NOT NULL;
ALTER TABLE HitterHandicap ALTER COLUMN UserId INT NOT NULL;
ALTER TABLE HitterHandicap ALTER COLUMN HitterRound SMALLINT NOT NULL;
ALTER TABLE HitterHandicap ALTER COLUMN SerialNo SMALLINT NOT NULL;
ALTER TABLE HitterHandicap ALTER COLUMN Score INT NOT NULL;


ALTER TABLE HitterHandicap ADD CONSTRAINT CHK_HitterHandicap_HitteRound CHECK (HitterRound > 0 and HitterRound < 4);
ALTER TABLE HitterHandicap ADD CONSTRAINT CHK_HitterHandicap_SerialNo CHECK (SerialNo > 0 and SerialNo < 11);


ALTER TABLE HitterHandiCapRetake ALTER COLUMN EventMetaId BIGINT NOT NULL;
ALTER TABLE HitterHandiCapRetake ALTER COLUMN RetakeNo SMALLINT NOT NULL;
ALTER TABLE HitterHandiCapRetake ALTER COLUMN RetakeDate DATETIME NOT NULL;

--============ 28-Jan-2019 ====
--DROP VIEW VW_EventTypeSports;

ALTER TABLE OrgSettings ADD ShowFacilityInPulbicProfile BIT;

-- FOR AUTO PAYMENT OF Membership (setting organizationwise)
CREATE TABLE OrgMembershipPaymentSetting
(
	OrgMembershipPaymentSettingId INT IDENTITY
	,OrganizationId				INT NOT NULL
	,EnableAutoPayment			BIT NOT NULL
);
ALTER TABLE OrgMembershipPaymentSetting ADD CONSTRAINT PK_OrgMembershipPaymentSetting 
		PRIMARY KEY (OrgMembershipPaymentSettingId);
ALTER TABLE OrgMembershipPaymentSetting ADD CONSTRAINT FK_OrgMembershipPaymentSetting_OrganizationInfo
		FOREIGN KEY (OrganizationId) REFERENCES OrganizationInfo(OrganizationId);

--============= 29-JAN-2019 ===========

CREATE TABLE HitterHandicapStatus
(
	HitterHandicapStatusId INT IDENTITY
	,EventMetaId BIGINT NOT NULL
	, UserId	INT	NOT NULL
	, RetakeId	INT	
	, Iscompleted BIT  NOT NULL
);
ALTER TABLE HitterHandicapStatus ADD CONSTRAINT PK_HitterHandicapStatus PRIMARY KEY (HitterHandicapStatusId);
ALTER TABLE HitterHandicapStatus ADD CONSTRAINT FK_HitterHandicapStatus_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta(EventMetaId);
ALTER TABLE HitterHandicapStatus ADD CONSTRAINT FK_HitterHandicapStatus_UserInfo FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE HitterHandicapStatus ADD CONSTRAINT FK_HitterHandicapStatus_HitterHandiCapRetake FOREIGN KEY (RetakeId)
	REFERENCES HitterHandiCapRetake(RetakeId);
	
--=========== moved to live also
alter table userdoc alter column documentTypeName VARCHAR(500)
alter table userdoc alter column PhysicalDocumentName VARCHAR(500)
alter table userdoc alter column DocumentPath VARCHAR(500)

alter table OrgPlayerDoc alter column documentTypeName VARCHAR(500)
alter table OrgPlayerDoc alter column PhysicalDocumentName VARCHAR(500)
alter table OrgPlayerDoc alter column DocumentPath VARCHAR(500)

--=============
/*STATIC TABLE FOR HitterHandicap having 3 round * 10 Take */
CREATE TABLE HitterHandicapRound
(
	HitterRound		SMALLINT
	,SerialNo		SMALLINT
);

INSERT INTO HitterHandicapRound
(HitterRound, SerialNo)
VALUES
(1,1),
(1,2),
(1,3),
(1,4),
(1,5),
(1,6),
(1,7),
(1,8),
(1,9),
(1,10),
(2,1),
(2,2),
(2,3),
(2,4),
(2,5),
(2,6),
(2,7),
(2,8),
(2,9),
(2,10),
(3,1),
(3,2),
(3,3),
(3,4),
(3,5),
(3,6),
(3,7),
(3,8),
(3,9),
(3,10);
