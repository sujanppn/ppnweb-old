
/*THIS PROCEDURE IS USED TO List orgLicense which are ready to generate bill for next period
@Created By: Manoj Kumar Shrestha
Created Date: 19-Aug-2016
Test: 
EXEC  [dbo].[Lc.OrgLicense.TobeRenewed] 
*/

/*
Updated By: 
Change Log Date: 19-Feb-2018
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.OrgLicense.TobeRenewed]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	
	SELECT OrgLicenseId AS Id , 'OrgLicense' AS ForPurpose
	FROM
		VWOrgLicenseWithLastBill VOL
	WHERE
		ISNULL(IsNextBillGenerated,0) <> 1
		AND CancelledDate IS NULL
		AND VOL.InactivatedDate IS NULL
		AND (@CurDateTime BETWEEN DATEADD(DD,-5,VOL.BillToDate) AND VOL.BillToDate
			OR @CurDateTime >  VOL.BillToDate OR VOL.BillToDate IS NULL);
		

END;