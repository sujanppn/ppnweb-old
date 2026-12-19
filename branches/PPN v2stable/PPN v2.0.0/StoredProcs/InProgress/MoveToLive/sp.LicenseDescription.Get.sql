


/* THIS PROCEDURE IS USED TO GET ALL LICENSE INFORMATION
Created by:      Manoj Kumar Shrestha
Created Date:    29-Jun-2016
Desc:            get data from [dbo].[LicenseType] , LicenseSubType, LicenseTypeDtl
Test: 
EXEC [dbo].[sp.LicenseDescription.Get]
@UserType = 'coach'


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.LicenseDescription.Get]
(
	--@EditionCategoryId	INT
	@UserType		VARCHAR(20) 
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @EditionCategoryId	INT;
	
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
		
		
	--====== SELECTING License Type
	SELECT LT.LicenseTypeId, LT.EditionCategoryId, LT.LicenseTypeName, LT.LookupName, LT.LicenseDescription,LT.IsFree
		,EC.EditionCategoryName, EC.ShortName
	INTO #Tmp_LicenseType
	FROM
		[dbo].[LicenseType] LT WITH (NOLOCK)
	INNER JOIN
		[dbo].[EditionCategory] EC WITH (NOLOCK)
		ON LT.EditionCategoryId = EC.EditionCategoryId
	WHERE
		EC.EditionCategoryId = @EditionCategoryId
		AND EC.DeletedDate IS NULL
		
	SELECT * FROM #Tmp_LicenseType
		
	--===== License Sub Type List Only for 'Coach'
	IF @UserType = 'coach' 
	BEGIN					
		SELECT LST.LicenseSubTypeId,LST.LicenseSubTypeName, LST.LookupName
		FROM
			[dbo].[LicenseSubType] LST WITH (NOLOCK)
		WHERE
			IsActive = 1
			
		SELECT VL.LicenseTypeDtlId,VL.LicenseTypeId, VL.LicenseSubTypeId, VL.BasePrice, VL.PricePerAdditionTeam, VL.PricePerAdditionPlayer
		, VL.MaxPlayerAllowed,VL.IsDiscountPercent, VL.PlayerLicenseRate
		, VL.DiscountValue, VL.IsTrialAllowed, VL.TrialDays   --, VL.CutoffDays
	FROM 
		VWLicense VL
	WHERE 
		VL.EditionCategoryId = @EditionCategoryId
		AND VL.LicenseSubTypeId IS NOT NULL
	END;
	ELSE -- PLAYER DO NOT HAVE LicenseSubType
	BEGIN
		SELECT LicenseSubTypeId ,LicenseSubTypeName, LookupName FROM LicenseSubType WHERE 1 = 0
		
		--=========== License detail
		SELECT VL.LicenseTypeDtlId,VL.LicenseTypeId, VL.LicenseSubTypeId, VL.BasePrice, VL.PricePerAdditionTeam, VL.PricePerAdditionPlayer
			, VL.MaxPlayerAllowed,VL.IsDiscountPercent, VL.PlayerLicenseRate
			, VL.DiscountValue, VL.IsTrialAllowed, VL.TrialDays   --, VL.CutoffDays
		FROM 
			VWLicense VL
		WHERE 
			VL.EditionCategoryId = @EditionCategoryId
	END;
		
	--====== License Features =======
	SELECT LF.LicenseTypeId, LF.LicenseSubTypeId, LF.FeatureName
	FROM
		[dbo].[LicenseFeature] LF WITH (NOLOCK)
	INNER JOIN
		#Tmp_LicenseType T
		ON LF.LicenseTypeId = T.LicenseTypeId
	LEFT JOIN
		[dbo].[LicenseSubType] LS
		ON LS.LicenseSubTypeId = LF.LicenseSubTypeId	
		AND LS.IsActive = 1
	WHERE 
		LF.IsActive = 1
		AND (LS.LicenseSubTypeId IS NOT NULL OR LF.LicenseSubTypeId IS NULL);
END;
