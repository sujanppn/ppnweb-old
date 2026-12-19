/*THIS PROCEDURE IS USED TO List orgLicenseAdvance which are ready to Implement as current License
@Created By: Manoj Kumar Shrestha
Created Date: 30-May-2019
Test: 
EXEC  [dbo].[Lc.OrgLicenseAdvance.TobeImplement] 
*/

/*
Updated By: 
Change Log Date: 
Desc: 
*/


ALTER PROCEDURE [dbo].[Lc.OrgLicenseAdvance.TobeImplement]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = GETUTCDATE();
	
	
	SELECT OrgLicenseAdvanceId AS Id, OrgLicenseId, 'OrgLicenseAdvance' AS ForPurpose
	FROM 
		OrgLicenseAdvance
	WHERE
		EffectiveDate <= @CurDate
		AND ISNULL(IsImplemented,0) = 0;

END;