/*
Created by:      RAJ SILWAL
Created Date:    9/9/2016
Desc:            To Get Data From [dbo].[OrgGroupMember] 
Test: 
EXEC [dbo].[sp.OrgGroupMember.Get]
@OrgGroupMemberId = 0
,@OrgGroupId = 106
,@UserId = 0
,@PageNumber = 1
,@PageSize = 2
,@ShowAll = 1
,@RootURL = 'http://localhost'
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.OrgGroupMember.Get]
(

	@OrgGroupMemberId INT = 0
	,@OrgGroupId INT = 0
	,@UserId INT = NULL	
	,@RequestingUserId INT = NULL
	,@PageNumber INT = 1
	,@PageSize INT = 20
	,@ShowAll INT = 0
	,@RootURL VARCHAR(200) = ''
) AS 
BEGIN

	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY REPLACE(UI.FullName,' ','')))  AS RowNumber
	,O.OrgGroupMemberId
	FROM
	[dbo].[OrgGroupMember] O WITH(NOLOCK)
	INNER JOIN
		VW_UserProfile UI WITH (NOLOCK)
		ON UI.UserId = O.UserId
	WHERE 
		(ISNULL(@OrgGroupMemberId,0) = 0 OR O.OrgGroupMemberId = @OrgGroupMemberId)
		AND (ISNULL(@OrgGroupId,0) = 0 OR O.OrgGroupId = @OrgGroupId)
		AND (ISNULL(@UserId,0) = 0 OR O.UserId = @UserId)	
		AND (O.DeletedDate IS NULL)
	)
	 SELECT T.RowNumber,
				O.OrgGroupMemberId,
				O.OrgGroupId,
				O.UserId, 
				(CASE WHEN UP.[UserProfileImage] IS NOT NULL AND UP.[UserProfileImage] <> '' THEN ''+@RootURL + ''+UP.[UserProfileImage] ELSE '' END) AS UserImage,
				UI.FullName As UserName,
				UI.FullName As FullName,
				EC.EditionCategoryName AS UserType	
				,UI.UserEmail AS UserEmail
				,UP.PhoneNumber AS PhoneNumber
				,UP.Gender AS Gender
				,UP.BirthDate AS BirthDate
				,UP.HighSchoolGraduation AS GraduationYear 
				,ISNULL(CS.StatusName,'') AS UserStatusName
				,ISNULL(CS.LookUpname,'') AS UserStatusLookUpName
	INTO #TBL_OrgGroupMember
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[OrgGroupMember] O  WITH(NOLOCK) 
		ON O.OrgGroupMemberId = T.OrgGroupMemberId
	INNER JOIN 
		VW_UserProfile UI 
		ON UI.UserId = O.UserId
	INNER JOIN 
		UserProfile UP 
		ON UP.UserId = O.UserId
	INNER JOIN 
		EditionCategory EC 
		ON UI.EditionCategoryId =EC.EditionCategoryId
	INNER JOIN
		OrgGroup OG
		ON OG.OrgGroupId = O.OrgGroupId
	LEFT JOIN
		VWOrgUserLatestStatus VOLS
		ON VOLS.OrganizationId = OG.OrganizationId
		AND VOLS.UserId = O.UserId
	LEFT JOIN
		ContractStatus CS
		ON CS.StatusId = VOLS.UserStatusId
		
		

	 SELECT * FROM #TBL_OrgGroupMember
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber;
	 
	 
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_OrgGroupMember

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END
