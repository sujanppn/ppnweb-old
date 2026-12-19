/* This procedure is used to add/edit PBActivity
Created by:      Manoj Kumar Shrestha
Created Date:    29-Sep-2015
Desc:            Update Data to [dbo].[PBActivity] 
Test: 

Select * from 
DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100),@ReturnPrimaryID VARCHAR(25)

EXEC [dbo].[sp.PBActivity.Update]
@ActionType  = 'UPDATE'
,@PBActivityId = 0
,@ActivityName = ''
,@Description = ''
,@PBTemplateCategoryId = 0
,@PBActivityTypeId = 0
,@PBActivityCategoryId = 0
,@ExerciseClassificationId = 0
,@ExerciseTypeId = 0
,@IntensityId = 0
,@MinimumAge = 0
,@SuggestedDuration = 0
,@MeasurementTypeId = 0
,@MeasurementUnitId = 0
,@IsAccuracyRequired = 1
,@SecurityType = 'PR'
,@Price = 0.0
,@CanMakeCopy = 1
,@Sports = '1,2'
,@BodyParts = '3,4'
,@SkillLevels	= '5,2'
,@AgeGroups	= '7,4'
,@Equipments = '2,5'
,@ActivityFiles = '<ActivityFiles>
						<ActivityFile>
							<ActivityFileId></ActivityFileId>
							<FileName> </FileName>
							<FileType> </FileType>
							<FileExtension> </FileExtension>
							<MimeType></MimeType>
							<FilePath> </FilePath>
							<FileSizeInBytes> </FileSizeInBytes>
						</ActivityFile>
					</ActivityFiles>'
,@ReturnPrimaryID = @ReturnPrimaryID OUTPUT
,@MsgType =	@MsgType OUTPUT
,@MsgText =	@MsgText OUTPUT

SELECT @MsgType, @MsgText, @ReturnPrimaryID 

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilder.Update]
(
	@ActionType VARCHAR(10)
	,@PBActivityId INT = 0
	,@ActivityName VARCHAR(200) = ''
	,@Description VARCHAR(MAX) = ''
	,@PBTemplateCategoryId INT = NULL
	,@PBActivityTypeId INT = 0
	,@PBActivityCategoryId INT = 0
	,@ActivityClassificationId INT = 0
	,@ActivitySubTypeId INT = 0
	,@IntensityId INT = 0
	,@OrganizationId INT = 0
	,@MinimumAge INT = 0
	,@SuggestedDuration INT = 0
	,@MeasurementTypeId INT = 0
	,@MeasurementUnitId INT = 0
	,@MeasurementTypeId2 INT = 0
	,@MeasurementUnitId2 INT = 0
	,@MeasurementTypeId3 INT = 0
	,@MeasurementUnitId3 INT = 0
	,@UseSet BIT = 0
	,@TotalSets		INT = null
	,@TotalReps		INT = NULL
	,@Tempo 	VARCHAR(10) = NULL
	,@ActivityGroupId INT = 0
	,@IsAccuracyRequired BIT = 1
	,@SecurityType CHAR(2) = ''
	,@Price MONEY = 0.0
	,@CanMakeCopy BIT = 1
	,@IsPublished 	BIT = 1
	,@Sports VARCHAR(200)
	,@BodyParts VARCHAR(200)
	,@PBSkillLevelId	INT = 0
	--,@SkillLevels	VARCHAR(200)
	,@AgeGroups		VARCHAR(200)
	,@Equipments	VARCHAR(200)
	,@ActivityFiles XML
	,@RequestingUserId 	INT
	,@ReturnPrimaryID	VARCHAR(25) = NULL OUTPUT
	,@MsgType	VARCHAR(10) =	NULL OUTPUT
	,@MsgText	VARCHAR(100) =	NULL OUTPUT
) AS 
BEGIN

	IF (
		(@ActionType <> 'ADD')
		AND NOT EXISTS (SELECT 1 FROM [dbo].[PBActivity] WHERE [PBActivityId] = @PBActivityId AND DeletedDate IS NULL)
	)
	BEGIN
		SET @ReturnPrimaryID = ''
		SET @MsgType='ERROR'
		SET @MsgText='Record does not exist.'
		RETURN;
	END
	
	DECLARE @CanEdit BIT, @IsActivityUsed BIT;
	
	IF @ActionType <> 'ADD'
	BEGIN
		SET @CanEdit = [dbo].[fn.Activity.CanEdit] (@PBActivityId, @RequestingUserId)
		
		IF EXISTS (SELECT 1 FROM [dbo].[PBTemplateActivity] WITH (NOLOCK)
					WHERE PBActivityId = @PBActivityId
					AND DeletedDate IS NULL)
		BEGIN
			SET @IsActivityUsed = 1;
		END;
		ELSE
			SET @IsActivityUsed = 0;
			
		--IF @IsActivityUsed = 1
		--BEGIN
		--	SET @ReturnPrimaryID = ''
		--	SET @MsgType='ERROR'
		--	SET @MsgText='Activity is already used in Program Template.'
		--	RETURN;
		--END;
		
		IF @CanEdit = 0
		BEGIN
			SET @ReturnPrimaryID = ''
			SET @MsgType='ERROR'
			SET @MsgText='You can not edit this Activity'
			RETURN;
		END;
		
									
	END;

	DECLARE @PBActivityOUTPUT TABLE (Id INT);
	DECLARE @CurrentDate DATETIME = GETUTCDATE();
	
	-- inserting xml data into table format
	SELECT
		ROW_NUMBER() OVER(ORDER BY T.C.value('ActivityFileId[1]','int')) AS ID
		,T.C.value('ActivityFileId[1]','INT') AS ActivityFileId
		,T.C.value('FileName[1]','VARCHAR(200)') AS FileName
		,T.C.value('FileType[1]','CHAR(1)') AS FileType
		,T.C.value('FileExtension[1]','VARCHAR(10)') AS FileExtension
		,T.C.value('MimeType[1]','VARCHAR(100)') AS MimeType
		,T.C.value('FilePath[1]','VARCHAR(200)') AS FilePath
		,T.C.value('FileSizeInBytes[1]','INT') AS FileSizeInBytes
	INTO
		#Tmp_ActivityFiles
	FROM
		@ActivityFiles.nodes('/ActivityFiles/ActivityFile') T(C)
		
	--========
	SELECT items INTO #Tmp_Sports FROM dbo.splitby(@Sports,',');
	
	SELECT items INTO #Tmp_BodyParts FROM dbo.splitby(@BodyParts,',');
	
	--SELECT items INTO #Tmp_SkillLevels FROM dbo.splitby(@SkillLevels,',');
	
	SELECT items INTO #Tmp_AgeGroups FROM dbo.splitby(@AgeGroups,',');
	
	SELECT items INTO #Tmp_Equipments FROM dbo.splitby(@Equipments,',');
	
	IF (@PBActivityId = 0)
		Set @PBActivityId = NULL
	IF (@PBSkillLevelId = 0)
		Set @PBSkillLevelId = NULL
	IF (@ActivityClassificationId = 0)
		Set @ActivityClassificationId = NULL
	IF (@ActivitySubTypeId = 0)
		Set @ActivitySubTypeId = NULL
	IF (@ActivityGroupId = 0)
		Set @ActivityGroupId = NULL
	IF (@IntensityId = 0)
		Set @IntensityId = NULL
	IF (@MeasurementTypeId = 0)
		SET @MeasurementTypeId = NULL
	IF (@MeasurementUnitId = 0)
		SET @MeasurementUnitId = NULL
	IF (@MeasurementTypeId2 = 0)
		SET @MeasurementTypeId2 = NULL
	IF (@MeasurementUnitId2 = 0)
		SET @MeasurementUnitId2 = NULL
	IF (@MeasurementTypeId3 = 0)
		SET @MeasurementTypeId3 = NULL
	IF (@MeasurementUnitId3 = 0)
		SET @MeasurementUnitId3 = NULL
		
	
	IF (@ActionType <> 'DELETE')
	BEGIN
		SELECT * FROM PBTemplateCategory 
		IF EXISTS (SELECT 1 FROM PBTemplateCategory WHERE PBTemplateCategoryId = @PBTemplateCategoryId and PBTemplateCategoryName IN ('fitness','rehab'))
		BEGIN
			IF EXISTS (SELECT 1 FROM PBActivityType WHERE PBActivityTypeId = @PBActivityTypeId AND ActivityTypeName = 'Drill')
			BEGIN
				SET @ReturnPrimaryID = ''
				SET @MsgType='ERROR'
				SET @MsgText='Invalid Activity Type found.'
				RETURN;
			END
		END
		IF (@ActionType = 'ADD')
		BEGIN
			--BEGIN TRANSACTION 
			INSERT INTO [dbo].[PBActivity]
			(
				[ActivityName]
				,[Description]
				,[PBTemplateCategoryId]
				,[PBActivityTypeId]
				,[PBActivityCategoryId]
				,[ActivityClassificationId]
				,[ActivitySubTypeId]
				,[IntensityId]
				,[PBSkillLevelId]
				,[OrganizationId]
				,[MinimumAge]
				,[SuggestedDuration]
				,[MeasurementTypeId]
				,[MeasurementUnitId]
				,[MeasurementTypeId2]
				,[MeasurementUnitId2]
				,[MeasurementTypeId3]
				,[MeasurementUnitId3]
				,[UseSet]
				,[TotalSets]
				,[TotalReps]
				,[Tempo]
				,[ActivityGroupId]
				,[IsAccuracyRequired]
				,[SecurityType]
				,[Price]
				,[IsActive]
				,[IsPublished]
				,[CanMakeCopy]
				,[CreatedBy]
				,[CreatedDate]
				
			)
			OUTPUT inserted.PBActivityId INTO @PBActivityOUTPUT
			VALUES
			(
				@ActivityName
				,@Description
				,@PBTemplateCategoryId
				,@PBActivityTypeId
				,@PBActivityCategoryId
				,@ActivityClassificationId
				,@ActivitySubTypeId
				,@IntensityId
				,@PBSkillLevelId
				,@OrganizationId
				,@MinimumAge
				,@SuggestedDuration * 60		-- converting minute to second
				,@MeasurementTypeId
				,@MeasurementUnitId
				,@MeasurementTypeId2
				,@MeasurementUnitId2
				,@MeasurementTypeId3
				,@MeasurementUnitId3
				,@UseSet
				,@TotalSets
				,@TotalReps
				,@Tempo
				,@ActivityGroupId
				,@IsAccuracyRequired
				,@SecurityType
				,@Price
				,1				--IsActive default to 1
				,@IsPublished
				,@CanMakeCopy
				,@RequestingUserId
				,@CurrentDate
			)
			
			-- assigning newly inserted activityId into PBActivityId
			SELECT @PBActivityId = Id FROM @PBActivityOUTPUT;
			
			INSERT INTO [dbo].[PBActivitySports]
			(
				[PBActivityId]
				,[SportsId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_Sports;
			
			INSERT INTO [dbo].[PBActivityBodyParts]
			(
				[PBActivityId]
				,[BodyPartId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_Bodyparts;	
				
			/*INSERT INTO [dbo].[PBActivityPBSkillLevelMap]
			(
				[PBActivityId]
				,[PBSkillLevelId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_SkillLevels;	*/
			
			INSERT INTO [dbo].[PBActivityAgeGroup]
			(
				[PBActivityId]
				,[AgeGroupId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_AgeGroups;	
			
			INSERT INTO [dbo].[PBActivityEquipment]
			(
				[PBActivityId]
				,[EquipmentId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_Equipments;	
			
			/*INSERT INTO [dbo].[PBActivityFiles]
			(
				PBActivityId
				,FileName
				,FileType
				,FileExtension
				,MimeType
				,FilePath
				,FileSizeInBytes
				,CreatedDate
			)
			SELECT @PBActivityId, FileName, FileType, FileExtension, MimeType, FilePath, FileSizeInBytes, @CurrentDate
			FROM #Tmp_ActivityFiles;
			*/

			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PBActivityId)
			SET @MsgType='OK'
			SET @MsgText='Data added successfully.'
		END
		ELSE IF (@ActionType = 'UPDATE')
		BEGIN
			IF (@IsActivityUsed = 1)
			BEGIN
				UPDATE [dbo].[PBActivity]
				SET
					[ActivityName] = CASE WHEN ISNULL(@ActivityName,'') = '' THEN [ActivityName] ELSE @ActivityName END
					,[Description] = CASE WHEN ISNULL(@Description,'') = '' THEN [Description] ELSE @Description END
					,[ActivitySubTypeId] = CASE WHEN ISNULL(@ActivitySubTypeId,0) = 0 THEN [ActivitySubTypeId] ELSE @ActivitySubTypeId END
					,[IntensityId] = CASE WHEN ISNULL(@IntensityId,0) = 0 THEN [IntensityId] ELSE @IntensityId END
					,[PBSkillLevelId] = CASE WHEN ISNULL(@PBSkillLevelId,0) = 0 THEN [PBSkillLevelId] ELSE @PBSkillLevelId END
					,[OrganizationId] = @OrganizationId
					,[MinimumAge] = CASE WHEN ISNULL(@MinimumAge,0) = 0 THEN [MinimumAge] ELSE @MinimumAge END
					,[SuggestedDuration] = CASE WHEN ISNULL(@SuggestedDuration,0) = 0 
											THEN [SuggestedDuration] ELSE @SuggestedDuration * 60 END
					,[MeasurementTypeId] = CASE WHEN ISNULL(@MeasurementTypeId,0) = 0 THEN [MeasurementTypeId] ELSE @MeasurementTypeId END
					,[MeasurementUnitId] = CASE WHEN ISNULL(@MeasurementUnitId,0) = 0 THEN [MeasurementUnitId] ELSE @MeasurementUnitId END
					,[MeasurementTypeId2] = CASE WHEN ISNULL(@MeasurementTypeId2,0) = 0 THEN [MeasurementTypeId2] ELSE @MeasurementTypeId2 END
					,[MeasurementUnitId2] = CASE WHEN ISNULL(@MeasurementUnitId2,0) = 0 THEN [MeasurementUnitId2] ELSE @MeasurementUnitId2 END
					,[MeasurementTypeId3] = CASE WHEN ISNULL(@MeasurementTypeId3,0) = 0 THEN [MeasurementTypeId3] ELSE @MeasurementTypeId3 END
					,[MeasurementUnitId3] = CASE WHEN ISNULL(@MeasurementUnitId3,0) = 0 THEN [MeasurementUnitId3] ELSE @MeasurementUnitId3 END
					,[UseSet] = @UseSet
					,[TotalSets] = @TotalSets
					,[TotalReps] = @TotalReps
					,[Tempo] = @Tempo
					----,[ActivityGroupId] = CASE WHEN ISNULL(@ActivityGroupId,0) = 0 THEN [ActivityGroupId] ELSE @ActivityGroupId END
					,[SecurityType] = CASE WHEN ISNULL(@SecurityType,'') = '' THEN [SecurityType] ELSE @SecurityType END
					,[Price] = CASE WHEN ISNULL(@Price,0.0) = 0.0 THEN [Price] ELSE @Price END
					,[IsPublished] = @IsPublished
					,[CanMakeCopy] = CASE WHEN ISNULL(@CanMakeCopy,1) = 1 THEN [CanMakeCopy] ELSE @CanMakeCopy END
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE PBActivityId = @PBActivityId AND DeletedDate IS NULL
				SET @ReturnPrimaryID = @PBActivityId
				SET @MsgText = 'Only some fields are updated because the template is already used for an event'
			END
			ELSE
			BEGIN
				UPDATE [dbo].[PBActivity]
				SET
					[ActivityName] = CASE WHEN ISNULL(@ActivityName,'') = '' THEN [ActivityName] ELSE @ActivityName END
					,[Description] = CASE WHEN ISNULL(@Description,'') = '' THEN [Description] ELSE @Description END
					,[PBTemplateCategoryId] = CASE WHEN @PBTemplateCategoryId = 0 THEN NULL ELSE @PBTemplateCategoryId END
					,[PBActivityTypeId] = CASE WHEN @PBActivityTypeId = 0 THEN NULL ELSE @PBActivityTypeId END
					,[PBActivityCategoryId] = CASE WHEN @PBActivityCategoryId = 0 THEN NULL ELSE @PBActivityCategoryId END
					,[ActivityClassificationId] = CASE WHEN ISNULL(@ActivityClassificationId,0) = 0 THEN [ActivityClassificationId] ELSE @ActivityClassificationId END
					,[ActivitySubTypeId] = CASE WHEN ISNULL(@ActivitySubTypeId,0) = 0 THEN [ActivitySubTypeId] ELSE @ActivitySubTypeId END
					,[IntensityId] = CASE WHEN ISNULL(@IntensityId,0) = 0 THEN [IntensityId] ELSE @IntensityId END
					,[PBSkillLevelId] = CASE WHEN ISNULL(@PBSkillLevelId,0) = 0 THEN [PBSkillLevelId] ELSE @PBSkillLevelId END
					,[OrganizationId] = @OrganizationId
					,[MinimumAge] = CASE WHEN ISNULL(@MinimumAge,0) = 0 THEN [MinimumAge] ELSE @MinimumAge END
					,[SuggestedDuration] = CASE WHEN ISNULL(@SuggestedDuration,0) = 0 
											THEN [SuggestedDuration] ELSE @SuggestedDuration * 60 END
					,[MeasurementTypeId] = CASE WHEN ISNULL(@MeasurementTypeId,0) = 0 THEN [MeasurementTypeId] ELSE @MeasurementTypeId END
					,[MeasurementUnitId] = CASE WHEN ISNULL(@MeasurementUnitId,0) = 0 THEN [MeasurementUnitId] ELSE @MeasurementUnitId END
					,[MeasurementTypeId2] = CASE WHEN ISNULL(@MeasurementTypeId2,0) = 0 THEN [MeasurementTypeId2] ELSE @MeasurementTypeId2 END
					,[MeasurementUnitId2] = CASE WHEN ISNULL(@MeasurementUnitId2,0) = 0 THEN [MeasurementUnitId2] ELSE @MeasurementUnitId2 END
					,[MeasurementTypeId3] = CASE WHEN ISNULL(@MeasurementTypeId3,0) = 0 THEN [MeasurementTypeId3] ELSE @MeasurementTypeId3 END
					,[MeasurementUnitId3] = CASE WHEN ISNULL(@MeasurementUnitId3,0) = 0 THEN [MeasurementUnitId3] ELSE @MeasurementUnitId3 END
					,[UseSet] = @UseSet
					,[TotalSets] = @TotalSets
					,[TotalReps] = @TotalReps
					,[Tempo] = @Tempo
					,[ActivityGroupId] = CASE WHEN ISNULL(@ActivityGroupId,0) = 0 THEN [ActivityGroupId] ELSE @ActivityGroupId END
					,[IsAccuracyRequired] = CASE WHEN ISNULL(@IsAccuracyRequired,1) = 1 THEN [IsAccuracyRequired] ELSE @IsAccuracyRequired END
					,[SecurityType] = CASE WHEN ISNULL(@SecurityType,'') = '' THEN [SecurityType] ELSE @SecurityType END
					,[Price] = CASE WHEN ISNULL(@Price,0.0) = 0.0 THEN [Price] ELSE @Price END
					,[IsPublished] = @IsPublished
					,[CanMakeCopy] = CASE WHEN ISNULL(@CanMakeCopy,1) = 1 THEN [CanMakeCopy] ELSE @CanMakeCopy END
					,[UpdatedBy] = @RequestingUserId
					,[UpdatedDate] = @CurrentDate
				WHERE PBActivityId = @PBActivityId AND DeletedDate IS NULL
				SET @MsgText='Data edited successfully.'
			END
				
			--====== INSERT NEW SPORTS IN PBActivitySports
			INSERT INTO [dbo].[PBActivitySports]
			(
				[PBActivityId]
				,[SportsId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_Sports T
			LEFT JOIN
				[dbo].[PBActivitySports] PAS WITH (NOLOCK)
				ON T.Items = PAS.SportsId
				AND PAS.PBActivityId = @PBActivityId
				AND PAS.DeletedDate IS NULL
			WHERE
				PAS.PBActivityId IS NULL
			-- DELETE FROM ActivitySports which is not listed in #Tmp_Sports table	
			UPDATE 
			PAS
			SET
				PAS.DeletedDate = @CurrentDate
				,PAS.DeletedBy = @RequestingUserId
			FROM
				[dbo].[PBActivitySports] PAS WITH (NOLOCK)
			LEFT JOIN
				#Tmp_Sports T
				ON PAS.SportsId = T.Items
			WHERE
				PAS.PBActivityId = @PBActivityId
				AND PAS.DeletedDate IS NULL
				AND T.Items IS NULL
					
			--======= NEW BODY PARTS INSERT ========
			INSERT INTO [dbo].[PBActivityBodyParts]
			(
				[PBActivityId]
				,[BodyPartId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_Bodyparts T
			LEFT JOIN
				[dbo].[PBActivityBodyParts] ABP WITH (NOLOCK)
				ON T.Items = ABP.BodyPartId
				AND ABP.PBActivityId = @PBActivityId
				AND ABP.DeletedDate IS NULL
			WHERE
				ABP.PBActivityId IS NULL
					
			-- Delete BodyPart which is not selected now ======
			UPDATE 
				ABP
			SET
				ABP.DeletedDate = @CurrentDate
				,ABP.DeletedBy = @RequestingUserId
			FROM
				[dbo].[PBActivityBodyParts] ABP WITH (NOLOCK)
			LEFT JOIN
				#Tmp_Bodyparts T
				ON ABP.BodyPartId = T.Items
			WHERE
				ABP.PBActivityId = @PBActivityId
				AND ABP.DeletedDate IS NULL
				AND T.Items IS NULL	
					
			--======= NEW SKILL LEVEL INSERT ========
			/*INSERT INTO [dbo].[PBActivityPBSkillLevelMap]
			(
				[PBActivityId]
				,[PBSkillLevelId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_SkillLevels T
			LEFT JOIN
				[dbo].[PBActivityPBSkillLevelMap] SL WITH (NOLOCK)
				ON T.Items = SL.PBSkillLevelId
				AND SL.PBActivityId = @PBActivityId
				AND SL.DeletedDate IS NULL
			WHERE
				SL.PBActivityId IS NULL 
					
			-- Delete SkillLevel which is not selected now ======
			UPDATE 
				SL
			SET
				SL.DeletedDate = @CurrentDate
				,SL.DeletedBy = @RequestingUserId
			FROM
				[dbo].[PBActivityPBSkillLevelMap] SL WITH (NOLOCK)
			LEFT JOIN
				#Tmp_SkillLevels T
				ON SL.PBSkillLevelId = T.Items
			WHERE
				SL.PBActivityId = @PBActivityId
				AND SL.DeletedDate IS NULL
				AND T.Items IS NULL	*/	
				
			--======= NEW AgeGroup INSERT ========
			INSERT INTO [dbo].[PBActivityAgeGroup]
			(
				[PBActivityId]
				,[AgeGroupId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_AgeGroups T
			LEFT JOIN
				[dbo].[PBActivityAgeGroup] AG WITH (NOLOCK)
				ON T.Items = AG.AgeGroupId
				AND AG.PBActivityId = @PBActivityId
				AND AG.DeletedDate IS NULL
			WHERE
				AG.PBActivityId IS NULL
					
			-- Delete AgeGroup which is not selected now ======
			UPDATE 
				AG
			SET
				AG.DeletedDate = @CurrentDate
				,AG.DeletedBy = @RequestingUserId
			FROM
				[dbo].[PBActivityAgeGroup] AG WITH (NOLOCK)
			LEFT JOIN
				#Tmp_AgeGroups T
				ON AG.AgeGroupId = T.Items
			WHERE
				AG.PBActivityId = @PBActivityId
				AND AG.DeletedDate IS NULL
				AND T.Items IS NULL		
				
			--======= NEW Equipment INSERT ========
			INSERT INTO [dbo].[PBActivityEquipment]
			(
				[PBActivityId]
				,[EquipmentId]
				,[CreatedBy]
				,[CreatedDate]
			)
			SELECT @PBActivityId, items, @RequestingUserId, @CurrentDate 
			FROM #Tmp_Equipments T
			LEFT JOIN
				[dbo].[PBActivityEquipment] AE WITH (NOLOCK)
				ON T.Items = AE.EquipmentId
				AND AE.PBActivityId = @PBActivityId
				AND AE.DeletedDate IS NULL
			WHERE
				AE.PBActivityId IS NULL
					
			-- Delete Equipment which is not selected now ======
			UPDATE
				AE
			SET 
				AE.DeletedDate = @CurrentDate
				,AE.DeletedBy = @RequestingUserId
			FROM
				[dbo].[PBActivityEquipment] AE WITH (NOLOCK)
			LEFT JOIN
				#Tmp_Equipments T
				ON AE.EquipmentId = T.Items
			WHERE
				AE.PBActivityId = @PBActivityId
				AND AE.DeletedDate IS NULL
				AND T.Items IS NULL	
				
				
			--======= NEW ActivityFiles INSERT ========
			/*INSERT INTO [dbo].[PBActivityFiles]
			(
				PBActivityId
				,FileName
				,FileType
				,FileExtension
				,MimeType
				,FilePath
				,FileSizeInBytes
				,CreatedDate
			)
			SELECT @PBActivityId, FileName, FileType, FileExtension, MimeType, FilePath, FileSizeInBytes, @CurrentDate
			FROM #Tmp_ActivityFiles T
			LEFT JOIN
				[dbo].[PBActivityFiles] AF WITH (NOLOCK)
				ON T.PBActivityFileId = AF.PBActivityFileId
				AND AF.PBActivityId = @PBActivityId
				AND AF.DeletedDate IS NULL
			WHERE
				AF.PBActivityId IS NULL
					
			-- Delete Equipment which is not selected now ======
			UPDATE 
				AF 
			SET
				AF.DeletedDate = @CurrentDate
			FROM
				[dbo].[PBActivityFiles] AF WITH (NOLOCK)
			LEFT JOIN
				#Tmp_Equipments T
				ON AF.PBActivityFileId = T.PBActivityFileId
			WHERE
				AF.PBActivityId = @PBActivityId
				AND AF.DeletedDate IS NULL
				AND T.PBActivityFileId IS NULL	
			*/
				
			SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PBActivityId)
			SET @MsgType='OK'
		END
	END
	ELSE
	BEGIN
		--======
		IF (@IsActivityUsed = 1)
		BEGIN
			UPDATE [dbo].[PBActivity] SET
				IsActive = 0,
				InactivatedBy = @RequestingUserId
			WHERE PBActivityId = @PBActivityId
			AND DeletedDate IS NULL;
		END
		ELSE
		BEGIN
			UPDATE [dbo].[PBActivityFiles] SET
				DeletedDate = @CurrentDate
			WHERE PBActivityId = @PBActivityId
			AND DeletedDate IS NULL;
		
			UPDATE [dbo].[PBActivityEquipment] SET
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE PBActivityId = @PBActivityId
			AND DeletedDate IS NULL;
		
			UPDATE [dbo].[PBActivityAgeGroup] SET
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE PBActivityId = @PBActivityId
			AND DeletedDate IS NULL;
		
			/*UPDATE [dbo].[PBActivityPBSkillLevelMap] SET
				DeletedDate = @CurrentDate
			WHERE PBActivityId = @PBActivityId
			AND DeletedDate IS NULL;*/
		
			UPDATE [dbo].[PBActivityBodyParts] SET
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE PBActivityId = @PBActivityId
			AND DeletedDate IS NULL;
		
			UPDATE [dbo].[PBActivitySports] SET
				DeletedDate = @CurrentDate
				,DeletedBy = @RequestingUserId
			WHERE PBActivityId = @PBActivityId
			AND DeletedDate IS NULL;
		
			UPDATE [dbo].[PBActivity]
			SET 
				DeletedBy = @RequestingUserId
				,[DeletedDate] = @CurrentDate
			WHERE PBActivityId = @PBActivityId
		END
		
		SET @ReturnPrimaryID = CONVERT(VARCHAR(25),@PBActivityId)
		SET @MsgType='OK'
		SET @MsgText='Data deleted successfully.'
	END
END
