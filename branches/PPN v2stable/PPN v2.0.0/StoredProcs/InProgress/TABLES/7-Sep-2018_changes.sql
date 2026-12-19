--======== 7-Sep-2018 ==============
ALTER TABLE OrgMembershipRegistration ADD TransactionFee NUMERIC(12,2), CreditCardFee NUMERIC(12,2);
ALTER TABLE OrgMembershipBill ADD TransactionFee NUMERIC(12,2), CreditCardFee NUMERIC(12,2);

--==============
alter table BioMeasurementDetails ALTER COLUMN  MeasurementValue NUMERIC(12,2);

ALTER TABLE OrgMembershipRegistration ADD TCandCCPaidByPlayer BIT;

--======= 10-Sep-2018 =========

ALTER TABLE PBTemplate ADD CopiedFromId INT;
ALTER TABLE PBTemplateActivityGroup ADD CopiedFromId INT;
ALTER TABLE PBTemplateActivitySection ADD CopiedFromId INT;
ALTER TABLE PBTemplateActivity ADD CopiedFromId INT;

