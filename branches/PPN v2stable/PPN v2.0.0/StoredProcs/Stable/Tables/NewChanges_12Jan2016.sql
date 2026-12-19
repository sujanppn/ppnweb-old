
--======= changed date : 12-Jan-2016 =======
-- Organization wise Player Contract (keeps the ContractStatus) (like offer, signed, pending etc)
CREATE TABLE OrgPlayerContractStatus
(
	OrgPlayerContractStatusId INT IDENTITY
	,OrganizationId		INT
	,UserId				INT
	,ContractStatusId	INT
	,EffectiveDate		DATETIME
	,EffectiveToDate	DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);

ALTER TABLE OrgPlayerContractStatus ADD CONSTRAINT Pk_OrgPlayerContractStatus PRIMARY KEY (OrgPlayerContractStatusId);
ALTER TABLE OrgPlayerContractStatus ADD CONSTRAINT Fk_OrgPlayerContractStatus_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgPlayerContractStatus ADD CONSTRAINT Fk_OrgPlayerContractStatus_UserInfo0 FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgPlayerContractStatus ADD CONSTRAINT Fk_OrgPlayerContractStatus_ContractStatus FOREIGN KEY (ContractStatusId)
	REFERENCES ContractStatus (StatusId);
ALTER TABLE OrgPlayerContractStatus ADD CONSTRAINT Fk_OrgPlayerContractStatus_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgPlayerContractStatus ADD CONSTRAINT Fk_OrgPlayerContractStatus_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgPlayerContractStatus ADD CONSTRAINT Fk_OrgPlayerContractStatus_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);
	
	
--========== 
CREATE TABLE UserSignature
(
	UserSignatureId 	INT IDENTITY
	,OrganizationId		INT
	,UserId				INT NOT NULL
	,Signature			NVARCHAR(2000)
	,CreatedDate		DATETIME
	,UpdatedDate		DATETIME
	,DeletedDate		DATETIME
);
ALTER TABLE UserSignature ADD CONSTRAINT PK_UserSignature PRIMARY KEY (UserSignatureId);
ALTER TABLE UserSignature ADD CONSTRAINT PK_UserSignature_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE UserSignature ADD CONSTRAINT PK_UserSignature_UserInfo0 FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
	
ALTER TABLE UserSignature ADD UseSignature BIT;
	
--===================
CREATE TABLE OrgPlayerPosition
(
	OrgPlayerPositionId INT IDENTITY
	,OrganizationId		INT
	,PlayerId			INT
	,PositionId			INT
	,IsActive 			BIT
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE OrgPlayerPosition ADD CONSTRAINT PK_OrgPlayerPosition PRIMARY KEY (OrgPlayerPositionId);
ALTER TABLE OrgPlayerPosition ADD CONSTRAINT FK_OrgPlayerPosition_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgPlayerPosition ADD CONSTRAINT FK_OrgPlayerPosition_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer (PlayerId);
ALTER TABLE OrgPlayerPosition ADD CONSTRAINT FK_OrgPlayerPosition_Position FOREIGN KEY (PositionId)
	REFERENCES Position (PositionId);
ALTER TABLE OrgPlayerPosition ADD CONSTRAINT FK_OrgPlayerPosition_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgPlayerPosition ADD CONSTRAINT FK_OrgPlayerPosition_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgPlayerPosition ADD CONSTRAINT FK_OrgPlayerPosition_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);
	
	
CREATE TABLE OrgPlayerHitter
(
	OrgPlayerHitterId 	INT IDENTITY
	,OrganizationId		INT
	,PlayerId 			INT
	,HitterTypeId		INT
	,IsActive 			BIT
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE OrgPlayerHitter ADD CONSTRAINT PK_OrgPlayerHitter PRIMARY KEY (OrgPlayerHitterId);
ALTER TABLE OrgPlayerHitter ADD CONSTRAINT FK_OrgPlayerHitter_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgPlayerHitter ADD CONSTRAINT FK_OrgPlayerHitter_OrgPlayer FOREIGN KEY (PlayerId)
	REFERENCES OrgPlayer (PlayerId);
ALTER TABLE OrgPlayerHitter ADD CONSTRAINT FK_OrgPlayerHitter_HitterType FOREIGN KEY (HitterTypeId)
	REFERENCES HitterType (HitterTypeId);	
ALTER TABLE OrgPlayerHitter ADD CONSTRAINT FK_OrgPlayerHitter_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgPlayerHitter ADD CONSTRAINT FK_OrgPlayerHitter_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgPlayerHitter ADD CONSTRAINT FK_OrgPlayerHitter_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);
	
