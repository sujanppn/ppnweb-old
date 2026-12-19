
/* GET THE Current License of Organization
Created by:      Manoj Kumar Shrestha
Created Date:    22-Aug-2017
Desc:            To Get Data From [dbo].[OrgLicense], LicenseType, OrgLicenseBill
Test: 
EXEC [dbo].[Lc.OrgLicenseBill.Cancel]
	@OrgLicenseBillId = 17
	,@RequestingUserId = 0
	,@IsSystemRequest = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.OrgLicenseBill.Cancel]
(
	@OrgLicenseBillId INT = 0
	,@RequestingUserId INT = 0
	,@IsSystemRequest BIT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	BEGIN TRANSACTION BillCancel
		
	DELETE FROM [dbo].[OrgLicensePaymentDtl] WHERE OrgLicenseBillId = @OrgLicenseBillId
	
	DELETE FROM 
END;