/* GET THE Current License of Organization
Created by:      Manoj Kumar Shrestha
Created Date:    19-Jul-2017
Desc:            To Get Data From [dbo].[OrgLicense], LicenseType, OrgLicenseBill
Test: 
EXEC [dbo].[Lc.PlayerActiveLicense.Get]
	@UserId = 3
	,@RequestingUserId = 0
	,@IsSystemRequest = 1
*/
/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Lc.PlayerActiveLicense.Get]
(
	@UserId INT = 0
	,@RequestingUserId INT = 0
	,@IsSystemRequest BIT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE(), @DueAmount NUMERIC(12,2), @DueDate DATETIME;
	
	/*IF @IsSystemRequest = 1 -- OR @RequestingUserId
	BEGIN
		NULL;
	END;*/
	
	-- CHECK USER IS PLAYER OR NOT
	IF NOT EXISTS (SELECT 1 FROM [dbo].[UserInfo] UI WITH (NOLOCK)
					INNER JOIN
						[dbo].[EditionCategory] EC WITH (NOLOCK)
						ON EC.EditionCategoryId = UI.EditionCategoryId
					WHERE
						UI.UserId = @UserId
						AND EC.ShortName = 'PL')
	BEGIN
		RETURN;
	END;
	
	
	/*-- SELECTING THE CURRENT LICENSE
	SELECT LT.LicenseTypeName, LT.LookUPName AS LicenseTypeLookUpName
		, PL.UserId, PL.PlayerLicenseId
	INTO #Tmp_CurLicense
	FROM
		[dbo].[PlayerLicense] PL WITH (NOLOCK)
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = PL.LicenseTypeId
	WHERE
		PL.UserId = @UserId
		AND ISNULL(PL.InactivatedDate, @CurDate) >= @CurDate*/
		
	
	
	-- SELECTING THE CURRENT LICENSE
	SELECT LT.LicenseTypeName, LT.LookUPName AS LicenseTypeLookUpName, PLB.IsTrial AS IsTrial 
	, (CASE WHEN PLB.IsTrial = 1 THEN DATEDIFF(DAY, @CurDate, DATEADD(DD,1, PLB.BillToDate)) END) AS TrialRemainingDays
	,ISNULL((SELECT  SUM(PLB1.TotalAmount)  
			FROM
				[dbo].[PlayerLicenseBill] PLB1 WITH (NOLOCK)
			INNER JOIN
				[dbo].[PlayerLicense] PL1 WITH (NOLOCK)
				ON PL1.PlayerLicenseId = PLB1.PlayerLicenseId
			LEFT JOIN
				[dbo].[PlayerLicensePaymentDtl] PLPD1 WITH (NOLOCK)
				ON PLB1.PlayerlicenseBillId = PLPD1.PlayerLicenseBillId
			WHERE
				PL1.UserId = @UserId
				AND PL1.PlayerLicenseId = PL.PlayerLicenseId
				AND PLPD1.PlayerLicensePaymentDtlId IS NULL),0) AS DueAmount
	,(SELECT TOP 1 PLB1.BillFromDate
			FROM
				[dbo].[PlayerLicenseBill] PLB1 WITH (NOLOCK)
			INNER JOIN
				[dbo].[PlayerLicense] PL1 WITH (NOLOCK)
				ON PL1.PlayerLicenseId = PLB1.PlayerLicenseId
			LEFT JOIN
				[dbo].[PlayerLicensePaymentDtl] PLPD1 WITH (NOLOCK)
				ON PLB1.PlayerlicenseBillId = PLPD1.PlayerLicenseBillId
			WHERE
				PL1.UserId = @UserId
				AND PL1.PlayerLicenseId = PL.PlayerLicenseId
				AND PLPD1.PlayerLicensePaymentDtlId IS NULL
			ORDER BY BillFromDate) AS DueDate
	, PL.UserId, PL.PlayerLicenseId
	INTO #Tmp_CurLicense
	FROM
		[dbo].[PlayerLicense] PL WITH (NOLOCK)
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = PL.LicenseTypeId
	INNER JOIN
		[dbo].[PlayerLicenseBill] PLB WITH (NOLOCK)
		ON PL.PlayerLicenseId = PLB.PlayerLicenseId
	WHERE
		PL.UserId = @UserId
		AND @CurDate BETWEEN PLB.BillFromDate AND PLB.BillToDate
		AND ISNULL(PL.InactivatedDate, @CurDate) >= @CurDate
		
	-- get the due amount of organization
	SELECT  @DueAmount = SUM(TotalAmount)  
	FROM
		[dbo].[PlayerLicenseBill] PLB WITH (NOLOCK)
	INNER JOIN
		[dbo].[PlayerLicense] PL WITH (NOLOCK)
		ON PL.PlayerLicenseId = PLB.PlayerLicenseId
	LEFT JOIN
		[dbo].[PlayerLicensePaymentDtl] PLPD WITH (NOLOCK)
		ON PLB.PlayerlicenseBillId = PLPD.PlayerLicenseBillId
	WHERE
		PL.UserId = @UserId
		AND PL.PlayerLicenseId NOT IN (SELECT PlayerLicenseId FROM #Tmp_CurLicense)
		AND PLPD.PlayerLicensePaymentDtlId IS NULL;
		
	-- get the first due date of License
	SET @DueDate = (SELECT TOP 1 BillFromDate
						FROM
							[dbo].[PlayerLicenseBill] PLB WITH (NOLOCK)
						INNER JOIN
							[dbo].[PlayerLicense] PL WITH (NOLOCK)
							ON PL.PlayerLicenseId = PLB.PlayerLicenseId
						LEFT JOIN
							[dbo].[PlayerLicensePaymentDtl] PLPD WITH (NOLOCK)
							ON PLB.PlayerlicenseBillId = PLPD.PlayerLicenseBillId
						WHERE
							PL.UserId = @UserId
							AND PL.PlayerLicenseId NOT IN (SELECT PlayerLicenseId FROM #Tmp_CurLicense)
							AND PLPD.PlayerLicensePaymentDtlId IS NULL
						ORDER BY BillFromDate);
	
	-- IF Player HAS License
	IF EXISTS (SELECT 1 FROM #Tmp_CurLicense WHERE UserId = @UserId)
	BEGIN
		IF ISNULL(@DueAmount,0) <> 0
		BEGIN		
			SELECT LicenseTypeName, LicenseTypeLookUpName, IsTrial
				, TrialRemainingDays 
				, DueAmount
				, DueDate				
			FROM 
				#Tmp_CurLicense T
			UNION ALL
			SELECT 
				'Basic' AS LicenseTypeName, 'playerbasic' AS LicenseTypeLookUpName, CAST(0 AS BIT) AS IsTrial
				, NULL AS TrialRemainingDays
				,ISNULL(@DueAmount,0) AS DueAmount
				,@DueDate AS DueDate;
		END;
		ELSE
		BEGIN
			SELECT LicenseTypeName, LicenseTypeLookUpName, IsTrial
				, TrialRemainingDays 
				, DueAmount
				, DueDate				
			FROM 
				#Tmp_CurLicense T
		END;
		
	END;
	ELSE
	BEGIN
		IF EXISTS (SELECT 1 FROM PlayerLicense WHERE UserId = @UserId)
		BEGIN
			SELECT 'Basic' AS LicenseTypeName, 'playerbasic' AS LicenseTypeLookUpName, CAST(0 AS BIT) AS IsTrial
			, NULL AS TrialRemainingDays
			,ISNULL(@DueAmount,0) AS DueAmount
			,@DueDate AS DueDate
				
		END;
		ELSE
		BEGIN
			SELECT NULL AS LicenseTypeName, NULL AS LicenseTypeLookUpName, NULL AS IsTrial
			, NULL AS TrialRemainingDays
			,ISNULL(@DueAmount,0) AS DueAmount
			,@DueDate AS DueDate
				
		END;
	END;
	
	DROP TABLE #Tmp_CurLicense;
	
END;