--============ 18-Jan-2016 =============
INSERT INTO RELATION 
(RelationShip, ShortName, DisplayOrder, IsActive, CreatedDate)
Values
('Step Father', 'StepDad', 1, 1, GETUTCDATE()),
('Step Mother', 'Stepmom', 1, 1, GETUTCDATE()),
('Step Sister', 'StepSis', 1, 1, GETUTCDATE()),
('Step Brother', 'StepBro', 1, 1, GETUTCDATE());

ALTER TABLE FamilyInfo ADD UseAsGuardian BIT, AllowManageProfile BIT;

UPDATE ProgramType SET ProgramTypeName = 'Self Evaluation' where ProgramTypeCode = 'SELFEVAL'

update EventMeta 
set EventTypeId = (select EventTypeId from EventType where EventTypeName = 'Other')
where 
	eventTypeId = (select EventTypeId from EventType where EventTypeName = 'Camp');

Delete from EventType where EventTypeName = 'Camp';

update EventType set DisplayOrder = 100 where EventTypeName = 'Other'



ALTER TABLE  DateTimeUtil.Timezone ADD UseInPPN BIT;

update  DateTimeUtil.Timezone
set 
UseInPPN = 1
where 
Id =3;

update  DateTimeUtil.Timezone
set 
UseInPPN = 1
where 
Id =4;

update  DateTimeUtil.Timezone
set 
UseInPPN = 1
,DisplayName = '(UTC-08:00) Pacific'
where 
Id =6;


update  DateTimeUtil.Timezone
set 
UseInPPN = 1
,DisplayName = '(UTC-07:00) Mountain'
where 
Id =9;


update  DateTimeUtil.Timezone
set 
UseInPPN = 1
,DisplayName = '(UTC-06: 00) Central Time'
where 
Id =10;


update  DateTimeUtil.Timezone
set 
UseInPPN = 1
,DisplayName = '(UTC-05:00) Eastern'
where 
Id =15;

--=========
ALTER TABLE OrganizationInfo ADD TimeZone VARCHAR(100);

update OrganizationInfo set TimeZone = 'Central Standard Time' 



INSERT INTO OrgPlayerPosition 
(OrganizationId, PlayerId, PositionId, IsActive, createdBy, CreatedDate)
select DISTINCT OST.OrganizationId,sp.PlayerId, sp.PositionId, sp.IsActive, 3, GETUTCDATE() from SeasonPosition SP
INNER JOIN
	OrgSeasonTeam OST
	ON SP.SeasonTeamId = OST.SeasonTeamId
WHERE
	SP.DeletedDate IS NULL
AND OST.DeletedDate IS NULL

select playerId, PositionId
from OrgPlayerPosition
group by playerId, PositionId
having count(*) > 1


--Inserting data into orgHitter from SeasonHitter
Insert INTO OrgPlayerHitter
(OrganizationId, PlayerId, HitterTypeId, IsActive, CreatedBy, CreatedDate)
select DISTINCT OST.OrganizationId, SH.PlayerId, sh.HitterTypeId, sh.IsActive, 3 ,GETUTCDATE()
from SeasonHitter SH
INNER JOIN OrgSeasonTeam OST
ON SH.SeasonTeamId = OST.SeasonTeamId
WHERE SH.DeletedDate IS NULL
AND OST.DeletedDate IS NULL

--checking if any duplicate found
select PlayerId, HitterTypeId
from orgPlayerHitter
group by PlayerId, HitterTypeId
having count(*) > 1


--==============
ALTER TABLE ContractStatus ADD LookupName VARCHAR(60);


update OrgSeasonTeamRoster
set ContractStatusId = 7
where ContractStatusId = 2

update OrgSeasonTeamRoster
set ContractStatusId = 1
where ContractStatusId = 8

update ContractStatus 
set StatusName = 'Inactive' , LookupName = 'inactiveContract'
where StatusName = 'Expired'
and Usefor = 'contract'

update ContractStatus 
set LookupName = 'activeContract'
where StatusName = 'Active'
and Usefor = 'contract'


