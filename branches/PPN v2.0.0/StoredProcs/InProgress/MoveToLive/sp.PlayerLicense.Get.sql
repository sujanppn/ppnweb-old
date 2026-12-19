

/* THIS PROCEDURE IS USED TO get the player license
Created by:      Manoj Kumar Shrestha
Created Date:    21-Jul-2016
Desc:            get data from [dbo].[PlayerLicense] , PlayerLicenseDtl
Test: 
EXEC [dbo].[sp.PlayerLicense.Get]
	@RequestingUserId	 =335
	,@IsActiveOnly	= 1
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll  = 0


*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.PlayerLicense.Get]
(
	@RequestingUserId	INT = 0
	,@IsActiveOnly		BIT = 0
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
	
	IF @IsActiveOnly = 1 
	BEGIN
		SELECT Row_Number() OVER(ORDER BY VP.EffectiveFromDate DESC) AS RowNumber,
		VP.PlayerLicenseId, VP.LicenseTypeId,LT.LicenseTypeName, VP.UserId, VP.PlayerLicenseName, 
		VP.LicensePrice, VP.Remarks, VP.PaidDate, VP.IsUsedAsTrial,VP.EffectiveFromDate, VP.EffectiveToDate
		INTO #Tmp_ActiveLicense
		FROM
			VWPlayerLicenseCurrent VP
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON VP.LicenseTypeId = LT.LicenseTypeId
		WHERE
			UserId = @RequestingUserId;
			
		-- Paging
		SELECT * FROM #Tmp_ActiveLicense
		WHERE 
			(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_ActiveLicense

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
				 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		
		DROP TABLE #Tmp_ActiveLicense;
	END;
	ELSE
	BEGIN
		
		SELECT Row_Number() OVER(ORDER BY VP.EffectiveFromDate DESC) AS RowNumber,
		VP.PlayerLicenseId, VP.LicenseTypeId,LT.LicenseTypeName, VP.UserId, VP.PlayerLicenseName, 
		VP.LicensePrice, VP.Remarks, VP.PaidDate, VP.IsUsedAsTrial,VP.EffectiveFromDate, VP.EffectiveToDate
		INTO #Tmp_License
		FROM
			[dbo].[VWPlayerLicense] VP
		INNER JOIN
			[dbo].[LicenseType] LT WITH (NOLOCK)
			ON VP.LicenseTypeId = LT.LicenseTypeId
		WHERE
			UserId = @RequestingUserId;
		
		-- Paging
		SELECT * FROM #Tmp_License
		WHERE 
			(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
			AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
		-- Finally Bind Pagination Info
		SELECT @TotalRecords = COUNT(1) FROM #Tmp_License

		IF (ISNULL(@ShowAll,0) <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
				 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
		DROP TABLE #Tmp_License;
	END;
		
		
			
	
END;