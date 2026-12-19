/*--============= 23-Feb-2017 ==========
CREATE TABLE OrgMembershipFeeCategory
(
	OrgMembershipFeeCategoryId	INT IDENTITY
	,OrganizationId		INT
	,FeeCategory			VARCHAR(300)
	,ShortName			VARCHAR(100)
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,IsActive			BIT
	,InactivatedBy		INT
	,InactivatedDate	DATETIME
);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT PK_OrgMembershipFeeCategory PRIMARY KEY (OrgMembershipFeeCategoryId);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT FK_OrgMembershipFeeCategory_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT FK_OrgMembershipFeeCategory_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT FK_OrgMembershipFeeCategory_UserInfo2 FOREIGN KEY (InactivatedBy)
	REFERENCES UserInfo (UserId);
	
--=====================
CREATE TABLE OrgMembershipFeeCategoryDtl
(
	OrgMembershipFeeCategoryDtlId	INT IDENTITY
	,OrgMembershipFeeCategoryId	INT
	,MembershipTypeId		SMALLINT
	,PaymentFrequencyId		INT			-- monthly, annually
	,FeeAmount			NUMERIC(12,2)
	,EffectiveDate		DATETIME
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UPdatedDate		DATETIME
);
ALTER TABLE OrgMembershipFeeCategoryDtl ADD CONSTRAINT PK_OrgMembershipFeeCategoryDtl PRIMARY KEY (OrgMembershipFeeCategoryDtlId);
ALTER TABLE OrgMembershipFeeCategoryDtl ADD CONSTRAINT FK_OrgMembershipFeeCategoryDtl_OrgMembershipFeeCategory 
	FOREIGN KEY (OrgMembershipFeeCategoryId) REFERENCES OrgMembershipFeeCategory (OrgMembershipFeeCategoryId);
ALTER TABLE OrgMembershipFeeCategoryDtl ADD CONSTRAINT FK_OrgMembershipFeeCategoryDtl_MembershipType FOREIGN KEY (MembershipTypeId)
	REFERENCES MembershipType(MemberShipTypeId);
ALTER TABLE OrgMembershipFeeCategoryDtl ADD CONSTRAINT FK_OrgMembershipFeeCategoryDtl_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgMembershipFeeCategoryDtl ADD CONSTRAINT FK_OrgMembershipFeeCategoryDtl_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgMembershipFeeCategoryDtl ADD CONSTRAINT FK_OrgMembershipFeeCategoryDtl_FrequencyType FOREIGN KEY (PaymentFrequencyId)
	REFERENCES FrequencyType(FrequencyTypeId);
*/	
--=====================
/*CREATE TABLE MembershipRegistration
(
	MembershipRegistrationId	INT IDENTITY
	,MemberCode				VARCHAR(50)
	,OrganizationId			INT
	,UserId					INT
	,CreatedBy				INT
	,CreatedDate			DATETIME
);
ALTER TABLE MembershipRegistration ADD CONSTRAINT PK_MembershipRegistration PRIMARY KEY (MembershipRegistrationId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_OrganizationId FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_UserId1 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_UserInfo2 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
*/
	
/*
--=====================
CREATE TABLE MembershipRegistration
(
	MembershipRegistrationId 	INT IDENTITY
	,OrganizationId			INT
	,UserId					INT
	,OrgMembershipFeeCategoryId		INT  -- u16, u19
	,MembershipTypeId		SMALLINT	--Annual, Monthly
	,EffectiveDate			DATETIME
	,EffectiveToDate		DATETIME
	,PaymentFrequencyId		INT			-- monthly, annually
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
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_Userinfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_OrgMembershipFeeCategory FOREIGN KEY 
	(OrgMembershipFeeCategoryId) REFERENCES OrgMembershipFeeCategory(OrgMembershipFeeCategoryId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_MembershipType FOREIGN KEY (MembershipTypeId)
	REFERENCES MembershipType(MembershipTypeId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_FrequencyType FOREIGN KEY (PaymentFrequencyId)
	REFERENCES FrequencyType(FrequencyTypeId);
ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_UserInfo2 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);

--=====================	
CREATE TABLE OrgMembershipBill
(
	OrgMembershipBillId		INT IDENTITY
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
	,CreatedDate 		DATETIME
);
ALTER TABLE OrgMembershipBill ADD CONSTRAINT PK_OrgMembershipBill PRIMARY KEY (OrgMembershipBillId);
ALTER TABLE OrgMembershipBill ADD CONSTRAINT FK_OrgMembershipBill_MembershipRegistration FOREIGN KEY (MembershipRegistrationId)
	REFERENCES MembershipRegistration(MembershipRegistrationId);
ALTER TABLE OrgMembershipBill ADD CONSTRAINT FK_OrgMembershipBill_PaymentStatus FOREIGN KEY (PaymentStatusId)
	REFERENCES PaymentStatus(PaymentStatusId);
	
--============
CREATE TABLE OrgMembershipPayment
(
	OrgMembershipPaymentId		INT IDENTITY
	,OrgMembershipBillId			INT
	,PaidBy						INT
	,PaidDate					DATETIME
	,Remarks				VARCHAR(500)
	,PaymentGUID			UNIQUEIDENTIFIER DEFAULT NEWID()
	,PaidAmount				NUMERIC(12,2)
	,PaymentStatusId		INT
);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT PK_OrgMembershipPayment PRIMARY KEY(OrgMembershipPaymentId);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT FK_OrgMembershipPayment_OrgMembershipBill FOREIGN KEY(OrgMembershipBillId)
	REFERENCES OrgMembershipBill(OrgMembershipBillId);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT FK_OrgMembershipPayment_UserInfo1 FOREIGN KEY(PaidBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT FK_OrgMembershipPayment_PaymentStatus FOREIGN KEY(PaymentStatusId)
	REFERENCES PaymentStatus(PaymentStatusId);
*/
--======== 01-Mar-2017 ========	
ALTER TABLE FrequencyType Add LookUpName VARCHAR(60);
UPDATE FrequencyType SET LookUpName = Lower(FrequencyTypeName)
	
--===== 03-Mar-2017 ============
ALTER TABLE Tryouts ADD IsProgramSkipped BIT;
ALTER TABLE PlayerActivityMeasurement ALTER COLUMN MeasuredValue Numeric(9,2);

-- Player can skip any activity of Program Assigned
CREATE TABLE PlayerSkippedActivity
(
	PlayerSkippedActivityId		INT IDENTITY
	,TryoutId					INT
	,PBTemplateActivityId	INT
	,CreatedDate				DATETIME
);
ALTER TABLE PlayerSkippedActivity ADD CONSTRAINT PK_PlayerSkippedActivity PRIMARY KEY (PlayerSkippedActivityId);
ALTER TABLE PlayerSkippedActivity ADD CONSTRAINT FK_PlayerSkippedActivity_Tryouts FOREIGN KEY (TryoutId)
	REFERENCES Tryouts (TryoutId);
ALTER TABLE PlayerSkippedActivity ADD CONSTRAINT FK_PlayerSkippedActivity_PBTemplateActivity FOREIGN KEY (PBTemplateActivityId)
	REFERENCES PBTemplateActivity (PBTemplateActivityId);
	