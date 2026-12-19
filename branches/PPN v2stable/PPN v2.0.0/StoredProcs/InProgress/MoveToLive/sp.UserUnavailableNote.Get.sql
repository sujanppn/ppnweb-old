/*
Created by:      Manoj Kumar Shrestha
Created Date:    29-Mar-2017
Desc:            To Get Data From [dbo].[UserUnavailableNote] 
Test: 
EXEC [dbo].[sp.UserUnavailableNote.Get]
@UserUnavailableId = 0
,@UserId = 335
,@AvailableId = ''
,@Remarks = ''
,@RequestingUserId = 0
,@InjuryStatusId = 0
,@InjuryTypeId = 0

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.UserUnavailableNote.Get]
(
	@UserUnavailableId INT = 0
	,@UserId INT = 0
	,@AvailableId SMALLINT = ''
	,@TimeZoneIdentifier VARCHAR(200) = 'Central Standard Time'
	,@SportsId INT = 0
	,@OrganizationId INT = 0
	,@Remarks VARCHAR(200) = ''
	,@RequestingUserId INT = 0
	,@InjuryStatusId INT = 0
	,@InjuryTypeId INT = 0
	--,@PageNumber INT = 1
	--,@PageSize INT = 20
	--,@ShowAll INT = 0
) AS 
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @CurDate DATE = GETUTCDATE(), @CurDateTime DATETIME = GETUTCDATE();
	
	
	
	IF ISNULL(@OrganizationId,0) <> 0
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM [dbo].[UserUnavailableNote] U WITH(NOLOCK)
						WHERE 
						U.UserId = @UserId
						AND (U.OrganizationId = @OrganizationId
							OR U.SportsId = (SELECT DefaultSportsId FROM OrganizationInfo WHERE OrganizationId = @OrganizationId))			
						AND @CurDateTime BETWEEN 
						[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate)))
		BEGIN
			SELECT 'Available' AS AvailState, '#009900' AS InjuredStatusColor;			
		END;
		
		ELSE
		BEGIN
			WITH TMP_TBL AS
			(
			SELECT
			(ROW_NUMBER() OVER(ORDER BY U.[ToDate] desc))  AS RowNumber
			,U.UserUnavailableId
			FROM
			[dbo].[UserUnavailableNote] U WITH(NOLOCK)
			WHERE 
				U.UserId = @UserId
				AND (U.OrganizationId = @OrganizationId
					OR U.SportsId = (SELECT DefaultSportsId FROM OrganizationInfo WHERE OrganizationId = @OrganizationId))			
				AND @CurDateTime BETWEEN 
					[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate))			)
			SELECT
				RowNumber
				,ISNULL(U.[UserUnavailableId],0) AS UserUnavailableId
				,ISNULL(U.[UserId],0) AS UserId
				, (UI.FirstName + ' ' + UI.LastName) AS UserFullName
				, ISNULL(U.SportsId,0) AS SportsId 
				,ISNULL(U.OrganizationId,0) AS OrganizationId
				,ISNULL(U.[AvailableId],'') AS AvailableId
				,ISNULL(A.AvailState,'') AS AvailState
				,ISNULL(A.LookUpName,'') AS AvailStateLookupName
				,U.[FromDate] AS FromDate
				,DATEADD(DAY,1,U.[ToDate]) AS ToDate
				,ISNULL(U.BaseTimeZoneIdentifier, 'Central Standard Time') AS TimeZoneIdentifier
				,ISNULL(U.[Remarks],'') AS Remarks
				,ISNULL(U.[CreatedBy],0) AS CreatedBy
				,ISNULL(CONVERT(VARCHAR(10),U.[CreatedDate],1),'') AS CreatedDate
				,ISNULL(U.[InjuryStatusId],0) AS InjuryStatusId
				,ISNULL(I.InjuryStatusName,'') AS InjuryStatusName
				,ISNULL(U.[InjuryTypeId],0) AS InjuryTypeId	
				,ISNULL(IT.InjuryTypeName,'') AS InjuryTypeName
				, ISNULL(I.Color,A.Color) AS InjuredStatusColor
			FROM 
				TMP_TBL T
			INNER JOIN 
				[dbo].[UserUnavailableNote] U  WITH(NOLOCK) 
				ON U.UserUnavailableId = T.UserUnavailableId
			INNER JOIN
				AvailableState A
				ON A.AvailableId = U.AvailableId
			INNER JOIN
				UserInfo UI
				ON UI.UserId = U.UserId
			LEFT JOIN
				InjuryStatus I
				ON I.InjuryStatusId = U.InjuryStatusId
			LEFT JOIN
				InjuryType IT
				ON IT.InjuryTypeId = U.InjuryTypeId
			WHERE
				RowNumber = 1
		END;
	END;
	ELSE
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM [dbo].[UserUnavailableNote] U WITH(NOLOCK)
						WHERE 
							U.UserId = @UserId
							AND U.SportsId = @SportsId			
							AND @CurDateTime BETWEEN 
					[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate)))
		BEGIN
			SELECT 'Available' AS AvailState, '#009900' AS InjuredStatusColor;			
		END;
		/*IF NOT EXISTS (SELECT 1 FROM [dbo].[UserUnavailableNote] U WITH(NOLOCK)
						WHERE 
							U.UserId = @UserId
							AND (U.OrganizationId IN (SELECT OI.OrganizationId FROM OrganizationInfo OI 
														INNER JOIN OrgPlayer OP ON OP.OrganizationId = OI.OrganizationId
														WHERE OP.UserId = @UserId AND OP.DeletedDate IS NULL)
								OR U.SportsId = @SportsId)			
							AND @CurDateTime BETWEEN 
					[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate)))
		BEGIN
			SELECT 'Available' AS AvailState, '#009900' AS InjuredStatusColor;			
		END;*/
		
		ELSE
		BEGIN
			WITH TMP_TBL AS
			(
			SELECT
			(ROW_NUMBER() OVER(ORDER BY U.[ToDate] desc))  AS RowNumber
			,U.UserUnavailableId
			FROM
			[dbo].[UserUnavailableNote] U WITH(NOLOCK)
			WHERE 
				U.UserId = @UserId
				AND (/*U.OrganizationId IN (SELECT OI.OrganizationId FROM OrganizationInfo OI 
											INNER JOIN OrgPlayer OP ON OP.OrganizationId = OI.OrganizationId
											WHERE OP.UserId = @UserId AND OP.DeletedDate IS NULL)
					OR*/ U.SportsId = @SportsId)			
				AND @CurDateTime BETWEEN 
					[TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),U.FromDate) AND [TSqlToolbox].[DateTimeUtil].[UDF_ConvertLocalToUtcByTimezoneIdentifier] (ISNULL(U.BaseTimeZoneIdentifier,'Central Standard Time'),DATEADD(DAY,1,U.ToDate))
			)
			SELECT
				RowNumber
				,ISNULL(U.[UserUnavailableId],0) AS UserUnavailableId
				,ISNULL(U.[UserId],0) AS UserId
				, (UI.FirstName + ' ' + UI.LastName) AS UserFullName
				, ISNULL(U.SportsId,0) AS SportsId 
				,ISNULL(U.OrganizationId,0) AS OrganizationId
				,ISNULL(U.[AvailableId],'') AS AvailableId
				,ISNULL(A.AvailState,'') AS AvailState
				,ISNULL(A.LookUpName,'') AS AvailStateLookupName
				,U.[FromDate] AS FromDate
				,DATEADD(DAY,1,U.[ToDate]) AS ToDate
				,ISNULL(U.BaseTimeZoneIdentifier, 'Central Standard Time') AS TimeZoneIdentifier
				,ISNULL(U.[Remarks],'') AS Remarks
				,ISNULL(U.[CreatedBy],0) AS CreatedBy
				,ISNULL(CONVERT(VARCHAR(10),U.[CreatedDate],1),'') AS CreatedDate
				,ISNULL(U.[InjuryStatusId],0) AS InjuryStatusId
				,ISNULL(I.InjuryStatusName,'') AS InjuryStatusName
				,ISNULL(U.[InjuryTypeId],0) AS InjuryTypeId	
				,ISNULL(IT.InjuryTypeName,'') AS InjuryTypeName
				,ISNULL(I.Color,A.Color) AS InjuredStatusColor
			FROM 
				TMP_TBL T
			INNER JOIN 
				[dbo].[UserUnavailableNote] U  WITH(NOLOCK) 
				ON U.UserUnavailableId = T.UserUnavailableId
			INNER JOIN
				AvailableState A
				ON A.AvailableId = U.AvailableId
			INNER JOIN
				UserInfo UI
				ON UI.UserId = U.UserId
			LEFT JOIN
				InjuryStatus I
				ON I.InjuryStatusId = U.InjuryStatusId
			LEFT JOIN
				InjuryType IT
				ON IT.InjuryTypeId = U.InjuryTypeId
			WHERE
				RowNumber = 1
		END;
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
