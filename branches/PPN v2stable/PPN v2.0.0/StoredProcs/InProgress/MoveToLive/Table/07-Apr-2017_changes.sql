--==== 07-Apr-2017 ====
ALTER TABLE UserUnavailableNote ADD BaseTimeZoneIdentifier VARCHAR(200);

-- Payment setting update 
INSERT INTO OrgPaymentSettingByPPN
(OrganizationId, EnableLicenseFee, EnableOrgMembershipFee, EnableEventFee, EnableStationReservation, EnableCashNCheque,CreatedBy, CreatedDate)
SELECT OI.OrganizationId, 0, 0, OI.EnablePaymentSystem, 0, OPS.EnableCashnCheque, NULL, GETUTCDATE()
FROM	OrganizationInfo OI
LEFT JOIN
	OrgPaymentSetting OPS
	ON OPS.OrganizationId = OI.OrganizationId
WHERE OI.DeletedDate IS NULL

--======== 12-Apr-2017 =========
ALTER TABLE EventPayment ADD ReverseId INT, IsReversed BIT, ReverseRemarks VARCHAR(500);

ALTER TABLE EventPayment ADD CONSTRAINT FK_EventPayment_EventPayment1 FOREIGN KEY (ReverseId)
	REFERENCES EventPayment (EventPaymentId);
	
--======= 17-Apr-2017 ===========
ALTER TABLE OrgMembershipPayment ADD TransactionFee NUMERIC(12,2), CreditCardFee NUMERIC(12,2), BillAmount NUMERIC(12,2);

ALTER TABLE OrgMembershipPayment 
ADD RefundedAmount NUMERIC(12,2), OrgCommission NUMERIC(12,2), CheckNumber VARCHAR(50), ReverseId INT, IsReversed BIT, ReverseRemarks VARCHAR(500);

--================
CREATE TABLE OrgPaymentDtlForMembership
(
	OrgPaymentDtlForMembershipId	INT IDENTITY
	,OrgPaymentId					INT
	,OrgMembershipPaymentId			INT
	,PaidAmount					NUMERIC(12,2)
);
ALTER TABLE OrgPaymentDtlForMembership ADD CONSTRAINT PK_OrgPaymentDtlForMembership PRIMARY KEY (OrgPaymentDtlForMembershipId);
ALTER TABLE OrgPaymentDtlForMembership ADD CONSTRAINT FK_OrgPaymentDtlForMembership_OrgPayment FOREIGN KEY (OrgPaymentId)
	REFERENCES OrgPayment(OrgPaymentId);
ALTER TABLE OrgPaymentDtlForMembership ADD CONSTRAINT FK_OrgPaymentDtlForMembership_OrgMembershipPayment FOREIGN KEY (OrgMembershipPaymentId)
	REFERENCES OrgMembershipPayment(OrgMembershipPaymentId);
	
--============ 18-Apr-2017 ==========

CREATE TABLE OrgMembershipPaymentRefund
(
	OrgMembershipPaymentRefundId INT IDENTITY
	,OrgMembershipPaymentId INT
	,AuthorizationTransactionCode NVARCHAR(MAX)
	,RefundedAmount		NUMERIC(12,2)
	,RefundedDate		DATETIME
);
ALTER TABLE OrgMembershipPaymentRefund ADD CONSTRAINT PK_OrgMembershipPaymentRefund PRIMARY KEY (OrgMembershipPaymentRefundId);
ALTER TABLE OrgMembershipPaymentRefund ADD CONSTRAINT FK_OrgMembershipPaymentRefund_OrgMembershipPayment FOREIGN KEY (OrgMembershipPaymentId)
	REFERENCES OrgMembershipPayment(OrgMembershipPaymentId);
	
ALTER TABLE InviteesAttendance ADD IsSurveySkipped BIT;
