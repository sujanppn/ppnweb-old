--==== 10-Aug-2018 ==========

ALTER TABLE BioCategory ADD DefaultMeasurementUnitId INT;

UPDATE BioCategory SET DefaultMeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'pound')
WHERE LookUpName = 'bodyweight'

UPDATE BioCategory SET DefaultMeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'mmhg')
WHERE LookUpName = 'bloodpressure'
UPDATE BioCategory SET DefaultMeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'mmhg')
WHERE LookUpName = 'systolic'
UPDATE BioCategory SET DefaultMeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'mmhg')
WHERE LookUpName = 'diastolic'
UPDATE BioCategory SET DefaultMeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'percent')
WHERE LookUpName = 'bodyfatpercentage'
UPDATE BioCategory SET DefaultMeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'inches')
WHERE LookUpName = 'height'
UPDATE BioCategory SET DefaultMeasurementUnitId = (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'bpm')
WHERE LookUpName = 'heartrate'

INSERT INTO BioCategory
(CategoryName, ShortName, IsActive, CreatedDate ,LookUpName, DisplayOrder, DefaultMeasurementUnitId)
VALUES
('Wing Span','WS', 1, GETUTCDATE(), 'wingspan',10, (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'inches')),
('Hand Size','HS', 1, GETUTCDATE(), 'handsize',11, (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'inches')),
('Shoulder width','SW', 1, GETUTCDATE(), 'shoulderwidth',12, (SELECT MeasurementId FROM MeasurementUnit WHERE LookUpName = 'inches'))


--===== 13-Aug-2018 ========
ALTER TABLE EvaluationScoreColor ADD EvaluationDescription VARCHAR(500);

--======== 22-Aug-2018 ===== changes ====
INSERT INTO OrgLicensePayment
(OrganizationId, BillTotal, PaymentStatusId, PaymentMethodSystemName, BillingAddressId
, TaxAmount, DiscountAmt, PaidBy, PaidDate, ReverseId, IsReversed, ReverseRemarks)
VALUES
(1352, -139.94, 1, 'CreditCard',4919, 
0,0,944, GETUTCDATE(), 71, 1, 'Payment Refunded and Reverse transaction generated. LicenseCancelled before bill start date'),
(1352, -139.94, 1, 'CreditCard',4919, 
0,0,944, GETUTCDATE(), 72, 1, 'Payment Refunded and Reverse transaction generated. LicenseCancelled before bill start date');

INSERT INTO OrgLicensePaymentDtl
(OrgLicensePaymentId, OrgLicenseBillId, BillAmount)
VALUES
(73, 870, -139.94),
(74, 870, -139.94);


select * from OrgLicense where  Organizationid = 1352 -- 316
SELECT * FROM OrgLicenseBill where OrgLicenseId = 316  --870
select * from OrgLicensePaymentDtl WHERE OrgLicenseBillId  = 870
SELECT * FROM OrgLicensePayment WHERE OrgLicensePaymentId IN ( 71,72,73,74)