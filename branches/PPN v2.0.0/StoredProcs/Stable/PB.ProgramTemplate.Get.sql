
/*
Created by:      Sunil
Created Date:    7/1/2015
Desc:            To Get Data From [dbo].[ProgramTemplate] 
Test: 

EXEC [dbo].[PB.ProgramTemplate.Get]
@AgeGroupId = 0
,@OrganizationId = 0
,@RequestingUserId = 374

EXEC [dbo].[PB.ProgramTemplate.Get]
@PBTemplateId = 0
,@OrganizationId = 8
,@ProgramTypeId= 0
,@AgeGroupId = 0
,@PBSkillLevelId = 0
,@SportsId = 0
,@PassingScore = NULL
,@PBTemplateName = ''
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

ALTER PROCEDURE [dbo].[PB.ProgramTemplate.Get]
(
	@PBTemplateId INT = 0
	,@OrganizationId INT = 0
	,@ProgramTypeId INT = 0
	,@AgeGroupId INT = 0
	,@PBSkillLevelId INT = 0
	,@SportsId INT = 0
	,@PassingScore NUMERIC = NULL
	,@PBTemplateName VARCHAR(100) = ''
	,@IsActive BIT = 1
	,@RequestingUserId	INT = null
	/*,@CreatedBy INT = 0
	,@CreatedDate DATETIME = ''
	,@UpdatedBy INT = 0
	,@UpdatedDate DATETIME = ''
	,@DeletedBy INT = 0
	,@DeletedDate DATETIME = ''*/
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 1
) AS 
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE @TotalRecords INT = 0;
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY P.[PBTemplateId]))  AS RowNumber
	,P.PBTemplateId
	FROM
		[dbo].[PBTemplate] P WITH(NOLOCK)
	LEFT JOIN
		[dbo].[PBTemplateAgeGroup] A WITH (NOLOCK)
		ON P.PBTemplateId = A.PBTemplateId AND A.DeletedDate IS NULL
	LEFT JOIN	
		[dbo].[PBTemplateSports] S WITH (NOLOCK)
		ON P.PBTemplateId = S.PBTemplateId AND S.DeletedDate IS NULL
	WHERE 
		(ISNULL(@PBTemplateId,0) = 0 OR P.PBTemplateId = @PBTemplateId)
		AND (((P.OrganizationId = @OrganizationId OR P.OrganizationId IS NULL) AND P.SecurityType = 'OR') OR (P.CreatedBy = @RequestingUserId AND P.SecurityType = 'PR'))
		AND (ISNULL(@ProgramTypeId,0) = 0 OR P.ProgramTypeId = @ProgramTypeId)
		AND ((ISNULL(@AgeGroupId,0) = 0 OR A.AgeGroupId IN (@AgeGroupId,(SELECT GroupId FROM AgeGroup WHERE GroupName = 'All Ages'))) OR ((SELECT GroupId FROM AgeGroup WHERE GroupName = 'All Ages') = @AgeGroupId))
		AND (ISNULL(@PBSkillLevelId,0) = 0 OR P.PBSkillLevelId = @PBSkillLevelId)
		AND (ISNULL(@SportsId,0) = 0 OR S.SportsId = @SportsId)
		--AND (ISNULL(@PassingScore,0) = 0 OR P.PassingScore = @PassingScore)
		AND (ISNULL(@PBTemplateName,'') = '' OR P.PBTemplateName = @PBTemplateName)
		AND P.DeletedDate IS NULL
		AND P.IsPublished = 1
		AND ISNULL(P.IsActive,1) = (CASE WHEN @IsActive IS NULL THEN ISNULL(P.IsActive,1) ELSE @IsActive END)
	GROUP BY P.PBTemplateId
		/*AND (ISNULL(@CreatedBy,0) = 0 OR P.CreatedBy = @CreatedBy)
		AND (ISNULL(@CreatedDate,'') = '' OR P.CreatedDate = @CreatedDate)
		AND (ISNULL(@UpdatedBy,0) = 0 OR P.UpdatedBy = @UpdatedBy)
		AND (ISNULL(@UpdatedDate,'') = '' OR P.UpdatedDate = @UpdatedDate)
		AND (ISNULL(@DeletedBy,0) = 0 OR P.DeletedBy = @DeletedBy)
		AND (ISNULL(@DeletedDate,'') = '' OR P.DeletedDate = @DeletedDate)*/
	)


	SELECT
		RowNumber
		,ISNULL(P.[PBTemplateId],0) AS PBTemplateId
		,ISNULL(P.[OrganizationId],0) AS OrganizationId
		,ISNULL(P.[ProgramTypeId],0) AS ProgramTypeId
		--,ISNULL(P.[AgeGroupId],0) AS AgeGroupId
		,ISNULL(P.[PBSkillLevelId],0) AS PBSkillLevelId
		--,ISNULL(P.[SportsId],0) AS SportsId
		--,P.[PassingScore] AS PassingScore
		,ISNULL(P.[PBTemplateName],'') AS PBTemplateName
		, P.UseScore AS UseScore
		
	INTO #TBL_ProgramTemplate
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[PBTemplate] P  WITH(NOLOCK) 
		ON P.PBTemplateId = T.PBTemplateId

	 SELECT * FROM #TBL_ProgramTemplate
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_ProgramTemplate

	 SELECT
	 @PageNumber AS PageNumber
	 ,@PageSize AS PageSize
	 ,@TotalRecords AS TotalRecords
	 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
END

