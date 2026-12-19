/*THIS PROCEDURE IS USED TO GET THE ACTIVITY DETAIL
Created by:      Manoj Kumar Shrestha
Created Date:    25-Sep-2015

Test:
	EXEC [dbo].[sp.ActivityBuilder.GetDetails]
	@PBActivityId = 5
	,@RequestingUserId = 373
*/
/*
Updated By:
Change Log Date: 
Desc: Addition of 'PBTemplateCategoryId' (Like Sports, Fitness, Rehab, General)

*/

ALTER PROCEDURE [dbo].[sp.ActivityBuilder.GetDetails]
(
	@PBActivityId INT = 0
	,@RequestingUserId	INT
)
AS
BEGIN
	
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	/*CREATE TABLE #TBL_PBActivity (RowNumber Int, PBActivityId INT, ActivityName VARCHAR(100), Description VARCHAR(MAX)
	, PBActivityTypeId INT, PBActivityName VARCHAR(100), PBActivityCategoryId INT, PBActivityCategoryName VARCHAR(100)
	, ExerciseClassificationId INT, ExerciseClassificationName VARCHAR(100), ExerciseTypeId INT, ExerciseName VARCHAR(100)
	, IntensityId INT, IntensityName VARCHAR(100), MinimumAge INT, SuggestedDuration INT, MeasurementTypeId INT
	,MeasurementType VARCHAR(60), MeasurementUnitId INT , MeasurementUnitName VARCHAR(100), IsAccuracyRequired BIT
	,SecurityType VARCHAR(2), Price MONEY, CanMakeCopy BIT, VideoPath VARCHAR(MAX), ImagePath VARCHAR(MAX)
	, InstructionFilePath VARCHAR(MAX), CreatedBy INT, CreatedDate DATETIME, UpdatedBy INT, UPdatedDate DATETIME
	,DeletedDate DATETIME, DeletedBy INT);*/
	
	
	SELECT
		(ROW_NUMBER() OVER(ORDER BY P.[PBActivityId]))  AS RowNumber
		,ISNULL(P.[PBActivityId],0) AS PBActivityId
		,ISNULL(P.[ActivityName],'') AS ActivityName
		,ISNULL(P.[Description],'') AS Description
		,ISNULL(P.[PBTemplateCategoryId],0) AS PBTemplateCategoryId
		, ISNULL((SELECT PBTemplateCategoryName FROM PBTemplateCategory WHERE PBTemplateCategoryId = P.PBTemplateCategoryId),'') AS PBTemplateCategoryName
		,ISNULL(P.[PBActivityTypeId],0) AS PBActivityTypeId
		,(SELECT ActivityTypeName FROM [dbo].[PBActivityType] WITH (NOLOCK) 
			WHERE PBActivityTypeId = P.PBActivityTypeId AND DeletedDate IS NULL) AS ActivityTypeName
		,ISNULL(P.[PBActivityCategoryId],0) AS PBActivityCategoryId
		,(SELECT ActivityCategoryName FROM [dbo].[PBActivityCategory] WITH (NOLOCK) 
			WHERE PBActivityCategoryId = P.PBActivityCategoryId AND DeletedDate IS NULL) AS ActivityCategoryName
		--,ISNULL(P.[ActivityClassificationId],0) AS ActivityClassificationId
		--,(SELECT ActivityClassificationName FROM [dbo].[ActivityClassification] WITH (NOLOCK) 
		--	WHERE ActivityClassificationId = P.ActivityClassificationId AND DeletedDate IS NULL) AS ActivityClassificationName
		,ISNULL(P.[ActivitySubTypeId],0) AS ActivitySubTypeId
		,(SELECT ActivitySubTypeName FROM [dbo].[ActivitySubType] WITH (NOLOCK) 
			WHERE ActivitySubTypeId = P.ActivitySubTypeId AND DeletedDate IS NULL) AS ActivitySubTypeName
		,ISNULL(P.[IntensityId],0) AS IntensityId
		,(SELECT IntensityName FROM [dbo].[Intensity] WITH (NOLOCK) 
			WHERE IntensityId = P.IntensityId AND DeletedDate IS NULL) AS IntensityName
		,ISNULL(P.[PBSkillLevelId],0) AS PBSkillLevelId
		,(SELECT SkillLevelName FROM [dbo].[PBSkillLevel] WITH (NOLOCK) 
			WHERE PBSkillLevelId = P.PBSkillLevelId AND DeletedDate IS NULL) AS PBSkillLevelName
		,ISNULL(P.[MinimumAge],0) AS MinimumAge
		,ISNULL(P.[SuggestedDuration]/60,0) AS SuggestedDuration
		--,ISNULL(CAST(P.[SuggestedDuration]/60.0 AS NUMERIC(6,2)),0.0) AS SuggestedDuration  -- DURATION CHANGED TO MINUTE
		,ISNULL(P.[MeasurementTypeId],0) AS MeasurementTypeId
		,(SELECT MeasurementName FROM [dbo].[MeasurementType] WITH (NOLOCK) 
			WHERE TypeId = P.MeasurementTypeId AND DeletedDate IS NULL) AS MeasurementTypeName
		,ISNULL(P.[MeasurementUnitId],0) AS MeasurementUnitId
		,(SELECT UnitName FROM [dbo].[MeasurementUnit] WITH (NOLOCK) 
			WHERE MeasurementId = P.MeasurementUnitId AND DeletedDate IS NULL) AS MeasurementUnitName
		,ISNULL(AllowNegativeMeasurement1,0) AS AllowNegativeMeasurement1
		,ISNULL(P.[MeasurementTypeId2],0) AS MeasurementTypeId2
		,(SELECT MeasurementName FROM [dbo].[MeasurementType] WITH (NOLOCK) 
			WHERE TypeId = P.MeasurementTypeId2 AND DeletedDate IS NULL) AS MeasurementTypeName2
		,ISNULL(P.[MeasurementUnitId2],0) AS MeasurementUnitId2
		,(SELECT UnitName FROM [dbo].[MeasurementUnit] WITH (NOLOCK) 
			WHERE MeasurementId = P.MeasurementUnitId2 AND DeletedDate IS NULL) AS MeasurementUnitName2
		,ISNULL(AllowNegativeMeasurement2,0) AS AllowNegativeMeasurement2
		,ISNULL(P.[MeasurementTypeId3],0) AS MeasurementTypeId3
		,(SELECT MeasurementName FROM [dbo].[MeasurementType] WITH (NOLOCK) 
			WHERE TypeId = P.MeasurementTypeId3 AND DeletedDate IS NULL) AS MeasurementTypeName3
		,ISNULL(P.[MeasurementUnitId3],0) AS MeasurementUnitId3
		,(SELECT UnitName FROM [dbo].[MeasurementUnit] WITH (NOLOCK) 
			WHERE MeasurementId = P.MeasurementUnitId3 AND DeletedDate IS NULL) AS MeasurementUnitName3
		,ISNULL(AllowNegativeMeasurement3,0) AS AllowNegativeMeasurement3
		,ISNULL(P.IsLowestBest1,0) AS  IsLowestBest1
		,ISNULL(P.IsLowestBest2,0) AS  IsLowestBest2
		,ISNULL(P.IsLowestBest3,0) AS  IsLowestBest3
		,ISNULL(P.UseSet, 0) AS UseSet
		,P.TotalSets AS TotalSets
		,P.TotalReps AS TotalReps
		,P.Tempo As Tempo
		--,ISNULL(P.[ActivityGroupId],0) AS ActivityGroupId
		--,(SELECT ActivityGroupName FROM [dbo].[ActivityGroup] WITH (NOLOCK) 
		--	WHERE ActivityGroupId = P.ActivityGroupId AND DeletedDate IS NULL) AS ActivityGroupName
		,ISNULL(P.[IsAccuracyRequired],1) AS IsAccuracyRequired
		,ISNULL(P.[SecurityType],'') AS SecurityType
		,(CASE WHEN P.SecurityType = 'PU' THEN 'Public' WHEN P.SecurityType = 'OR' THEN 'Organization' 
			WHEN P.SecurityType = 'SY' THEN 'System' ELSE 'Private' END) AS SecurityTypeFullName
		,ISNULL(P.[Price],0.0) AS Price
		,ISNULL(P.[CanMakeCopy],1) AS CanMakeCopy
		/*,ISNULL(P.[VideoPath],'') AS VideoPath
		,ISNULL(P.[ImagePath],'') AS ImagePath
		,ISNULL(P.[InstructionFilePath],'') AS InstructionFilePath
		,(SELECT STUFF((SELECT ', ' + FilePath FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND FileType = 'V'
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) VideoPath
		,(SELECT STUFF((SELECT ', ' + FilePath FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND FileType = 'I'
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) ImagePath
		,(SELECT STUFF((SELECT ', ' + FilePath FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND FileType = 'D'
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) InstructionFilePath*/
		,'[' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileName":' + '"' + ISNULL(FileName,'')  + '" ,'
						+'"FileType":' + '"' + ISNULL(FileType,'')  + '" ,'
						+'"FileExtension":' + '"' + ISNULL(FileExtension,'')  + '" ,'
						+'"MimeType":' + '"' + ISNULL(MimeType,'')  + '" ,'
						+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
						+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
						+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) + ' ,'
						+'"FileSizeInBytes":' +ISNULL( CAST(FileSizeInBytes AS VARCHAR(10)),0) + '}'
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
						+'"FileSizeInBytes":' + isnull(CAST(FileSizeInBytes AS VARCHAR(10)),0) + '}'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = P.PBActivityId
				AND FileType = 'D'
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			+ ']' AS InstructionFilePath
		,(SELECT STUFF((SELECT ', ' + CAST(SportsId AS VARCHAR(10)) FROM [dbo].[PBActivitySports] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As ActivitySportIds
		,(SELECT STUFF((SELECT ', ' + SportsName FROM [dbo].[PBActivitySports] PAS WITH (NOLOCK)
			INNER JOIN [dbo].[SportsType] ST WITH (NOLOCK) ON PAS.SportsId = ST.SportsId 
			WHERE PAS.PBActivityId = P.PBActivityId AND ST.DeletedDate IS NULL
			AND PAS.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As ActivitySportsName
		,(SELECT STUFF((SELECT ', ' + CAST(BodypartId AS VARCHAR(10)) FROM [dbo].[PBActivityBodyparts] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As ActivityBodyPartIds
		,(SELECT STUFF((SELECT ', ' + BodypartName FROM [dbo].[PBActivityBodyparts] PAB WITH (NOLOCK) 
			INNER JOIN [dbo].[BodyParts] BP WITH (NOLOCK) ON PAB.BodyPartId = BP.BodyPartId
			WHERE PAB.PBActivityId = P.PBActivityId
			AND PAB.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As ActivityBodyPartsName
		/*,(SELECT STUFF((SELECT ', ' + CAST(PBSkillLevelId AS VARCHAR(10)) FROM [dbo].[PBActivityPBSkillLevelMap] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As SkillLevel
		,(SELECT STUFF((SELECT ', ' + SkillLevelName FROM [dbo].[PBActivityPBSkillLevelMap] PAPS WITH (NOLOCK) 
			INNER JOIN [dbo].[PBSkillLevel] PS WITH (NOLOCK) ON PAPS.PBSkillLevelId = PS.PBSkillLevelId
			WHERE PAPS.PBActivityId = P.PBActivityId
			AND PAPS.DeletedDate IS NULL FOR XML PATH ('')),1,2,'')) As SkillLevelName*/
		,(SELECT STUFF((SELECT ', ' + CAST(AgeGroupId AS VARCHAR(10)) FROM [dbo].[PBActivityAgeGroup] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As ActivityAgeGroupIds
		,(SELECT STUFF((SELECT ', ' + GroupName FROM [dbo].[PBActivityAgeGroup] PAA WITH (NOLOCK)
			INNER JOIN [dbo].[AgeGroup] A WITH (NOLOCK) ON PAA.AgeGroupId = A.GroupId
			WHERE PAA.PBActivityId = P.PBActivityId
			AND PAA.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As ActivityAgeGroupsName
		,(SELECT STUFF((SELECT ', ' + CAST(EquipmentId AS VARCHAR(10)) FROM [dbo].[PBActivityEquipment] WITH (NOLOCK) 
			WHERE PBActivityId = P.PBActivityId
			AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As EquipmentIds
		,(SELECT STUFF((SELECT ', ' + EquipmentName FROM [dbo].[PBActivityEquipment] PAE WITH (NOLOCK) 
			INNER JOIN [dbo].[Equipments] E WITH (NOLOCK) ON PAE.EquipmentId = E.EquipmentId
			WHERE PAE.PBActivityId = P.PBActivityId
			AND PAE.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,2,'')) As EquipmentName
		,ISNULL(P.IsPublished,0) AS IsPublished
		, P.UseInKPM AS UseInKPM
		,P.AllowPlayerToUseinKPM AS AllowPlayerToUseinKPM
		,P.AllowNegativeMeasurement1 AS AllowNegativeMeasurement1
		,P.AllowNegativeMeasurement2 AS AllowNegativeMeasurement2
		,P.AllowNegativeMeasurement3 AS AllowNegativeMeasurement3
		,P.DefaultRankingMeasurement AS DefaultRankingMeasurement
		,CASE WHEN SecurityType = 'SY' THEN 'SYSTEM' ELSE UI.FirstName + ' ' + UI.LastName END AS ActivityOwner
		,UseInPlayerActivityLog AS UseInPlayerActivityLog
	FROM 
		[dbo].[PBActivity] P WITH (NOLOCK)
	LEFT JOIN UserInfo UI
		ON UI.UserId = P.CreatedBy AND P.CreatedBy IS NOT NULL
	WHERE 
		P.PBActivityId = @PBActivityId
		AND P.DeletedDate IS NULL;

END;