--===== 27-Jul-2018 =============

-- these flag are useful for EnterPrise License Only
ALTER TABLE OrgLicense ADD ChargePerPlayer BIT, WithUnlimitedStorage BIT;

ALTER TABLE OrgLicenseLog ADD ChargePerPlayer BIT, WithUnlimitedStorage BIT;