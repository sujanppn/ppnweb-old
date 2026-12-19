
/*
Created by: Prashant
Created Date:1/30/2015
Desc: To Get data from Organization Info

Test: 
EXEC [dbo].[sp.OrganizationInfo.Get]
	@OrganizationID = 1088
	,@UserId= 3
	,@PageNumber = 1
	,@PageSize = 3
	,@ShowDeleted = 0
	,@ShowAll = 0

*/

/*
Updated By: Manoj	
Change Log Date: 2/9/2015
Desc: Deleted_Date check For Address Table and also Temporary Table is dropped.

Updated By: Manoj	
Change Log Date: 09-Sep-2015
Desc: check the permission to get organizationInfo (only Organization Owner, Admin and Regional coach can get the list)
*/


ALTER PROCEDURE [dbo].[sp.OrganizationInfo.Get]
(
	@UserId				INT = 0
	,@OrganizationId	INT = 0
	,@OrganizationCode	VARCHAR(5) = NULL
	,@PageNumber		INT = 1
	,@IsSystemRequest 	BIT = 0
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 0

)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	DECLARE @CheckPermission BIT;
	
	IF (ISNULL(@OrganizationId, 0) <> 0)
	BEGIN
		SET @PageNumber = 1
		SET @PageSize = 1
	END;

	IF (ISNULL(@OrganizationId, 0) = 0)
		SELECT TOP 1 @OrganizationId = OrganizationId from OrganizationInfo Where UserId = @UserId AND ParentId IS NULL AND DeletedDate IS NULL
	
	-- Check if user is organization level coach
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin'
	BEGIN
		SET @CheckPermission = 1;
	END;
	
	IF @IsSystemRequest = 1 
		SET @CheckPermission = 1;

	WITH TMP_TBL AS
	(
		SELECT
			(ROW_NUMBER() OVER(ORDER BY O.[OrganizationName]))  AS RowNumber
			,O.OrganizationId
		FROM 
			[dbo].[OrganizationInfo] O WITH(NOLOCK)
		WHERE 
			(@CheckPermission = 1 OR O.UserId = @UserId)
			AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
			AND (ISNULL(@OrganizationCode,'') = '' OR O.OrganizationCode LIKE '%'+@OrganizationCode+'%')
			AND (O.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)

	SELECT
		RowNumber
		,T.OrganizationID
		,ISNULL(O.[OrganizationCode],'') AS OrganizationCode
		,ISNULL(O.[OrganizationName],'') AS OrganizationName
		,ISNULL(O.[EmailAddress],'') AS EmailAddress
		,ISNULL(O.[GoverningId],0) AS GoverningId
		,ISNULL(O.[DefaultSportsId],0) AS SportsId
		,ISNULL(O.[IsActive],0) AS IsActive
		,ISNULL(O.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(O.[UpdatedBy],0) AS UpdatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[UpdatedDate],1),'') AS UpdatedDate
		,ISNULL(O.[DeletedBy],0) AS DeletedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[DeletedDate],1),'') AS DeletedDate
		,ISNULL(O.[ProfilePhoto],'') AS ProfilePhoto
		,ISNULL(O.BrandImage,'') AS BrandImage
		,ISNULL(O.OrgIntroduction,'') AS OrgIntroduction
		,ISNULL(O.OrgFooter,'') AS OrgFooter
		,ISNULL(O.[TaxID],'') AS TaxID
		,ISNULL(O.[UserId],0) AS UserID
		,ISNULL(O.[PrimaryColor],'') AS PrimaryColor
		,ISNULL(O.[SecondaryColor],'') AS SecondaryColor
		,ISNULL(A.[AddressId],0) AS AddressId
		,ISNULL(A.[AddressOf],'') AS AddressOf
		,A.[AddressType] AS AddressType
		,ISNULL(A.[Address1],'') AS StreetAdderss
		,ISNULL(A.[Address2],'') AS StreetNumber
		,ISNULL(A.[City],'') AS City
		,ISNULL(A.[StateId],0) AS StateId
		,ISNULL(A.[CountryId],0) AS CountryId
		,ISNULL(A.[ZipCode],'') AS Zip
		,ISNULL(O.PhoneNumber,'') AS PhoneNumber
		,ISNULL(O.OrganizationTypeId,0) AS OrganizationTypeId
		, OT.LookupName AS OrganizationTypeLookUpName
		,ISNULL(O.ParentId,0) AS ParentId
		,ISNULL(O.Website,'') AS Website
		,ISNULL(O.GoverningOrganization,'') AS GoverningOrganization
		,ISNULL(O.League,'') AS League
		,O.TimeZone AS TimeZone
		--,ISNULL(A.[PhoneNumber],'') AS PhoneNumber
		,ISNULL(A.[IsActive],0) AS Address_IsActive
		,ISNULL(CONVERT(VARCHAR(10),A.[CreatedDate],1),'') AS CreatedDate_Address
		,ISNULL(CONVERT(VARCHAR(10),A.[UpdatedDate],1),'') AS UpdatedDate_Address
		,ISNULL(CONVERT(VARCHAR(10),A.[DeletedDate],1),'') AS DeletedDate_Address
		,ISNULL(A.[ApartmentSuite],'') AS ApartmentSuite
		,ISNULL(ST.[SportsName],'') AS SportsName
		,ISNULL(SP.[StateName],'') AS StateName
		,ISNULL(C.[CountryName],'') AS CountryName
		,ISNULL(OT.[OrgTypeName],'') AS OrganizationTypeName
		,(SELECT TOP 1 DisplayName FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WITH(NOLOCK)
			WHERE Identifier = O.TimeZone) AS TimeZoneName
		, ISNULL(O.AllowPlayerInMultipleTeam,0) AS AllowPlayerInMultipleTeam
		, O.PPNDomain AS PPNDomain
		, ISNULL(OAT.IsActive, CAST(0 AS BIT)) AS EnableOrgAccessToken
	INTO #TBL_OrganizationInfo
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrganizationInfo] O  WITH(NOLOCK) ON O.OrganizationId = T.OrganizationId
	LEFT JOIN 
		[dbo].[Address] A WITH(NOLOCK) 
		ON A.OrganizationId = T.OrganizationId 
		AND A.AddressType IS NULL
		AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Country] C WITH(NOLOCK) ON A.CountryId = C.CountryId AND C.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] SP WITH(NOLOCK) ON A.StateId = SP.StateId AND SP.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationType] OT WITH(NOLOCK) ON O.OrganizationTypeId = OT.OrganizationTypeId AND OT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = O.DefaultSportsId AND ST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrgAccessToken] OAT WITH (NOLOCK)
		ON OAT.OrganizationId = O.OrganizationId
	WHERE (A.DeletedDate IS NULL OR (@ShowDeleted = 1));
	
	SELECT * FROM #TBL_OrganizationInfo
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_OrganizationInfo;

	IF @ShowAll = 0
	BEGIN 
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;
	END;
		
	DROP TABLE #TBL_OrganizationInfo;
