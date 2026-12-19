--======= 29-May-2017 ==========

ALTER TABLE OrgLicense ADD NumberOfPlayers INT;
ALTER TABLE LicenseTypeDtl ADD YearlyFeePerPlayer NUMERIC(14,2);


CREATE TABLE OrgLicensePackage
(
	OrgLicensePackageId		INT IDENTITY
	,OrgLicenseId			INT
	,PPNPackageId			INT
	,CreatedDate			DATETIME
	,UpdatedDate			DATETIME
);
ALTER TABLE OrgLicensePackage ADD CONSTRAINT PK_OrgLicensePackage PRIMARY KEY (OrgLicensePackageId);
ALTER TABLE OrgLicensePackage ADD CONSTRAINT FK_OrgLicensePackage_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);
ALTER TABLE OrgLicensePackage ADD CONSTRAINT FK_OrgLicensePackage_PPNPackage FOREIGN KEY (PPNPackageId)
	REFERENCES PPNPackage(PPNPackageId);
	
--=======

ALTER TABLE OrgLicenseBill DROP CONSTRAINT PK_OrgLicenseBill_OrgLicense;
ALTER TABLE OrgLicenseBill DROP CONSTRAINT Fk_OrgLicenseBill_OrgLicenseDtl;
ALTER TABLE OrgLicensePayment DROP CONSTRAINT FK_LicensePayment_OrgLicenseBill;
ALTER TABLE OrgLicensePaymentDtl DROP CONSTRAINT FK_OrgLicensePaymentDtl_OrgLicenseBill;
ALTER TABLE OrgLicenseBill DROP CONSTRAINT PK_OrgLicenseBill;

EXEC sp_rename 'dbo.OrgLicenseBill', 'OrgLicenseBill_old';

ALTER TABLE OrgLicense ADD IsPaymentUsingPPN	BIT, IsDirectDeposit BIT;

CREATE TABLE OrgLicenseBill
(
	OrgLicenseBillId	INT IDENTITY
	,OrgLicenseId		INT
	,BillFromDate		DATETIME
	,BilltoDate			DATETIME
	,TotalAmount			NUMERIC(14,2)
	,IsTrial			BIT
	,CreatedDate		DATETIME
)
ALTER TABLE OrgLicenseBill ADD CONSTRAINT PK_OrgLicenseBill PRIMARY KEY (OrgLicenseBillId);
ALTER TABLE OrgLicenseBill ADD CONSTRAINT PK_OrgLicenseBill_OrgLicense FOREIGN KEY (OrgLicenseId)
	REFERENCES OrgLicense(OrgLicenseId);

CREATE TABLE OrgLicenseBillDtl
(
	OrgLicenseBillDtlId		INT IDENTITY
	,OrgLicenseBillId		INT
	,BillFor				VARCHAR(500)
	,Quantity				INT
	,TotalAmount			NUMERIC(12,2)
);
ALTER TABLE OrgLicenseBillDtl ADD CONSTRAINT PK_OrgLicenseBillDtl PRIMARY KEY (OrgLicenseBillDtlId);
ALTER TABLE OrgLicenseBillDtl ADD CONSTRAINT PK_OrgLicenseBillDtl_OrgLicenseBill FOREIGN KEY (OrgLicenseBillId)
	REFERENCES OrgLicenseBill(OrgLicenseBillId);
	
insert into NotificationTemplate
(Code,TriggerCondition,Title,[Text],SelfText,SendIN,Sender,ActionRequired,CreatedDate,TextMobile,Module,[Action])
values
('ORGMEM002','Organization Membership Payment Success','Payment success','<p> %USERNAME% has paid for the following membership successfully. </p> <p> Membership: %MEMBERSHIPNAME% </p> <p> Date: %DATE% </p> <p> Amount: %AMOUNT% </p>','<p> Thank you for your payment. </p> <p> Membership: %MEMBERSHIPNAME% </p> <p> Date: %DATE% </p> <p> Amount: %AMOUNT% </p>','web','Admin Coach',NULL,GETUTCDATE(),'%USERNAME% has paid for the following membership successfully. Station: %MEMBERSHIPNAME%  Date: %DATE%  Amount: %AMOUNT%','OrgMembership',NULL);

