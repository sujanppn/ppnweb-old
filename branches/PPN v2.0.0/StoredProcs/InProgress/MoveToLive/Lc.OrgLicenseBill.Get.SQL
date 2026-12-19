
/*THIS FUNCTION IS USED TO COUNT THE ACTIVE PLAYERS IN ORGANIZATION ON GIVEN DATE
@Created By: Manoj Kumar Shrestha
Created Date: 27-Jul-2016
Test: 
SELECT  [dbo].[Fn.ActivePlayer.count] (18, '6/30/2016')

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

CREATE PROCEDURE [dbo].[Lc.OrgLicenseBill.Get]
(
	@OrgLicenseId	INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @EffectiveDate DATE, @OrganizationId INT, @LicenseTypeId INT, @LicenseSubTypeId INT
	DECLARE @BasePrice MONEY, @TeamRate MONEY, @PlayerRate MONEY, @PlayerLicenseRate MONEY
	DECLARE @MaxPlayerAllowed INT;
	DECLARE NumberOfTeams INT, @NumberOfPlayers INT, @NumberOfPlayerLicense INT
	
	
	
	--====== get effective date for billing, LicenseType
	SELECT @EffectiveDate = CAST(EffectiveToDate AS DATE) + 1
		, @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId, @LicenseSubTypeId = LicenseSubTypeId
	FROM 
		VWActiveOrgLicenseEffectiveDate
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	--====== find out rate of license =====
	SELECT @BasePrice = BasePrice, @TeamRate = PricePerAdditionTeam, @PlayerRate= PricePerAdditionPlayer
	, @MaxPlayerAllowed = MaxPlayerAllowed, @PlayerLicenseRate = PlayerLicenseRate 
	FROM
		VWLicense
	WHERE 
		LicenseTypeId = @LicenseTypeId
		AND LiceseSubTypeId = @LicenseSubTypeId
		
	--==== find out Number of players
	SELECT @NumberOfTeams = NumberOfTeams
		, @NumberOfPlayerLicense = NumberOfPlayerLicense, @NumberOfPlayers = NumberOfPlayers
	FROM 
		VWOrgLicense
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	CREATE TABLE #Tmp_Bill (NumberOfTeams INT, NumberOfPlayerLicense INT, NumberOfPlayers INT,BasePrice MONEY, TeamRate MONEY
	,PlayerRate MONEY, PlayerLicenseRate MONEY, MaxPlayerAllowed INT)
		
	
	
END;
	
	