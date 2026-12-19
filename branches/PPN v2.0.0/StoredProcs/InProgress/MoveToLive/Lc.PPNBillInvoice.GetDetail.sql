
/* To get Detail of bill 
Created by:      Manoj Kumar Shrestha
Created Date:    25-Aug-2016
Desc:            To Get Data From [dbo].[PPNBill] , PPNBillDtl
Test: 
EXEC [dbo].[Lc.PPNBillInvoice.GetDetail]
	@PPNBillId = 0
	,@RequestingUserId = 0
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE  [dbo].[Lc.PPNBillInvoice.GetDetail]
(
	@PPNBillId	INT
	, @RequestingUserId INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT ItemName,Quantity,  Rate, TotalMonth, TotalAmt
	FROM
	(SELECT PBD.ItemName AS ItemName, PBD.Quantity AS Quantity, PBD.Rate AS Rate
		, PBD.TotalMonth AS TotalMonth, PBD.TotalAmt AS TotalAmt
	FROM
		[dbo].[PPNBillDtl] PBD WITH (NOLOCK)
	INNER JOIN
		[dbo].[PPNBill] PB WITH (NOLOCK)
		ON PBD.PPNBillId = PB.PPNBillId
	WHERE
		PB.PPNBillId = @PPNBillId
	UNION ALL
	SELECT 'TAX' AS ItemName, 0 AS Quantity, 0.00 AS Rate
		, 0 AS TotalMonth, PB.VatAmount AS TotalAmt
	FROM 
		[dbo].[PPNBill] PB WITH (NOLOCK)
	WHERE
		PB.PPNBillId = @PPNBillId) a
END;