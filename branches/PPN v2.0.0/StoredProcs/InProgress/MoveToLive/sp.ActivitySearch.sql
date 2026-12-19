

/* This procedure is used to search Activities
Created by:      Manoj Kumar Shrestha
Created Date:    12-Oct-2015
Desc:            To Get Data From [dbo].[PBActivity] 
Test: 
EXEC [dbo].[sp.ActivitySearch]
@PBActivityId = 0
,@PBActivityTypeId = 0
,@SearchText	= 'my-activity'
,@ActivityName  = ''
,@Description  = ''
,@RequestingUserId = 3
,@organizationId=2
,@PageNumber = 1
,@PageSize = 7
,@ShowDeleted = 0
,@ShowAll = 1
*/


/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ActivitySearch]
(
	@PBActivityId INT = 0
	,@SearchText	VARCHAR(100) = ''
	,@ActivityName VARCHAR(200) = ''
	,@Description VARCHAR(MAX) = ''
	,@OrganizationId INT = NULL
	,@PBTemplateCategoryId INT = 0
	,@PBActivityTypeId INT = 0
	,@PBActivityCategoryId INT = 0
	,@ActivityClassificationId INT = 0
	,@ActivitySubTypeId INT = 0
	,@IntensityId INT = 0
	,@PBSkillLevelId INT = 0
	,@MinimumAge INT = 0
	,@SuggestedDuration INT = 0
	,@MeasurementTypeId INT = 0
	,@MeasurementUnitId INT = 0
	,@IsAccuracyRequired BIT = 1
	,@SecurityType CHAR(2) = ''
	,@Price MONEY = 0.0
	,@CanMakeCopy BIT = 1
	,@IsPublished BIT = 1
	,@IsActive BIT = 1
	,@RequestingUserId	INT
	,@PageNumber INT = 1
	,@ShowDeleted SMALLINT = 0
	,@PageSize INT = 20
	,@ShowAll INT = 0
	
) AS 
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TotalRecords INT = 0;

	DECLARE @UserEditionCategory VARCHAR(30) = ''
	SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
		JOIN
	EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId 
		AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
	
	IF (@UserEditionCategory = 'Player')
	BEGIN
		Set @OrganizationId = 0
	END
	ELSE IF (@UserEditionCategory = 'Coach')
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM OrganizationCoach OC 
					INNER JOIN 
						UserInfo UI 
						ON OC.UserId = UI.UserId
					INNER  JOIN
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

	print cast(@OrganizationId as varchar(4));
			
	WITH TMP_TBL AS
	(
	SELECT
	(ROW_NUMBER() OVER(ORDER BY P.[ActivityName]))  AS RowNumber
	,P.PBActivityId
	, [dbo].[fn.Activity.CanUse] (P.PBActivityId, @RequestingUserId) ReadPermission
	FROM
	[dbo].[PBActivity] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@PBActivityId,0) = 0 OR P.PBActivityId = @PBActivityId)
		AND (ISNULL(@ActivityName,'') = '' OR P.ActivityName = @ActivityName)
		AND (ISNULL(@Description,'') = '' OR P.Description = @Description)
		AND ((P.OrganizationId = @OrganizationId AND P.SecurityType = 'OR') OR (P.CreatedBy = @RequestingUserId ) OR P.SecurityType = 'SY')
		AND (ISNULL(@PBTemplateCategoryId,0) = 0 OR P.PBTemplateCategoryId = @PBTemplateCategoryId)
		AND (ISNULL(@PBActivityTypeId,0) = 0 OR P.PBActivityTypeId = @PBActivityTypeId)
		AND (ISNULL(@PBActivityCategoryId,0) = 0 OR P.PBActivityCategoryId = @PBActivityCategoryId)
		AND (ISNULL(@ActivityClassificationId,0) = 0 OR P.ActivityClassificationId = @ActivityClassificationId)
		AND (ISNULL(@ActivitySubTypeId,0) = 0 OR P.ActivitySubTypeId = @ActivitySubTypeId)
		AND (ISNULL(@IntensityId,0) = 0 OR P.IntensityId = @IntensityId)
		AND (ISNULL(@PBSkillLevelId,0) = 0 OR P.PBSkillLevelId = @PBSkillLevelId)
		AND (ISNULL(@MinimumAge,0) = 0 OR P.MinimumAge = @MinimumAge)
		AND (ISNULL(@SuggestedDuration,0) = 0 OR P.SuggestedDuration/60 = @SuggestedDuration)
		AND (ISNULL(@MeasurementTypeId,0) = 0 OR P.MeasurementTypeId = @MeasurementTypeId)
		AND (ISNULL(@MeasurementUnitId,0) = 0 OR P.MeasurementUnitId = @MeasurementUnitId)
		AND (ISNULL(@IsAccuracyRequired,1) = 1 OR P.IsAccuracyRequired = @IsAccuracyRequired)
		AND (ISNULL(@SecurityType,'') = '' OR P.SecurityType = @SecurityType)
		AND (ISNULL(@Price,0.0) = 0.0 OR P.Price = @Price)
		AND (ISNULL(@CanMakeCopy,1) = 1 OR P.CanMakeCopy = @CanMakeCopy)
		AND P.IsPublished = (CASE WHEN @IsPublished IS NULL THEN P.IsPublished  ELSE @IsPublished END )
		AND P.IsActive = (CASE WHEN @IsActive IS NULL THEN P.IsActive ELSE @IsActive END)
		AND (P.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	SELECT
		RowNumber
		,ISNULL(P.[PBActivityId],0) AS PBActivityId
		,ISNULL(P.[ActivityName],'') AS ActivityName
		,ISNULL(P.[Description],'') AS Description
		,ISNULL(P.[MeasurementTypeId],0) AS MeasurementTypeId
		/*,(SELECT MeasurementName FROM [dbo].[MeasurementType] WITH (NOLOCK) 
			WHERE TypeId = P.MeasurementTypeId AND DeletedDate IS NULL) AS MeasurementTypeName*/
		,ISNULL(P.[MeasurementUnitId],0) AS MeasurementUnitId
		/*,(SELECT UnitName FROM [dbo].[MeasurementUnit] WITH (NOLOCK) 
			WHERE MeasurementId = P.MeasurementUnitId AND DeletedDate IS NULL) AS MeasurementUnitName*/
		,ISNULL(P.[MeasurementTypeId2],0) AS MeasurementTypeId2
		,ISNULL(P.[MeasurementUnitId2],0) AS MeasurementUnitId2
		,ISNULL(P.[MeasurementTypeId3],0) AS MeasurementTypeId3
		,ISNULL(P.[MeasurementUnitId3],0) AS MeasurementUnitId3
		,ISNULL(P.UseSet,0) AS UseSet
		,P.TotalSets As TotalSets
		,P.TotalReps AS TotalReps
		,p.Tempo AS Tempo
		,ISNULL(P.[SuggestedDuration],0)/60 AS SuggestedDuration
		,P.SecurityType AS SecurityType
		,(CASE WHEN P.SecurityType = 'PU' THEN 'PUBLIC' WHEN P.SecurityType = 'OR' THEN 'ORGANIZATION' WHEN P.SecurityType = 'SY' THEN 'SYSTEM' ELSE 'PRIVATE' END) AS SecurityTypeFullName
		,ISNULL(P.[Price],0.0) AS Price
		,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
						+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) + ' '
						/*+'"FileName":' + '"' + FileName  + '" ,'
						+'"FileType":' + '"' + FileType  + '" ,'
						+'"FileExtension":' + '"' + FileExtension  + '" ,'
						+'"MimeType":' + '"' + MimeType  + '" ,'
						+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0) */ + '}'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = P.PBActivityId
				AND FileType = 'V'
				AND DeletedDate IS NULL FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' AS VideoPath
		,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) /*+ ','
						+'"FileName":' + '"' + FileName  + '" ,'
						+'"FileType":' + '"' + FileType  + '" ,'
						+'"FileExtension":' + '"' + FileExtension  + '" ,'
						+'"MimeType":' + '"' + MimeType  + '" ,'
						+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0) */+ '}'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = P.PBActivityId
				AND FileType = 'I'
				AND DeletedDate IS NULL FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' AS ImagePath
		,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) /*+ ','
						+'"FileName":' + '"' + FileName  + '" ,'
						+'"FileType":' + '"' + FileType  + '" ,'
						+'"FileExtension":' + '"' + FileExtension  + '" ,'
						+'"MimeType":' + '"' + MimeType  + '" ,'
						+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0)*/ + '}'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = P.PBActivityId
				AND FileType = 'D'
				AND DeletedDate IS NULL FOR XML PATH ('') , root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' AS InstructionFilePath
		
	INTO #TBL_PBActivity
	FROM 
		TMP_TBL T
	INNER JOIN 
		[dbo].[PBActivity] P  WITH(NOLOCK) 
		ON P.PBActivityId = T.PBActivityId
	LEFT JOIN
		[dbo].[PBActivityType] PBAT  WITH(NOLOCK) 
		ON PBAT.PBActivityTypeId = P.PBActivityTypeId AND PBAT.DeletedDate IS NULL
	WHERE T.ReadPermission = 1
	ORDER BY P.ActivityName
		
	--========= ADDED FOR SEARCH TEXT ======== 
	SELECT * INTO #TBL_PBActivity1 FROM #TBL_PBActivity WHERE 1 = 0;
	
	IF ISNULL(@SearchText,'') <> ''
	BEGIN
		INSERT INTO #TBL_PBActivity1
		SELECT ROW_NUMBER() OVER(Order by ActivityName),PBActivityId,ActivityName,Description
		,MeasurementTypeId,MeasurementUnitId,MeasurementTypeId2,MeasurementUnitId2,MeasurementTypeId3
		,MeasurementUnitId3,UseSet,TotalSets,TotalReps,Tempo,SuggestedDuration,SecurityType,SecurityTypeFullName
		,Price,VideoPath,ImagePath,InstructionFilePath
		FROM 
			#TBL_PBActivity
		WHERE 
			ActivityName LIKE '%'+@SearchText+'%'
	END;
	ELSE
		INSERT INTO #TBL_PBActivity1
		SELECT *
		FROM 
			#TBL_PBActivity
	
	/*;WITH T AS
	(SELECT RowNumber, (ROW_NUMBER() OVER(ORDER BY PBActivityId))  AS NewRowNumber 
		FROM #TBL_PBActivity1)
	UPDATE
		T
	SET RowNumber = NewRowNumber

	select * from #TBL_PBActivity1*/
	
	/*WITH T
     AS (SELECT RowNumber,
                Row_number() OVER (ORDER BY FirstName ) AS RN
         FROM   #TMP_SearchedOrganizationUser)
	UPDATE T
	SET    RowNumber = RN*/
	
	--========= ADDED FOR SEARCH TEXT ======== END ==	
		
	-- ADDED FOR SORTING PURPOSE ONLY ======
	/*SELECT * INTO #TBL_PBActivity2 FROM #TBL_PBActivity WHERE 1 = 0;
	
	ALTER TABLE #TBL_PBActivity2 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_PBActivity2
									SELECT * FROM #TBL_PBActivity1 ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	*/

	SELECT * FROM #TBL_PBActivity1
	WHERE 
	(@ShowAll =1 OR (RowNumber > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber <=((@PageNumber-1) * @PageSize) +@PageSize))
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_PBActivity1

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
