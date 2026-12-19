--========== 09-Feb-2017 =========
ALTER TABLE UserLibrary ADD SportsId INT;

--====13-Feb-2017 ========

INSERT INTO PaymentStatus(PaymentstatusName, LookUpName, IsActive, CreatedDate)
values
('Cancel','cancel',1,getutcdate())

--======== 15-Feb-2017 ===========
ALTER TABLE TeamSkillLevel alter column ShortName varchar(40);

ALTER TABLE TeamSkillLevel ADD OrganizationTypeId INT;
ALTER TABLE TeamSkillLevel ADD CONSTRAINT FK_TeamSkillLevel_OrganizationType FOREIGN KEY (OrganizationTypeId)
	REFERENCES OrganizationType(OrganizationTypeId);
	
INSERT INTO TeamSkillLevel 
(SportsId, TeamSkillName, DisplayOrder, ShortName,IsActive, CreatedDate, OrganizationTypeId)
VALUES
(NULL,'Varsity', 1,'varsity', 1, getutcdate(),(SELECT OrganizationTypeId FROM OrganizationType WHERE OrgTypeName = 'High School')),
(NULL,'Junior Varsity', 1,'jrvarsity', 1, getutcdate(),(SELECT OrganizationTypeId FROM OrganizationType WHERE OrgTypeName = 'High School')),
(NULL,'Sophomore', 1,'sophomore', 1, getutcdate(),(SELECT OrganizationTypeId FROM OrganizationType WHERE OrgTypeName = 'High School')),
(NULL,'Freshman', 1,'freshman', 1, getutcdate(),(SELECT OrganizationTypeId FROM OrganizationType WHERE OrgTypeName = 'High School'));

INSERT INTO TeamSkillLevel 
(SportsId, TeamSkillName, DisplayOrder, ShortName,IsActive, CreatedDate, OrganizationTypeId)
VALUES
(NULL,'Junior College', 1,'jrcollege', 1, getutcdate(),(SELECT OrganizationTypeId FROM OrganizationType WHERE OrgTypeName = 'College')),
(NULL,'NAIA', 1,'naia', 1, getutcdate(),(SELECT OrganizationTypeId FROM OrganizationType WHERE OrgTypeName = 'College'))

---====
update PreviousTeam
SET
	TeamSkillLevelId = 1
WHERE
	TeamSkillLevelId IN (8,15,20);

update PlayingCategory
SET
	TeamSkillLevelId = 1
WHERE
	TeamSkillLevelId IN (8,15,20);
	
--==========
update PreviousTeam
SET
	TeamSkillLevelId = 2
WHERE
	TeamSkillLevelId IN (9,16,21);

update PlayingCategory
SET
	TeamSkillLevelId = 2
WHERE
	TeamSkillLevelId IN (9,16,21);

--==========	
update PreviousTeam
SET
	TeamSkillLevelId = 3
WHERE
	TeamSkillLevelId IN (10,17,22);

update PlayingCategory
SET
	TeamSkillLevelId = 3
WHERE
	TeamSkillLevelId IN (10,17,22);

--==========	
update PreviousTeam
SET
	TeamSkillLevelId = 4
WHERE
	TeamSkillLevelId IN (18,23);

update PlayingCategory
SET
	TeamSkillLevelId = 4
WHERE
	TeamSkillLevelId IN (18,23);
	
--==========
update PreviousTeam
SET
	TeamSkillLevelId = 5
WHERE
	TeamSkillLevelId IN (19,24);

update PlayingCategory
SET
	TeamSkillLevelId = 5
WHERE
	TeamSkillLevelId IN (19,24);

--==========
update PreviousTeam
SET
	TeamSkillLevelId = 6
WHERE
	TeamSkillLevelId IN (25);

update PlayingCategory
SET
	TeamSkillLevelId = 6
WHERE
	TeamSkillLevelId IN (25);
	
--==========
update PreviousTeam
SET
	TeamSkillLevelId = 7
WHERE
	TeamSkillLevelId IN (11,26);

update PlayingCategory
SET
	TeamSkillLevelId = 7
WHERE
	TeamSkillLevelId IN (11,26);
	
--==========
update PreviousTeam
SET
	TeamSkillLevelId = 27
WHERE
	TeamSkillLevelId IN (28,29,30);

update PlayingCategory
SET
	TeamSkillLevelId = 27
WHERE
	TeamSkillLevelId IN (28,29,30);
	
--==========
DELETE FROM TeamSkillLevel WHERE TeamSkillLevelId IN (8,9,10,11,15,16,17,18,19,20,21,22,23,24,25,26, 28,29,30);

--============
UPDATE 
	TeamSkillLevel
SET 
	SportsId = NULL

UPDATE 
	TeamSkillLevel
SET 
	OrganizationTypeId = 5
where 
	TeamSkillLevelId in (12,13,14)
	
UPDATE 
	TeamSkillLevel
SET 
	OrganizationTypeId = 3
where 
	TeamSkillLevelId in (27);
	
--========= 16-Feb-2017 =============
ALTER TABLE OrgManagementSettings ADD EnableOrgMembership BIT, EnableLicenseFee BIT, EnableEventFee BIT;

--========
CREATE TABLE OrgMemberGroup
(
	OrgMemberGroupId	INT IDENTITY
	,OrganizationId		INT
	,GroupName			VARCHAR(300)
	,ShortName			VARCHAR(100)
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,DeletedBy			INT
	,DeletedDate		DATETIME
);
ALTER TABLE OrgMemberGroup ADD CONSTRAINT PK_OrgMemberGroup PRIMARY KEY (OrgMemberGroupId);
ALTER TABLE OrgMemberGroup ADD CONSTRAINT FK_OrgMemberGroup_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgMemberGroup ADD CONSTRAINT FK_OrgMemberGroup_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgMemberGroup ADD CONSTRAINT FK_OrgMemberGroup_UserInfo2 FOREIGN KEY (DeletedBy)
	REFERENCES UserInfo (UserId);
	
