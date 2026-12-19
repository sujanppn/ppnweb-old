
/*
Created by:      Prashant
Created Date:    3/23/2015
Desc:            To Get Data From [dbo].[PlayingCategory] 
Test: 

EXEC [dbo].[sp.PlayingCategory.Get]
@PlayingCategoryId = 0
,@OrganizationId = 1060
,@SportsId = 1
,@AgeGroupId = 0
,@TeamSkillLevelId = 0
,@PageNumber = 1
,@PageSize = 2
,@ShowDeleted = 0
,@ShowAll = 1

*/
--Select * from PlayingCategory
/*
Updated By: Vivek
Change Log Date: 4/6/2015
Desc: Added column GroupName and TeamSkillName in output table
*/

ALTER PROCEDURE [dbo].[sp.PlayingCategory.Get]
(
	@PlayingCategoryId INT = NULL
	,@OrganizationId INT = NULL
	,@SportsId INT = NULL
	,@AgeGroupId INT = NULL
	,@TeamSkillLevelId INT = NULL
	,@UserId INT = NULL
	,@PageNumber INT = 1
	,@RequestingUserId	INT = NULL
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
	(ROW_NUMBER() OVER(ORDER BY P.[PlayingCategoryName]))  AS RowNumber
	,P.PlayingCategoryId
	FROM
	[dbo].[PlayingCategory] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@PlayingCategoryId,0) = 0 OR P.PlayingCategoryId = @PlayingCategoryId)
		AND (ISNULL(@OrganizationId,0) = 0 OR P.OrganizationId = @OrganizationId)
		AND (ISNULL(@SportsId,0) = 0 OR P.SportsId = @SportsId)
		AND (ISNULL(@AgeGroupId,0) = 0 OR P.AgeGroupId = @AgeGroupId)
		AND (ISNULL(@TeamSkillLevelId,0) = 0 OR P.TeamSkillLevelId = @TeamSkillLevelId)
		AND (P.DeletedDate IS NULL)
		AND (P.IsActive = 1)
	)
	SELECT
		RowNumber
		,ISNULL(P.[PlayingCategoryId],0) AS PlayingCategoryId
		,ISNULL(P.[OrganizationId],0) AS OrganizationId
		,ISNULL(P.[SportsId],0) AS SportsId
		,ISNULL(P.[AgeGroupId],0) AS AgeGroupId
		,ISNULL(AG.[GroupName],'') AS GroupName
		,ISNULL(P.[TeamSkillLevelId],0) AS TeamSkillLevelId
		,ISNULL(TSL.[TeamSkillName],'') AS TeamSkillName
		,ISNULL(P.[PlayingCategoryName],'') AS PlayingCategoryName
		,ISNULL(P.IsActive, 0) AS IsActive
		,ISNULL(P.[MaxRosterSize],'') AS MaxRosterSize
		,ISNULL(P.[MinRosterSize],'') AS MinRosterSize	
		,ISNULL(P.UseSettingsToAll, 0) AS UseSettingsToAll
	INTO #TBL_PlayingCategory
	FROM 
	TMP_TBL T
	 INNER JOIN
	[dbo].[PlayingCategory] P  WITH(NOLOCK) ON P.PlayingCategoryId = T.PlayingCategoryId
		LEFT JOIN 
	[dbo].[AgeGroup] AG ON AG.GroupId = P.AgeGroupId AND AG.IsActive = 1 AND AG.DeletedDate IS NULL
		LEFT JOIN
	[dbo].[TeamSkillLevel] TSL ON  TSL.TeamSkillLevelId = P.TeamSkillLevelId AND TSL.IsActive = 1 AND TSL.DeletedDate IS NULL


	 SELECT * FROM #TBL_PlayingCategory
	 WHERE 
	 (@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	 AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	ORDER BY RowNumber;
	
	 -- Finally Bind Pagination Info
	 SELECT @TotalRecords = COUNT(1) FROM #TBL_PlayingCategory

	 IF (@ShowAll <> 1)
		BEGIN
			 SELECT
				 @PageNumber AS PageNumber
				 ,@PageSize AS PageSize
				 ,@TotalRecords AS TotalRecords
			 ,CAST(CEILING(CAST(@TotalRecords AS FLOAT) / @PageSize) AS INT) AS TotalPages
		END
END;



