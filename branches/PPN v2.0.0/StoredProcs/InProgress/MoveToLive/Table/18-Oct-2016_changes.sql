
--============= 18-Oct-2016 =============
INSERT INTO PaymentStatus
(PaymentStatusName, LookupName, IsActive, CreatedDate)
VALUES
('Authorized', 'authorized', 1, GETUTCDATE()),
('PartiallyRefunded', 'partiallyrefunded', 1, GETUTCDATE()),
('Refunded', 'refunded', 1, GETUTCDATE());


ALTER TABLE EventPayment ADD RefundedAmount MONEY;

--========== 19-OCT-2016 =================
ALTER TABLE OrgPayment ADD PaymentStatusId INT, RefundedAmount MONEY;

--==== 21-Oct-2016 ========================
CREATE TABLE EventPaymentRefund
(
	EventPaymentRefundId		INT IDENTITY
	,EventPaymentId				INT
	,AuthorizationTransactionCode	NVARCHAR(MAX)
	,RefundedAmount				MONEY
	,RefundedDate				DATETIME
)
ALTER TABLE EventPaymentRefund ADD CONSTRAINT PK_EventPaymentRefund PRIMARY KEY (EventPaymentRefundId);
ALTER TABLE EventPaymentRefund ADD CONSTRAINT FK_EventPaymentRefund_EventPayment FOREIGN KEY (EventPaymentId)
	REFERENCES EventPayment(EventPaymentId);
	

--===== 25-Oct-2016 ================
ALTER TABLE OrganizationInfo ADD AllowPlayerinMultipleTeam BIT;

--======== 28-Oct-2016 ==============
CREATE TABLE RecruitingEmail
(
	RecruitingEmailId		INT IDENTITY
	,OrganizationId			INT
	,EmailSubject				VARCHAR(200)
	,EmailText					VARCHAR(MAX)
	,SendBy						INT
	,SendDate					DATETIME
	,MailGUID					UNIQUEIDENTIFIER DEFAULT NEWID()
	,EmailAttachment			VARCHAR(MAX)
	,ToCoachIds					VARCHAR(MAX)
)
ALTER TABLE RecruitingEmail ADD CONSTRAINT PK_RecruitingEmail PRIMARY KEY (RecruitingEmailId);
ALTER TABLE RecruitingEmail ADD CONSTRAINT FK_RecruitingEmail FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);	