--=========== 01-Feb-2018 =========== LiveChanges
update 
    OrgLicense
    set HasIntroductoryPlan = 1
    ,LicenseTypeId = 7
    ,IsEnterPrise = 0
WHERE OrgLicenseId = 80

update
OrgLicenseBill
set IsTrial = 1
    ,TotalAmount = 0
WHERE OrgLicenseBillId = 582