ALTER TABLE OrgLicense ADD PaymentFrequency VARCHAR(20); -- 'yearly','monthly'

--==========30-May-2017 ========
ALTER TABLE LicenseTypeDtl DROP Constraint FK_LicenseTypeDtl_LicenseSubType
ALTER TABLE LicenseTypeDtl DROP COLUMN LicenseSubTypeId

ALTER TABLE LicenseTypeDtl drop column IstrialAllowed, TrialDays;

INSERT INTO PPNPackage
(PackageName, MonthlyFee, YearlyFee ,IsActive, CreatedDate, LookUpName)
VALUES
('Player Membership', 50, 550, 1, GETUTCDATE(), 'playermembership'),
('Rental Reservation', 50, 550, 1, GETUTCDATE(), 'rentalreservation'),
('Recruiting', 50, 550, 1, GETUTCDATE(), 'recruiting');

INSERT INTO PPNPackage
(PackageName, MonthlyFee, YearlyFee ,IsActive, CreatedDate, LookUpName)
VALUES
('Event Payment', 0, 0, 1, GETUTCDATE(), 'eventpayment')

insert into NotificationTemplate
(Code,TriggerCondition,Title,[Text],SelfText,SendIN,Sender,ActionRequired,CreatedDate,TextMobile,Module,[Action])
values
('ORGMEM003','Organization Membership cancelled','Membership cancelled','%USERNAME% has cancelled %MEMBERSHIPNAME% , %OrgName%  Membership. Cancel From : %DATE%','Your membership subscription of %MEMBERSHIPNAME% has been cancelled. Date:%DATE%,  %OrgName%','web','Admin Coach',NULL,GETUTCDATE(),'%USERNAME% has cancelled %MEMBERSHIPNAME% , %OrgName%  Membership. Cancel From : %DATE%','OrgMembership',NULL)

---=========== 31-May-2017 ===========

ALTER TABLE OrgLicense drop constraint FK_OrgLicense_LicenseSubType;
ALTER TABLE OrgLicense drop column LicenseSubTypeId;

ALTER TABLE LicenseTypeDtl drop constraint FK_LicenseTypeDtl_LicenseSubType;
ALTER TABLE LicenseTypeDtl drop column LicenseSubTypeId;


--============ 01-Jun-2017 ==============
ALTER TABLE ActivityGroup DROP CONSTRAINT FK_ActivityGroup_ProgramType;
ALTER TABLE ProgramTemplate DROP CONSTRAINT FK_ProgramTemplate_ProgramType;
alter table ProgramType alter COLUMN ProgramTypeCode VARCHAR(20);
alter table ActivityGroup alter COLUMN ProgramTypeCode VARCHAR(20);
alter table ProgramTemplate alter COLUMN ProgramTypeCode VARCHAR(20);
ALTER TABLE ActivityGroup ADD CONSTRAINT FK_ActivityGroup_ProgramType FOREIGN KEY (ProgramTypeCode)
	REFERENCES ProgramType (ProgramTypeCode);
ALTER TABLE ProgramTemplate ADD CONSTRAINT FK_ProgramTemplate_ProgramType FOREIGN KEY (ProgramTypeCode)
	REFERENCES ProgramType (ProgramTypeCode);
alter table EventMeta alter COLUMN ProgramTypeCode VARCHAR(20);	


INSERT INTO ProgramType
(EventTypeId, ProgramTypeCode, ProgramTypeName, IsEvaluationRequired, CreatedDate, IsForPlayer, IsForCoach)
VALUES
((SELECT EventTypeId FROM EventType WHERE LookUpName = 'program'), 'REHABILITATION','Rehabilitation',1, GETUTCDATE(), 1,1)
,((SELECT EventTypeId FROM EventType WHERE LookUpName = 'program'), 'RECOVERY','Recovery',1, GETUTCDATE(), 1,1)
