
/* THIS PROCEDURE IS USED TO check User License
Created by:      Manoj Kumar Shrestha
Created Date:    25-Jul-2016
Desc:            get data from PlayerLicense
Test: 
EXEC [dbo].[LC.PlayerLicense.Check]
	@RequestingUserId	 = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[LC.PlayerLicense.Check]
(
	@RequestingUserId	INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = CAST(GETUTCDATE() AS DATE);
	--DECLARE @TotalRecords INT = 0;
	DECLARE @UserType VARCHAR(4);
	
	-- CHECK USER IS COACH OR PLAYER
	SELECT @UserType = EC.ShortName
	FROM
		[dbo].[UserInfo] UI WITH (NOLOCK)
	INNER JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE
		UI.UserId = @RequestingUserId
		AND UI.DeletedDate IS NULL;
	
	--============= FOR Player ==============
	IF @UserType = 'PL' 
	BEGIN
		SELECT VPL.PlayerLicenseId, VPL.LicenseTypeId, VPL.PlayerLicenseName, VPL.Remarks, VPL.IsUsedAsTrial
			,VPL.EffectiveFromDate AS LicenseEffectiveFromDate, VPL.EffectiveToDate AS LicenseEffectiveToDate
			,LT.LicenseTypeName, LT.LookUpName LicenseTypeLookupName
			,PLO.PlayerLicenseForOrgId, PLO.OrganizationId, PLO.Remarks
			,PLO.EffectiveFromDate AS OrgEffectiveFromDate, PLO.EffectiveToDate AS OrgEffectiveToDate
			,OI.OrganizationName
		FROM
			VWPlayerLicenseCurrent VPL
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON VPL.LicenseTypeId = LT.LicenseTypeId
		LEFT JOIN
			[dbo].[PlayerLicenseForOrg] PLO WITH (NOLOCK)
			ON VPL.PlayerLicenseId = PLO.PlayerLicenseId
			AND @CurDate BETWEEN PLO.EffectiveFromDate AND PLO.EffectiveToDate
		LEFT JOIN
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON PLO.OrganizationId = OI.OrganizationId 
		WHERE
			VPL.UserId = @RequestingUserId	
			
	
	END;
	
	
	

END;
	