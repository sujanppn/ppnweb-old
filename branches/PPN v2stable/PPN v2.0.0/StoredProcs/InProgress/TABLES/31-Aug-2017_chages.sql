--==========
ALTER TABLE OrgLicensePackage ADD CONSTRAINT UNQ_OrgLicensePackage_OrgLicenseId_PPNPackageId UNIQUE (OrgLicenseId,PPNPackageId)


CREATE VIEW VWCurOrgLicenseFirstBill
AS 
WITH CTE AS 
(SELECT ROW_NUMBER() OVER (PARTiTION BY OL.OrgLicenseId ORDER BY OLB.BillFromDate) AS RowNumber
    ,OL.OrgLicenseId, OL.LicenseRefNo, OLB.OrgLicenseBillId
FROM	   
    OrgLicense OL WITH (NOLOCK)
INNER JOIN 
    OrgLicenseBill OLB WITH (NOLOCK)
    ON OL.OrgLicenseId = OLB.OrgLicenseId
    AND OL.LicenseRefNo = OLB.LicenseRefNo
)
SELECT * FROM CTE
WHERE RowNumber = 1

insert into NotificationTemplate(Code, TriggerCondition, Title, [Text], SendIn, Sender, CreatedDate, textMobile, Module)
values('ORGLIC008', 'OrgLicenseCancelToday', 'License Cancelled', 'Your PPN license has been downgraded to basic plan from %DATE%', 'web', 'System',
GETUTCDATE(), 'Your PPN license has been downgraded to basic plan from %DATE%', 'OrgLicense')