--========06-Mar-2017 ===========

ALTER TABLE PlayerActivityMeasurement ADD IsComplete BIT;

--======== 07-Mar-2017 =============
CREATE TABLE OrgMembershipFeeCategory
(
	OrgMembershipFeeCategoryId	INT IDENTITY
	,OrganizationId		INT
	,FeeCategory			VARCHAR(300)
	,ShortName			VARCHAR(100)
	,MonthlyFeeAmount	NUMERIC(12,2)
	,YearlyFeeAmount	NUMERIC(12,2)
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,IsActive			BIT
	,UpdatedBy		INT
	,UpdatedDate	DATETIME
);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT PK_OrgMembershipFeeCategory PRIMARY KEY (OrgMembershipFeeCategoryId);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT FK_OrgMembershipFeeCategory_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo (OrganizationId);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT FK_OrgMembershipFeeCategory_UserInfo1 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo (UserId);
ALTER TABLE OrgMembershipFeeCategory ADD CONSTRAINT FK_OrgMembershipFeeCategory_UserInfo2 FOREIGN KEY (UpdatedBy)
	REFERENCES UserInfo (UserId);
	
--=============
CREATE TABLE OrgMembershipRegistration
(
	OrgMembershipRegistrationId 	INT IDENTITY
	,OrganizationId			INT
	,UserId					INT
	,OrgMembershipFeeCategoryId		INT  -- u16, u19
	,MembershipTypeId		SMALLINT	--Annual, Monthly
	,EffectiveDate			DATETIME
	,EffectiveToDate		DATETIME
	--,PaymentFrequencyId		INT			-- monthly, annually
	,MembershipFee			NUMERIC(12,2)
	,DiscountAmt			NUMERIC(12,2)
	,TaxAmt					NUMERIC(12,2)
	,TotalAmt				NUMERIC(12,2)
	,CreatedBy				INT
	,CreatedDate			DATETIME
	,SubscriptionTransactionId VARCHAR(MAX)
	,EnableRecurring 	BIT
);
ALTER TABLE OrgMembershipRegistration ADD CONSTRAINT PK_OrgMembershipRegistration PRIMARY KEY (OrgMembershipRegistrationId);	
ALTER TABLE OrgMembershipRegistration ADD CONSTRAINT FK_OrgMembershipRegistration_OrganizationId FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE OrgMembershipRegistration ADD CONSTRAINT FK_OrgMembershipRegistration_Userinfo1 FOREIGN KEY (UserId)
	REFERENCES UserInfo(UserId);
ALTER TABLE OrgMembershipRegistration ADD CONSTRAINT FK_OrgMembershipRegistration_OrgMembershipFeeCategory FOREIGN KEY 
	(OrgMembershipFeeCategoryId) REFERENCES OrgMembershipFeeCategory(OrgMembershipFeeCategoryId);
ALTER TABLE OrgMembershipRegistration ADD CONSTRAINT FK_OrgMembershipRegistration_MembershipType FOREIGN KEY (MembershipTypeId)
	REFERENCES MembershipType(MembershipTypeId);
/*ALTER TABLE MembershipRegistration ADD CONSTRAINT FK_MembershipRegistration_FrequencyType FOREIGN KEY (PaymentFrequencyId)
	REFERENCES FrequencyType(FrequencyTypeId);*/
