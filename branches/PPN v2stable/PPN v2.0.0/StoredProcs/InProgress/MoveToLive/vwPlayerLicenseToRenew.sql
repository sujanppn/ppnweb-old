
ALTER VIEW  vwPlayerLicenseToRenew
AS
SELECT PL.[PlayerLicenseId],
	  ISNULL([PaymentFrequency], 'Monthly') AS [paymentFrequency],
	  PLB.IsNextBillGenerated,
	  ISNULL([UpdatedDate], PL.[CreatedDate]) AS  [IssuedDate],
	  CASE
		 WHEN ISNULL([PaymentFrequency], 'Monthly') = 'Monthly'
		 THEN DATEADD(Day, -1, DATEADD(Month, 1, ISNULL([UpdatedDate], PL.[CreatedDate])))
		 ELSE DATEADD(Day, -1, DATEADD(Year, 1, ISNULL([UpdatedDate], PL.[CreatedDate])))
		 END AS                               [ExpiryDate]
FROM [PlayerLicense] as PL
INNER JOIN PlayerLicenseBill  as PLB on PL.PlayerLicenseId = PLB.PlayerLicenseId

