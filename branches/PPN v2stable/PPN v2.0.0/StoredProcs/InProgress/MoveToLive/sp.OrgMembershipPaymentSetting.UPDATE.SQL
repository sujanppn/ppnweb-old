
/*TO ENABLE/DISABLE THE AUTOPAYMENT FOR OrgMembership
@Created By: Manoj Kumar Shrestha
Created Date: 29-Jan-2019
Test: 


EXEC [dbo].[sp.OrgMembershipPaymentSetting.UPDATE]
	@OrganizationId		 = 29
	, @EnableAutoPayment  = 1
	,@RequestingUserId = null

*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 06-Mar-2019
Desc: EnableMultipleMembership parameter added
*/

ALTER PROCEDURE [dbo].[sp.OrgMembershipPaymentSetting.UPDATE]
(
	@OrganizationId			INT = NULL
	,@EnableAutoPayment		BIT = NULL
	,@EnableMultipleMembership BIT = NULL
	,@RequestingUserId		INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @MsgType VARCHAR(10) = 'OK',@MsgText VARCHAR(200)='OK'
	
	IF ISNULL(@OrganizationId,0) =0
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Please choose the Organization';
		SELECT @MsgType AS MsgType, @MsgText AS MsgText
		RETURN;
	END;
	
	IF EXISTS (SELECT 1 FROM OrgMembershipPaymentSetting WHERE OrganizationId = @OrganizationId)
	BEGIN
		UPDATE	
			OrgMembershipPaymentSetting
		SET 
			EnableAutoPayment = @EnableAutoPayment
			,EnableMultipleMembership = @EnableMultipleMembership
		WHERE 
			OrganizationId = @OrganizationId
	END;
	ELSE
	BEGIN
		INSERT INTO OrgMembershipPaymentSetting
		(OrganizationId, EnableAutoPayment,EnableMultipleMembership)
		VALUES
		(@OrganizationId, @EnableAutoPayment,@EnableMultipleMembership);
	END;
	SELECT @MsgType AS MsgType, @MsgText AS MsgText
END;