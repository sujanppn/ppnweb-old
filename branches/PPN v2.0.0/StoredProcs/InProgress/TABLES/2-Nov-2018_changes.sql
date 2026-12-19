-- 02-Nov-2018 ==============
alter table QueuedEmail alter COLUMN BCC NVARCHAR(MAX);

-- 20-Nov-2018 =============
ALTER TABLE OrgMembershipBill ALTER COLUMN [REMARKS] VARCHAR(MAX);

--=======21-Nov-2017 === changes for buckmand membership fee ===== and bill generated for november ===
update OrgMembershipRegistration
set DiscountAmt = 0
,TransactionFee = 3.98
,CreditCardFee = 6.35
,TCandCCPaidByPlayer = 1
, GenerateNextBillOn = '2018-12-01'
where orgmembershipRegistrationId = 374;


INSERT INTO OrgMembershipBill
(orgmembershipRegistrationId, FromDate, ToDate, MembershipFee, DiscountAmt, TotalAmt, PaymentStatusId, remarks, CreatedDate,
transactionFee, CreditCardfee)
values
(374, '2018-11-01 00:00:00.000', '2018-11-30 00:00:00.000', 169, 0, 169, 2, 'Manual bill generated for Month November', getutcdate(),
3.98, 6.35)

--==== evnetMetaId = 72687, UserId = 11590 =========== event sign up cancel and payment cancel
update EventPayment
    set 
	   PaymentStatusId = 7
 where eventPaymentId = 4145
 
 update InviteesAttendance
set isSignUped = 0
 where eventMetaid = 72687 and UserId = 11590
 
 
 --========= has been moved to live ==========
 
INSERT INTO NotificationTemplate
(Code, TriggerCondition, Title
, [text]
, SelfText, SendIN,Sender, CreatedDate, TextMobile
, Module, DisplayText)
VALUES
('ORGMEM007','Membership Bill Update by Coach', 'Membership bill updated'
, 'Your membership "%MEMBERSHIPNAME% " bill has been updated. New bill amount is %AMOUNT% for bill date(%BILLFROMDATE% - %BILLTODATE%)'
,NULL, 'web', 'Admin Coach', GETUTCDATE(), 'Your %MEMBERSHIPNAME% bill has been updated. New bill amount is %AMOUNT% for bill date(%BILLFROMDATE% - %BILLTODATE%)'
,'OrgMembership', 'Membership Bill Update by Coach');

--=== 29-Nov-2018 ===========
INSERT INTO CoachTitle
(CoachTitle, ShortName, IsActive, CreatedDate)
values
('Graduate Assistant Coach','GradAss',1, GETUTCDATE()),
('Advisor','advisor',1, GETUTCDATE());

INSERT INTO BioCategory
(CategoryName, ShortName, IsActive, CreatedDate, LookUpName, DisplayOrder, DefaultMeasurementUnitId)
VALUES
('Grip Strength - Right', 'GSR', 1, GETUTCDATE(), 'gripstrengthright', 13, (SELECT MeasurementId from MeasurementUnit WHERE LookUpName = 'pound')),
('Grip Strength - Left', 'GSL', 1, GETUTCDATE(), 'gripstrengthleft', 14, (SELECT MeasurementId from MeasurementUnit WHERE LookUpName = 'pound'));

--========== 30-Nov-2018 =========
INSERT INTO MeasurementType ( MeasurementName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUpName)
VALUES
('Power', 'power', 1, 1, GETUTCDATE(), 'power');


INSERT INTO MeasurementUnit
(UnitName, ShortName, DisplayOrder, IsActive, CreatedDate, LookUpName, UnitDataType)
VALUES
('KiloWatt', 'kW', 1,1,GETUTCDATE(), 'kilowatt', 'N2');

INSERT INTO MeasurementMap
(MeasurementTypeId, MeasurementUnitId, IsActive, CreatedDate)
values
((select TypeId from MeasurementType where LookUpName = 'power'), (SELECT MeasurementId FROM MeasurementUnit where LookUpName = 'kilowatt'), 1, GETUTCDATE());