
/* THIS PROCEDURE IS USED TO GET ALL LICENSE INFORMATION
Created by:      Manoj Kumar Shrestha
Created Date:    29-Jun-2016
Desc:            get data from [dbo].[LicenseType] , LicenseSubType, LicenseTypeDtl
Test: 
EXEC [dbo].[sp.LicenseType.Get]
@UserType = 'Coach'
,@Organizationid = 446

SELECT * FROM LicenseType
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/


ALTER PROCEDURE [dbo].[sp.LicenseType.Get]
(
	--@EditionCategoryId	INT
	@UserType		VARCHAR(20)
	,@OrganizationId	INT = NULL
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @EditionCategoryId	INT,@CurDate DATE = GETUTCDATE(), @CreatedDate DATETIME;
	DECLARE @HasIntroductoryPlan BIT,@IntroductoryPlanCancelDate DATETIME, @MonthlyFeePerPlayer NUMERIC(12,2)
	   ,@YearlyFeePerPlayer NUMERIC(12,2), @IntroductoryMonthlyFee NUMERIC(12,2),@IntroductoryYearlyFee NUMERIC(12,2)
	   ,@OrgLicenseId INT, @LicenseTypeId INT
	
	-- SELECTING EditionCategory
	IF @UserType = 'coach' 
		SELECT @EditionCategoryId = EditionCategoryId 
		FROM 
			[dbo].[EditionCategory] WITH (NOLOCK) 
		WHERE 
			ShortName = 'CO'
			AND DeletedDate IS NULL;
	ELSE IF @UserType = 'player' 
		SELECT @EditionCategoryId = EditionCategoryId 
		FROM 
			[dbo].[EditionCategory] WITH (NOLOCK) 
		WHERE 
			ShortName = 'PL'
			AND DeletedDate IS NULL;
	ELSE
		SET @EditionCategoryId = 0;
		
		
	-- IF Organization has already purchased the License as trial , downgraded to basic and again license purchase case
	IF ISNULL(@OrganizationId,0) <> 0 
	BEGIN
		SELECT @HasIntroductoryPlan = HasIntroductoryPlan, @IntroductoryPlanCancelDate = IntroductoryPlanCancelDate
			, @OrgLicenseId = OrgLicenseId, @CreatedDate = CreatedDate
		FROM
			OrgLicense
		WHERE 
			OrganizationId = @OrganizationId;
			
		--===========
		IF @HasIntroductoryPlan = 1 AND @CurDate <=  CAST(ISNULL(@IntroductoryPlanCancelDate,@CurDate) AS DATE)
		BEGIN
			SELECT @IntroductoryMonthlyFee = IntroductoryMonthlyFee , @IntroductoryYearlyFee = IntroductoryYearlyFee
				,@MonthlyFeePerPlayer = PlayerMonthlyFee, @YearlyFeePerPlayer = YearlyFeePerPlayer
			FROM
				LicenseTypeDtl 
			WHERE
				LicenseTypeId = (SELECT LicenseTypeId FROM LicenseType WHERE LookUpName = 'premium')  
				AND EffectiveDate <=  @CreatedDate;
				
			SELECT LT.LicenseTypeId, LT.EditionCategoryId, LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription,@HasIntroductoryPlan AS IsIntroductory
				,EC.EditionCategoryName, EC.ShortName, @MonthlyFeePerPlayer AS MonthlyFeePerPlayer, @YearlyFeePerPlayer AS YearlyFeePerPlayer
				, LT.EffectiveDate, @IntroductoryMonthlyFee AS IntroductoryMonthlyFee, @IntroductoryYearlyFee AS IntroductoryYearlyFee
			--INTO #Tmp_LicenseType
			FROM
				VWLicenseType LT WITH (NOLOCK)
			INNER JOIN
				[dbo].[EditionCategory] EC WITH (NOLOCK)
				ON LT.EditionCategoryId = EC.EditionCategoryId
			
			WHERE
				ISNULL(EC.EditionCategoryId,0) = CASE WHEN @EditionCategoryId = 0 THEN ISNULL(EC.EditionCategoryId,0) ELSE @EditionCategoryId END
				AND LT.LookupName <> CASE WHEN @EditionCategoryId = 0 THEN '' ELSE 'enterprise' END
				AND EC.DeletedDate IS NULL
				AND ISNULL(LT.IsFree,0) <> 1	
		END;
		ELSE
		BEGIN
			SELECT LT.LicenseTypeId, LT.EditionCategoryId, LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription, LT.IsIntroductory
				,EC.EditionCategoryName, EC.ShortName, LT.MonthlyFeePerPlayer, LT.YearlyFeePerPlayer, LT.EffectiveDate, LT.IntroductoryMonthlyFee, LT.IntroductoryYearlyFee
			--INTO #Tmp_LicenseType
			FROM
				VWLicenseType LT WITH (NOLOCK)
			INNER JOIN
				[dbo].[EditionCategory] EC WITH (NOLOCK)
				ON LT.EditionCategoryId = EC.EditionCategoryId
			WHERE
				ISNULL(EC.EditionCategoryId,0) = CASE WHEN @EditionCategoryId = 0 THEN ISNULL(EC.EditionCategoryId,0) ELSE @EditionCategoryId END
				AND LT.LookupName <> CASE WHEN @EditionCategoryId = 0 THEN '' ELSE 'enterprise' END
				AND EC.DeletedDate IS NULL
				AND ISNULL(LT.IsFree,0) <> 1
		END;
	
	END;
	ELSE
	BEGIN
		
		--====== SELECTING License Type
		SELECT LT.LicenseTypeId, LT.EditionCategoryId, LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription, LT.IsIntroductory
			,EC.EditionCategoryName, EC.ShortName, LT.MonthlyFeePerPlayer, LT.YearlyFeePerPlayer, LT.EffectiveDate, LT.IntroductoryMonthlyFee, LT.IntroductoryYearlyFee
		--INTO #Tmp_LicenseType
		FROM
			VWLicenseType LT WITH (NOLOCK)
		INNER JOIN
			[dbo].[EditionCategory] EC WITH (NOLOCK)
			ON LT.EditionCategoryId = EC.EditionCategoryId
		WHERE
			ISNULL(EC.EditionCategoryId,0) = CASE WHEN @EditionCategoryId = 0 THEN ISNULL(EC.EditionCategoryId,0) ELSE @EditionCategoryId END
			AND LT.LookupName <> CASE WHEN @EditionCategoryId = 0 THEN '' ELSE 'enterprise' END
			AND EC.DeletedDate IS NULL
			AND ISNULL(LT.IsFree,0) <> 1
	END;
		
	--SELECT * FROM #Tmp_LicenseType
		
	
END;