END;
=======

GO
/****** Object:  StoredProcedure [dbo].[sp.OrganizationInfo.Get]    Script Date: 12/4/2017 11:51:54 AM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

/*
Created by: Prashant
Created Date:1/30/2015
Desc: To Get data from Organization Info

Test: 
EXEC [dbo].[sp.OrganizationInfo.Get]
	@OrganizationID = 1088
	,@UserId= 3
	,@PageNumber = 1
	,@PageSize = 3
	,@ShowDeleted = 0
	,@ShowAll = 0

*/

/*
Updated By: Manoj	
Change Log Date: 2/9/2015
Desc: Deleted_Date check For Address Table and also Temporary Table is dropped.

Updated By: Manoj	
Change Log Date: 09-Sep-2015
Desc: check the permission to get organizationInfo (only Organization Owner, Admin and Regional coach can get the list)
*/


ALTER PROCEDURE [dbo].[sp.OrganizationInfo.Get]
(
	@UserId				INT = 0
	,@OrganizationId	INT = 0
	,@OrganizationCode	VARCHAR(5) = NULL
	,@PageNumber		INT = 1
	,@IsSystemRequest 	BIT = 0
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 0

)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	DECLARE @CheckPermission BIT;
	
	IF (ISNULL(@OrganizationId, 0) <> 0)
	BEGIN
		SET @PageNumber = 1
		SET @PageSize = 1
	END;

	IF (ISNULL(@OrganizationId, 0) = 0)
		SELECT TOP 1 @OrganizationId = OrganizationId from OrganizationInfo Where UserId = @UserId AND ParentId IS NULL AND DeletedDate IS NULL
	
	-- Check if user is organization level coach
	-- Checked Organization admin in parent organization also
	IF ([dbo].[Fn.IsOrgExecutive] (@UserId,@OrganizationId)) = 1 OR 
		([dbo].[Fn.AdminUserRole.check] (@UserId,@OrganizationId,'NAME')) = 'Org_Admin'
	BEGIN
		SET @CheckPermission = 1;
	END;
	
	IF @IsSystemRequest = 1 
		SET @CheckPermission = 1;

	WITH TMP_TBL AS
	(
		SELECT
			(ROW_NUMBER() OVER(ORDER BY O.[OrganizationName]))  AS RowNumber
			,O.OrganizationId
		FROM 
			[dbo].[OrganizationInfo] O WITH(NOLOCK)
		WHERE 
			(@CheckPermission = 1 OR O.UserId = @UserId)
			AND (ISNULL(@OrganizationId,0) = 0 OR O.OrganizationId = @OrganizationId)
			AND (ISNULL(@OrganizationCode,'') = '' OR O.OrganizationCode LIKE '%'+@OrganizationCode+'%')
			AND (O.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)

	SELECT
		RowNumber
		,T.OrganizationID
		,ISNULL(O.[OrganizationCode],'') AS OrganizationCode
		,ISNULL(O.[OrganizationName],'') AS OrganizationName
		,ISNULL(O.[EmailAddress],'') AS EmailAddress
		,ISNULL(O.[GoverningId],0) AS GoverningId
		,ISNULL(O.[DefaultSportsId],0) AS SportsId
		,ISNULL(O.[IsActive],0) AS IsActive
		,ISNULL(O.[CreatedBy],0) AS CreatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[CreatedDate],1),'') AS CreatedDate
		,ISNULL(O.[UpdatedBy],0) AS UpdatedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[UpdatedDate],1),'') AS UpdatedDate
		,ISNULL(O.[DeletedBy],0) AS DeletedBy
		,ISNULL(CONVERT(VARCHAR(10),O.[DeletedDate],1),'') AS DeletedDate
		,ISNULL(O.[ProfilePhoto],'') AS ProfilePhoto
		,ISNULL(O.BrandImage,'') AS BrandImage
		,ISNULL(O.OrgIntroduction,'') AS OrgIntroduction
		,ISNULL(O.OrgFooter,'') AS OrgFooter
		,ISNULL(O.[TaxID],'') AS TaxID
		,ISNULL(O.[UserId],0) AS UserID
		,ISNULL(O.[PrimaryColor],'') AS PrimaryColor
		,ISNULL(O.[SecondaryColor],'') AS SecondaryColor
		,ISNULL(A.[AddressId],0) AS AddressId
		,ISNULL(A.[AddressOf],'') AS AddressOf
		,A.[AddressType] AS AddressType
		,ISNULL(A.[Address1],'') AS StreetAdderss
		,ISNULL(A.[Address2],'') AS StreetNumber
		,ISNULL(A.[City],'') AS City
		,ISNULL(A.[StateId],0) AS StateId
		,ISNULL(A.[CountryId],0) AS CountryId
		,ISNULL(A.[ZipCode],'') AS Zip
		,ISNULL(O.PhoneNumber,'') AS PhoneNumber
		,ISNULL(O.OrganizationTypeId,0) AS OrganizationTypeId
		, OT.LookupName AS OrganizationTypeLookUpName
		,ISNULL(O.ParentId,0) AS ParentId
		,ISNULL(O.Website,'') AS Website
		,ISNULL(O.GoverningOrganization,'') AS GoverningOrganization
		,ISNULL(O.League,'') AS League
		,O.TimeZone AS TimeZone
		--,ISNULL(A.[PhoneNumber],'') AS PhoneNumber
		,ISNULL(A.[IsActive],0) AS Address_IsActive
		,ISNULL(CONVERT(VARCHAR(10),A.[CreatedDate],1),'') AS CreatedDate_Address
		,ISNULL(CONVERT(VARCHAR(10),A.[UpdatedDate],1),'') AS UpdatedDate_Address
		,ISNULL(CONVERT(VARCHAR(10),A.[DeletedDate],1),'') AS DeletedDate_Address
		,ISNULL(A.[ApartmentSuite],'') AS ApartmentSuite
		,ISNULL(ST.[SportsName],'') AS SportsName
		,ISNULL(SP.[StateName],'') AS StateName
		,ISNULL(C.[CountryName],'') AS CountryName
		,ISNULL(OT.[OrgTypeName],'') AS OrganizationTypeName
		,(SELECT TOP 1 DisplayName FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WITH(NOLOCK)
			WHERE Identifier = O.TimeZone) AS TimeZoneName
		, ISNULL(O.AllowPlayerInMultipleTeam,0) AS AllowPlayerInMultipleTeam
		, O.PPNDomain AS PPNDomain
		, ISNULL(OAT.IsActive, CAST(0 AS BIT)) AS EnableOrgAccessToken
	INTO #TBL_OrganizationInfo
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrganizationInfo] O  WITH(NOLOCK) ON O.OrganizationId = T.OrganizationId
	LEFT JOIN 
		[dbo].[Address] A WITH(NOLOCK) 
		ON A.OrganizationId = T.OrganizationId 
		AND A.AddressType IS NULL
		AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Country] C WITH(NOLOCK) ON A.CountryId = C.CountryId AND C.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] SP WITH(NOLOCK) ON A.StateId = SP.StateId AND SP.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationType] OT WITH(NOLOCK) ON O.OrganizationTypeId = OT.OrganizationTypeId AND OT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = O.DefaultSportsId AND ST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrgAccessToken] OAT WITH (NOLOCK)
		ON OAT.OrganizationId = O.OrganizationId
	WHERE (A.DeletedDate IS NULL OR (@ShowDeleted = 1));
	
	SELECT * FROM #TBL_OrganizationInfo
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize));

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_OrganizationInfo;

	IF @ShowAll = 0
	BEGIN 
		SELECT
			@PageNumber AS PageNumber
			,@PageSize AS PageSize
			,@TotalRecords AS TotalRecords
			,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages;
	END;
		
	DROP TABLE #TBL_OrganizationInfo;
END;
>>>>>>> .r12524
