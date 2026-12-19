--===== 31-May-2017 =========
ALTER VIEW [dbo].[VWLicense]
AS
WITH License AS
(SELECT ROW_NUMBER() OVER (PARTITION BY LD.LicenseTypeId ORDER BY LD.EffectiveDate DESC) AS RowNumber,
	L.LicenseTypeId, L.EditionCategoryId, L.LicenseTypeName, L.LookupName AS LicenseTypeLookUp, L.LicenseDescription, L.CssClass, L.IsActive,
	LD.LicenseTypeDtlId, LD.BasePrice, LD.PricePerAdditionTeam,LD.PricePerAdditionPlayer, LD.MaxPlayerAllowed,LD.IsDiscountPercent, LD.DiscountValue
	, LD.EffectiveDate, LD.Remarks, LD.PlayerLicenseRate, LD.CutoffDays
FROM 
	[dbo].[LicenseType] L WITH (NOLOCK)
INNER JOIN
	[dbo].[LicenseTypeDtl] LD WITH (NOLOCK)
	ON L.LicenseTypeId = LD.LicenseTypeId
WHERE
	CAST(GETUTCDATE() AS DATE) >= CAST(LD.EffectiveDate AS DATE)
)
SELECT LicenseTypeId, EditionCategoryId, LicenseTypeName, LicenseTypeLookUp, LicenseDescription, CssClass, IsActive,
	
	LicenseTypeDtlId, BasePrice, PricePerAdditionTeam, PricePerAdditionPlayer, MaxPlayerAllowed,IsDiscountPercent, DiscountValue
	,  EffectiveDate, Remarks,PlayerLicenseRate, CutoffDays
FROM License
WHERE 
	RowNumber = 1

--==============

ALTER VIEW [dbo].[VWOrgLicense]
AS
WITH OL
AS
(SELECT 
	ROW_NUMBER() OVER (PARTITION BY O.OrgLicenseId ORDER BY OD.EffectiveFromDate DESC) AS RowNUmber
	,O.OrgLicenseId, O.LicenseTypeId, O.OrganizationId, O.IsEnterPrise
	,OD.OrgLicenseDtlId, OD.NumberOfTeams, OD.NumberOfPlayerLicense, OD.NumberOfPlayers, OD.LicensePrice, OD.Remarks
	, OD.IsUsedAsTrial,OD.EffectiveFromDate, OD.EffectiveToDate, OD.CutoffDays
	,OD.IsNextBillGenerated, OD.IsActive
FROM 
	[dbo].[OrgLicense] O WITH (NOLOCK)
INNER JOIN
	[dbo].[OrgLicenseDtl] OD WITH (NOLOCK)
	ON O.OrgLicenseId = OD.OrgLicenseId
)
SELECT OrgLicenseId, LicenseTypeId, OrganizationId, IsEnterPrise
	,OrgLicenseDtlId, NumberOfTeams, NumberOfPlayerLicense, NumberOfPlayers, LicensePrice, Remarks
	, IsUsedAsTrial,EffectiveFromDate, EffectiveToDate, CutoffDays
	,IsNextBillGenerated,IsActive
FROM OL
WHERE	
	OL.RowNUmber = 1