ALTER TABLE OrgMembershipRegistration ADD CONSTRAINT FK_OrgMembershipRegistration_UserInfo2 FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
--ALTER TABLE MembershipRegistration ADD  SubscriptionTransactionId VARCHAR(MAX), EnableRecurring BIT;
--=====================	
CREATE TABLE OrgMembershipBill
(
	OrgMembershipBillId		INT IDENTITY
	,BillNumber			VARCHAR(15)
	,OrgMembershipRegistrationId	INT
	,FromDate			DATETIME
	,ToDate				DATETIME
	,MembershipFee			NUMERIC(12,2)
	,DiscountAmt			NUMERIC(12,2)
	,TaxAmt					NUMERIC(12,2)
	,TotalAmt				NUMERIC(12,2)
	--,CutoffDays				INT
	,PaymentStatusId		INT
	,Remarks			VARCHAR(500)
	--,RemainingAmt		NUMERIC(12,2)
	,CreatedDate 		DATETIME
);
ALTER TABLE OrgMembershipBill ADD CONSTRAINT PK_OrgMembershipBill PRIMARY KEY (OrgMembershipBillId);
ALTER TABLE OrgMembershipBill ADD CONSTRAINT FK_OrgMembershipBill_OrgMembershipRegistration FOREIGN KEY (OrgMembershipRegistrationId)
	REFERENCES OrgMembershipRegistration(OrgMembershipRegistrationId);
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
	,PaidAmount				NUMERIC(12,2)
	,PaymentStatusId		INT
	,PaymentMethodSystemName 	VARCHAR(200)
	,BillingAddressID			INT
	,VatNumber			VARCHAR(30)
	,VatBillNumber		VARCHAR(30)
	,VatAmount			NUMERIC(12,2)
	,CardType			VARCHAR(MAX) 
	,CardName			VARCHAR(MAX)
	,CardNumber			VARCHAR(MAX)
	,MaskedCreditCardNumber	VARCHAR(MAX)
	,CardCvv2				VARCHAR(MAX)
	,CardExpirationMonth	VARCHAR(MAX)
	,CardExpirationYear		VARCHAR(MAX)
	,AuthorizationTransactionId		VARCHAR(MAX)
	,AuthorizationTransactionCode	VARCHAR(MAX)
	,AuthorizationTransactionResult	VARCHAR(MAX)
	,CaptureTransactionId		VARCHAR(MAX)
	,CaptureTransactionResult	VARCHAR(MAX)
	,BillingAddress				VARCHAR(MAX)
	,PaymentGUID			UNIQUEIDENTIFIER DEFAULT NEWID()
	
);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT PK_OrgMembershipPayment PRIMARY KEY(OrgMembershipPaymentId);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT FK_OrgMembershipPayment_OrgMembershipBill FOREIGN KEY(OrgMembershipBillId)
	REFERENCES OrgMembershipBill(OrgMembershipBillId);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT FK_OrgMembershipPayment_UserInfo1 FOREIGN KEY(PaidBy)
	REFERENCES UserInfo(UserId);
ALTER TABLE OrgMembershipPayment ADD CONSTRAINT FK_OrgMembershipPayment_PaymentStatus FOREIGN KEY(PaymentStatusId)
	REFERENCES PaymentStatus(PaymentStatusId);
	
--=== LATEST MEMBERSHIP BILL
CREATE VIEW VWLatestOrgMembershipBill  AS
WITH LatestBill AS
(SELECT ROW_NUMBER() OVER (PARTITION BY OrgMembershipRegistrationId ORDER BY FromDate DESC) AS RowNumber
	,OrgMembershipBillId,BillNumber, OrgMembershipRegistrationId, FromDate, ToDate
	,MemberShipFee, DiscountAmt, TaxAmt, TotalAmt, PaymentStatusId, Remarks, CreatedDate
	FROM 
		[dbo].[OrgMembershipBill]  WITH (NOLOCK)			
)
SELECT 
	OrgMembershipBillId,BillNumber, OrgMembershipRegistrationId, FromDate, ToDate
	,MemberShipFee, DiscountAmt, TaxAmt, TotalAmt, PaymentStatusId, Remarks, CreatedDate
FROM LatestBill
WHERE RowNumber = 1


ALTER TABLE OrgPlayer ADD PlayerRank INT;

--========= 13-Mar-2017 ===========
ALTER TABLE UserLibrary ADD ThumbnailPath VARCHAR(600)


--======== 15-Mar-2017 ============
-- Pending bill 
CREATE VIEW VWPendingOrgMembershipBill AS
SELECT MR.OrganizationId, Mr.UserId, MR.OrgMembershipRegistrationId, OMB.OrgMembershipBillId, OMB.FromDate, OMB.ToDate
	,OMB.MembershipFee, OMB.DiscountAmt, OMB.TaxAmt, OMB.TotalAmt
FROM
	[dbo].[OrgMembershipRegistration] MR WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
	ON OMB.OrgMembershipRegistrationId = MR.OrgMembershipRegistrationId
LEFT JOIN
	[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
WHERE
	 OMP.OrgMembershipPaymentId IS NULL;

-- LATEST PAID BILL OF Player	 
CREATE VIEW VWLatestOrgMembershipPaidBill AS
WITH paidbill
AS(
SELECT ROW_NUMBER() OVER(PARTITION BY MR.OrganizationId, Mr.UserId ORDER BY OMB.FromDate DESC) AS RowNumber
	,MR.OrganizationId, Mr.UserId, MR.OrgMembershipRegistrationId, OMB.OrgMembershipBillId, OMB.FromDate, OMB.ToDate
	,OMB.MembershipFee, OMB.DiscountAmt, OMB.TaxAmt, OMB.TotalAmt
FROM
	[dbo].[OrgMembershipRegistration] MR WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgMembershipBill] OMB WITH (NOLOCK)
	ON OMB.OrgMembershipRegistrationId = MR.OrgMembershipRegistrationId
INNER JOIN
	[dbo].[OrgMembershipPayment] OMP WITH (NOLOCK)
	ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
)
SELECT * FROM paidbill
WHERE RowNumber = 1;
	 
--==========  
ALTER TABLE OrgMembershipBill ADD IsNotified BIT;
	 

