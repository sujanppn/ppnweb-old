
/*THIS PROCEDURE IS USED GET THE PLAYER Activity data
@Created By: Abin
Created Date: 3/17/2017 1:48:12 PM
Test: 

DECLARE @EvaluationOutput VARCHAR(MAX)
EXEC [dbo].[PB.PlayerEvaluationByPBTemplateActivityId.Get]
	@TryoutId	= 3967
	,@PBTemplateActivityId	= 1409
	,@RequestingUserId 	=  335
	,@EvaluationOutput = @EvaluationOutput OUTPUT
SELECT @EvaluationOutput EvaluationOut

*/

ALTER PROCEDURE [dbo].[PB.PlayerEvaluationByPBTemplateActivityId.Get]
(
	@TryoutId	INT
	,@PBTemplateActivityId	INT
	,@RequestingUserId 	INT
	,@EvaluationOutput VARCHAR(MAX) OUTPUT
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @ProgramTemplateId INT, @UserId INT, @EventMetaId INT, @OrganizationId INT;
	DECLARE @EvaluationGroup VARCHAR(MAX), @ActivityMeasurement VARCHAR(MAX);
	DECLARE @HasAccuracy BIT, @TotalScore NUMERIC(9,4),  @AverageScore NUMERIC(9,4);
	DECLARE @PlayerActivityEvaluation VARCHAR(MAX);
	DECLARE @UseScore BIT = 0;

	-- FIND OUT PROGRAM TEMPLATE USED AND USER ID AND USESCORE
	SELECT @ProgramTemplateId = EM.ProgramTemplateId, @UserId = T.UserId, @EventMetaId = T.EventMetaId, @UseScore = ISNULL(PT.UseScore, 0)
	FROM 
		[dbo].[Tryouts] T WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON T.EventMetaId = EM.EventMetaId
	INNER JOIN
		[dbo].[PBTemplate] PT ON EM.ProgramTemplateId = PT.PBTemplateId
	WHERE 
		T.TryoutId = @TryoutId
		AND T.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		AND PT.DeletedDate IS NULL
		
	SELECT @OrganizationId = OwnerOrganizationId FROM [dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId and DeletedDate IS NULL;
	
	IF @ProgramTemplateId IS NULL OR @UserId IS NULL
	BEGIN
		RETURN;
	END;

	----------- ACTIVITY DATA AND MEASURED VALUES OF USER ---------------
	SELECT @PlayerActivityEvaluation =
		'{"ActivityId": ' + CAST(ISNULL(PTA.PBTemplateActivityId,0) AS VARCHAR(10))  + ','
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
				PBA.MeasurementTypeId AND PBMT.DeletedDate IS NULL),'') + '",'
			+ '"MeasurementUnit": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU 
				Where PBMU.MeasurementId = PBA.MeasurementUnitId AND PBMU.DeletedDate IS NULL),'') + '",'
			+'"MeasuredValue": ' + ISNULL((SELECT ISNULL( CONVERT( VARCHAR(10), PAM.MeasuredValue),'')
										FROM 
											[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
										WHERE PAM.TryoutId = @TryoutId
											AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
											AND PAM.DeletedDate IS NULL),0) + ','
			+ '"ActivitySets": [' 
				+ ISNULL(STUFF(
				(SELECT ','
				+ '{"ActivitySetId": '+ CAST(ISNULL(PAS.PlayerActivitySetId, 0) AS VARCHAR(10)) + ','
				+ '"MeasuredValue": ' + (SELECT ISNULL( CONVERT( VARCHAR(10), PAS.MeasuredValue),'')) + ','
				+ '"MeasuredValue2": ' + (SELECT ISNULL( CONVERT( VARCHAR(10), PAS.MeasuredValue2),'')) + ','
				+ '"MeasuredValue3": ' + (SELECT ISNULL( CONVERT( VARCHAR(10), PAS.MeasuredValue3),'')) + ','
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
			+'"MeasuredValue2": ' + ISNULL((SELECT ISNULL( CONVERT( VARCHAR(10), PAM.MeasuredValue2),'')
										FROM 
											[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
										WHERE PAM.TryoutId = @TryoutId
											AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
											AND PAM.DeletedDate IS NULL),0) + ','
					
			+ '"MeasurementUnitId3": '+ CAST(ISNULL(PBA.MeasurementUnitId3, 0) AS VARCHAR(10)) + ','					
			+ '"MeasurementType3": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
				PBA.MeasurementTypeId3 
				AND PBMT.DeletedDate IS NULL),'') + '",'
			+'"MeasurementUnit3": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
			PBA.MeasurementUnitId3 
				AND PBMU.DeletedDate IS NULL),'') + '",'
			+'"MeasuredValue3": ' + ISNULL((SELECT ISNULL( CONVERT( VARCHAR(10), PAM.MeasuredValue3),'')
										FROM 
											[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
										WHERE PAM.TryoutId = @TryoutId
											AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
											AND PAM.DeletedDate IS NULL),0) + ','
			+'"IsComplete": ' + ISNULL((SELECT ISNULL( CONVERT( VARCHAR(10), ISNULL(PAM.IsComplete,0)),'')
										FROM 
											[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
										WHERE PAM.TryoutId = @TryoutId
											AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
											AND PAM.DeletedDate IS NULL),0) + ','
					
			+ '"EvaluationPoint": ' + CAST(ISNULL(PAA.EvaluationPoint,0) AS VARCHAR(10)) + ','
			+ '"Color": "' + ISNULL(ESC.EvaluationColor,'#FFF') + '",'	
			+ '"HasAccuracy": ' + CAST(ISNULL(PBA.IsAccuracyRequired,0) AS VARCHAR(5)) + ',' 
			+ '"AccuracyValue": '+ CAST(ISNULL(PAA.AccuracyValue,0) AS VARCHAR(10)) + ',' 
			+ '"Strikes": '+ CAST(ISNULL(PAA.Strikes,0) AS VARCHAR(10)) + ','
			+ '"Balls": '+ CAST(ISNULL(PAA.Balls,0) AS VARCHAR(10)) + ','
			+ '"IsSkipped": '+ CAST((CASE WHEN (SELECT COUNT(*) FROM PlayerSkippedActivity PSA
								WHERE PSA.TryoutId = @TryoutId AND PSA.PBTemplateActivityId = PTA.PBTemplateActivityId) 
								= 0 THEN 0 ELSE 1 END) AS VARCHAR(10)) + ','
			+ '"EvaluationGroupId": '+ CAST (PTAS.PBTemplateActivitySectionId AS VARCHAR(10)) + ','
			+ '"EvaluationGroup": "'+ CAST(ISNULL(PTAS.SectionName,'') AS VARCHAR(80)) 
			+ '"}'
		FROM
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivitySection] PTAS WITH (NOLOCK)
			ON PTA.PBTemplateActivitySectionId = PTAS.PBTemplateActivitySectionId
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[PBActivity] PBA WITH (NOLOCK)
			ON PTA.PBActivityId = PBA.PBActivityId
		INNER JOIN
			[dbo].[PBActivityType] PBAT WITH (NOLOCK)
			ON PBA.PBActivityTypeId = PBAT.PBActivityTypeId
		LEFT JOIN
			[dbo].[PlayerActivityAccuracy] PAA WITH (NOLOCK)
			ON PTA.PBTemplateActivityId = PAA.PBTemplateActivityId
			AND PAA.DeletedDate IS NULL
			AND PAA.TryoutId = @TryoutId
		LEFT JOIN
			EventMeta EM ON EM.EventMetaId = @EventMetaId AND EM.DeletedDate IS NULL
		LEFT JOIN
			EvaluationScoreSettings ESS ON ESS.OrganizationId = EM.OwnerOrganizationId AND ESS.DeletedDate IS NULL
		LEFT JOIN
			EvaluationScoreColor ESC ON ESC.EvaluationScoreSettingsId = ESS.EvaluationScoreSettingsId 
			AND ESC.EvaluationPoint = PAA.EvaluationPoint AND ESC.DeletedDate IS NULL
		WHERE
			PTAG.PBTemplateId = @ProgramTemplateId
			AND PTA.PBTemplateActivityId = @PBTemplateActivityId
			AND PTA.DeletedDate IS NULL
			AND PTAS.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND PBA.DeletedDate IS NULL
			AND PBAT.DeletedDate IS NULL
						
	--SELECT @PlayerEvaluation
	SET @EvaluationOutput = @PlayerActivityEvaluation

END;
