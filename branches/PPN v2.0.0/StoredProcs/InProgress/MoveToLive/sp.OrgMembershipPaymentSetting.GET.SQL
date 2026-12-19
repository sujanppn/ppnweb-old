/*
@Created By: Manoj Kumar Shrestha
Created Date: 29-Jan-2019
TABLES : OrgMembershipPaymentSetting
Test: 


EXEC [dbo].[sp.OrgMembershipPaymentSetting.GET]
	@OrganizationId		 = 29
	,@RequestingUserId = null

*/

/*
Updated By:
Change Log Date: 
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipPaymentSetting.GET]
(
	@OrganizationId			INT = NULL
	,@RequestingUserId		INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	SELECT OrgMembershipPaymentSettingId, OrganizationId, EnableAutoPayment, EnableMultipleMembership 
	FROM
		OrgMembershipPaymentSetting
	WHERE
		OrganizationId = @OrganizationId;
END;