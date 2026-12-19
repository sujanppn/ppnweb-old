

/*
Created by: Sunil
Created Date:11 Nov 2016
Desc: To Get data from Organization Info

Test: 
	
EXEC [dbo].[sp.UserHierarchialOrganizationsSelect.Get]
	@UserId= 3
	,@ParentOrganizationId=2
	,@CurrentOrganizationId=29

*/

/*
Updated By: 
Change Log Date: 
Desc:
*/


ALTER PROCEDURE [dbo].[sp.UserHierarchialOrganizationsSelect.Get]
(
	@UserId				INT = 0
	,@ParentOrganizationId INT=0
	,@CurrentOrganizationId INT=0

)AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @TotalRecords INT = 0;
	--DECLARE @CheckPermission BIT;
	
	-- Select all organizations of user with admin role
	SELECT OrganizationId into #Tmp_AdminRoleOrganizations FROM [dbo].[OrganizationUserRoles] WITH (NOLOCK)
		WHERE UserId = @UserId
		AND UserRoleId IN (SELECT UserRoleId FROM [dbo].[UserRole] WITH (NOLOCK)
							WHERE CategoryType = 'ORGANIZATION'
							AND ShortName IN ('OA','RC')
							AND DeletedDate IS NULL)
							AND OrganizationId=@ParentOrganizationId
		AND DeletedDate IS NULL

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
	SELECT DISTINCT ChildId AS OrganizationId
		into #Tmp_Organizations FROM Hierarchy
		OPTION(MAXRECURSION 1000)

	--Add admin role organizations into the organization list
	Insert Into #Tmp_Organizations(OrganizationId)
	Select AO.OrganizationId 
	FROM 
		#Tmp_AdminRoleOrganizations AO
	LEFT JOIN
		#Tmp_Organizations CO ON AO.OrganizationId = CO.OrganizationId
	WHERE CO.OrganizationId IS NULL

	--Select necessary data of the organizations
	;WITH TMP_TBL AS
	(
		SELECT
			(ROW_NUMBER() OVER(ORDER BY O.[OrganizationId]))  AS RowNumber
			,O.OrganizationId
		FROM 
			[dbo].[OrganizationInfo] O WITH(NOLOCK)
			JOIN #Tmp_Organizations CO ON O.OrganizationId = CO.OrganizationId
		WHERE 
			(O.DeletedDate IS NULL )
	)

	SELECT
		RowNumber
		,T.OrganizationID AS Id
		,ISNULL(O.[OrganizationName],'') AS Value
		
	INTO #TBL_OrganizationInfo
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrganizationInfo] O  WITH(NOLOCK) ON O.OrganizationId = T.OrganizationId

	
	SELECT * FROM #TBL_OrganizationInfo where Id <> @CurrentOrganizationId ORDER BY [value]
	DROP TABLE #TBL_OrganizationInfo;
	DROP TABLE #Tmp_AdminRoleOrganizations;
	DROP TABLE #Tmp_Organizations
END;



