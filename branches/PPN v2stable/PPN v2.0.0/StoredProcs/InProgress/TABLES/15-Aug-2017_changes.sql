--=========15-Aug-2017 ============================
-- effective date only for Package inactivated Case
ALTER TABLE OrgLicensePackage ADD EffectiveDate DATETIME, IsActive BIT;
update OrgLicensePackage SET IsActive = 1

--======== 17-Aug-2017 ==============
ALTER TABLE OrgLicenseBill ADD IsRegularBill BIT;
UPDATE OrgLicenseBill SET IsRegularBill = 1;
--==========
ALTER VIEW [dbo].[VWOrgLicenseWithLastBill]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OLB.BillFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.IsEnterPrise,O.NumberOfPlayers,O.NumberOfPlayerLicense
	, O.IsPaymentUsingPPN, O.EnterpriseLicensePrice, O.CreatedDate AS LicenseCreatedDate
	,O.IsDirectDeposit, O.PaymentFrequency, O.IsActive, O.InactivatedDate
	,OLB.OrgLicenseBillId, OLB.BillFromDate, OLB.BillToDate, OLB.TotalAmount, OLB.Istrial
	,OLB.IsNextBillGenerated, OLB.IsNotified, O.LicenseRefNo,OLB.IsRegularBill	
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
	ON O.OrgLicenseId = OLB.OrgLicenseId
	AND O.LicenseRefNo = OLB.LicenseRefNo	
WHERE
	ISNULL(InActivatedDate, GETUTCDATE()) >= GETUTCDATE()
	AND OLB.IsRegularBill = 1
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise, NumberOfPlayers,NumberOfPlayerLicense
	, IsPaymentUsingPPN,EnterpriseLicensePrice,LicenseCreatedDate
	,IsDirectDeposit,PaymentFrequency,IsActive,InactivatedDate
	,OrgLicenseBillId, BillFromDate, BillToDate, TotalAmount, Istrial
	,IsNextBillGenerated,IsNotified, LicenseRefNo,IsRegularBill
FROM OL
WHERE	
	OL.RowNUmber = 1
--=====	
DROP PROCEDURE [dbo].[Lc.OrgLicense.Cancel]

--======= 18-Aug-2017 ==============
ALTER TABLE OrganizationInfo ADD CONSTRAINT UNQ_OrganizationInfo_Organizationname UNIQUE(OrganizationName);

--=============== 23-Aug-2017 ===============
ALTER TABLE OrgMembershipBill ADD InstallmentNo INT;

update NotificationTemplate
set [Text]='Your PPN license(%OrgName%) bill in the amount of %BILLAMOUNT% is available for your review. '
,TextMobile='Your PPN license(%OrgName%)bill in the amount of %BILLAMOUNT% is available for your review. '
 where Code='ORGLIC001'
 
 --======== 25-Aug-2017 ============
 update NotificationTemplate set [text]='Thank you for your PPN License payment of %PAIDAMOUNT% for ''%ORGNAME%''. We have posted a payment to your account.'
,TextMobile='Thank you for your PPN License payment of %PAIDAMOUNT% for ''%ORGNAME%''. We have posted a payment to your account.'
where code ='ORGLIC002'

drop table UserLicense
DROP TABLE PromotionCode
drop table PPNEdition


CREATE TABLE PackageChangePreserve
(
    OrgLicenseId INT
    ,OrgLicenseBillId INT
    , PPNPackageId	INT
    ,NumberOfplayers    INT
    ,ChangeType VARCHAR(20) -- 'NumberOfPlayers', 'Packages'
 );
 
 
 --============ 30-Aug-2017 ==============
 ALTER TABLE InviteesAttendance ADD SeasonTeamId INT;
ALTER TABLE InviteesAttendance ADD CONSTRAINT FK_InviteesAttendance_OrgSeasonTeam FOREIGN KEY (SeasonTeamId)
    REFERENCES OrgSeasonTeam (SeasonTeamId);
	
	


