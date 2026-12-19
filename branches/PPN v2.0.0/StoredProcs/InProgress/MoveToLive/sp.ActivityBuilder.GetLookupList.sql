


/* This procedure is used to get lookup list of Activity
Created by:      Vivek Shrestha
Created Date:    19-Jan-2016
Desc:            To Get Lookup Data From [dbo].[PBActivity] 
Test: 
EXEC [dbo].[sp.ActivityBuilder.GetLookupList]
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
*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilder.GetLookupList]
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
	,@ActivityGroupId INT = 0
	,@IsAccuracyRequired BIT = 1
	,@SecurityType CHAR(2) = ''
	,@Price MONEY = 0.0
	,@CanMakeCopy BIT = 1
	,@IsActive BIT = 1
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
	DECLARE @TotalRecords INT = 0, @CurDate DATETIME = GETUTCDATE();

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
					INNER JOIN 
						UserInfo UI 
						ON OC.UserId = UI.UserId
					INNER JOIN
						VWOrgUserLatestStatus VLS	
						ON OC.OrganizationId = VLS.OrganizationId
						AND OC.UserId = VLS.UserId
					INNER JOIN
						[dbo].[ContractStatus] CS WITH (NOLOCK)
						ON VLS.UserStatusId = CS.StatusId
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
	(ROW_NUMBER() OVER(ORDER BY P.[PBActivityId]))  AS RowNumber
	,P.PBActivityId
	,([dbo].[fn.Activity.List] (P.PBActivityId, @RequestingUserId)) as CanList
	FROM
	[dbo].[PBActivity] P WITH(NOLOCK)
	WHERE 
		(ISNULL(@PBActivityId,0) = 0 OR P.PBActivityId = @PBActivityId)
		AND (ISNULL(@ActivityName,'') = '' OR P.ActivityName = @ActivityName)
		AND (ISNULL(@Description,'') = '' OR P.Description = @Description)
		AND ((P.OrganizationId = @OrganizationId AND P.SecurityType = 'OR') OR (P.CreatedBy = @RequestingUserId ))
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
		AND (P.DeletedDate IS NULL OR (@ShowDeleted = 1))
	)
	SELECT
		RowNumber
		,ISNULL(P.[PBActivityId],0) AS PBActivityId
		,ISNULL(P.[ActivityName],'') AS ActivityName
		,(SELECT ActivityTypeName FROM [dbo].[PBActivityType] WITH (NOLOCK) 
			WHERE PBActivityTypeId = P.PBActivityTypeId AND DeletedDate IS NULL) AS ActivityTypeName
		,(SELECT ActivityCategoryName FROM [dbo].[PBActivityCategory] WITH (NOLOCK) 
			WHERE PBActivityCategoryId = P.PBActivityCategoryId AND DeletedDate IS NULL) AS ActivityCategoryName
		,(CASE WHEN P.SecurityType = 'PU' THEN 'Public' WHEN P.SecurityType = 'OR' THEN 'Organization' ELSE 'Private' END) AS SecurityTypeFullName
	INTO #TBL_PBActivity
	FROM 
		TMP_TBL T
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
