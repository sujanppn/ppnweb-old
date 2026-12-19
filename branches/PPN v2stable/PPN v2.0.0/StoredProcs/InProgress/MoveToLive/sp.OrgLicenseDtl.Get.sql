
/* THIS PROCEDURE IS USED TO GET ORG License History and detail
Created by:      Manoj Kumar Shrestha
Created Date:    13-Jul-2016
Desc:            get data from [dbo].[OrgLicenseDtl]
Test: 
EXEC [dbo].[sp.OrgLicenseDtl.Get]
	@OrgLicenseDtlId = 0
	,OrglicenseId = 1
	,@RequestingUserId	 = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgLicenseDtl.Get]
(
	@OrgLicenseDtlId	INT = 0
	,@OrglicenseId		INT = 0
	,@OrganizationId	INT = 0
	,@RequestingUserId	INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @CurDate DATE = CAST(GETUTCDATE() AS DATE);
	DECLARE @TotalRecords INT = 0;
	
	SELECT 
		ROW_NUMBER() OVER (ORDER BY LD.EffectiveFromDate DESC) AS RowNumber
		,OL.LicenseTypeId, LT.LicenseTypeName
		, OL.LicenseSubTypeId, LST.LicenseSubTypeName
		,LD.OrgLicenseDtlId, LD.OrgLicenseId, LD.NumberOfTeams AS NumberOfTeams
		,LD.NumberOfPlayers AS NumberOfPlayers, LD.NumberOfPlayerLicense AS NumberOfPlayerLicense
		,LD.LicensePrice AS LicensePrice, LD.EffectiveFromDate AS EffectiveFromDate
		,LD.EffectiveToDate AS EffectiveToDate, LD.Remarks 
		,LD.PaidDate, LD.IsUsedAsTrial, LD.TotalPeriodInMonth, LD.IsActive
	INTO #Tmp_OrgLicenseDtl
	FROM
		[dbo].[OrgLicense] OL WITH (NOLOCK)
	INNER JOIN
		[dbo].[OrgLicenseDtl] LD WITH (NOLOCK)
		ON OL.OrgLicenseId = LD.OrgLicenseId
	INNER JOIN
		[dbo].[LicenseType] LT WITH (NOLOCK)
		ON OL.LicenseTypeId = LT.LicenseTypeId
	INNER JOIN
		[dbo].[LicenseSubType] LST WITH (NOLOCK)
		ON OL.LicenseSubTypeId = LST.LicenseSubTypeId
	WHERE
		LD.OrgLicenseDtlId = (CASE WHEN ISNULL(@OrgLicenseDtlId,0) = 0 THEN LD.OrgLicenseDtlId ELSE @OrgLicenseDtlId END)
		AND OL.OrgLicenseId = (CASE WHEN ISNULL(@OrgLicenseId,0) = 0 THEN OL.OrgLicenseId ELSE @OrgLicenseId END)
		AND OL.OrganizationId =  @OrganizationId 
		
	
	-- Paging
	SELECT * FROM #Tmp_OrgLicenseDtl
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #Tmp_OrgLicenseDtl

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		 SELECT
			 @PageNumber AS PageNumber
			 ,@PageSize AS PageSize
			 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	
	DROP TABLE #Tmp_OrgLicenseDtl;
	
END;