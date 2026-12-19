
/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Jun-2016
Desc:            get data from [dbo].[LicenseType] , LicenseSubType, LicenseTypeDtl
Test: 
EXEC [dbo].[sp.EventCoach.Update]
@EditionCategoryId = 2


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[sp.PlayerLicense.GetList]
(
	@UserId			INT
	,@RequestingUserId		INT
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	SELECT PlayerLicenseId, LicenseTypeId, UserId, PlayerLicenseName, 
	PlayerLicenseDtlId, LicensePrice, Remarks, PaidDate, IsUsedAsTrial,EffectiveFromDate, EffectiveToDate
	FROM
		VWPlayerLicense
	WHERE
		UserId = @UserId;
		


END;