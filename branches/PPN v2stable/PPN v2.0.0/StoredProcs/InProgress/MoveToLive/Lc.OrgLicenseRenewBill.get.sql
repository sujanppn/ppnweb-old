
/* THIS PROCEDURE IS USED to get OrgLicense Bill
@Created By: Manoj Kumar Shrestha
Created Date: 01-Aug-2016 

Test: 
Exec  [dbo].[Lc.OrgLicenseRenewBill.get]
	@OrganizationId	= 2
	,@RequestingUserId = NULL

*/
/*	
@Updated By : 
Updated Date : 
Changed Remarks : 
*/

CREATE PROCEDURE [dbo].[Lc.OrgLicenseRenewBill.get]
(
	@OrganizationId		INT
	,@RequestingUserId	INT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT OrgLicenseId, NumberOfTeams, TeamRate, NumberOfPlayers, PlayerRate, NumberOfPlayerLicense, PlayerLicenseRate, TotalMonth
		, EffectiveFromDate, EffectiveToDate, TotalLicensePrice, Remarks
	FROM
		[dbo].[OrgLicenseBill] WITH (NOLOCK)
	WHERE
		IsProceedForPayment IS NULL;
	
	
END;