--===== 29-Aug-2016 ========

UPDATE NotificationTemplate
SET TEXT = 'Calendar Invitation for "%EVENTNAME%". <p>Date(s) : %EVENTDATE%.</p><p>Location : %EVENTLOCATION%.</p> <br/> <a href="%EventUrl%">Click here to sign up event</a>'
 WHERE CODE = 'CAL0001';
 
 ALTER TABLE OrgLicenseDtl ADD IsActive BIT;
 ALTER TABLE PlayerLicensedtl ADD IsActive BIT;
 
 --=============
ALTER VIEW [dbo].[VWOrgLicense]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OD.EffectiveFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.LicenseSubTypeId, O.IsEnterPrise
	,OD.OrgLicenseDtlId, OD.NumberOfTeams, OD.NumberOfPlayerLicense, OD.NumberOfPlayers, OD.LicensePrice, OD.Remarks
	, OD.IsUsedAsTrial,OD.EffectiveFromDate, OD.EffectiveToDate, OD.CutoffDays
	,OD.IsNextBillGenerated, OD.IsActive
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseDtl] OD WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, LicenseSubTypeId, IsEnterPrise
	,OrgLicenseDtlId, NumberOfTeams, NumberOfPlayerLicense, NumberOfPlayers, LicensePrice, Remarks
	, IsUsedAsTrial,EffectiveFromDate, EffectiveToDate, CutoffDays
	,IsNextBillGenerated,IsActive
FROM OL
WHERE	
	OL.RowNUmber = 1;
	
--===================
ALTER VIEW [dbo].[VWPlayerLicense]
AS
WITH PL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY P.PlayerLicenseId ORDER BY PD.EffectiveFromDate DESC) AS RowNUmber
	,P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName, 
	PD.PlayerLicenseDtlId, PD.LicensePrice, PD.Remarks, PD.PaidDate, PD.IsUsedAsTrial,PD.EffectiveFromDate, PD.EffectiveToDate, PD.CutoffDays
	,PD.IsNextBillGenerated, PD.IsActive
FROM 
	[dbo].[PlayerLicense] P WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
	ON P.PlayerLicenseId = PD.PlayerLicenseId
)
SELECT PlayerLicenseId, LicenseTypeId, UserId, PlayerLicenseName, 
	PlayerLicenseDtlId, LicensePrice, Remarks, PaidDate, IsUsedAsTrial,EffectiveFromDate, EffectiveToDate
	,CutoffDays, IsNextBillGenerated, IsActive
FROM PL
WHERE	
	PL.RowNUmber = 1
	
--======30-Aug-20106 ============

ALTER TABLE BillPayment ADD PaymentGUID UNIQUEIDENTIFIER DEFAULT NEWID();

ALTER TABLE [ADDRESS] ADD FirstName VARCHAR(60), LastName VARCHAR(60), PhoneNumber VARCHAR(20), Email VARCHAR(300);


CREATE VIEW VWUserDocSharedCnt
AS
SELECT U.UserId,DW.OrganizationId, COUNT(*) NumberOfDocShared
FROM	
	[dbo].[UserDoc] U WITH (NOLOCK)
INNER JOIN
	[dbo].[DocSharedWith] DW WITH (NOLOCK)
	ON U.UserDocId = DW.UserDocId
WHERE
	U.DeletedDate IS NULL
	AND DW.DeletedDate IS NULL
GROUP BY U.UserId,DW.OrganizationId

--====== 31-Aug-2016 ===========
ALTER TABLE BillPayment ADD CONSTRAINT FK_BillPayment_Address FOREIGN KEY (BillingAddressId)
	REFERENCES [Address](AddressId);
	
--=== 02-Sep-2016 =======
UPDATE
	q
SET
	Q.OrganizationId = OI.OrganizationId
FROM
	QueuedEmail Q
INNER JOIN
	OrganizationInfo OI
	ON Q.FromName =  OI.OrganizationName
	

ALTER VIEW [dbo].[VWPlayerOrgLicense]
AS
SELECT PL.PlayerLicenseId AS LicenseId, PL.UserId As UserId, PL.LicenseTypeId As LicenseTypeId
, PLO.PlayerLicenseForOrgId AS PlayerOrgLicenseId, PLO.OrganizationId AS OrganizationId, PLO.Remarks, CAST(0 AS BIT) IsOwnedByOrg
, CAST((CASE WHEN VL.PlayerLicenseId IS NOT NULL THEN 1 ELSE 0 END) AS BIT) AS IsLicenseActive, VL.EffectiveToDate AS LicenseExpireDate
FROM
	[dbo].[PlayerLicense] PL WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseForOrg] PLO WITH (NOLOCK)
	ON PL.PlayerLicenseId = PLO.PlayerLicenseId
LEFT JOIN
	[VWPlayerLicense] VL
	ON PL.PlayerLicenseId = VL.PlayerLicenseId
	AND CAST(GETUTCDATE() AS DATE) BETWEEN CAST(VL.EffectiveFromDate AS DATE) AND CAST(ISNULL(VL.EffectiveToDate, GETUTCDATE()) AS DATE)
WHERE
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(PLO.EffectiveFromDate AS DATE) AND CAST(ISNULL(PLO.EffectiveToDate, GETUTCDATE()) AS DATE)
UNION ALL
SELECT OL.OrgLicenseId AS LicenseId, OLP.UserId As UserId, OL.LicenseTypeId As LicenseTypeId
,OLP.OrgLicenseForPlayerId AS PlayerOrgLicenseId, OL.OrganizationId As OrganizationId, OLP.Remarks, CAST(1 AS BIT) IsOwnedByOrg
, CAST((CASE WHEN VL.OrgLicenseId IS NOT NULL THEN 1 ELSE 0 END) AS BIT) AS IsLicenseActive, VL.EffectiveToDate AS LicenseExpireDate
FROM 
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	ON OL.OrgLicenseId = OLP.OrgLicenseId
LEFT JOIN
	[VWOrgLicense] VL
	ON OL.OrgLicenseId = VL.OrgLicenseId
	AND CAST(GETUTCDATE() AS DATE) BETWEEN CAST(VL.EffectiveFromDate AS DATE) AND CAST(ISNULL(VL.EffectiveToDate, GETUTCDATE()) AS DATE)
WHERE 
	CAST(GETUTCDATE() AS DATE) BETWEEN CAST(OLP.EffectiveFromDate AS DATE) AND CAST(ISNULL(OLP.EffectiveToDate, GETUTCDATE()) AS DATE)

--==

ALTER TABLE [PBActivityFiles] ADD [FileTitle] [varchar](300) NULL,
	[FileUrl] [varchar](max) NULL,
	[IsUrl] [bit] NULL