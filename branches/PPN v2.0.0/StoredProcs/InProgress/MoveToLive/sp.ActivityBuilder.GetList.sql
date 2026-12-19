/* This procedure is used to get list of Activity
Created by:      Manoj Kumar Shrestha
Created Date:    28-Sep-2015
Desc:            To Get Data From [dbo].[PBActivity] 
Test: 
EXEC [dbo].[sp.ActivityBuilder.GetList]
@OrganizationId = 2
,@SearchText = ''
,@RequestingUserId = 321
,@Field = ''
,@Dir = ''
,@PageNumber = 1
,@PageSize = 100
,@ShowAll = 0
*/

/*
Updated By: Manoj Kumar Shrestha
Change Log Date: 15-Oct-2015
Desc: IsActivityUsed: if activity is already used in template then do not allow to edit the Activity, CanEdit: if CanEdit is true then user can edit the activity but if IsActivityUsed is true then can not edit.

Updated By: Manoj Kumar Shrestha
Change Log Date: 25-Jan-2019
Desc: ActivityCategory list is same for baseball and softball so hardcode is done for it.
*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilder.GetList]
(
	@PBActivityId INT = 0
	,@SearchText	VARCHAR(100) = ''
	,@ActivityName VARCHAR(200) = ''
	,@Description VARCHAR(MAX) = ''
	,@OrganizationId INT = NULL
	--,@SportsId		INT = NULL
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
	,@ActivityGroupId INT = 0
	,@IsAccuracyRequired BIT = 1
	,@SecurityType CHAR(2) = ''
	,@Price MONEY = 0.0
	,@CanMakeCopy BIT = 1
	,@IsActive BIT = 1
	,@IsMyDrill			BIT = 0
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
	DECLARE @TotalRecords INT = 0,@SportsId INT;
	DECLARE @NextSportsId INT;

	DECLARE @UserEditionCategory VARCHAR(30) = ''
	SELECT @UserEditionCategory = EC.EditionCategoryName FROM UserInfo UI 
		JOIN
	EditionCategory EC ON UI.EditionCategoryId = EC.EditionCategoryId
	WHERE 
		UI.UserId = @RequestingUserId 
		AND UI.DeletedDate IS NULL AND EC.DeletedDate IS NULL
		
	
	
	IF (@UserEditionCategory = 'Player')
	BEGIN
		--IF NOT EXISTS (SELECT 1 FROM OrgPlayer OP 
		--				JOIN 
		--			UserInfo UI ON OP.UserId = UI.UserId
		--				JOIN 
		--			ContractStatus CS ON CS.StatusId = OP.ContractStatusId
		--			WHERE
		--			UI.UserId = @RequestingUserId
		--			AND OP.OrganizationId = @OrganizationId
		--			AND CS.StatusName NOT IN ('Expired','Rejected','Released')
		--			AND UI.DeletedDate IS NULL
		--			AND OP.DeletedDate IS NULL
		--			AND CS.DeletedDate IS NULL)
		--BEGIN
		Set @OrganizationId = 0
		--END
	END
	ELSE IF (@UserEditionCategory = 'Coach')
	BEGIN
		IF NOT EXISTS (SELECT 1 FROM OrganizationCoach OC 
						JOIN 
					UserInfo UI ON OC.UserId = UI.UserId
					LEFT  JOIN
						VWTerminatedUser VTU
						ON OC.OrganizationId = VTU.OrganizationId
						AND OC.UserId = VTU.UserId
					WHERE
					UI.UserId = @RequestingUserId
					AND OC.OrganizationId = @OrganizationId
					AND VTU.OrgUserStatusId IS NULL
					AND UI.DeletedDate IS NULL
					AND OC.DeletedDate IS NULL)
		BEGIN
			Set @OrganizationId = 0
		END
	END;
	
	-- get the sportsId of the Organization
	IF @OrganizationId <> 0
	BEGIN
		SELECT @SportsId = DefaultSportsId FROM dbo.OrganizationInfo WHERE OrganizationId = @OrganizationId;
		
		--======== PBActivityCategory == same for baseball and softball ============
		
		
		IF EXISTS (SELECT 1 FROM SportsType
					WHERE 
						SportsId = @SportsId
						AND DefSportsId = 'baseball'
						AND DeletedDate IS NULL)
		BEGIN
			SELECT @NextSportsId = SportsId
			FROM 
				SportsType
			WHERE 
				DefSportsId = 'softball'
				AND DeletedDate IS NULL;
		END;
		
		IF EXISTS (SELECT 1 FROM SportsType
					WHERE 
						SportsId = @SportsId
						AND DefSportsId = 'softball'
						AND DeletedDate IS NULL)
		BEGIN
			SELECT @NextSportsId = SportsId
			FROM 
				SportsType
			WHERE 
				DefSportsId = 'baseball'
				AND DeletedDate IS NULL;
		END;
		
		--======== PBActivityCategory == same for baseball and softball ============
	END;
	
	CREATE TABLE #Tmp_ActivityList
	(
		RowNumber INT
		,PBActivityId	INT
		,CanList 	BIT
	);
	
	IF @IsMyDrill = 1 
	BEGIN
		INSERT INTO #Tmp_ActivityList
		(RowNumber, PBActivityId, CanList)
		SELECT
			(ROW_NUMBER() OVER(ORDER BY P.[ActivityName]))  AS RowNumber
			,P.PBActivityId
			,([dbo].[fn.Activity.List] (P.PBActivityId, @RequestingUserId)) as CanList
		FROM
			[dbo].[PBActivity] P WITH(NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PT WITH(NOLOCK)
			ON PT.PBActivityTypeId = P.PBActivityTypeId
		LEFT JOIN
			dbo.PBActivitySports PS
			ON PS.PBActivityId = P.PBActivityId
			AND PS.DeletedDate IS NULL
		WHERE 
			(ISNULL(@PBActivityId,0) = 0 OR P.PBActivityId = @PBActivityId)
			AND (ISNULL(@ActivityName,'') = '' OR P.ActivityName = @ActivityName)
			AND (ISNULL(@Description,'') = '' OR P.Description = @Description)
			AND (P.CreatedBy = @RequestingUserId ) 
			AND PT.LookUpName = 'Drill' 
			AND (PS.SportsId = @SportsId OR PS.SportsId = @NextSportsId OR PS.SportsId IS NULL)
			AND (ISNULL(@PBTemplateCategoryId,0) = 0 OR P.PBTemplateCategoryId = @PBTemplateCategoryId)
			AND (ISNULL(@PBActivityTypeId,0) = 0 OR P.PBActivityTypeId = @PBActivityTypeId)
			AND (ISNULL(@PBActivityCategoryId,0) = 0 OR P.PBActivityCategoryId = @PBActivityCategoryId)
			AND (ISNULL(@ActivityClassificationId,0) = 0 OR P.ActivityClassificationId = @ActivityClassificationId)
			AND (ISNULL(@ActivitySubTypeId,0) = 0 OR P.ActivitySubTypeId = @ActivitySubTypeId)
			AND (ISNULL(@IntensityId,0) = 0 OR P.IntensityId = @IntensityId)
			AND (ISNULL(@PBSkillLevelId,0) = 0 OR P.PBSkillLevelId = @PBSkillLevelId)
			AND (ISNULL(@MinimumAge,0) = 0 OR P.MinimumAge = @MinimumAge)
			AND (ISNULL(@SuggestedDuration,0) = 0 OR P.SuggestedDuration/60 = @SuggestedDuration)
			--AND (ISNULL(@SuggestedDuration,0) = 0 OR CAST(P.SuggestedDuration/60.0 AS NUMERIC(6,2)) = @SuggestedDuration)
			AND (ISNULL(@MeasurementTypeId,0) = 0 OR P.MeasurementTypeId = @MeasurementTypeId)
			AND (ISNULL(@MeasurementUnitId,0) = 0 OR P.MeasurementUnitId = @MeasurementUnitId)
			AND (ISNULL(@IsAccuracyRequired,1) = 1 OR P.IsAccuracyRequired = @IsAccuracyRequired)
			AND (ISNULL(@SecurityType,'') = '' OR P.SecurityType = @SecurityType)
			AND (ISNULL(@Price,0.0) = 0.0 OR P.Price = @Price)
			AND (ISNULL(@CanMakeCopy,1) = 1 OR P.CanMakeCopy = @CanMakeCopy)
			AND ISNULL(P.IsActive,1) =  (CASE WHEN @IsActive IS NULL THEN ISNULL(P.IsActive,1) ELSE @IsActive END)
			AND (P.DeletedDate IS NULL OR (@ShowDeleted = 1));
		
	END;
	ELSE
	BEGIN
		INSERT INTO #Tmp_ActivityList
		(RowNumber, PBActivityId, CanList)
		SELECT
			(ROW_NUMBER() OVER(ORDER BY P.[ActivityName]))  AS RowNumber
			,P.PBActivityId
			,([dbo].[fn.Activity.List] (P.PBActivityId, @RequestingUserId)) as CanList
		FROM
			[dbo].[PBActivity] P WITH(NOLOCK)
		INNER JOIN
			[dbo].[PBActivityType] PT WITH(NOLOCK)
			ON PT.PBActivityTypeId = P.PBActivityTypeId
		LEFT JOIN
			dbo.PBActivitySports PS
			ON PS.PBActivityId = P.PBActivityId
			AND PS.DeletedDate IS NULL
		WHERE 
			(ISNULL(@PBActivityId,0) = 0 OR P.PBActivityId = @PBActivityId)
			AND (ISNULL(@ActivityName,'') = '' OR P.ActivityName = @ActivityName)
			AND (ISNULL(@Description,'') = '' OR P.Description = @Description)
			AND ((P.OrganizationId = @OrganizationId AND P.SecurityType = 'OR') OR (P.CreatedBy = @RequestingUserId ) OR P.SecurityType = 'SY')
			AND (PS.SportsId = @SportsId OR PS.SportsId = @NextSportsId OR PS.SportsId IS NULL)
			AND (ISNULL(@PBTemplateCategoryId,0) = 0 OR P.PBTemplateCategoryId = @PBTemplateCategoryId)
			AND (ISNULL(@PBActivityTypeId,0) = 0 OR P.PBActivityTypeId = @PBActivityTypeId)
			AND (ISNULL(@PBActivityCategoryId,0) = 0 OR P.PBActivityCategoryId = @PBActivityCategoryId)
			AND (ISNULL(@ActivityClassificationId,0) = 0 OR P.ActivityClassificationId = @ActivityClassificationId)
			AND (ISNULL(@ActivitySubTypeId,0) = 0 OR P.ActivitySubTypeId = @ActivitySubTypeId)
			AND (ISNULL(@IntensityId,0) = 0 OR P.IntensityId = @IntensityId)
			AND (ISNULL(@PBSkillLevelId,0) = 0 OR P.PBSkillLevelId = @PBSkillLevelId)
			AND (ISNULL(@MinimumAge,0) = 0 OR P.MinimumAge = @MinimumAge)
			AND (ISNULL(@SuggestedDuration,0) = 0 OR P.SuggestedDuration/60 = @SuggestedDuration)
			--AND (ISNULL(@SuggestedDuration,0) = 0 OR CAST(P.SuggestedDuration/60.0 AS NUMERIC(6,2)) = @SuggestedDuration)
			AND (ISNULL(@MeasurementTypeId,0) = 0 OR P.MeasurementTypeId = @MeasurementTypeId)
			AND (ISNULL(@MeasurementUnitId,0) = 0 OR P.MeasurementUnitId = @MeasurementUnitId)
			AND (ISNULL(@IsAccuracyRequired,1) = 1 OR P.IsAccuracyRequired = @IsAccuracyRequired)
			AND (ISNULL(@SecurityType,'') = '' OR P.SecurityType = @SecurityType)
			AND (ISNULL(@Price,0.0) = 0.0 OR P.Price = @Price)
			AND (ISNULL(@CanMakeCopy,1) = 1 OR P.CanMakeCopy = @CanMakeCopy)
			AND ISNULL(P.IsActive,1) =  (CASE WHEN @IsActive IS NULL THEN ISNULL(P.IsActive,1) ELSE @IsActive END)
			AND (P.DeletedDate IS NULL OR (@ShowDeleted = 1));
	END;

	
	SELECT
		RowNumber
		,ISNULL(P.[PBActivityId],0) AS PBActivityId
		,ISNULL(P.[ActivityName],'') AS ActivityName
		--,ISNULL(P.[Description],'') AS Description
		--,ISNULL(P.[PBActivityTypeId],0) AS PBActivityTypeId
		,(SELECT ActivityTypeName FROM [dbo].[PBActivityType] WITH (NOLOCK) 
			WHERE PBActivityTypeId = P.PBActivityTypeId AND DeletedDate IS NULL) AS ActivityTypeName
		--,ISNULL(P.[PBActivityCategoryId],0) AS PBActivityCategoryId
		,(SELECT ActivityCategoryName FROM [dbo].[PBActivityCategory] WITH (NOLOCK) 
			WHERE PBActivityCategoryId = P.PBActivityCategoryId AND DeletedDate IS NULL) AS ActivityCategoryName
		/*,ISNULL(P.[ActivityClassificationId],0) AS ActivityClassificationId
		,(SELECT ActivityClassificationName FROM [dbo].[ActivityClassification] WITH (NOLOCK) 
			WHERE ActivityClassificationId = P.ActivityClassificationId AND DeletedDate IS NULL) AS ActivityClassificationName
		,ISNULL(P.[ActivitySubTypeId],0) AS ActivitySubTypeId
		,(SELECT ActivitySubTypeName FROM [dbo].[ActivitySubType] WITH (NOLOCK) 
			WHERE ActivitySubTypeId = P.ActivitySubTypeId AND DeletedDate IS NULL) AS ActivitySubTypeName
		,ISNULL(P.[IntensityId],0) AS IntensityId
		,(SELECT IntensityName FROM [dbo].[Intensity] WITH (NOLOCK) 
			WHERE IntensityId = P.IntensityId AND DeletedDate IS NULL) AS IntensityName
		,ISNULL(P.[PBSkillLevelId],0) AS PBSkillLevelId
		,(SELECT SkillLevelName FROM [dbo].[PBSkillLevel] WITH (NOLOCK) 
			WHERE PBSkillLevelId = P.PBSkillLevelId AND DeletedDate IS NULL) AS PBSkillLevelName*/
		,ISNULL(P.[MinimumAge],0) AS MinimumAge
		,ISNULL(P.[SuggestedDuration]/60,0) AS SuggestedDuration
		,(SELECT STUFF((SELECT ', ' + GroupName FROM [dbo].[PBActivityAgeGroup] PAA WITH (NOLOCK)
			INNER JOIN [dbo].[AgeGroup] A WITH (NOLOCK) ON PAA.AgeGroupId = A.GroupId
			WHERE PAA.PBActivityId = P.PBActivityId
			AND PAA.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As ActivityAgeGroupsName
		/*,ISNULL(P.[MeasurementTypeId],0) AS MeasurementTypeId
		,(SELECT MeasurementName FROM [dbo].[MeasurementType] WITH (NOLOCK) 
			WHERE TypeId = P.MeasurementTypeId AND DeletedDate IS NULL) AS MeasurementTypeName
		,ISNULL(P.[MeasurementUnitId],0) AS MeasurementUnitId
		,(SELECT UnitName FROM [dbo].[MeasurementUnit] WITH (NOLOCK) 
			WHERE MeasurementId = P.MeasurementUnitId AND DeletedDate IS NULL) AS MeasurementUnitName
		,ISNULL(P.[ActivityGroupId],0) AS ActivityGroupId
		,(SELECT ActivityGroupName FROM [dbo].[ActivityGroup] WITH (NOLOCK) 
			WHERE ActivityGroupId = P.ActivityGroupId AND DeletedDate IS NULL) AS ActivityGroupName
		,ISNULL(P.[IsAccuracyRequired],1) AS IsAccuracyRequired*/
		,P.SecurityType AS SecurityType
		,(CASE WHEN P.SecurityType = 'PU' THEN 'Public' WHEN P.SecurityType = 'OR' THEN 'Organization' WHEN P.SecurityType = 'SY' THEN 'System' ELSE 'Private' END) AS SecurityTypeFullName
		,ISNULL(P.[Price],0.0) AS Price
		--,ISNULL(P.[CanMakeCopy],1) AS CanMakeCopy
		,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileName":' + '"' + ISNULL(FileName,'')  + '" ,'
						+'"FileType":' + '"' + ISNULL(FileType,'')  + '" ,'
						+'"FileExtension":' + '"' + ISNULL(FileExtension,'')  + '" ,'
						+'"MimeType":' + '"' + ISNULL(MimeType,'')  + '" ,'
						+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
						+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) + ' ,'
						+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0) + '}'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = P.PBActivityId
				AND FileType = 'V'
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' AS VideoPath
		,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileName":' + '"' + ISNULL(FileName,'')  + '" ,'
						+'"FileType":' + '"' + ISNULL(FileType,'')  + '" ,'
						+'"FileExtension":' + '"' + ISNULL(FileExtension,'')  + '" ,'
						+'"MimeType":' + '"' + ISNULL(MimeType,'')  + '" ,'
						+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
						+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) + ' ,'
						+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0) + '}'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = P.PBActivityId
				AND FileType = 'I'
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' AS ImagePath
		,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileName":' + '"' + ISNULL(FileName,'')  + '" ,'
						+'"FileType":' + '"' + ISNULL(FileType,'')  + '" ,'
						+'"FileExtension":' + '"' + ISNULL(FileExtension,'')  + '" ,'
						+'"MimeType":' + '"' + ISNULL(MimeType,'')  + '" ,'
						+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
						+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) + ' ,'
						+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0) + '}'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = P.PBActivityId
				AND FileType = 'D'
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' AS InstructionFilePath
			,(CASE WHEN EXISTS (SELECT 1 FROM [dbo].[PBTemplateActivity] WITH (NOLOCK)
								WHERE PBActivityId = @PBActivityId
								AND DeletedDate IS NULL) THEN CAST(0 AS BIT) ELSE CAST(1 AS BIT) END) AS IsActivityUsed
			,([dbo].[fn.Activity.CanEdit] (P.PBActivityId, @RequestingUserId) ) AS CanEdit
			,ISNULL(P.IsPublished,0) AS IsPublished
			,P.CreatedBy
		/*,(SELECT STUFF((SELECT ', ' + CAST(SportsId AS VARCHAR(10)) FROM [dbo].[PBActivitySports] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As ActivitySports
		,(SELECT STUFF((SELECT ', ' + SportsName FROM [dbo].[PBActivitySports] PAS WITH (NOLOCK)
			INNER JOIN [dbo].[SportsType] ST WITH (NOLOCK) ON PAS.SportsId = ST.SportsId 
			WHERE PAS.PBActivityId = P.PBActivityId AND ST.DeletedDate IS NULL
			AND PAS.DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As ActivitySportsName
		,(SELECT STUFF((SELECT ', ' + CAST(BodypartId AS VARCHAR(10)) FROM [dbo].[PBActivityBodyparts] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As ActivityBodyParts
		,(SELECT STUFF((SELECT ', ' + BodypartName FROM [dbo].[PBActivityBodyparts] PAB WITH (NOLOCK) 
			INNER JOIN [dbo].[BodyParts] BP WITH (NOLOCK) ON PAB.BodyPartId = BP.BodyPartId
			WHERE PAB.PBActivityId = P.PBActivityId
			AND PAB.DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As ActivityBodyPartsName
		,(SELECT STUFF((SELECT ', ' + CAST(PBSkillLevelId AS VARCHAR(10)) FROM [dbo].[PBActivityPBSkillLevelMap] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As SkillLevel
		,(SELECT STUFF((SELECT ', ' + SkillLevelName FROM [dbo].[PBActivityPBSkillLevelMap] PAPS WITH (NOLOCK) 
			INNER JOIN [dbo].[PBSkillLevel] PS WITH (NOLOCK) ON PAPS.PBSkillLevelId = PS.PBSkillLevelId
			WHERE PAPS.PBActivityId = P.PBActivityId
			AND PAPS.DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As SkillLevelName
		,(SELECT STUFF((SELECT ', ' + CAST(AgeGroupId AS VARCHAR(10)) FROM [dbo].[PBActivityAgeGroup] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As ActivityAgeGroups
		,(SELECT STUFF((SELECT ', ' + GroupName FROM [dbo].[PBActivityAgeGroup] PAA WITH (NOLOCK)
			INNER JOIN [dbo].[AgeGroup] A WITH (NOLOCK) ON PAA.AgeGroupId = A.GroupId
			WHERE PAA.PBActivityId = P.PBActivityId
			AND PAA.DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As ActivityAgeGroupsName
		,(SELECT STUFF((SELECT ', ' + CAST(EquipmentId AS VARCHAR(10)) FROM [dbo].[PBActivityEquipment] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As EquipmentId
		,(SELECT STUFF((SELECT ', ' + EquipmentName FROM [dbo].[PBActivityEquipment] PAE WITH (NOLOCK) 
			INNER JOIN [dbo].[Equipments] E WITH (NOLOCK) ON PAE.EquipmentId = E.EquipmentId
			WHERE PAE.PBActivityId = P.PBActivityId
			AND PAE.DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As EquipmentName	*/
	INTO #TBL_PBActivity
	FROM 
		#Tmp_ActivityList T
	INNER JOIN 
		[dbo].[PBActivity] P  WITH(NOLOCK) 
		ON P.PBActivityId = T.PBActivityId
	--WHERE 
	--	T.CanList = 1
		
	--========= ADDED FOR SEARCH TEXT ======== 
	SELECT * INTO #TBL_PBActivity1 FROM #TBL_PBActivity WHERE 1 = 0;
	
	IF ISNULL(@SearchText,'') <> ''
	BEGIN
		INSERT INTO #TBL_PBActivity1
		SELECT *
		FROM 
			#TBL_PBActivity
		WHERE 
			ActivityName LIKE '%'+@SearchText+'%'
			OR ActivityTypeName LIKE '%'+@SearchText+'%'
			OR ActivityCategoryName LIKE '%'+@SearchText+'%'
			OR SecurityTypeFullName LIKE '%'+@SearchText+'%'
	END;
	ELSE
		INSERT INTO #TBL_PBActivity1
		SELECT *
		FROM 
			#TBL_PBActivity
	
	--SELECT * FROM #TBL_PBActivity1 order by activityname
	--========= ADDED FOR SEARCH TEXT ======== END ==	
		
	-- ADDED FOR SORTING PURPOSE ONLY ======
	SELECT * INTO #TBL_PBActivity2 FROM #TBL_PBActivity WHERE 1 = 0;
	
	ALTER TABLE #TBL_PBActivity2 ADD RowNumber1 INT IDENTITY;	
	
	DECLARE @SQL NVARCHAR(MAX) = N'INSERT INTO #TBL_PBActivity2
									SELECT * FROM #TBL_PBActivity1 ORDER BY  '
									+ (CASE WHEN ISNULL(@Field,'') = '' THEN 'RowNumber' ELSE @Field END) + ' '+
									(CASE WHEN ISNULL(@Dir,'') = '' THEN 'ASC' ELSE @Dir END) 

	--print @sql
									
	EXECUTE sp_executeSQL      -- Dynamic T-SQL
            @SQL	
	-- ADDED FOR SORTING PURPOSE ONLY ====== END
	

	SELECT * FROM #TBL_PBActivity2
	WHERE 
	(@ShowAll =1 OR (RowNumber1 > ((@PageNumber-1) * @PageSize)))
	AND  ((@ShowAll = 1 OR RowNumber1 <=((@PageNumber-1) * @PageSize) +@PageSize))
	order by RowNumber1
	-- Finally Bind Pagination Info
	SELECT @TotalRecords = COUNT(1) FROM #TBL_PBActivity2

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
