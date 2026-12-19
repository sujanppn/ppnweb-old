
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

CREATE PROCEDURE [dbo].[Lc.MonthlyExceedBill.OrgLicense.Get]
(
	@CheckDate		DATE  --
	,@OrgLicenseId	INT
	,@RequestingUserId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @OrganizationId INT , @ActivePlayers INT, @LicenseTypeId INT, @LicenseSubTypeId INT
	DECLARE @NumberOfPlayers INT
	--DECLARE @EffectiveFROMDate DATE, @EffectiveToDate DATE
	DECLARE @ExceedPlayers INT
	DECLARE @PlayerRate MONEY;
	DECLARE @MonthLastdate DATE;
	
	--== GET THE MONTH LAST DATE
	--SET @MonthLastdate = EOMONTH(@MonthDate);
	
	--===
	SELECT @NumberOfPlayers = NumberOfPlayers
		--, @EffectiveFromDate = CAST(EffectiveFromDate AS DATE)
		--, @EffectiveToDate = CAST(EffectiveToDate AS DATE)
	FROM 
		[dbo].[OrgLicenseDtl] WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId
		AND @CheckDate BETWEEN CAST(EffectiveFromDate AS DATE) AND CAST(EffectiveToDate AS DATE)
			
	-- SELECTING Organization, LicenseType, LicenseSubType
	SELECT @OrganizationId = OrganizationId, @LicenseTypeId = LicenseTypeId, @LicenseSubTypeId = LicenseSubTypeId
	FROM
		[dbo].[OrgLicense] WITH (NOLOCK)
	WHERE
		OrgLicenseId = @OrgLicenseId;
		
	--=== Active player in the give date =====
	SET @ActivePlayers = [dbo].[Fn.ActivePlayer.count] (@OrganizationId, @CheckDate)
	
	
	CREATE TABLE #Tmp_Bill (ExceedPlayers INT, PlayerRate MONEY, TotalCharge MONEY)
	
	-- IF Organization Active Player is greater than the Number of Players in License then create the bill
	IF @ActivePlayers > @NumberOfPlayers
	BEGIN
		SET @ExceedPlayers = @ActivePlayers - @NumberOfPlayers;
		
		SELECT @PlayerRate = PricePerAdditionPlayer
		FROM
			[dbo].[LicenseTypeDtl]
		WHERE
			LicenseTypeId = @LicenseTypeId
			AND LicenseSubTypeId = @LicenseSubTypeId
			AND EffectiveDate = (SELECT  Max(EffectiveDate) FROM [dbo].[LicenseTypeDtl]
									WHERE 
										LicenseTypeId = @LicenseTypeId
										AND LicenseSubTypeId = @LicenseSubTypeId
										AND EffectiveDate <= @CheckDate)
			
		INSERT INTO #Tmp_Bill
		VALUES( @ExceedPlayers, @PlayerRate, (@ExceedPlayers * @PlayerRate))
			
		SELECT ExceedPlayers, PlayerRate,TotalCharge FROM #Tmp_Bill 
	END;
	ELSE
		SELECT ExceedPlayers, PlayerRate,TotalCharge FROM #Tmp_Bill WHERE 1 = 0 
		
		
	DROP TABLE #Tmp_Bill 	

	
END;

