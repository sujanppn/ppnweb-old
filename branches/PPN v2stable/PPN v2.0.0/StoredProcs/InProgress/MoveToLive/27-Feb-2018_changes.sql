--======= 27-Feb-2018 ===============
CREATE TABLE OrgLicensePaymentAudit
(
	OrgLicensePaymentAuditId 	INT IDENTITY
	,ActionType 		VARCHAR(20)
	,OrgLicensepaymentId	INT
	, OrganizationId		INT
	,BillTotal 			NUMERIC(12,2)
	,PaymentStatusId	INT
	,PaymentMethodSystemName	VARCHAR(20)
	,BillingAddressId	INT
	,VatNumber			VARCHAR(30)
	,VatBillNumber		VARCHAR(30)
	,TaxAmount			NUMERIC(12,2)
	,DiscountAmt		NUMERIC(12,2)
	,CardType			NVARCHAR(MAX)
	,CardName			NVARCHAR(MAX)
	,CardNumber			NVARCHAR(MAX)
	,MaskedCreditCardNumber		NVARCHAR(MAX)
	,CardCvv2				NVARCHAR(MAX)
	,CardExpirationMonth	NVARCHAR(MAX)
	,CardExpirationYear		NVARCHAR(MAX)
	,AuthorizationTransactionId		NVARCHAR(MAX)
	,AuthorizationTransactionCode	NVARCHAR(MAX)
	,AuthorizationTransactionResult	NVARCHAR(MAX)
	,CaptureTransactionId			NVARCHAR(MAX)
	,CaptureTransactionResult		NVARCHAR(MAX)
	,PaymentGUID					VARCHAR(MAX)
	,TransactionFee			NUMERIC(12,2)
	,CreditCardFee			NUMERIC(12,2)
	,CheckOutPrice			NUMERIC(12,2)
	,PaidBy					INT
	,PaidDate				DATETIME
	,Remarks				VARCHAR(MAX)
	,ReverseId				INT
	,IsReversed				BIT
	,ReverseRemarks			VARCHAR(MAX)
	,ChangedBy				INT
	,ChangedDate			DATETIME
);
ALTER TABLE OrgLicensePaymentAudit ADD CONSTRAINT PK_OrgLicensePaymentAudit PRIMARY KEY (OrgLicensePaymentAuditId);


CREATE TABLE OrgLicensePaymentDtlAudit
(
	OrgLicensePaymentDtlAuditId		INT IDENTITY
	,ActionType 		VARCHAR(20)
	,OrgLicensePaymentDtlId		INT
	,OrgLicensePaymentId		INT
	,OrgLicenseBillId			INT
	,BillAmount				NUMERIC(12,2)
	,RefundedAmount			NUMERIC(12,2)
	,RefundRemarks			VARCHAR(500)
	,RefundedBy				INT
	,RefundedDate			DATETIME
	,ChangedBy				INT
	,ChangedDate			DATETIME
);
ALTER TABLE OrgLicensePaymentDtlAudit ADD CONSTRAINT PK_OrgLicensePaymentDtlAudit PRIMARY KEY (OrgLicensePaymentDtlAuditId);


CREATE TABLE OrgMembershipPaymentAudit
(
	OrgMembershipPaymentAuditId	INT IDENTITY
	,ActionType 		VARCHAR(20)
	,OrgMembershipBillId	INT
	,PaidBy				INT
	,PaidDate			DATETIME
	,Remarks		VARCHAR(500)
	,PaidAmount		NUMERIC(12,2)
	,PaymentStatusId	INT
	,PaymentMethodSystemName 	VARCHAR(200)
	,BillingAddressId	INT
	,VatNumber			VARCHAR(30)
	,VatBillNumber		VARCHAR(30)
	,VatAmount			NUMERIC(12,2)
	,CardType			NVARCHAR(MAX)
	,CardName			NVARCHAR(MAX)
	,CardNumber			NVARCHAR(MAX)
	,MaskedCreditCardNumber		NVARCHAR(MAX)
	,CardCvv2				NVARCHAR(MAX)
	,CardExpirationMonth	NVARCHAR(MAX)
	,CardExpirationYear		NVARCHAR(MAX)
	,AuthorizationTransactionId		NVARCHAR(MAX)
	,AuthorizationTransactionCode	NVARCHAR(MAX)
	,AuthorizationTransactionResult	NVARCHAR(MAX)
	,CaptureTransactionId			NVARCHAR(MAX)
	,CaptureTransactionResult		NVARCHAR(MAX)
	,BillingAddress					VARCHAR(MAX)
	,PaymentGUID					VARCHAR(MAX)
	,IsSettled				BIT
	,TransactionFee			NUMERIC(12,2)
	,CreditCardFee			NUMERIC(12,2)
	,BillAmount				NUMERIC(12,2)
	,RefundedAmount			NUMERIC(12,2)
	,OrgCommission			NUMERIC(12,2)
	,CheckNumber			VARCHAR(50)
	,ReverseId				INT
	,IsReversed				BIT
	,ReverseRemarks			VARCHAR(500)
	,NetPayAmt				NUMERIC(12,2)
	,CreditCardFeesByInvitee	BIT
	,TransactionFeesByInvitee	BIT
	,ChangedBy				INT
	,ChangedDate			DATETIME
)
ALTER TABLE OrgMembershipPaymentAudit ADD CONSTRAINT PK_OrgMembershipPaymentAudit PRIMARY KEY (OrgMembershipPaymentAuditId);

CREATE TABLE OrgMembershipPaymentDtlAudit
(
	OrgMembershipPaymentDtlAuditId		INT IDENTITY
	,ActionType 		VARCHAR(20)
	,OrgMembershipPaymentDtlId	INT
	,OrgMembershipPaymentId		INT
	,OrgMembershipBillId		INT
	,ChangedBy				INT
	,ChangedDate			DATETIME
);
ALTER TABLE OrgMembershipPaymentDtlAudit ADD CONSTRAINT PK_OrgMembershipPaymentDtlAudit PRIMARY KEY (OrgMembershipPaymentDtlAuditId);


--==================== 03-MAR-2018 ==============
CREATE TABLE PPNPressRelease
(
	PPNPressReleaseId	INT IDENTITY
	,PressReleaseDate	DATETIME
	,PressReleaseTitle	VARCHAR(500)
	,PressReleaseBody	VARCHAR(MAX)
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
);
ALTER TABLE PPNPressRelease ADD CONSTRAINT PK_PPNPressRelease PRIMARY KEY (PPNPressReleaseId);

CREATE TABLE PPNPressReleaseAudit
(
	PPNPressReleaseAuditId	INT IDENTITY
	,ActionType 		VARCHAR(20)
	,PPNPressReleaseId	INT 
	,PressReleaseDate	DATETIME
	,PressReleaseTitle	VARCHAR(500)
	,PressReleaseBody	VARCHAR(MAX)
	,CreatedBy			INT
	,CreatedDate		DATETIME
	,UpdatedBy			INT
	,UpdatedDate		DATETIME
	,ChangedBy				INT
	,ChangedDate			DATETIME
);
ALTER TABLE PPNPressReleaseAudit ADD CONSTRAINT PK_PPNPressReleaseAudit PRIMARY KEY (PPNPressReleaseAuditId);

--=========

ALTER TABLE OrgPlayerNote alter column Note varchar(1500)

