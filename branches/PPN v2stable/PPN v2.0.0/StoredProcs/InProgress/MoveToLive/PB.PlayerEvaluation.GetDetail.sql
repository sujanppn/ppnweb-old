/*THIS PROCEDURE IS USED GET THE PLAYER Activity List and associate marks
@Created By: Manoj Kumar Shrestha
Created Date: 22-Mar-2017
Test: 

DECLARE @EvaluationOutput VARCHAR(MAX)
EXEC [dbo].[PB.PlayerEvaluation.GetDetail]
	@TryoutId	= 3967
	,@ActivityGroupId	= 10
	,@RequestingUserId 	=  335
SELECT @EvaluationOutput EvaluationOut

*/

/*
Updated By: 
Change Log Date:06-Mar-2017 
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerEvaluation.GetDetail]
(
	@TryoutId	INT
	,@ActivityGroupId	INT
	,@RequestingUserId 	INT
)
AS 

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @ProgramTemplateId INT, @UserId INT, @EventMetaId INT, @OrganizationId INT;
	DECLARE @EvaluationGroup VARCHAR(MAX), @ActivityMeasurement VARCHAR(MAX);
	DECLARE @Activities	VARCHAR(MAX), @HasAccuracy BIT, @TotalScore NUMERIC(9,4),  @AverageScore NUMERIC(9,4);
	DECLARE @PlayerEvaluation VARCHAR(MAX), @Note VARCHAR(1000);
	--DECLARE @ActivityGroupName VARCHAR(100)= (SELECT ActivityGroupName FROM ActivityGroup WHERE ActivityGroupId = @ActivityGroupId AND DeletedDate IS NULL)
	DECLARE @UseScore BIT = 0;


	-- FIND OUT PROGRAM TEMPLATE USED AND USER ID AND USESCORE
	SELECT PAG.PBTemplateActivityGroupId, PAG.ActivityGroupId, AG.ActivityGroupName 
		,PAG.Duration/60 AS Duration, PAG.DisplayOrder,PAG.ActivityCount,PAG.SituationCount
		,ISNULL(T.TotalScore,0) TotalScore,ISNULL(T.AverageScore ,0) AS AverageScore
		,'[' + ISNULL(STUFF((SELECT ', ' + '{"EvaluationGroupId":'+ CAST(PTAS.PBTemplateActivitySectionId AS VARCHAR(10)) 
			+ ',"EvaluationGroupName":"'+ PTAS.SectionName 
			+ '","DisplayOrder":' + CAST(PTAS.DisplayOrder AS VARCHAR(10)) 
				+ ',"Activities":['
				+ ISNULL(STUFF((SELECT ', ' + '{"ActivityId":' + CAST(ISNULL(PTA.PBTemplateActivityId,0) AS VARCHAR(10)) + ','
				+ '"ActivityMasterId": ' + CAST(ISNULL(PTA.PBActivityId,0) AS VARCHAR(10))  + ','
				+'"VideoPath": [' + ISNULL((SELECT STUFF((SELECT ', ' 
							+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
							+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
							+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
							+'"IsUrl":' +  (CASE WHEN IsUrl = 1 THEN 'true' ELSE 'false' END) + ' ,'
							+'"FileName":' + '"' + ISNULL(FileName,'')  + '" }'
					FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
					WHERE PBActivityId = PTA.PBActivityId
					AND FileType = 'V'
					AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
		 
				+ '],'
				+'"ImagePath": [' + ISNULL((SELECT STUFF((SELECT ', ' 
							+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
							+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
							+'"FileName":' + '"' + ISNULL(FileName,'')  + '" }'
					FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
					WHERE PBActivityId = PTA.PBActivityId
					AND FileType = 'I'
					AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
		 
				+ '],'
				
				+'"InstructionFilePath": [' + ISNULL((SELECT STUFF((SELECT ', ' 
							+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
							+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
							+'"FileName":' + '"' + ISNULL(FileName,'')  + '" }'
					FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
					WHERE PBActivityId = PTA.PBActivityId
					AND FileType = 'D'
					AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
						 ).value('/MyString[1]','varchar(max)'),1,2,'')),'')
		 
				+ '],'
				
				+ '"ActivityName": "'+ PBA.ActivityName + '",'
				+ '"UseSet": '+ CASE WHEN (PTA.UseSet = 1) THEN 'true' ELSE 'false' END + ','
				+ '"SetCount": '+ CAST(ISNULL(PTA.TotalSets,ISNULL(PBA.TotalSets,0)) AS VARCHAR(10))  + ','
				+ '"RepCount": '+ CAST(ISNULL(PTA.TotalReps,ISNULL(PBA.TotalReps,0)) AS VARCHAR(10)) + ','
				+ '"Tempo": "'+ ISNULL(PTA.Tempo,ISNULL(PBA.Tempo,'')) + '",'
				+ '"MeasurementUnitId": '+ CAST(ISNULL(PBA.MeasurementUnitId, 0) AS VARCHAR(10)) + ','					
				+ '"MeasurementType": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
				  PBA.MeasurementTypeId 
				 AND PBMT.DeletedDate IS NULL),'') + '",'
				+'"MeasurementUnit": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
				PBA.MeasurementUnitId
				 AND PBMU.DeletedDate IS NULL),'') + '",'
				+'"MeasuredValue": ' + CAST(PAM.MeasuredValue AS VARCHAR(10)) + ','
				+ '"ActivitySets": [' 
					+ ISNULL(STUFF(
					(SELECT ','
					+ '{"ActivitySetId": '+ CAST(ISNULL(PAS.PlayerActivitySetId, 0) AS VARCHAR(10)) + ','
					+ '"MeasuredValue": ' +  CAST(ISNULL(PAS.MeasuredValue,0) AS VARCHAR(10)) + ','
					+ '"MeasuredValue2": ' +  CAST(ISNULL(PAS.MeasuredValue2,0) AS VARCHAR(10)) + ','
					+ '"MeasuredValue3": ' +  CAST(ISNULL(PAS.MeasuredValue3,0) AS VARCHAR(10)) + ','
					+ '"SetOrder": '+ CAST(ROW_NUMBER() OVER (ORDER BY PAS.PlayerActivitySetId) AS VARCHAR(10)) + ','
					+ '"Reps": '+ CAST(ISNULL(PAS.Reps, 0) AS VARCHAR(10)) + ','
					+ '"Duration": '+ CAST(ISNULL(PAS.Duration/60, 0) AS VARCHAR(10)) + '}'
					FROM PlayerActivitySet PAS WITH(NOLOCK)
					WHERE PAS.TryoutId = @TryoutId
						AND PAS.PBTemplateActivityId = PTA.PBTemplateActivityId
						AND PAS.DeletedDate IS NULL
					FOR XML PATH(''), root('MyString'), type 
				 ).value('/MyString[1]','varchar(max)'),1,1,''),'')
				+ '],'  
				+ '"MeasurementUnitId2": '+ CAST(ISNULL(PBA.MeasurementUnitId2, 0) AS VARCHAR(10)) + ','					
				+ '"MeasurementType2": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
				 PBA.MeasurementTypeId2 
				 AND PBMT.DeletedDate IS NULL),'') + '",'
				+'"MeasurementUnit2": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
				PBA.MeasurementUnitId2 
				 AND PBMU.DeletedDate IS NULL),'') + '",'
				+'"MeasuredValue2": ' + CAST(PAM.MeasuredValue2  AS VARCHAR(10)) + ','
				
				+ '"MeasurementUnitId3": '+ CAST(ISNULL(PBA.MeasurementUnitId3, 0) AS VARCHAR(10)) + ','					
				+ '"MeasurementType3": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
				  PBA.MeasurementTypeId3 
				 AND PBMT.DeletedDate IS NULL),'') + '",'
				+'"MeasurementUnit3": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
				PBA.MeasurementUnitId3 
				 AND PBMU.DeletedDate IS NULL),'') + '",'
				+'"MeasuredValue3": ' + CAST(PAM.MeasuredValue3  AS VARCHAR(10)) + ','
				+'"IsComplete": ' + CAST(ISNULL(PAM.IsComplete,0) AS VARCHAR(10)) + ','
				
				+ '"EvaluationPoint": ' + CASE WHEN PAM.EvaluationPoint IS NULL THEN '""' ELSE CAST(PAM.EvaluationPoint AS VARCHAR(10)) END + ','
				+ '"Color": "' + ISNULL(ESC.EvaluationColor,'#FFF') + '",'	
				+ '"HasAccuracy": ' + CAST(ISNULL(PBA.IsAccuracyRequired,0) AS VARCHAR(5)) + ',' 
				+ '"AccuracyValue": '+ CAST(ISNULL(PAA.AccuracyValue,0) AS VARCHAR(10)) + ',' 
				+ '"Strikes": '+ CAST(ISNULL(PAA.Strikes,0) AS VARCHAR(10)) + ','
				+ '"Balls": '+ CAST(ISNULL(PAA.Balls,0) AS VARCHAR(10)) + ','
				+ '"IsSkipped": '+ CAST(ISNULL(PAM.IsSkipped,0) AS VARCHAR(10)) + '}'
			FROM
				[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
				INNER JOIN
					[dbo].[PBActivity] PBA WITH (NOLOCK)
					ON PTA.PBActivityId = PBA.PBActivityId
				INNER JOIN
					[dbo].[PBActivityType] PBAT WITH (NOLOCK)
					ON PBA.PBActivityTypeId = PBAT.PBActivityTypeId				
				INNER JOIN
					[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
					ON PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
					AND PAM.DeletedDate IS NULL
					AND PAM.TryoutId = @TryoutId
				LEFT JOIN
					[dbo].[PlayerActivityAccuracy] PAA WITH (NOLOCK)
					ON PTA.PBTemplateActivityId = PAA.PBTemplateActivityId
					AND PAA.DeletedDate IS NULL
					AND PAA.TryoutId = @TryoutId
				LEFT JOIN
					EvaluationScoreSettings ESS 
					ON ESS.OrganizationId = EM.OwnerOrganizationId 
					AND ESS.DeletedDate IS NULL
				LEFT JOIN
					EvaluationScoreColor ESC 
					ON ESC.EvaluationScoreSettingsId = ESS.EvaluationScoreSettingsId 
					AND ESC.EvaluationPoint = PAM.EvaluationPoint 
					AND ESC.DeletedDate IS NULL
			WHERE
				PTA.PBTemplateActivitySectionId =PTAS.PBTemplateActivitySectionId
				AND (ISNULL(PAM.MeasuredValue,0) <> 0 OR ISNULL(PAM.MeasuredValue2,0) <> 0 OR ISNULL(PAM.MeasuredValue3,0) <> 0)
				AND PTA.DeletedDate IS NULL
				AND PBA.DeletedDate IS NULL
				AND PBAT.DeletedDate IS NULL
				ORDER BY PTAS.DisplayOrder, PTA.DisplayOrder
				FOR XML PATH(''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,''),'') +']' +'}'
			FROM [dbo].[PBTemplateActivitySection] PTAS WITH (NOLOCK)
			WHERE
				PTAS.PBTemplateActivityGroupId = PAG.PBTemplateActivityGroupId
				AND PTAS.DeletedDate IS NULL
				ORDER BY PAG.DisplayOrder, PTAS.DisplayOrder
				FOR XML PATH(''), root('MyString'), type ).value('/MyString[1]','varchar(max)'),1,2,''),'') + ']'  AS EvaluationGroupJson
	INTO #TMP_ActivityGroup
	FROM 
		[dbo].[Tryouts] T WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON T.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PBTemplate] PT 
		ON EM.ProgramTemplateId = PT.PBTemplateId
	INNER JOIN
		[dbo].[PBTemplateActivityGroup] PAG WITH (NOLOCK)
		ON PAG.PBTemplateId = PT.PBTemplateId
	INNER JOIN
		[dbo].[ActivityGroup] AG WITH (NOLOCK)
		ON PAG.ActivityGroupId = AG.ActivityGroupId
	WHERE 
		T.TryoutId = @TryoutId
		AND AG.ActivityGroupId = (CASE WHEN ISNULL(@ActivityGroupId,0) = 0 THEN AG.ActivityGroupId ELSE @ActivityGroupId END)
		AND T.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND PT.DeletedDate IS NULL;
		
	SELECT * FROM  #TMP_ActivityGroup;

	DROP TABLE  #TMP_ActivityGroup;

END;
