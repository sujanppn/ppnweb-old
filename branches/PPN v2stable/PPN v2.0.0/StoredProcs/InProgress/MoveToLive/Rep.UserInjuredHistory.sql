/*
Created by:      Manoj Kumar Shrestha
Created Date:    24-APR-2017
Desc:            To Get Data From [dbo].[UserUnavailableNote] 
Test: 
EXEC [dbo].[Rep.UserInjuredHistory]
	@UserId = 335
	,@TimeZoneIdentifier  = 'Central Standard Time'
	,@SportsId  = 0
	,@OrganizationId  = 2
	,@FromDate = '1/24/2017'
	,@ToDate = '4/24/2017'
	,@RequestingUserId = 0
	,@PageNumber  = 1
	,@PageSize  = 20
	,@ShowAll = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[Rep.UserInjuredHistory]
(
	@UserId INT = 0
	,@TimeZoneIdentifier VARCHAR(200) = 'Central Standard Time'
	,@SportsId INT = 0
	,@OrganizationId INT = 0
	,@FromDate	DATE
	,@ToDate	DATE
	,@RequestingUserId INT = 0
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE(), @CurDateTime DATETIME = GETUTCDATE();
	
	SET @TimeZoneIdentifier = [TSqlToolbox].[DateTimeUtil].[Fn.CheckTimeZone](@TimeZoneIdentifier);
	
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		SELECT 
			ISNULL(U.[UserUnavailableId],0) AS UserUnavailableId
			,ISNULL(A.AvailState,'') AS AvailState
			,ISNULL(A.LookUpName,'') AS AvailStateLookupName
			,U.[FromDate] AS UnavailableFrom 
			,DATEADD(DAY,1,U.[ToDate]) AS UnavailableTo 
			,ISNULL(U.[Remarks],'') AS Remarks
			, (UI.FirstName + ' ' + UI.LastName) AS CreatedByName
			,ISNULL(I.InjuryStatusName,'') AS InjuryStatusName
			,ISNULL(IT.InjuryTypeName,'') AS InjuryTypeName
			, ISNULL(I.Color,A.Color) AS ColorCode
			
		FROM
			[dbo].[UserUnavailableNote] U WITH(NOLOCK)
		INNER JOIN
			AvailableState A  WITH(NOLOCK)
			ON A.AvailableId = U.AvailableId
		INNER JOIN
			InjuryStatus I WITH(NOLOCK)
			ON I.InjuryStatusId = U.InjuryStatusId
		INNER JOIN
			InjuryType IT WITH(NOLOCK)
			ON IT.InjuryTypeId = U.InjuryTypeId
		LEFT JOIN
			UserInfo UI WITH (NOLOCK)
			ON UI.UserId = U.CreatedBy
		WHERE
			U.UserId = @UserId
			AND (U.OrganizationId = @OrganizationId
				OR U.SportsId = (SELECT DefaultSportsId FROM OrganizationInfo WHERE OrganizationId = @OrganizationId))		
			AND( [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@FromDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate))
				OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@ToDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate))
				OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,@ToDate))
				OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.ToDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,@ToDate))
					)
			ORDER BY U.FromDate DESC
	END;
	ELSE IF ISNULL(@SportsId,0) <> 0
	BEGIN
		SELECT 
			ISNULL(U.[UserUnavailableId],0) AS UserUnavailableId
			,ISNULL(A.AvailState,'') AS AvailState
			,ISNULL(A.LookUpName,'') AS AvailStateLookupName
			,U.[FromDate] AS UnavailableFrom 
			,DATEADD(DAY,1,U.[ToDate]) AS UnavailableTo 
			,ISNULL(U.[Remarks],'') AS Remarks
			, (UI.FirstName + ' ' + UI.LastName) AS CreatedByName
			,ISNULL(I.InjuryStatusName,'') AS InjuryStatusName
			,ISNULL(IT.InjuryTypeName,'') AS InjuryTypeName
			, ISNULL(I.Color,A.Color) AS ColorCode
		FROM
			[dbo].[UserUnavailableNote] U WITH(NOLOCK)
		INNER JOIN
			AvailableState A  WITH(NOLOCK)
			ON A.AvailableId = U.AvailableId
		INNER JOIN
			InjuryStatus I WITH(NOLOCK)
			ON I.InjuryStatusId = U.InjuryStatusId
		INNER JOIN
			InjuryType IT WITH(NOLOCK)
			ON IT.InjuryTypeId = U.InjuryTypeId
		LEFT JOIN
			UserInfo UI WITH (NOLOCK)
			ON UI.UserId = U.CreatedBy
		WHERE
			U.UserId = @UserId
			AND (U.OrganizationId IN (SELECT OI.OrganizationId FROM OrganizationInfo OI 
										INNER JOIN OrgPlayer OP ON OP.OrganizationId = OI.OrganizationId
										WHERE OP.UserId = @UserId 
										AND OI.DefaultSportsId = @SportsId
										AND OP.DeletedDate IS NULL)
					OR U.SportsId = @SportsId)
			AND( [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@FromDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate))
				OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@ToDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate))
				OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,@ToDate))
				OR [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.ToDate) 		BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),@FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(@TimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,@ToDate))
					)
			ORDER BY U.FromDate DESC
	END;
	
	
	
	/*SELECT * FROM #TBL_UserUnavailableNote
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_UserUnavailableNote

	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
	*/
	
END
