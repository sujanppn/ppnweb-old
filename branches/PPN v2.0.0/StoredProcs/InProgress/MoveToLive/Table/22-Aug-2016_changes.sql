--=============22-Aug-2016 =====================

ALTER TABLE OrganizationInfo ADD OrgFooter VARCHAR(MAX);

ALTER TABLE PPNBill ADD LicenseDtlId INT;

--========== 23-Aug-2016 ===========

ALTER TABLE QueuedEmail ADD OrganizationId INT, CreatedBy INT;
ALTER TABLE QueuedEmail ADD CONSTRAINT FK_QueuedEmail_OrganizationInfo FOREIGN KEY (OrganizationId)
	REFERENCES OrganizationInfo(OrganizationId);
ALTER TABLE QueuedEmail ADD CONSTRAINT FK_QueuedEmail_UserInfo FOREIGN KEY (CreatedBy)
	REFERENCES UserInfo(UserId);
	


ALTER VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId,LD.LicenseSubTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LS.LicenseSubTypeId, LS.LicenseSubTypeName, LS.LookupName AS LicenseSubTypeLookup,
	LD.LicenseTypeDtlId, LD.BasePrice, LD.PricePerAdditionTeam,LD.PricePerAdditionPlayer, LD.MaxPlayerAllowed,LD.IsDiscountPercent, LD.DiscountValue
	, LD.IsTrialAllowed, LD.TrialDays, LD.EffectiveDate, LD.Remarks, LD.PlayerLicenseRate, LD.CutoffDays
FROM 
	[dbo].[LicenseType] L WITH (NOLOCK)
INNER JOIN
	[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
	ON L.LicenseTypeId = LD.LicenseTypeId
LEFT JOIN
	[dbo].[LicenseSubType] LS WITH (NOLOCK)
	ON LS.LicenseSubTypeId = LD.LicenseSubTypeId
	AND LS.IsActive = 1
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	LicenseSubTypeId, LicenseSubTypeName, LicenseSubTypeLookup,
	LicenseTypeDtlId, BasePrice, PricePerAdditionTeam, PricePerAdditionPlayer, MaxPlayerAllowed,IsDiscountPercent, DiscountValue
	, IsTrialAllowed, TrialDays, EffectiveDate, Remarks,PlayerLicenseRate, CutoffDays
FROM License
WHERE 
	RowNumber = 1
	
	
--============== 24-Aug-2016 =============

CREATE TABLE PaymentStatus
(
	PaymentStatusId		INT IDENTITY
	,PaymentStatusName	VARCHAR(30)
	,LookupName			VARCHAR(30) 
	,IsActive			BIT
	,CreatedDate		DATETIME
);

ALTER TABLE PaymentStatus ADD CONSTRAINT PK_PaymentStatus PRIMARY KEY (PaymentStatusId);

INSERT INTO PaymentStatus
(PaymentStatusName, LookUpName, IsActive, CreatedDate)
VALUES
('Paid', 'paid', 1, GETUTCDATE()),
('Pending', 'pending', 1, GETUTCDATE()),
('Voided', 'voided', 1, GETUTCDATE());


exec sp_rename 'BillPayment.PaymentStatus','PaymentStatusId','COLUMN'
ALTER TABLE BillPayment ALTER  COLUMN PaymentStatusId INT;
ALTER TABLE BillPayment ADD CONSTRAINT FK_BillPayment_PaymentStatus FOREIGN KEY (PaymentStatusId)
	REFERENCES PaymentStatus (PaymentStatusId);
	
DROP FUNCTION [Lc.OrgActivePlayer.count]

--============== 25-Aug-2016 ===========

ALTER TABLE BillPayment ADD BillingAddress VARCHAR(300);


CREATE VIEW VWBillWithPaidDate AS
WITH Payment AS
(
SELECT ROW_NUMBER() OVER (PARTITION BY PB.PPNBillId ORDER BY BP.PaidDate Desc) AS RowNumber
	, PB.PPNBillId, BP.PaidDate
FROM
	BillPaymentDtl BPD WITH (NOLOCK)
INNER JOIN
	PPNBill PB WITH (NOLOCK)
	ON BPD.PPNBillId = PB.PPNBillId
INNER JOIN
	BillPayment BP WITH (NOLOCK)
	ON BPD.BillPaymentId = BP.BillPaymentId
)
SELECT PPNBillId, PaidDate
FROM Payment
WHERE RowNumber =1


	