update ContractStatus 
set StatusName = 'Released' , LookupName = 'releasedContract'
where StatusName = 'Rejected'
and Usefor = 'contract'

update OrgSeasonTeamRoster
set ContractStatusId = 3
where ContractStatusId = 7

update ContractStatus 
set LookupName = 'interviewedContract'
where StatusName = 'Interviewed'
and Usefor = 'contract'

--========
update ContractStatus 
set  LookupName = 'offeredContract'
where StatusName = 'Offered'
and Usefor = 'contract'	

update ContractStatus 
set  LookupName = 'verbalcommitContract',StatusName = 'Verbal Commit'
where StatusName = 'Accepted'
and Usefor = 'contract'	

update ContractStatus 
set  LookupName = 'SignedContract',StatusName = 'Signed'
where StatusName = 'Released'
and Usefor = 'contract'	

update ContractStatus 
set  LookupName = 'DeclinedContract',StatusName = 'Declined'
where StatusName = 'Invited'
and Usefor = 'contract'	

update ContractStatus 
set  LookupName = 'PendingContract',StatusName = 'Pending'
where StatusName = 'Applied'
and Usefor = 'contract'

update ContractStatus
set StatusName = 'Released'
,UseFor = 'userstatus', LookupName = 'releasedUserstatus'
where 
statusid = 3

update ContractStatus
set UseFor = 'userstatus', LookupName = replace(LookupName, 'Contract','Userstatus')
where 
statusid in (1,2,4,15)

update ContractStatus
set  LookupName = 'NewUserstatus'
where 
statusId = 15


UPDATE CONTRACTSTATUS 
SET 
	LookUpName = StatusName + UseFor
where 
	LookupName IS NULL

--===== 21-JAN-2016 ===========
-- Organization wise Player Status (keeps the UserStatus) (like Active, Released, inactive etc)
CREATE TABLE OrgUserStatus
(
	OrgUserStatusId 	INT IDENTITY
	,OrganizationId		INT
	,UserId				INT
	,UserStatusId		INT
	,EffectiveDate		DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);

ALTER TABLE OrgUserStatus ADD CONSTRAINT Pk_OrgUserStatus PRIMARY KEY (OrgUserStatusId);
ALTER TABLE OrgUserStatus ADD CONSTRAINT Fk_OrgUserStatus_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgUserStatus ADD CONSTRAINT Fk_OrgUserStatus_UserInfo0 FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgUserStatus ADD CONSTRAINT Fk_OrgUserStatus_ContractStatus FOREIGN KEY (UserStatusId)
	REFERENCES ContractStatus (StatusId);
ALTER TABLE OrgUserStatus ADD CONSTRAINT Fk_OrgUserStatus_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgUserStatus ADD CONSTRAINT Fk_OrgUserStatus_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgUserStatus ADD CONSTRAINT Fk_OrgUserStatus_UserInfo3 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);

--==========
CREATE TABLE OrgUserContractDoc
(
	OrgUserContractDocId INT IDENTITY
	,DocumentCode		UNIQUEIDENTIFIER DEFAULT NEWID()
	,OrganizationId		INT
	,ForUserId			INT
	,FromuserId			INT
	,ContractTypeId		
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE OrgUserContractDoc ADD CONSTRAINT PK_OrgUserContractDoc PRIMARY KEY (OrgUserContractDocId);
ALTER TABLE OrgUserContractDoc ADD CONSTRAINT PK_OrgUserContractDoc FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId)
	
--================ 25-Jan-2016 ==========
ALTER TABLE PBActivity ADD TotalSets INT, TotalReps INT, Tempo VARCHAR(10), MeasurementTypeId2 INT, MeasurementUnitId2 INT, MeasurementTypeId3 INT, MeasurementUnitId3 INT ;

ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementType2 FOREIGN KEY (MeasurementTypeId2)
	REFERENCES MeasurementType (TypeId);
ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementUnit2 FOREIGN KEY (MeasurementUnitId2)
	REFERENCES MeasurementUnit (MeasurementId);
ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementType3 FOREIGN KEY (MeasurementTypeId3)
	REFERENCES MeasurementType (TypeId);
ALTER TABLE PBActivity ADD CONSTRAINT FK_PBActivity_MeasurementUnit3 FOREIGN KEY (MeasurementTypeId3)
	REFERENCES MeasurementUnit (MeasurementId);
	