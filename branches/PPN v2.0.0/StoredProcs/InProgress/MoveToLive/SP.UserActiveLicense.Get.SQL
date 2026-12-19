--=====USER ACTIVE LICENSE

/*THIS PROCEDURE IS USED TO GET USER ACTIVE LICENSE
@Created By: Manoj Kumar Shrestha
Created Date: 19-May-2017
Test: 

EXEC [dbo].[SP.UserActiveLicense.Get]
	@UserId = 335

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[SP.UserActiveLicense.Get]
(
	@UserId		INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATETIME = GETUTCDATE();
	
	CREATE TABLE
	#Tmp_ActiveLicense
	(LicenseId INT, UserId INT, LicenseTypeId INT, PlayerUsedforOrgLicenseId INT, OrganizationId INT
	,Remarks VARCHAR(1000), IsOwnedByOrg BIT, IsLicenseActive BIT, LicenseExpireDate DATETIME);
	
	INSERT INTO #Tmp_ActiveLicense
	(LicenseId, UserId,LicenseTypeId,PlayerUsedforOrgLicenseId,OrganizationId
	,Remarks, IsOwnedByOrg, IsLicenseActive,LicenseExpireDate)
	SELECT PL.PlayerLicenseId AS LicenseId, PL.UserId As UserId, PL.LicenseTypeId As LicenseTypeId
	, PLO.PlayerLicenseForOrgId AS PlayerOrgLicenseId
	, PLO.OrganizationId AS OrganizationId
	, PLO.Remarks
	, CAST(0 AS BIT) IsOwnedByOrg
	, CAST((CASE WHEN VL.PlayerLicenseId IS NOT NULL THEN 1 ELSE 0 END) AS BIT) AS IsLicenseActive
	, VL.EffectiveToDate AS LicenseExpireDate
	FROM
		[dbo].[PlayerLicense] PL WITH (NOLOCK)
	INNER JOIN
		[VWPlayerLicense] VL
		ON PL.PlayerLicenseId = VL.PlayerLicenseId
	LEFT JOIN
		[dbo].[PlayerLicenseForOrg] PLO WITH (NOLOCK)
		ON PL.PlayerLicenseId = PLO.PlayerLicenseId
		AND @CurDate <= ISNULL(PLO.EffectiveToDate, @CurDate)
	WHERE
		@CurDate <= ISNULL(VL.EffectiveToDate, @CurDate);
		
	INSERT INTO #Tmp_ActiveLicense
	(LicenseId, UserId,LicenseTypeId,PlayerUsedforOrgLicenseId,OrganizationId
	,Remarks, IsOwnedByOrg, IsLicenseActive,LicenseExpireDate)
	SELECT OL.OrgLicenseId AS LicenseId, OLP.UserId As UserId, OL.LicenseTypeId As LicenseTypeId
		,OLP.OrgLicenseForPlayerId AS PlayerOrgLicenseId, OL.OrganizationId As OrganizationId, OLP.Remarks, CAST(1 AS BIT) IsOwnedByOrg
		, CAST((CASE WHEN VL.OrgLicenseId IS NOT NULL THEN 1 ELSE 0 END) AS BIT) AS IsLicenseActive, VL.EffectiveToDate AS LicenseExpireDate
		FROM 
			[dbo].[OrgLicense] OL WITH (NOLOCK)
		INNER JOIN
			[VWOrgLicense] VL
			ON OL.OrgLicenseId = VL.OrgLicenseId			
		INNER JOIN
			[dbo].[OrgLicenseForPlayer] OLP WITH (NOLOCK)
			ON OL.OrgLicenseId = OLP.OrgLicenseId
		WHERE 
			@CurDate <=  ISNULL(VL.EffectiveToDate, @CurDate) 
			AND @CurDate <=  ISNULL(OLP.EffectiveToDate, @CurDate)
	
		
	SELECT TOP 1 * FROM #Tmp_ActiveLicense
	ORDER BY LicenseExpireDate;
	
END;