--===========
CREATE TABLE OrgMemberGroupDtl
(
	OrgMemberGroupDtlId	INT IDENTITY
	,OrgMemberGroupId	INT 
	,UserId				INT
	,EffectiveDate		DATETIME
	,EffectiveToDate	DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
);
ALTER TABLE OrgMemberGroupDtl ADD CONSTRAINT PK_OrgMemberGroupDtl PRIMARY KEY (OrgMemberGroupDtlId);
ALTER TABLE OrgMemberGroupDtl ADD CONSTRAINT FK_OrgMemberGroupDtl_OrgMemberGroup FOREIGN KEY (OrgMemberGroupId)
	REFERENCES OrgMemberGroup (OrgMemberGroupId);
ALTER TABLE OrgMemberGroupDtl ADD CONSTRAINT FK_OrgMemberGroupDtl_UserInfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgMemberGroupDtl ADD CONSTRAINT FK_OrgMemberGroupDtl_UserInfo2 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
	
--============
CREATE TABLE OrgMembershipFee
(
	OrgMemberShipFeeId	INT IDENTITY
	,OrganizationId		INT
	,MembershipTypeId	SMALLINT
	,FeeAmount			NUMERIC(12,2)
	,EffectiveDate		DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
);

ALTER TABLE OrgMembershipFee ADD CONSTRAINT PK_OrgMembershipFee PRIMARY KEY (OrgMembershipFeeId);
ALTER TABLE OrgMembershipFee ADD CONSTRAINT FK_OrgMembershipFee_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgMembershipFee ADD CONSTRAINT FK_OrgMembershipFee_MembershipType FOREIGN KEY (MembershipTypeId)
	REFERENCES MembershipType (MembershipTypeId);
ALTER TABLE OrgMembershipFee ADD CONSTRAINT FK_OrgMembershipFee_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);

--=================
CREATE TABLE OrgMemberGroupFee
(
	OrgMemberGroupFeeId INT IDENTITY
	,OrgMemberGroupId	INT
	,MembershipTypeId	SMALLINT
	,FeeAmount			NUMERIC(12,2)
	,EffectiveDate		DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
);

ALTER TABLE OrgMemberGroupFee ADD CONSTRAINT PK_OrgMemberGroupFee PRIMARY KEY (OrgMemberGroupFeeId);
ALTER TABLE OrgMemberGroupFee ADD CONSTRAINT FK_OrgMemberGroupFee_OrgMemberGroupId FOREIGN KEY (OrgMemberGroupId)
	REFERENCES OrgMemberGroup (OrgMemberGroupId);
ALTER TABLE OrgMemberGroupFee ADD CONSTRAINT FK_OrgMemberGroupFee_MembershipType FOREIGN KEY (MembershipTypeId)
	REFERENCES MembershipType (MembershipTypeId);
ALTER TABLE OrgMemberGroupFee ADD CONSTRAINT FK_OrgMemberGroupFee_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
	
--=============

CREATE TABLE MembershipRegistration
(
	MembershipRegistrationId	INT IDENTITY
	,OrganizationId			INT
	,UserId					INT
	,MembershipTypeId		SMALLINT
	,EffectiveDate			DATETIME
	,EffectiveToDate		DATETIME
	,OrgMemberGroupId		INT
	,MembershipFee			NUMERIC(12,2)
	,DiscountAmt			NUMERIC(12,2)
	,TaxAmt					NUMERIC(12,2)
	,TotalAmt				NUMERIC(12,2)
	,CreatedBy				INT
	,CreatedDate			DATETIME
);
ALTER TABLE MembershipRegistration ADD CONSTRAINT PK_MembershipRegistration PRIMARY KEY (MembershipRegistrationId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_OrganizationId FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_UserId1 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_MembershipType FOREIGN KEY (MembershipTypeId)
	REFERENCES MembershipType(MembershipTypeId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_OrgMemberGroup FOREIGN KEY (OrgMemberGroupId)
	REFERENCES OrgMemberGroup(OrgMemberGroupId);
	
--==============
CREATE TABLE OrgMemberBill
(
	OrgMemberBillId		INT IDENTITY
	,BillNumber			VARCHAR(15)
	,MembershipRegistrationId	INT
	,FromDate			DATETIME
	,ToDate				DATETIME
	,MembershipFee			NUMERIC(12,2)
	,DiscountAmt			NUMERIC(12,2)
	,TaxAmt					NUMERIC(12,2)
	,TotalAmt				NUMERIC(12,2)
	,CutoffDays				INT
	,PaymentStatusId		INT
	,Remarks			VARCHAR(500)
	,RemainingAmt		NUMERIC(12,2)
);
ALTER TABLE OrgMemberBill ADD CONSTRAINT PK_OrgMemberBill PRIMARY KEY (OrgMemberBillId);
ALTER TABLE OrgMemberBill ADD CONSTRAINT FK_OrgMemberBill_MembershipRegistration FOREIGN KEY (MembershipRegistrationId)
	REFERENCES MembershipRegistration(MembershipRegistrationId);
ALTER TABLE OrgMemberBill ADD CONSTRAINT FK_OrgMemberBill_PaymentStatus FOREIGN KEY (PaymentStatusId)
	REFERENCES PaymentStatus(PaymentStatusId);
	


	
	