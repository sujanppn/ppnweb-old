
ALTER VIEW [dbo].[VWIntroductoryLicenseFee] AS
WITH Tmp_license AS
(SELECT
    ROW_NUMBER() OVER(PARTITION BY OL.OrgLicenseId ORDER BY  LTD.EffectiveDate DESC) AS RowNumber
    , OL.OrgLicenseId, LTD.PricePerAdditionPlayer AS MonthlyFeePerPlayer, LTD.YearlyFeePerPlayer 
	,LTD.EffectiveDate, LTD.IntroductoryMonthlyFee, LTD.IntroductoryYearlyFee,LTD.PlayerMonthlyFee, LTD.PlayerYearlyFee
FROM	   
    OrgLicense OL
INNER JOIN  
    LicenseTypeDtl LTD
    ON LTD.EffectiveDate <= OL.CreatedDate
INNER JOIN
	LicenseType LT
	ON LTD.LicenseTypeId = LT.LicenseTypeId
WHERE 
    OL.HasIntroductoryPlan = 1
    AND LT.LookupName = 'premium'
)
SELECT * FROM Tmp_license
WHERE RowNumber = 1