
/* THIS PROCEDURE IS USED TO get PlayerLicense Bills Payment list
Created by:      Manoj Kumar Shrestha
Created Date:    05-Aug-2016
Desc:            get data from  PlayerLicenseBill, LicensePayment
Test: 
EXEC [dbo].[Lc.PlayerLicenseBillPayment.Get]
	@OrganizationId = 2
	,@RequestingUserId	 = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.PlayerLicenseBillPayment.Get]
(
	@PlayerLicenseBillId	INT = 0
	,@RequestingUserId	INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalAmount MONEY, @TotalPaidAmt MONEY,@RemainingAmt MONEY;
	
	
	-- TOTAL Bill Amount
	SELECT @TotalAmount = TotalLicensePrice
	FROM
		[dbo].[PlayerLicenseBill] WITH (NOLOCK)
	WHERE
		PlayerLicenseBillId = @PlayerLicenseBillId;
	
	-- Selecting bill paid List
	SELECT LP.LicensePaymentId, LP.PaidDate, LP.PaidAmt, LP.PaidBy, (UI.FirstName + ' ' + UI.LastName) As PayerName ,LP.Remarks
	FROM
		[dbo].[LicensePayment] LP WITH (NOLOCK)
	LEFT JOIN
		[dbo].[UserInfo] UI WITH (NOLOCK)
		ON LP.PaidBy = UI.UserId
	WHERE
		LP.PlayerLicenseBillId = @PlayerLicenseBillId
	ORDER BY PaidDate;
	
	SELECT @TotalPaidAmt = SUM(PaidAmt)
	FROM
		[dbo].[LicensePayment] LP WITH (NOLOCK)
	WHERE
		LP.PlayerLicenseBillId = @PlayerLicenseBillId;;
		
	SET @RemainingAmt = @TotalAmount - @TotalPaidAmt
	
	SELECT @RemainingAmt AS RemainingAmt;
	
END;