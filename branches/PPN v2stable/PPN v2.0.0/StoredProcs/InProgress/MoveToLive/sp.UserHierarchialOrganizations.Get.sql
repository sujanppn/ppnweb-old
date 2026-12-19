
/*
Created by: Vivek
Created Date:3 Aug 2016
Desc: To Get data from Organization Info

Test: 
	Select * from ORganizationInfo
EXEC [dbo].[sp.UserHierarchialOrganizations.Get]
	@UserId= 483
	,@PageNumber = 1
	,@PageSize = 10
	,@ShowDeleted = 0
	,@ShowAll = 1
	,@ParentOrganizationId=15

*/

/*
Updated By: 
Change Log Date: 
Desc:
*/


ALTER PROCEDURE [dbo].[sp.UserHierarchialOrganizations.Get]
(
	@UserId				INT = 0
	,@PageNumber		INT = 1
	,@ShowDeleted		SMALLINT = 0
	,@PageSize			INT = 20
	,@ShowAll			INT = 0
	,@ParentOrganizationId INT=0

)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	--DECLARE @CheckPermission BIT;
	
	/*IF NOT EXISTS (SELECT 1
				FROM 
					[dbo].[OrganizationInfo]
				WHERE
					OrganizationId = @ParentOrganizationId
					AND ISNULL(ParentId,0) = 0)
	BEGIN
		RETURN;
	END;*/
	
	
	-- Select all organizations of user with admin role 
	SELECT OrganizationId into #Tmp_AdminRoleOrganizations FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
		WHERE UserId = @UserId
		AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
							WHERE CategoryType = 'ORGANIZATION'
							AND ShortName IN ('OA','RC')
							AND DeletedDate IS NULL)
		AND OrganizationId=@ParentOrganizationId
		AND DeletedDate IS NULL
		
	/*SELECT OrganizationId into #Tmp_AdminRoleOrganizations 
	FROM 	
		[dbo].[OrganizationUserRoles] AS OUR WITH(NOLOCK)
	INNER JOIN 
		[dbo].[UserRole] AS UR WITH(NOLOCK)
		ON OUR.UserRoleId = UR.UserRoleId
	INNER JOIN 
		[dbo].[OrganizationInfo] OI WITH (NOLOCK)
		ON OUR.OrganizationId = OI.OrganizationId
	INNER JOIN 
		[dbo].[OrganizationCoach] OC WITH (NOLOCK)
		ON OUR.OrganizationId = OC.OrganizationId
		AND OUR.UserId = OC.UserId
	INNER  JOIN
		VWOrgUserLatestStatus VUL
		ON OC.OrganizationId = VUL.OrganizationId
		AND OC.UserId = VUL.UserId
	INNER JOIN 
		ContractStatus CS 
		ON VUL.UserStatusId = CS.StatusId 
		AND CS.DeletedDate IS NULL
	WHERE
		OUR.UserId = @UserId 
		AND CS.LookupName = 'activeUserstatus'
		AND UR.CategoryType = 'ORGANIZATION'
		AND UR.ShortName IN ('OA','RC')
		AND OrganizationId=@ParentOrganizationId OR OI.ParentId = 
		AND OI.DeletedDate IS NULL
		AND OUR.DeletedDate IS NULL
		AND UR.DeletedDate IS NULL
		AND OC.DeletedDate IS NULL*/
		
	

	-- Selecting distinct child organizations under organizations of user with admin role into temp table
	;WITH Hierarchy(ChildId, ChildName, Generation, ParentId)
	AS
	(
		SELECT OrganizationId, OrganizationName, 0, ParentId
			FROM OrganizationInfo AS FirtGeneration
			WHERE
				ParentId IN (Select OrganizationId from #Tmp_AdminRoleOrganizations)  
		UNION ALL
		SELECT NextGeneration.OrganizationId, NextGeneration.OrganizationName, Parent.Generation + 1, Parent.ChildId
			FROM OrganizationInfo AS NextGeneration
			INNER JOIN Hierarchy AS Parent ON NextGeneration.ParentId = Parent.ChildId    
	)
	SELECT DISTINCT H.ChildId AS OrganizationId
		INTO 
			#Tmp_Organizations 
		FROM 
			Hierarchy H
		INNER JOIN
			[dbo].[OrganizationUserRoles] AS OUR WITH(NOLOCK)
			ON OUR.OrganizationId = H.ChildId
		INNER JOIN 
			[dbo].[UserRole] AS UR WITH(NOLOCK)
			ON OUR.UserRoleId = UR.UserRoleId
		INNER JOIN 
			[dbo].[OrganizationInfo] OI WITH (NOLOCK)
			ON H.ChildId = OI.OrganizationId
		INNER JOIN 
			[dbo].[OrganizationCoach] OC WITH (NOLOCK)
			ON OUR.OrganizationId = OC.OrganizationId
			AND OUR.UserId = OC.UserId
		INNER  JOIN
			VWOrgUserLatestStatus VUL
			ON OC.OrganizationId = VUL.OrganizationId
			AND OC.UserId = VUL.UserId
		INNER JOIN 
			ContractStatus CS 
			ON VUL.UserStatusId = CS.StatusId 
			AND CS.DeletedDate IS NULL
		WHERE
			OUR.UserId = @UserId 
			AND CS.LookupName = 'activeUserstatus'
			AND OI.DeletedDate IS NULL
			AND OUR.DeletedDate IS NULL
			AND UR.DeletedDate IS NULL
			AND OC.DeletedDate IS NULL
		OPTION(MAXRECURSION 1000)

	--Add admin role organizations into the organization list
	Insert Into #Tmp_Organizations(OrganizationId)
	Select AO.OrganizationId 
	FROM 
		#Tmp_AdminRoleOrganizations AO
	LEFT JOIN
		#Tmp_Organizations CO ON AO.OrganizationId = CO.OrganizationId
	WHERE CO.OrganizationId IS NULL
	
	/*Select AO.OrganizationId 
	INTO  #Tmp_Organizations
	FROM 
		#Tmp_AdminRoleOrganizations AO*/

	--Select necessary data of the organizations
	;WITH TMP_TBL AS
	(
		SELECT
			(ROW_NUMBER() OVER(ORDER BY O.[OrganizationName]))  AS RowNumber
			,O.OrganizationId
		FROM 
			[dbo].[OrganizationInfo] O WITH(NOLOCK)
			JOIN #Tmp_Organizations CO ON O.OrganizationId = CO.OrganizationId
		WHERE 
			(O.DeletedDate IS NULL OR (@ShowDeleted = 1))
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
		,ISNULL(O.[ParentId],0) AS ParentId
		,ISNULL(PO.[OrganizationName],'') AS ParentOrganizationName
		,(SELECT TOP 1 DisplayName FROM [TSqlToolbox].[DateTimeUtil].[Timezone] WITH(NOLOCK)
			WHERE Identifier = O.TimeZone) AS TimeZoneName
		, CAST('' AS VARCHAR(MAX)) AS ParentOrgHierarchy
	INTO #TBL_OrganizationInfo
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrganizationInfo] O  WITH(NOLOCK) ON O.OrganizationId = T.OrganizationId
	LEFT JOIN 
		[dbo].[Address] A WITH(NOLOCK) ON A.OrganizationId = T.OrganizationId AND A.AddressType IS NULL AND A.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[Country] C WITH(NOLOCK) ON A.CountryId = C.CountryId AND C.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[StateProvince] SP WITH(NOLOCK) ON A.StateId = SP.StateId AND SP.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationType] OT WITH(NOLOCK) ON O.OrganizationTypeId = OT.OrganizationTypeId AND OT.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[SportsType] ST WITH(NOLOCK) ON ST.SportsId = O.DefaultSportsId AND ST.DeletedDate IS NULL
	LEFT JOIN
		[dbo].[OrganizationInfo] PO WITH(NOLOCK) ON PO.OrganizationId = O.ParentId AND PO.DeletedDate IS NULL
	WHERE (A.DeletedDate IS NULL OR (@ShowDeleted = 1));
	--SELECT 'MAN1', * FROM #TBL_OrganizationInfo;
	--
	WITH Hierarchy(ChildId, ChildName, ParentId, Parents)
	AS
	(
		SELECT OrganizationId, OrganizationName, ParentId, CAST('' AS VARCHAR(MAX))
			FROM OrganizationInfo AS FirtGeneration
			WHERE ParentId IS NULL    
		UNION ALL
		SELECT NextGeneration.OrganizationId, NextGeneration.OrganizationName, Parent.ChildId,
		CAST(CASE WHEN Parent.Parents = ''
			THEN(Parent.ChildName)
			ELSE(Parent.Parents + ' >> ' + CAST(Parent.ChildName AS VARCHAR(MAX)))
		END AS VARCHAR(MAX))
			FROM OrganizationInfo AS NextGeneration
			INNER JOIN Hierarchy AS Parent ON NextGeneration.ParentId = Parent.ChildId    
	)
	SELECT H.*
		INTO #Tmp_parentOrg
		FROM Hierarchy H
		INNER JOIN  #TBL_OrganizationInfo T
		on H.ChildId = T.OrganizationId
	OPTION(MAXRECURSION 32767)
	
	UPDATE
		T
	SET
		T.ParentOrgHierarchy= T1.Parents
	FROM
		#TBL_OrganizationInfo T
	INNER JOIN
		#Tmp_parentOrg T1
		ON T.Organizationid = T1.ChildId
	
	SELECT * FROM #TBL_OrganizationInfo
	WHERE 
		(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
		AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY OrganizationName;

	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_OrganizationInfo;
	IF (ISNULL(@ShowAll,0) <> 1)
	BEGIN
			SELECT
				@PageNumber AS PageNumber
				,@PageSize AS PageSize
				,@TotalRecords AS TotalRecords
				,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END
		
	DROP TABLE #TBL_OrganizationInfo;
	DROP TABLE #Tmp_parentOrg;
	DROP TABLE #Tmp_AdminRoleOrganizations;
	DROP TABLE #Tmp_Organizations
END;



