--========== 06-Nov-2017 ===========
--pending tast
=========
[sp.UserNotificationSettingList.Get]
==================

DROP TABLE ParentToPlayerRequest;

CREATE TABLE [dbo].ParentToPlayerRequest
(
	RequestId		INT IDENTITY
	,RequestGUID 	UNIQUEIDENTIFIER NOT NULL DEFAULT Newid()
	,RequestedTo	INT
	,FirstName 	VARCHAR(100)
	,LastName		VARCHAR(100)
	,UserEmail	VARCHAR(200)
	,Remarks 		VARCHAR(500)
	,IsRequestedByParent	BIT
	,RequestedBy	INT
	,RequestedDate	DATETIME
	,RequestStatus	VARCHAR(20)   -- 'accepted', 'cancelled', 'joined'
	,StatusChangedDate	DATETIME
)
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT PK_ParentToPlayerRequest PRIMARY KEY (RequestId);
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT FK_ParentToPlayerRequest_UserInfoRequestedTo FOREIGN KEY (RequestedTo)
    REFERENCES UserInfo(UserId);
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT FK_ParentToPlayerRequest_UserInfoRequestedBy FOREIGN KEY (RequestedBy)
    REFERENCES UserInfo(UserId);
ALTER TABLE ParentToPlayerRequest ADD CONSTRAINT CHK_ParentToPlayerRequest_RequestStatus CHECK (RequestStatus IN ('accepted','cancelled','joined'));

--========= 20-Nov-2017 =============
ALTER TABLE [Notification] ADD OrganizationId INT, PushNotificationCnt INT;
ALTER TABLE [Notification] ADD CONSTRAINT PK_Notification_OrganizationInfo FOREIGN KEY (OrganizationId)
    REFERENCES OrganizationInfo (OrganizationId);
	
--======== 21-Nov-2017 =========
--========== have to replace previous table first

drop table SalesAgentDtl
drop table SalesAgent

CREATE TABLE dbo.SalesAgent
(
    SalesAgentId SMALLINT IDENTITY
    ,UserId	 INT
    ,IsActive	 BIT
    ,CreatedDate DATETIME2
);

ALTER TABLE dbo.SalesAgent ADD CONSTRAINT PK_SalesAgent PRIMARY KEY (SalesAgentId);
ALTER TABLE dbo.SalesAgent ADD CONSTRAINT FK_SalesAgent_UserInfo FOREIGN KEY (UserId)
    REFERENCES UserInfo (UserId);
	

CREATE TABLE dbo.OrgSalesAgent
(
    OrgSalesAgentId	    INT IDENTITY
    ,SalesAgentId	    SMALLINT
    ,OrganizationId	    INT
    ,EffectiveDate	    DATE
    ,EffectiveToDate    DATE
    ,CreatedDate	    DATETIME
);
ALTER TABLE dbo.OrgSalesAgent ADD CONSTRAINT PK_OrgSalesAgent PRIMARY KEY (OrgSalesAgentId);
ALTER TABLE dbo.OrgSalesAgent ADD CONSTRAINT FK_OrgSalesAgent_SalesAgentId FOREIGN KEY (SalesAgentId)
    REFERENCES SalesAgent(SalesAgentId);
ALTER TABLE dbo.OrgSalesAgent ADD CONSTRAINT FK_OrgSalesAgent_OrganizationInfo FOREIGN KEY (OrganizationId)
    REFERENCES OrganizationInfo(OrganizationId);
	

CREATE TABLE dbo.OrgSalesAgentDtl 
(
    OrgSalesAgentDtlId  INT IDENTITY
    ,OrgSalesAgentId    INT
    ,CommissionTypeId   INT
    ,CommissionPercent  Numeric(5,2)
    ,CreatedDate	    DATETIME
    ,UpdatedDate	    DATETIME
);
ALTER TABLE dbo.OrgSalesAgentDtl ADD CONSTRAINT PK_OrgSalesAgentDtl PRIMARY KEY (OrgSalesAgentDtlId);
ALTER TABLE dbo.OrgSalesAgentDtl ADD CONSTRAINT FK_OrgSalesAgentDtl_OrgSalesAgent FOREIGN KEY (OrgSalesAgentId)
    REFERENCES dbo.OrgSalesAgent(OrgSalesAgentId);
ALTER TABLE dbo.OrgSalesAgentDtl ADD CONSTRAINT FK_OrgSalesAgentDtl_CommissionType FOREIGN KEY (CommissionTypeId)
    REFERENCES CommissionType(Id);
	
--====================
delete from OrgSalesAgentPayment;
ALTER TABLE OrgSalesAgentPayment DROP CONSTRAINT FKOrgSalesAgentPayment_SalesAgent;
SP_RENAME 'OrgSalesAgentPayment.SalesAgentId','OrgSalesAgentId', 'COLUMN';
ALTER TABLE OrgSalesAgentPayment ADD CONSTRAINT FK_OrgSalesAgentPayment_OrgSalesAgent FOREIGN KEY (OrgSalesAgentId)
	REFERENCES OrgSalesAgent(OrgSalesAgentId);
	
drop procedure [sp.SalesAgent.GetSalesAgentWithPackage]
drop procedure [sp.SalesAgent.GetAllAgents]
drop procedure [Sp.SalesAgent.Update]
drop procedure [sp.SalesAgent.Get]
drop procedure [sp.OrgSalesAgents.Get]



--========================
CREATE TABLE dbo.KpmDtl
(
    KpmDtlId	 INT IDENTITY
    ,KpmId	 INT
    ,InviteeType	CHAR(1)
    ,InviteeCode	INT
);
ALTER TABLE KpmDtl ADD CONSTRAINT PK_KpmDtl PRIMARY KEY (KpmDtlId);
ALTER TABLE KpmDtl ADD CONSTRAINT FK_KpmDtl_Kpm FOREIGN KEY (KpmId)
    REFERENCES Kpm(KpmId);




