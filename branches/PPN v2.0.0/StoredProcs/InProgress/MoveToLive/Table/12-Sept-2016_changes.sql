CREATE TABLE OrgGroup
(
  OrgGroupId INT IDENTITY(1,1)
  ,OrganizationId INT
  ,Name VARCHAR(300)
  ,ShortName VARCHAR(100)
  ,CreatedBy INT
  ,CreatedDate DATETIME
  ,DeletedBy INT
  ,DeletedDate DATETIME
)

Alter table OrgGroup 
Add constraint  PKOrgGroup_OrgGroupId Primary key(OrgGroupId)

Alter table OrgGroup
Add constraint FKOrgGroup_OrganizationId foreign key(OrganizationId) references OrganizationInfo(OrganizationId)

Alter table OrgGroup
Add constraint FkOrgGroup_CreatedBy foreign key(CreatedBy) references UserInfo(userId)

Alter table OrgGroup
Add constraint FkOrgGroup_DeletedBy foreign key(DeletedBy) references UserInfo(userId)


CREATE TABLE OrgGroupMember
(
	OrgGroupMemberId INT IDENTITY(1,1)
	,OrgGroupId INT
	,UserId INT 
	,CreatedBy INT
	,CreatedDate DATETIME
	,DeletedBy INT
	,DeletedDate DATETIME
)

Alter table OrgGroupMember 
Add constraint  PKOrgGroupMember_OrgGroupMemberId Primary key(OrgGroupMemberId)

Alter table OrgGroupMember
Add constraint FKOrgGroupMember_OrgGroupId foreign key(OrgGroupId) references OrgGroup(OrgGroupId)

Alter table OrgGroupMember
Add constraint FKOrgGroupMember_UserId foreign key(UserId) references UserInfo(userId)

Alter table OrgGroupMember
Add constraint FkOrgGroupMember_CreatedBy foreign key(CreatedBy) references UserInfo(userId)

Alter table OrgGroupMember
Add constraint FkOrgGroupMember_DeletedBy foreign key(DeletedBy) references UserInfo(userId)


--======= 12-Sep-2016 ============

ALTER VIEW [dbo].[VWUserActiveOrg]
AS
SELECT OP.OrganizationId, OP.UserId, OP.PlayerId, VUL.UserStatusId
FROM 
	[dbo].[OrgPlayer] OP WITH (NOLOCK)
INNER JOIN
	VWOrgUserLatestStatus VUL
	ON OP.OrganizationId = VUL.OrganizationId
	AND OP.UserId = VUL.UserId
WHERE VUL.UserStatusId NOT IN (Select StatusId FROM
ContractStatus WHERE UseFor ='userstatus' AND LookupName = 'releasedUserstatus')
AND OP.DeletedDate IS NULL



--========== 15-Sep-2016 =============
-- Payment for Event
CREATE TABLE EventPayment
(
	EventPaymentId		INT IDENTITY
	,EventMetaId			BIGINT		
	,TotalAmount			MONEY
	,PaidDate				DATETIME
	,PaidBy					INT
	,Remarks				VARCHAR(500)
	,PaymentStatusId			INT 
	,PaymentMethodSystemName	varchar(max) NULL
	,BillingAddressId		int NULL
	,VatNumber				varchar(30) NULL
	,VatBillNumber			varchar(30) NULL
	,VatAmount				money NULL
	,DiscountAmt			money NULL
	,CardType				nvarchar(max) NULL
	,CardName				nvarchar(max) NULL
	,CardNumber				nvarchar(max) NULL
	,MaskedCreditCardNumber nvarchar(max) NULL
	,CardCvv2				nvarchar(max) NULL
	,CardExpirationMonth	nvarchar(max) NULL
	,CardExpirationYear		nvarchar(max) NULL
	,AuthorizationTransactionId		nvarchar(max) NULL
	,AuthorizationTransactionCode	nvarchar(max) NULL
	,AuthorizationTransactionResult nvarchar(max) NULL
	,CaptureTransactionId			nvarchar(max) NULL
	,CaptureTransactionResult	nvarchar(max) NULL
);
ALTER TABLE EventPayment ADD CONSTRAINT PK_EventPayment PRIMARY KEY (EventPaymentId);
ALTER TABLE EventPayment ADD CONSTRAINT FK_EventPayment_EventMeta FOREIGN KEY (EventMetaId)
	REFERENCES EventMeta(EventMetaId);
ALTER TABLE EventPayment ADD CONSTRAINT FK_EventPayment_UserInfo FOREIGN KEY (PaidBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE EventPayment ADD CONSTRAINT FK_EventPayment_PaymentStatus FOREIGN KEY (PaymentStatusId)
	REFERENCES PaymentStatus (PaymentStatusId);
