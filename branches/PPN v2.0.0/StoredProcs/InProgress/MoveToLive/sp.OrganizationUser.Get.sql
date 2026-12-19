
/*
Created by:      Vivek
Created Date:    10/12/2015
Desc:            To Get Data From Organization User
Test: 

EXEC [dbo].[sp.OrganizationUser.Get]
	@OrganizationId = 1398
	,@SearchText  = ''
	,@PageNumber = 1
	,@PageSize = 50
	,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrganizationUser.Get]
(
	@OrganizationId INT = 0
	,@SearchText VARCHAR(100) = ''
	,@UserType 	VARCHAR(2) = ''
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
	,@UserId INT=0
) AS 
BEGIN
	DECLARE @TotalRecords INT = 0;

	CREATE TABLE #TMP_OrganizationUser (
		RowNumber INT
		,UserId INT
		,UserName VARCHAR(100)
		,FirstName VARCHAR(100)
		,LastName VARCHAR(100)
		,UserEmail VARCHAR(500)
		,EmailVerified BIT
		,LastLogin DATETIME
		,PreventLogin BIT
		,PreventLoginNote VARCHAR(255)
		,EditionCategoryName VARCHAR(40)
		,OrganizationName VARCHAR(MAX)
		,UserRoles VARCHAR(MAX)
	)

	-- ONLY PLAYER TYPE USERS
	IF ISNULL(@UserType,'') = '' OR @UserType = 'PL'
	BEGIN
	--PRINT'PLAYER'
		INSERT INTO #TMP_OrganizationUser(RowNumber, UserId, UserName, FirstName, LastName, UserEmail, EmailVerified, LastLogin, OrganizationName, EditionCategoryName, UserRoles)
		Select 
		ROW_NUMBER() OVER(ORDER BY UI.UserId)
		,UI.UserId
		,UI.UserName
		,UI.FirstName
		,UI.LastName
		,UI.UserEmail
		,UI.EmailVerified
		,UI.LastLogin
		,STUFF((SELECT ',' + OI.OrganizationName 
			FROM OrganizationInfo OI
			RIGHT JOIN OrgPlayer OP
			ON OI.OrganizationId = OP.OrganizationId AND OP.DeletedDate IS NULL /*AND OP.ContractStatusId NOT IN (SELECT StatusId FROM ContractStatus WHERE StatusName IN ('Expired','Rejected','Released')) */
			WHERE OP.UserId = UI.UserId AND OI.DeletedDate IS NULL AND (ISNULL(@OrganizationId,0) = 0 OR OI.OrganizationId = @OrganizationId)
			FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,1,'') 
		,EC.EditionCategoryName
		,EC.EditionCategoryName
		from UserInfo UI
		JOIN EditionCategory EC ON EC.EditionCategoryId = UI.EditionCategoryId
		LEFT JOIN OrgPlayer ORG ON UI.UserId = ORG.UserId AND ORG.DeletedDate IS NULL
		WHERE
		(ISNULL(@OrganizationId,0) = 0 OR ORG.OrganizationId = @OrganizationId)
		AND UI.DeletedDate IS NULL
		AND EC.EditionCategoryName = 'PLAYER'
		AND EC.DeletedDate IS NULL
		Group By UI.UserId, UI.UserName, UI.FirstName, UI.LastName, UI.UserEmail, UI.EmailVerified, UI.LastLogin, EC.EditionCategoryName, EC.EditionCategoryName
		--PRINT'PLAYER AGER SELECTED '
	END;
	
	-- ONLY COACH TYPE USERS
	IF ISNULL(@UserType,'') = '' OR @UserType = 'CO'
	BEGIN
		--PRINT 'manoj0'
		Declare @MaxRowNumberPlayer INT = (Select MAX(RowNumber) from #TMP_OrganizationUser)
		INSERT INTO #TMP_OrganizationUser(RowNumber, UserId, UserName, FirstName, LastName, UserEmail, EmailVerified, LastLogin, OrganizationName, EditionCategoryName, UserRoles)
		Select
		ROW_NUMBER() OVER(ORDER BY UI.UserId) + @MaxRowNumberPlayer
		,UI.UserId
		,UI.UserName
		,UI.FirstName
		,UI.LastName
		,UI.UserEmail
		,UI.EmailVerified
		,UI.LastLogin
		,STUFF((SELECT ',' + OI.OrganizationName 
			FROM OrganizationInfo OI
			RIGHT JOIN OrganizationCoach OC
			ON OI.OrganizationId = OC.OrganizationId AND OC.DeletedDate IS NULL /*AND OP.ContractStatusId NOT IN (SELECT StatusId FROM ContractStatus WHERE StatusName IN ('Expired','Rejected','Released')) */
			WHERE OC.UserId = UI.UserId AND OI.DeletedDate IS NULL AND (ISNULL(@OrganizationId,0) = 0 OR OI.OrganizationId = @OrganizationId)
			FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,1,'') AS OrganizationName
		,EC.EditionCategoryName
		,STUFF((SELECT ',' + UR.RoleName
			FROM OrganizationUserRoles OUR
			RIGHT JOIN OrganizationCoach OC
			ON OUR.OrganizationId = OC.OrganizationId AND OUR.UserId = OC.UserId AND OC.DeletedDate IS NULL /*AND OP.ContractStatusId NOT IN (SELECT StatusId FROM ContractStatus WHERE StatusName IN ('Expired','Rejected','Released')) */
			LEFT JOIN UserRole UR ON UR.UserRoleId = OUR.UserRoleId
			WHERE OC.UserId = UI.UserId AND OUR.DeletedDate IS NULL AND (ISNULL(@OrganizationId,0) = 0 OR OC.OrganizationId = @OrganizationId)
			FOR XML PATH(''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,1,'') AS UserRoles
		--, STUFF(',' + SELECT OI.OrganizationName FROM OrganizationInfo OI JOIN OrgPlayer OP ON OP.OrganizationId = OI.OrganizationId JOIN OI ON OI.UserId = OP.UserId)
		from UserInfo UI
		JOIN EditionCategory EC ON EC.EditionCategoryId = UI.EditionCategoryId
		LEFT JOIN OrganizationCoach ORG ON ORG.UserId = UI.UserId
		WHERE
		(ISNULL(@OrganizationId,0) = 0 OR ORG.OrganizationId = @OrganizationId)
		AND EC.EditionCategoryName = 'COACH'
		AND UI.UserName NOT IN ('admin', 'manager')
		AND UI.DeletedDate IS NULL
		AND EC.DeletedDate IS NULL
		Group By UI.UserId, UI.UserName, UI.FirstName, UI.LastName, UI.UserEmail, UI.EmailVerified, UI.LastLogin, EC.EditionCategoryName, EC.EditionCategoryName
	END;
	
	-- ONLY Parent TYPE USERS
	IF ISNULL(@UserType,'') = '' OR @UserType = 'PR'
	BEGIN
		
		SET @MaxRowNumberPlayer  = (Select MAX(RowNumber) from #TMP_OrganizationUser)
		INSERT INTO #TMP_OrganizationUser(RowNumber, UserId, UserName, FirstName, LastName, UserEmail, EmailVerified, LastLogin, OrganizationName, EditionCategoryName, UserRoles)
		Select
			ROW_NUMBER() OVER(ORDER BY UI.UserId) + @MaxRowNumberPlayer
			,UI.UserId
			,UI.UserName
			,UI.FirstName
			,UI.LastName
			,UI.UserEmail
			,UI.EmailVerified
			,UI.LastLogin
			,NULL AS OrganizationName
			,EC.EditionCategoryName
			,EC.EditionCategoryName AS UserRoles
		FROM 
			UserInfo UI
		INNER JOIN 
			EditionCategory EC 
			ON EC.EditionCategoryId = UI.EditionCategoryId
		WHERE
			EC.EditionCategoryName = 'Parent'
			AND UI.DeletedDate IS NULL
			AND EC.DeletedDate IS NULL
		Group By UI.UserId, UI.UserName, UI.FirstName, UI.LastName, UI.UserEmail, UI.EmailVerified, UI.LastLogin, EC.EditionCategoryName
	END;
	
		
		SELECT * into #TMP_SearchedOrganizationUser FROM #TMP_OrganizationUser 
		Where
			UserName like '%' + @SearchText + '%'
			OR FirstName like '%' + @SearchText + '%'
			OR FirstName +' '+ LastName like '%' + @SearchText + '%'
			OR LastName +' '+ FirstName like '%' + @SearchText + '%'
			OR LastName like '%' + @SearchText + '%'
			OR UserEmail like '%' + @SearchText + '%'
		Order by FirstName;

	--PRINT 'manoj1';
	WITH T
     AS (SELECT RowNumber,
                Row_number() OVER (ORDER BY FirstName ) AS RN
         FROM   #TMP_SearchedOrganizationUser)
	UPDATE T
	SET    RowNumber = RN
	
	
	SELECT * FROM #TMP_SearchedOrganizationUser
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	Order By FirstName
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TMP_SearchedOrganizationUser

	IF ISNULL(@ShowAll,0) <> 1
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
END


