INSERT INTO NotificationTemplate 
 (
 CODE
 ,TRIGGERCONDITION
 ,TITLE
 ,TEXT
 ,SELFTEXT
 ,SENDIN
 ,SENDER
 ,ACTIONREQUIRED
 ,CREATEDDATE
 ,TEXTMOBILE
 ,MODULE
 ,ACTION
 )
values
('UP0011'
,'Player shared document with organization'
,'Notification - Player Shared document'
,'Player %PLAYERNAME% shared his %DOCUMENTTYPE% with %ORGANIZATIONNAME%'
,null
,'web'
, 'Player'
, null
, GETUTCDATE()
,'Player %PLAYERNAME% shared his %DOCUMENTTYPE% with %ORGANIZATIONNAME%'
,null
,null)

--=========07-Sep-2016 ===============

UPDATE [PPNBillDtl]
SET
	ItemName = 'Number Of Players'
where 
	ItemName = 'NumberOfPlayers';
	
UPDATE [PPNBillDtl]
SET
	ItemName = 'PPNLicense'
where 
	ItemName IN ('PlayerLicense');	

UPDATE PPNBill
SET BillType = 'PPNLICENSE'
WHERE BillType IN ('ORGLICENSE', 'PLAYERLICENSE');


--=========08-Sep-2016 =============

/*
ALTER VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId,LD.LicenseSubTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LD.LicenseSubTypeId, LS.LicenseSubTypeName, LS.LookupName AS LicenseSubTypeLookup,
	LD.LicenseTypeDtlId, LD.BasePrice, LD.PricePerAdditionTeam,LD.PricePerAdditionPlayer, LD.MaxPlayerAllowed,LD.IsDiscountPercent, LD.DiscountValue
	, LD.IsTrialAllowed, LD.TrialDays, LD.EffectiveDate, LD.Remarks, LD.PlayerLicenseRate, LD.CutoffDays
FROM 
	[dbo].[LicenseType] L WITH (NOLOCK)
INNER JOIN
	[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
	ON L.LicenseTypeId = LD.LicenseTypeId
LEFT JOIN
	[dbo].[LicenseSubType] LS WITH (NOLOCK)
	ON LS.LicenseSubTypeId = LD.LicenseSubTypeId
	--AND LS.IsActive = 1
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	LicenseSubTypeId, LicenseSubTypeName, LicenseSubTypeLookup,
	LicenseTypeDtlId, BasePrice, PricePerAdditionTeam, PricePerAdditionPlayer, MaxPlayerAllowed,IsDiscountPercent, DiscountValue
	, IsTrialAllowed, TrialDays, EffectiveDate, Remarks,PlayerLicenseRate, CutoffDays
FROM License
WHERE 
	RowNumber = 1
	*/
	
--========== 09-Sep-2016 ===============================

ALTER VIEW [dbo].[VWOrgUserLatestStatus]
AS
WITH PS AS (
SELECT Row_Number() OVER (partition by OrganizationId, UserId order by EffectiveDate Desc) AS RowNumber,
OrgUserStatusId, OrganizationId, UserId, UserStatusId, EffectiveDate,EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate,Remarks
FROM OrgUserStatus
WHERE DeletedDate IS NULL)
SELECT RowNumber,
OrgUserStatusId, OrganizationId, UserId, UserStatusId, EffectiveDate, EffectiveToDate
,CreatedBy, CreatedDate, UpdatedBy, UpdatedDate, DeletedBy, DeletedDate, Remarks
FROM PS
WHERE RowNumber = 1;

--==========
ALTER VIEW [dbo].[VWPlayerLicenseCurrent]
AS
SELECT P.PlayerLicenseId, P.LicenseTypeId, P.UserId, P.PlayerLicenseName, 
	PD.PlayerLicenseDtlId, PD.LicensePrice, PD.Remarks, PD.PaidDate, PD.IsUsedAsTrial,PD.EffectiveFromDate, PD.EffectiveToDate
FROM 
	[dbo].[PlayerLicense] P WITH (NOLOCK)
INNER JOIN
	[dbo].[PlayerLicenseDtl] PD WITH (NOLOCK)
	ON P.PlayerLicenseId = PD.PlayerLicenseId
WHERE
	GETUTCDATE() BETWEEN PD.EffectiveFromDate  AND ISNULL(PD.EffectiveToDate,GETUTCDATE());

--==========

ALTER VIEW [dbo].[VWOrgLicenseForPlayer]
AS
SELECT OL.OrgLicenseId, OL.OrganizationId, OL.LicenseTypeId, OL.LicenseSubTypeId
	,OLP.OrgLicenseForPlayerId, OLP.UserId, OLP.Remarks, OLP.EffectiveFromDate, OLP.EffectiveToDate
FROM 
	[dbo].[OrgLicense] OL WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
	ON OL.OrgLicenseId = OLP.OrgLicenseId
WHERE
	GETUTCDATE() BETWEEN OLP.EffectiveFromDate  AND ISNULL(OLP.EffectiveToDate,GETUTCDATE()) 
	
--=============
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
	AND GETUTCDATE()  BETWEEN VL.EffectiveFromDate  AND ISNULL(VL.EffectiveToDate, GETUTCDATE())
WHERE
	GETUTCDATE()  BETWEEN PLO.EffectiveFromDate  AND ISNULL(PLO.EffectiveToDate, GETUTCDATE())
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
	AND GETUTCDATE() BETWEEN VL.EffectiveFromDate AND ISNULL(VL.EffectiveToDate, GETUTCDATE()) 
WHERE 
	GETUTCDATE()  BETWEEN OLP.EffectiveFromDate AND ISNULL(OLP.EffectiveToDate, GETUTCDATE())

--==========
-- count the total Player license for the OrgLicense
ALTER VIEW [dbo].[VWTotalOrgPlayerLicense]
AS
SELECT OrgLicenseId, SUM(ISNULL(NumberOfPlayerLicense,0)) TotalPlayerLicense
FROM
	[dbo].[OrgLicenseDtl] WITH (NOLOCK)
WHERE
	GETUTCDATE() BETWEEN EffectiveFromDate AND ISNULL(EffectiveToDate,GETUTCDATE()) 
GROUP BY OrgLicenseId

--============
-- count the Total Player License used FROM OrgLicense
ALTER VIEW [dbo].[VWTotalOrgPlayerLicenseUsed]
AS
SELECT OrgLicenseId, COUNT(OrgLicenseForPlayerId) AS TotalUsedLicense
FROM
	[dbo].[OrgLicenseForPlayer] WITH (NOLOCK)
WHERE
	GETUTCDATE()  BETWEEN EffectiveFromDate AND ISNULL(EffectiveToDate,GETUTCDATE()) 
GROUP BY OrgLicenseId
	
	