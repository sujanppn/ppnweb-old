--====== 16-Apr-2019 ======= Table for License Payment Refund ======
CREATE TABLE OrgLicensePaymentRefund
(
	OrgLicensePaymentRefundId	INT IDENTITY
	,OrgLicensePaymentId		INT
	,AuthorizationTransactionCode	NVARCHAR(MAX)
	,RefundedAmount				NUMERIC(12,2)
	,RefundedDate				DATETIME
	,Remarks					VARCHAR(MAX)
);
ALTER TABLE OrgLicensepaymentRefund ADD CONSTRAINT PK_OrgLicensePaymentRefund PRIMARY KEY (OrgLicensePaymentRefundId);
ALTER TABLE OrgLicensepaymentRefund ADD CONSTRAINT FK_OrgLicensePaymentRefund_OrgLicensePayment FOREIGN KEY (OrgLicensePaymentId)
		REFERENCES OrgLicensePayment (OrgLicensePaymentId);