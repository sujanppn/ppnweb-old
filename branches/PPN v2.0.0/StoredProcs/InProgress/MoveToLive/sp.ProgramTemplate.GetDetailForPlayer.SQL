
/*THIS PROCEDURE IS only used for player to check the Program state and its detail
Created by:      Manoj Kumar Shrestha
Created Date:   16-Aug-2017

Test:

	EXEC [dbo].[sp.ProgramTemplate.GetDetailForPlayer]
	@EventMetaId = 1045
	,@RequestingUserId = 374

*/
/*
Updated By:
Change Log Date: 
Desc: 

*/

ALTER PROCEDURE [dbo].[sp.ProgramTemplate.GetDetailForPlayer]
(
	@EventMetaId BIGINT
	,@UserId 	INT
	,@RequestingUserId INT
	,@RootUrl	VARCHAR(300) = 'https://api.ppnsports.com'
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
	
	DECLARE @TryoutId INT,@PBTemplateId INT, @IsParent BIT = 0
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	-- Either Requesting Userid should be parent OR Should be self
	IF @IsParent = 1 OR @UserId = @RequestingUserId
	BEGIN
		
		
		-- get the tryout id
		SELECT @TryoutId = TryoutId, @PBTemplateId = ProgramTemplateId
		FROM
			[dbo].[Tryouts] T WITH (NOLOCK)
		INNER JOIN
			[dbo].[EventMeta] EM WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId		
		WHERE
			EM.EventMetaId = @EventMetaId
			AND T.UserId = @UserId;
		
		-- get detail of program template
		SELECT
			(ROW_NUMBER() OVER(ORDER BY P.[PBTemplateId]))  AS RowNumber
			,T.TryoutId AS TryoutId
			,ISNULL(T.IsComplete,0) AS IsProgramCompleted
			,T.CompletedDate As ProgramCopletedDate
			,ISNULL(T.IsProgramSkipped,0) AS IsProgramSkipped
			,ISNULL(P.[PBTemplateId],0) AS PBTemplateId
			,ISNULL(P.PBTemplateName,'') AS PBTemplateName
			,ISNULL(P.Description,'') AS Description
			,ISNULL(P.ProgramTypeId,0) AS ProgramTypeId
			,ISNULL(PT.ProgramTypeName,'') AS ProgramTypeName
			,ISNULL(PT.ProgramTypeCode,'') AS ProgramTypeCode
			,ISNULL(PBSkillLevelId,0) AS PBSkillLevelId
			,ISNULL((SELECT SkillLevelName FROM [dbo].[PBSkillLevel] WITH (NOLOCK) 
				WHERE PBSkillLevelId = P.PBSkillLevelId AND DeletedDate IS NULL),'') AS SkillLevelName
			,ISNULL(MinimumAge,0) As MinimumAge
			,ISNULL(P.[SecurityType],'PR') AS SecurityType
			,(CASE WHEN P.SecurityType = 'PU' THEN 'Public' WHEN P.SecurityType = 'OR' THEN 'Organization' 
				ELSE 'Private' END) AS SecurityTypeFullName
			,ISNULL(P.[Price],0.0) AS Price
			,ISNULL(P.[CanMakeCopy],1) AS CanMakeCopy
			,ISNULL(P.Notes,'') AS Notes
			, ISNULL(P.UseScore,0) AS UseScore
			,ISNULL(P.PBTemplateCategoryId,'') AS PBTemplateCategoryId
			,ISNULL(P.OrganizationId,'') AS OrganizationId
			,ISNULL(P.IsPublished,CAST(0 AS BIT)) AS IsPublished
			,ISNULL((SELECT PBTemplateCategoryName FROM [dbo].[PBTemplateCategory] WITH (NOLOCK)
					WHERE PBTemplateCategoryId = P.PBTemplateCategoryId AND DeletedDate IS NULL ),'') AS PBTemplateCategoryName
			,ISNULL((SELECT LookupName FROM [dbo].[PBTemplateCategory] WITH (NOLOCK)
					WHERE PBTemplateCategoryId = P.PBTemplateCategoryId AND DeletedDate IS NULL ),'') AS PBTemplateCategoryLookupName
			,ISNULL((SELECT STUFF((SELECT ', ' + CAST(SportsId AS VARCHAR(10)) FROM [dbo].[PBTemplateSports] WITH (NOLOCK) 
				WHERE PBTemplateId = P.PBTemplateId
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'') As SportsIds
			,ISNULL((SELECT STUFF((SELECT ', ' + SportsName FROM [dbo].[PBTemplateSports] PAS WITH (NOLOCK)
				INNER JOIN [dbo].[SportsType] ST WITH (NOLOCK) ON PAS.SportsId = ST.SportsId 
				WHERE PAS.PBTemplateId = P.PBTemplateId AND ST.DeletedDate IS NULL
				AND PAS.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'') As PBTemplateSportsName
			,ISNULL((SELECT STUFF((SELECT ', ' + CAST(ActivityGroupId AS VARCHAR(10)) FROM [dbo].[PBTemplateActivityGroup] WITH (NOLOCK) 
				WHERE PBTemplateId = P.PBTemplateId
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'') As ActivityGroupIds
			,ISNULL((SELECT STUFF((SELECT ', ' + ActivityGroupName FROM [dbo].[PBTemplateActivityGroup] PAG WITH (NOLOCK)
				INNER JOIN [dbo].[ActivityGroup] AG WITH (NOLOCK) ON PAG.ActivityGroupId = AG.ActivityGroupId 
				WHERE PAG.PBTemplateId = P.PBTemplateId AND AG.DeletedDate IS NULL
				AND PAG.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'') As ActivityGroupName
			, '[' + ISNULL((SELECT STUFF((SELECT ', ' +
				'{"Id":' + CAST(AG.ActivityGroupId AS VARCHAR(10)) + ','
				+'"Name":"' + ActivityGroupName + '"}' FROM [dbo].[PBTemplateActivityGroup] PAG WITH (NOLOCK)
				INNER JOIN [dbo].[ActivityGroup] AG WITH (NOLOCK) ON PAG.ActivityGroupId = AG.ActivityGroupId 
				WHERE PAG.PBTemplateId = P.PBTemplateId AND AG.DeletedDate IS NULL
				AND PAG.DeletedDate IS NULL 
				ORDER BY PAG.DisplayOrder
				FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'') +']'  As ActivityGroupJson
			,(SELECT STUFF((SELECT ', ' + CAST(AgeGroupId AS VARCHAR(10)) FROM [dbo].[PBTemplateAgeGroup] WITH (NOLOCK) 
				WHERE PBTemplateId = P.PBTemplateId
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')) As AgeGroupIds
			,(SELECT STUFF((SELECT ', ' + GroupName FROM [dbo].[PBTemplateAgeGroup] PTA WITH (NOLOCK)
				INNER JOIN [dbo].[AgeGroup] A WITH (NOLOCK) ON PTA.AgeGroupId = A.GroupId
				WHERE PTA.PBTemplateId = P.PBTemplateId
				AND PTA.DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')) As AgeGroupsName
		INTO #Tmp_PBTemplate	
		FROM
			[dbo].[EventMeta] EM WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplate] P WITH(NOLOCK)
			ON EM.ProgramTemplateId = P.PBTemplateId
		INNER JOIN
			[dbo].[Tryouts] T WITH (NOLOCK)
			ON EM.EventMetaId = T.EventMetaId
		LEFT JOIN
			[dbo].[ProgramType] PT WITH(NOLOCK) 
			ON P.ProgramTypeId = PT.ProgramTypeId 
			AND PT.DeletedDate IS NULL
		WHERE
			EM.EventMetaId = @EventMetaId
			AND T.UserId = @UserId
			AND P.DeletedDate IS NULL
			AND T.DeletedDate IS NULL;
			
		ALTER TABLE #Tmp_PBTemplate ADD ActivitiesJson VARCHAR(MAX);

		-- detail of Program template activity
		UPDATE  #Tmp_PBTemplate 
		SET ActivitiesJson =
		(SELECT '[' +  ISNULL(STUFF((SELECT ', '+
			'{"TemplateActivityGroupId":' + CAST(PAG.PBTemplateActivityGroupId AS VARCHAR(10)) + ','
			+'"ActivityGroupId":' + CAST(PAG.ActivityGroupId AS VARCHAR(10)) + ','
			+'"ActivityGroupName":' +'"'+ AG.ActivityGroupName + '",'
			+'"Duration":'+ '' + CAST(PAG.Duration/60 AS VARCHAR(10)) + ','
			+'"DisplayOrder":' + ISNULL(CAST(PAG.DisplayOrder AS VARCHAR(10)),1) + ','
			--+'"Duration":'+ '"' + CAST(CAST(PAG.Duration/60.0 AS NUMERIC(6,2)) AS VARCHAR(10)) + '",'
			+'"ActivityCount":' + CAST(PAG.ActivityCount AS VARCHAR(3)) + ','
			+'"SituationCount":' + CAST(PAG.SituationCount AS VARCHAR(2)) + ','
			+'"Situations":['+ 
				ISNULL(STUFF((SELECT ', ' + '{"SituationId":'+ CAST(PTAS.PBTemplateActivitySectionId AS VARCHAR(10)) + ',"SituationName":"'+ PTAS.SectionName 
				+ '","DisplayOrder":' + CAST(PTAS.DisplayOrder AS VARCHAR(10)) + ',"Activities":['
					+ ISNULL(STUFF((SELECT ', ' + '{"ActivityId":' + CASE WHEN PTA.PBActivityId IS NULL THEN 'null' ELSE CAST(PTA.PBActivityId AS VARCHAR(10)) END + ','
					+'"PBTemplateActivityId":' + CASE WHEN PTA.PBTemplateActivityId IS NULL THEN 'null' ELSE CAST(PTA.PBTemplateActivityId AS VARCHAR(10)) END + ','
					+'"ActivityName":"'+ CASE WHEN PTA.PBActivityId IS NULL THEN 'Break' ELSE PA.ActivityName END + '",'
					+'"HasActivityLogged":' 
						+ CAST((CASE WHEN 
							(SELECT COUNT(*) FROM PlayerActivitySet PAS 
								WHERE PAS.PBTemplateActivityId = PTA.PBTemplateActivityId
								AND PAS.TryoutId = @TryoutId) = 0 
						AND ISNULL(PAM.MeasuredValue,0) = 0 
						AND ISNULL(PAM.MeasuredValue2,0) = 0
						AND ISNULL(PAM.MeasuredValue3,0) = 0 THEN 0 ELSE 1 END) AS VARCHAR(2)) + ','
					+'"IsComplete":' + CAST(ISNULL(PAM.IsComplete,0) AS VARCHAR(2)) + ','
					+'"IsSkipped":' + CAST(ISNULL(PAM.IsSkipped,0) AS VARCHAR(2)) + ','
					+'"EvaluationPoint":' + CASE WHEN PAM.EvaluationPoint IS NULL THEN '""' ELSE CAST(PAM.EvaluationPoint AS VARCHAR(10)) END  + ','
					+'"ActivityTypeName":"'+ CASE WHEN PBAT.PBActivityTypeId IS NULL THEN '' ELSE PBAT.ActivityTypeName END + '",'
					+'"ActivityTypeLookup":"'+ CASE WHEN PBAT.PBActivityTypeId IS NULL THEN '' ELSE PBAT.LookupName END + '",'
					+'"DisplayOrder":'+ CAST(PTA.DisplayOrder AS VARCHAR(4)) + ','
					+'"TotalSets":'+ CASE WHEN PTA.TotalSets IS NULL THEN 'null' ELSE CAST(PTA.TotalSets AS VARCHAR(4)) END + ','
					+'"TotalReps":'+ CASE WHEN PTA.TotalReps IS NULL THEN 'null' ELSE CAST(PTA.TotalReps AS VARCHAR(4)) END + ','
					+'"AllowMultiRepsMeasurement":'+ CASE WHEN (PTA.AllowMultiRepsMeasurement = 1) THEN 'true' ELSE 'false' END   + ','
					+'"Tempo": "'+ CAST(ISNULL(PTA.Tempo,'') AS VARCHAR(10)) + '",'
					+'"UseSet":'+ CASE WHEN (PTA.UseSet = 1) THEN 'true' ELSE 'false' END  + ','
					+'"MeasurementTypeId":'+ CAST(ISNULL(PA.MeasurementTypeId,0) AS VARCHAR(4)) + ','
					/*+'"MeasurementType":"'
						+ (SELECT MeasurementName FROM MeasurementType WITH (NOLOCK) 
							WHERE TypeId = ISNULL(PTA.MeasurementTypeId,PA.MeasurementTypeId)
							AND DeletedDate IS NULL) + '",'*/
					+'"MeasurementUnitId":'+ ISNULL(CAST(ISNULL(PA.MeasurementUnitId,0) AS VARCHAR(4)),'0') + ','
					+'"AllowNegativeMeasurement1":'+ CASE WHEN PA.AllowNegativeMeasurement1 = 1 THEN 'true' ELSE 'false' END + ','
					/*+'"MeasurementUnit":"'+ (SELECT UnitName FROM MeasurementUnit WITH (NOLOCK)
											WHERE MeasurementId = ISNULL(PTA.MeasurementUnitId,PA.MeasurementUnitId)
											AND DeletedDate IS NULL) + '",'*/
					+'"MeasurementTypeId2":'+ CAST(ISNULL(PA.MeasurementTypeId2,0) AS VARCHAR(4)) + ','
					+'"MeasurementUnitId2":'+ CAST(ISNULL(PA.MeasurementUnitId2,0) AS VARCHAR(4)) + ','
					+'"AllowNegativeMeasurement2":'+ CASE WHEN PA.AllowNegativeMeasurement2 = 1 THEN 'true' ELSE 'false' END + ','
					
					+'"MeasurementTypeId3":'+ CAST(ISNULL(PA.MeasurementTypeId3,0) AS VARCHAR(4)) + ','
					+'"MeasurementUnitId3":'+ CAST(ISNULL(PA.MeasurementUnitId3,0) AS VARCHAR(4)) + ','
					+'"AllowNegativeMeasurement3":'+ CASE WHEN PA.AllowNegativeMeasurement3 = 1 THEN 'true' ELSE 'false' END + ','

						+'"ActivityDescription":' + '"' + [dbo].[Fn.JSONFormatter](ISNULL(PA.Description,''))  + '" ,'
				--	+'"ActivityDescription":"'+[dbo].[Fn.JSONFormatter]( ISNULL(PA.Description,''))+'"+,'
					+'"IsAccuracyRequired":'+ ( CASE WHEN ISNULL(PTA.IsAccuracyRequired,PA.IsAccuracyRequired) = 1 THEN 'true' ELSE 'false' END) + ','
					+'"IsEvaluationRequired":'+ ( CASE WHEN (PTA.IsEvaluationRequired =1) THEN 'true' ELSE 'false' END)  + ','
					+ '"VideoPath":[' + ISNULL((SELECT STUFF((SELECT ', ' 
											+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
											+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
											+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
											+'"FilePathUrl":' + '"' + (CASE WHEN ISNULL(FilePath,'') = '' THEN '' ELSE @RootUrl + Replace(FilePath,'~','') END)  + '" ,'
											+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) 
											 /*+ ','
											+'"FileName":' + '"' + FileName  + '" ,'
											+'"FileType":' + '"' + FileType  + '" ,'
											+'"FileExtension":' + '"' + FileExtension  + '" ,'
											+'"MimeType":' + '"' + MimeType  + '" ,'
											+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0) */ + '}'
										FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
										WHERE PBActivityId = PA.PBActivityId
										AND FileType = 'V'
										AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'') + ']'	+ ','							
					+ '"ImagePath":[' + ISNULL((SELECT STUFF((SELECT ', ' 
											+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
											+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
											+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
											+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) 
											/*+ ','
											+'"FileName":' + '"' + FileName  + '" ,'
											+'"FileType":' + '"' + FileType  + '" ,'
											+'"FileExtension":' + '"' + FileExtension  + '" ,'
											+'"MimeType":' + '"' + MimeType  + '" ,'
											+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0) */+ '}'
									FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
									WHERE PBActivityId = PA.PBActivityId
									AND FileType = 'I'
									AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
								+ ']' + ','
					+ '"InstructionFilePath":[' + ISNULL((SELECT STUFF((SELECT ', ' 
										+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
											+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
											+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
											+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) 
											/*+ ','
										+'"FileName":' + '"' + FileName  + '" ,'
										+'"FileType":' + '"' + FileType  + '" ,'
										+'"FileExtension":' + '"' + FileExtension  + '" ,'
										+'"MimeType":' + '"' + MimeType  + '" ,'
										+'"FileSizeInBytes":' + ISNULL(CAST(FileSizeInBytes AS VARCHAR(10)),0)*/ + '}'
								FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
								WHERE PBActivityId = PA.PBActivityId
								AND FileType = 'D'
								AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
							+ ']' + ','
					+'"ActivityDuration":'+ CAST(PTA.Duration/60 AS VARCHAR(10)) + '}'
					--+'"ActivityDuration":'+ CAST(CAST(PTA.Duration/60.0 AS NUMERIC(6,2)) AS VARCHAR(10)) + '}'
				FROM
					[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
				LEFT JOIN 
					[dbo].[PBActivity] PA WITH (NOLOCK)
					ON PTA.PBActivityId = PA.PBActivityId 
					AND PA.DeletedDate IS NULL
				LEFT JOIN
					[dbo].[PBActivityType] PBAT  WITH(NOLOCK) 
					ON PBAT.PBActivityTypeId = PA.PBActivityTypeId 
					AND PBAT.DeletedDate IS NULL
				LEFT JOIN 
					[dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
					ON PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
					AND PAM.TryoutId = @TryoutId
				/*LEFT JOIN 
					[dbo].[PlayerActivitySet] PAS WITH (NOLOCK)
					ON PAS.PBTemplateActivityId = PTA.PBTemplateActivityId
					AND PAS.TryoutId = @TryoutId*/
				WHERE
					--PTAS.PBTemplateActivityGroupId = PAG.PBTemplateActivityGroupId
					--AND 
					PTA.PBTemplateActivitySectionId =PTAS.PBTemplateActivitySectionId
					AND PTA.DeletedDate IS NULL
					--AND PAG.DeletedDate IS NULL
					ORDER BY PTAS.DisplayOrder, PTA.DisplayOrder
					FOR XML PATH(''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,''),'') +']' +'}'
				FROM [dbo].[PBTemplateActivitySection] PTAS WITH (NOLOCK)
				WHERE
					PTAS.PBTemplateActivityGroupId = PAG.PBTemplateActivityGroupId
					AND PTAS.DeletedDate IS NULL
					ORDER BY PAG.DisplayOrder, PTAS.DisplayOrder
					FOR XML PATH(''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,''),'') +']' +'}'
			
		FROM
			[dbo].[PBTemplateActivityGroup] PAG WITH (NOLOCK)
		INNER JOIN
			[dbo].[ActivityGroup] AG WITH (NOLOCK)
			ON PAG.ActivityGroupId = AG.ActivityGroupId
		WHERE
			PAG.PBTemplateId = @PBTemplateId
			AND PAG.DeletedDate IS NULL
			AND AG.DeletedDate IS NULL
		ORDER BY PAG.DisplayOrder
		FOR XML PATH (''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,''),'') +']')
		

		SELECT * FROM #Tmp_PBTemplate;

		DROP TABLE #Tmp_PBTemplate;
	END;
END;