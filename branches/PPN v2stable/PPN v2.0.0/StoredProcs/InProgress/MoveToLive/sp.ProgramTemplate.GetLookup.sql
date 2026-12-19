
/* This procedure is used to get lookup list of Program Template
Created by:      Vivek Shrestha
Created Date:    12-Jan-2016
Desc:            To Get ProgramTemplate Lookup Data From [dbo].[PBTemplate] with search and filter feature
Test: 

EXEC [dbo].[sp.ProgramTemplate.GetLookup]
@SearchText = ''
,@OrganizationId= 0
,@AgeGroupId  = 1
,@Field = ''
,@Dir = null
,@PageSize = 20
,@PageNumber = 1
,@RequestingUserId = 335

EXEC [dbo].[sp.ProgramTemplate.GetLookup]
@PBTemplateId = 0
,@SearchText = ''
,@PBTemplateName = ''
,@Description = ''
,@ProgramTypeId = 0
,@PBSkillLevelId = 0
,@MinimumAge = 0
,@SecurityType = ''
,@Price = 0.0
,@CanMakeCopy = 1
,@Notes = ''
,@PBTemplateCategoryId = 0
,@RequestingUserId = null
,@field = ''
,@dir = null
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1
*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ProgramTemplate.GetLookup]
(
	@PBTemplateId INT = 0
	,@SportsId INT = 0
	,@SearchText	VARCHAR(100) = ''
	,@PBTemplateName VARCHAR(200) = ''
	,@Description VARCHAR(MAX) = ''
	,@OrganizationId INT = 0
	,@ProgramTypeId INT = 0
	,@AgeGroupId INT = 0
	,@PBSkillLevelId INT = 0
	,@MinimumAge INT = 0
	,@SecurityType CHAR(2) = ''
	,@Price MONEY = 0.0
	,@CanMakeCopy BIT = 1
	,@Notes VARCHAR(MAX) = ''
	,@PBTemplateCategoryId INT = 0
	,@UserId		INT = NULL
	,@RequestingUserId	INT
	,@Field 	VARCHAR(40)
	,@Dir		VARCHAR(5)
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
) AS 
BEGIN
	
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0, @IsParent BIT = 0;
	
	DECLARE @UserEditionCategory VARCHAR(30) = ''
	SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
		JOIN
	EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @UserId 
		AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
		
	---
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @Userid
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
		
	IF ISNULL(@SportsId,0) = 0 
	BEGIN
		IF ISNULL(@OrganizationId,0) <> 0 
		BEGIN
			SELECT @SportsId = DefaultSportsId 
			FROM 
				[dbo].[OrganizationInfo]  WITH (NOLOCK)
			WHERE 
				OrganizationId = @OrganizationId
				AND DeletedDate IS NULL;
		END;
		ELSE
			SET @SportsId = 1;
	END;
	
	IF (@UserEditionCategory = 'Player')
	BEGIN
		Set @OrganizationId = 0
	END
	ELSE IF (@UserEditionCategory = 'Coach')
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM OrganizationCoach OC 
						JOIN 
					UserInfo UI ON OC.UserId = UI.UserId
					INNER JOIN
						VWOrgUserLatestStatus VUL
						ON OC.OrganizationId = VUL.OrganizationId
						AND OC.UserId = VUL.UserId
					INNER JOIN 
						ContractStatus CS 
						ON VUL.UserStatusId = CS.StatusId 
						AND CS.DeletedDate IS NULL
					WHERE
					UI.UserId = @RequestingUserId
					AND OC.OrganizationId = @OrganizationId
					AND CS.LookupName = 'activeUserstatus'
					--AND @CurDate BETWEEN VLS.EffectiveDate AND EffectiveToDate
					AND UI.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL)
		BEGIN
			Set @OrganizationId = 0
		END
	END;
	
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY P.[PBTemplateName]))  AS RowNumber
	,P.PBTemplateId
	--,([dbo].[fn.PBTemplate.List] (P.PBTemplateId, @RequestingUserId)) AS CanList
	FROM
		[dbo].[PBTemplate] P WITH(NOLOCK)
	LEFT JOIN
		[dbo].[PBTemplateAgeGroup] A WITH (NOLOCK)
		ON P.PBTemplateId = A.PBTemplateId AND A.DeletedDate IS NULL
	WHERE 
		(ISNULL(@PBTemplateId,0) = 0 OR P.PBTemplateId = @PBTemplateId)
		AND (ISNULL(@PBTemplateName,'') = '' OR P.PBTemplateName = @PBTemplateName)
		AND (ISNULL(@Description,'') = '' OR P.Description = @Description)
		AND ((P.OrganizationId = @OrganizationId AND P.SecurityType = 'OR') 
			OR (P.CreatedBy = @RequestingUserId AND P.SecurityType <> 'OR' ) OR 
			(P.CreatedBy <> @RequestingUserId AND @IsParent = 1 AND P.CreatedBy = @UserId) )
		AND (ISNULL(@ProgramTypeId,0) = 0 OR P.ProgramTypeId = @ProgramTypeId)
		AND ((ISNULL(@AgeGroupId,0) = 0 OR A.AgeGroupId IN (@AgeGroupId,(SELECT GroupId FROM AgeGroup WHERE GroupName = 'All Ages' AND SportsId = @SportsId))) OR ((SELECT GroupId FROM AgeGroup WHERE GroupName = 'All Ages' AND SportsId = @SportsId) = @AgeGroupId))
		AND (ISNULL(@PBSkillLevelId,0) = 0 OR P.PBSkillLevelId = @PBSkillLevelId)
		AND (ISNULL(@MinimumAge,0) = 0 OR P.MinimumAge = @MinimumAge)
		AND (ISNULL(@SecurityType,'') = '' OR P.SecurityType = @SecurityType)
		AND (ISNULL(@Price,0.0) = 0.0 OR P.Price = @Price)
		AND (ISNULL(@CanMakeCopy,1) = 1 OR P.CanMakeCopy = @CanMakeCopy)
		AND (ISNULL(@Notes,'') = '' OR P.Notes = @Notes)
		AND (ISNULL(@PBTemplateCategoryId,0) = 0 OR P.PBTemplateCategoryId = @PBTemplateCategoryId)
		AND (P.DeletedDate IS NULL OR (@ShowDeleted = 1))
	Group By P.PBTemplateId,PBTemplateName
	)
	SELECT
		RowNumber
		,ISNULL(P.[PBTemplateId],0) AS PBTemplateId
		,ISNULL(P.PBTemplateName,'') AS PBTemplateName
		,(SELECT ProgramTypeName FROM [dbo].[ProgramType] WITH (NOLOCK) 
			WHERE ProgramTypeId = P.ProgramTypeId AND DeletedDate IS NULL) AS ProgramTypeName
		,(SELECT STUFF((SELECT ', ' + GroupName FROM [dbo].[PBTemplateAgeGroup] PTA WITH (NOLOCK)
			INNER JOIN [dbo].[AgeGroup] A WITH (NOLOCK) ON PTA.AgeGroupId = A.GroupId
			WHERE PTA.PBTemplateId = P.PBTemplateId
			AND PTA.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As AgeGroupsName
	INTO #TBL_PBTemplate
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[PBTemplate] P  WITH(NOLOCK) 
		ON P.PBTemplateId = T.PBTemplateId
		
	/*WITH Parent(PBCategoryId, CategoryName, ParentCategoryId) AS
			(SELECT PBCategoryId, CategoryName, ParentCategoryId
				FROM [dbo].[PBCategory] WITH (NOLOCK)
				WHERE PBCategoryId = P.PBCategoryId AND DeletedDate IS NULL
			UNION ALL
			SELECT child.PBCategoryId, child.CategoryName, Child.ParentCategoryId
			FROM [dbo].[PBCategory] AS child WITH(NOLOCK), Parent
			WHERE Parent.ParentCategoryId = child.PBCategoryId)
			SELECT @CategoryName = STUFF((SELECT '-' + CategoryName FROM Parent order by PBCategoryId  FOR XML PATH('')),1,1,'')
			
	UPDATE #TBL_PBTemplate
		SET CategoryName = @CategoryName*/
		
	--========= ADDED FOR SEARCH TEXT ======== 
	SELECT * INTO #TBL_PBTemplate1 FROM #TBL_PBTemplate WHERE 1 = 0;
	
	IF ISNULL(@SearchText,'') <> ''
	BEGIN
		INSERT INTO #TBL_PBTemplate1
		SELECT *
		FROM 
			#TBL_PBTemplate
		WHERE 
			PBTemplateName LIKE '%'+@SearchText+'%'
			OR ProgramTypeName LIKE '%'+@SearchText+'%'
			OR AgeGroupsName LIKE '%'+@SearchText+'%'
	END;
	ELSE
		INSERT INTO #TBL_PBTemplate1
		SELECT *
		FROM 
			#TBL_PBTemplate
	
	
	--========= ADDED FOR SEARCH TEXT ======== END ==	
		
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #TBL_PBTemplate2 FROM #TBL_PBTemplate WHERE 1 = 0;
	
	ALTER TABLE #TBL_PBTemplate2 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_PBTemplate2
									SELECT * FROM #TBL_PBTemplate1 ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END

	SELECT * FROM #TBL_PBTemplate2
	WHERE 
	(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize));
	
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_PBTemplate2;
	
	-- ONLY WHEN SHOW ALL IS 0
	IF @ShowAll <> 1 
	BEGIN
		SELECT
		@PageNumber AS PageNumber
		,@PageSize AS PageSize
		,@TotalRecords AS TotalRecords
		,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
	END;
	
END
