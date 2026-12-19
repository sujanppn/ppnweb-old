--===========27-Sep-2018 ==================
ALTER TABLE OrgMembershipFeeCategory ADD MonthDayToBill SMALLINT;
ALTER TABLE OrgMembershipFeeCategory ADD HasFixedBillingDay  BIT;

--============
ALTER TABLE PlayerActivityMeasurement ALTER COLUMN Measuredvalue NUMERIC(10,3)
ALTER TABLE PlayerActivityMeasurement ALTER COLUMN Measuredvalue2 NUMERIC(10,3)
ALTER TABLE PlayerActivityMeasurement ALTER COLUMN Measuredvalue3 NUMERIC(10,3)

--========== 01-Oct-2018 ========
ALTER TABLE ReservationPayment ADD ErrorRemarks VARCHAR(MAX), PaymentTries INT;
ALTER TABLE OrgLicensePayment ADD ErrorRemarks VARCHAR(MAX), PaymentTries INT;
ALTER TABLE OrgMembershipPayment ADD ErrorRemarks VARCHAR(MAX), PaymentTries INT;
ALTER TABLE EventPayment ADD ErrorRemarks VARCHAR(MAX), PaymentTries INT;

--====08-oct-2018 ========
ALTER TABLE PlayerActivitySet ALTER  column MeasuredValue NUMERIC(11,3);
ALTER TABLE PlayerActivitySet ALTER  column MeasuredValue2 NUMERIC(11,3);
ALTER TABLE PlayerActivitySet ALTER  column MeasuredValue3 NUMERIC(11,3);

--====== 09-Oct-2018 =============

SELECT OI.OrganizationName, UP.FullName as UserFullName
    ,OMB.FromDate AS BillFromDate, OMB.ToDate AS BillToDate
    ,OMP.PaidAmount as PaidAmountBeforeRefund, OMPR.RefundedAmount, OMPR.RefundedDate, 
    OPD.PaidAmount AS SettledAmountWithOrg, (-OMP.TransactionFee - OMP.CreditCardFee) EstimatedSettlementAmt
FROM
    OrgMembershipPayment OMP
INNER JOIN
    OrgPaymentDtlForMembership OPD
    ON OMP.OrgMembershipPaymentId = OPD.OrgMembershipPaymentId
INNER JOIN
    OrgMembershipPaymentRefund OMPR
    ON OMPR.OrgMembershipPaymentId = OMP.OrgMembershipPaymentId
INNER JOIN
    OrgMembershipBill OMB
    ON OMB.OrgMembershipBillId = OMP.OrgMembershipBillId
INNER JOIN
    OrgMembershipRegistration OMR
    ON OMR.OrgMembershipRegistrationId = OMB.OrgMembershipRegistrationId
INNER JOIN
    OrganizationInfo OI
    ON OI.OrganizationId = OMR.Organizationid
INNER JOIN
    VW_UserProfile UP
    ON UP.UserId = OMR.UserId
WHERE
    OMP.PaymentStatusId = 6 and OMP.issettled= 1
	

SELECT OI.OrganizationName, UP.FullName as UserFullName, EM.EventTitle
    ,EM.StartDate AS EventStartDate
    ,EP.CheckOutPrice as PaidAmountBeforeRefund, EPR.RefundedAmount, EPR.RefundedDate, 
    OPD.PaidAmount AS SettledAmountWithOrg, (-EP.TransactionFee - EP.CreditCardFee) EstimatedSettlementAmt
FROM
    EventPayment EP
INNER JOIN
    OrgPaymentDtl OPD
    ON EP.EventPaymentId = OPD.EventPaymentId
INNER JOIN
    EventPaymentRefund EPR
    ON EPR.EventPaymentId = EP.EventPaymentId
INNER JOIN
    EventMeta EM
    ON EM.EventMetaId = EP.EventMetaId
INNER JOIN
    OrganizationInfo OI
    ON OI.OrganizationId = EM.OwnerOrganizationid
INNER JOIN
    VW_UserProfile UP
    ON UP.UserId = EP.PaidBy
WHERE
    EP.PaymentStatusId = 6 and EP.issettled= 1
	
--=============	
INSERT INTO MeasurementUnit
(UnitName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUPName, UnitDataType)
values
('Decimal Percent', '%',1,1, getutcdate(), 'decimalpercent', 'N3');

INSERT INTO MeasurementType
(MeasurementName, ShortName,  DisplayOrder, IsActive, CreatedDate, LookUpName)
values
('Decimal Percent', 'DP', 1, 1, GETUTCDATE(), 'decimalpercent');


insert into MeasurementMap 
(MeasurementTypeId, MeasurementUnitId, IsActive, CreatedDate)
values
((select TypeId from MeasurementType where LookUpName = 'decimalpercent')
    ,(select MeasurementId from MeasurementUnit where LookUpName = 'decimalpercent'), 1, getutcdate())