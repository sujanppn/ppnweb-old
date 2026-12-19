/* GET THE Current License of Organization
Created by:      Manoj Kumar Shrestha
Created Date:    19-Jul-2017
Desc:            To Get Data From [dbo].[OrgLicense], LicenseType, OrgLicenseBill
Test: 
EXEC [dbo].[sp.OrganizationCurrentLicensePlan.Get]
	@OrganizationId = 2
	,@RequestingUserId = 0
	,@IsSystemRequest = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrganizationCurrentLicensePlan.Get]
(
	@OrganizationId INT = 0
	,@RequestingUserId INT = 0
	,@IsSystemRequest BIT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @CurDate DATETIME = GETUTCDATE()
	
	SELECT LT.LicenseTypeName, LT.LookUPName AS LicenseTypeLookUpName, OLB.IsTrial AS IsTrial 
	, (CASE WHEN OLB.IsTrial = 1 THEN DATEDIFF(DAY, @CurDate, DATEADD(DD,1, OLB.BillToDate)) END) AS TrialRemainingDays, OL.OrganizationId
	INTO #Tmp_CurLicense
	FROM
		[dbo].[OrgLicense] OL WITH (NOLOCK)
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON LT.LicenseTypeId = OL.LicenseTypeId
	INNER JOIN
		[dbo].[OrgLicenseBill] OLB WITH (NOLOCK)
		ON OL.OrgLicenseId = OLB.OrgLicenseId
	WHERE
		OL.OrganizationId = @OrganizationId
		AND @CurDate BETWEEN OLB.BillFromDate AND OLB.BillToDate
		AND ISNULL(OL.InactivatedDate, @CurDate) >= @CurDate
		
	IF EXISTS (SELECT 1 FROM #Tmp_CurLicense WHERE OrganizationId = @OrganizationId)
	BEGIN
		SELECT * FROM #Tmp_CurLicense;
	END;
	ELSE
	BEGIN
		IF EXISTS (SELECT 1 FROM OrgLicense WHERE OrganizationId = @OrganizationId)
		BEGIN
			SELECT 'Basic' AS LicenseTypeName, 'coachbasic' AS LicenseTypeLookUpName, CAST(0 AS BIT) AS IsTrial
			, NULL AS TrialRemainingDays, @OrganizationId AS OrganizationId
		END;
		ELSE
		BEGIN
			SELECT NULL AS LicenseTypeName, NULL AS LicenseTypeLookUpName, NULL AS IsTrial
			, NULL AS TrialRemainingDays, NULL AS OrganizationId
		END;
	END;
		
		
	
END;