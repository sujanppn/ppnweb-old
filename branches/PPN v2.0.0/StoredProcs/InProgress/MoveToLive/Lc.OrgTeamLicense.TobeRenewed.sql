
 
/*THIS PROCEDURE IS USED TO List orgLicense which are ready to generate bill for next period
@Created By: Amrit Nepal
Created Date: 03-Sep-2020
Test: 
EXEC  [dbo].[Lc.OrgTeamLicense.TobeRenewed] 
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.OrgTeamLicense.TobeRenewed] 
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDateTime DATETIME = GETUTCDATE();
	
	SELECT TeamLicenseDetailId, 'TeamLicense' AS ForPurpose
	FROM
		[VWOrgTeamLicenseWithLastBill] VOL
	WHERE
		ISNULL(IsNextBillGenerated,0) <> 1
		AND CancelledDate IS NULL
		AND VOL.InactivatedDate IS NULL
		AND ISNULL(IsTeamLicenseDetailDeleted,0) <> 1
		AND (@CurDateTime BETWEEN DATEADD(DD,-5,VOL.BillToDate) AND VOL.BillToDate
			OR @CurDateTime >  VOL.BillToDate OR VOL.BillToDate IS NULL);
		

END;