
/*THIS PROCEDURE IS USED GET THE PLAYER Activity data
@Created By: Abin
Created Date: 3/17/2017 1:48:12 PM
Test: 

DECLARE @EvaluationOutput VARCHAR(MAX)
EXEC [dbo].[PB.PlayerEvaluationByActivityId.Get]
	@TryoutId	= 4022
	,@ActivityId	= 0
	,@PBTemplateActivityId = 1237
	,@RequestingUserId 	=  3
	,@EvaluationOutput = @EvaluationOutput OUTPUT
SELECT @EvaluationOutput EvaluationOut

*/

ALTER PROCEDURE [dbo].[PB.PlayerEvaluationByActivityId.Get]
(
	@TryoutId	INT
	,@ActivityId	INT = 0
	,@PBTemplateActivityid INT = 0
	,@RootUrl	VARCHAR(300) = 'https://api.ppnsports.com'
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

	IF ISNULL(@PBTemplateActivityid,0) = 0 AND ISNULL(@ActivityId,0) = 0
	BEGIN
		SET @EvaluationOutput =  '{}'
		RETURN;
	END;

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
		SET @EvaluationOutput =  '{}'
		RETURN;
	END;

	----------- ACTIVITY DATA AND MEASURED VALUES OF USER ---------------
	SELECT @PlayerActivityEvaluation =
		'{"ActivityId": ' + CAST(ISNULL(PTA.PBTemplateActivityId,0) AS VARCHAR(10))  + ','
			+ '"ActivityMasterId": ' + CAST(ISNULL(PTA.PBActivityId,0) AS VARCHAR(10))  + ','
					
			+'"VideoPath": [' + ISNULL((SELECT STUFF((SELECT ', ' 
						+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
						+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
						+'"FilePathUrl":' + '"' + (CASE WHEN ISNULL(FilePath,'') = '' THEN '' ELSE @RootUrl + Replace(FilePath,'~','') END)  + '" ,'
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
						+'"FilePathUrl":' + '"' + (CASE WHEN ISNULL(FilePath,'') = '' THEN '' ELSE @RootUrl + Replace(FilePath,'~','') END)  + '" ,'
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
						+'"FilePathUrl":' + '"' + (CASE WHEN ISNULL(FilePath,'') = '' THEN '' ELSE @RootUrl + Replace(FilePath,'~','') END)  + '" ,'
						+'"FileName":' + '"' + ISNULL(FileName,'')  + '" }'
				FROM [dbo].[PBActivityFiles] WITH (NOLOCK) 
				WHERE PBActivityId = PTA.PBActivityId
				AND FileType = 'D'
				AND DeletedDate IS NULL FOR XML PATH (''), root('MyString'), type 
						).value('/MyString[1]','varchar(max)'),1,2,'')),'')
			 
			+ '],'
			+ '"ActivityName": "'+ PBA.ActivityName + '",'
			+ '"ActivityTypeName": "'+ PBAT.ActivityTypeName + '",'
			+ '"UseSet": '+ CASE WHEN (PTA.UseSet = 1) THEN 'true' ELSE 'false' END + ','
			+ '"SetCount": '+ CAST(ISNULL(PTA.TotalSets,ISNULL(PBA.TotalSets,0)) AS VARCHAR(10))  + ','
			+ '"RepCount": '+ CAST(ISNULL(PTA.TotalReps,ISNULL(PBA.TotalReps,0)) AS VARCHAR(10)) + ','
			+ '"Tempo": "'+ ISNULL(PTA.Tempo,ISNULL(PBA.Tempo,'')) + '",'
			+ '"MeasurementUnitId": '+ CAST(ISNULL(PBA.MeasurementUnitId, 0) AS VARCHAR(10)) + ','					
			+ '"MeasurementType": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
				PBA.MeasurementTypeId AND PBMT.DeletedDate IS NULL),'') + '",'
			+ '"MeasurementUnit": "'+ ISNULL(MU1.ShortName,'') + '",'
			+'"MeasuredValue": ' + ISNULL(FORMAT(PAM.MeasuredValue,ISNULL(MU1.UnitDataType,'')),'')  + ','
			+ '"ActivitySets": [' 
				+ ISNULL(STUFF(
				(SELECT ','
				+ '{"ActivitySetId": '+ CAST(ISNULL(PAS.PlayerActivitySetId, 0) AS VARCHAR(10)) + ','
				+ '"MeasuredValue": ' + ISNULL(FORMAT(PAS.MeasuredValue,ISNULL(MU1.UnitDataType,'')),'')  + ','
				+ '"MeasuredValue2": ' + ISNULL(FORMAT(PAS.MeasuredValue2,ISNULL(MU2.UnitDataType,'')),'')  + ','
				+ '"MeasuredValue3": ' + ISNULL(FORMAT(PAS.MeasuredValue3,ISNULL(MU3.UnitDataType,'')),'')  + ','
				+ '"SetOrder": '+ CAST(PAS.SetOrder AS VARCHAR(4)) + ','  --  CAST(ROW_NUMBER() OVER (ORDER BY PAS.PlayerActivitySetId) AS VARCHAR(10))
				+ '"LoggedDate":"' + CAST((CAST(ISNULL(PAS.UpdatedDate, PAS.CreatedDate) AS DATE)) AS VARCHAR(25)) + '",'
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
			+'"MeasurementUnit2": "'+ ISNULL(MU2.ShortName,'') + '",'
			+'"MeasuredValue2": ' + ISNULL(FORMAT(PAM.MeasuredValue2,ISNULL(MU2.UnitDataType,'')),'')   + ','
					
			+ '"MeasurementUnitId3": '+ CAST(ISNULL(PBA.MeasurementUnitId3, 0) AS VARCHAR(10)) + ','					
			+ '"MeasurementType3": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
				PBA.MeasurementTypeId3 
				AND PBMT.DeletedDate IS NULL),'') + '",'
			+'"MeasurementUnit3": "'+ ISNULL(MU3.ShortName,'') + '",'
			+'"MeasuredValue3": ' +  ISNULL(FORMAT(PAM.MeasuredValue3,ISNULL(MU3.UnitDataType,'')),'') + ','
			+'"UnitDateType1": "'+ ISNULL(MU1.UnitDataType,'') + '",'
			+'"UnitDateType2": "'+ ISNULL(MU2.UnitDataType,'') + '",'
			+'"UnitDateType3": "'+ ISNULL(MU3.UnitDataType,'') + '",'
			+'"IsComplete": ' + ISNULL( CONVERT( VARCHAR(10), ISNULL(PAM.IsComplete,0)),'') + ','
			+'"LoggedDate": "' + ISNULL(CAST(CAST(ISNULL(PAM.UpdatedDate,PAM.CreatedDate) AS DATE) AS VARCHAR(25)),'') + '",'					
			+ '"EvaluationPoint": ' + ISNULL(CAST(PAM.EvaluationPoint AS VARCHAR(10)),'') + ','
			+ '"EventStartDate": "' + ISNULL(CONVERT(VARCHAR(25), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(EM.EventTimeZone, EM.StartDate), 101), '') + '",'
			+ '"Color": "' + ISNULL(ESC.EvaluationColor,'#FFF') + '",'	
			+ '"HasAccuracy": ' + CAST(ISNULL(PBA.IsAccuracyRequired,0) AS VARCHAR(5)) + ',' 
			+ '"AccuracyValue": '+ CAST(ISNULL(PAA.AccuracyValue,0) AS VARCHAR(10)) + ',' 
			+ '"Strikes": '+ CAST(ISNULL(PAA.Strikes,0) AS VARCHAR(10)) + ','
			+ '"Balls": '+ CAST(ISNULL(PAA.Balls,0) AS VARCHAR(10)) + ','
			+ '"IsSkipped": '+ CAST(ISNULL(PAM.IsSkipped,0) AS VARCHAR(10)) + ','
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
			MeasurementUnit MU1
			ON MU1.MeasurementId = PBA.MeasurementUnitId
		LEFT JOIN
			MeasurementUnit MU2
			ON MU2.MeasurementId = PBA.MeasurementUnitId2
		LEFT JOIN
			MeasurementUnit MU3
			ON MU3.MeasurementId = PBA.MeasurementUnitId3
		LEFT JOIN
			[dbo].[PlayerActivityAccuracy] PAA WITH (NOLOCK)
			ON PTA.PBTemplateActivityId = PAA.PBTemplateActivityId
			AND PAA.TryoutId = @TryoutId
			AND PAA.DeletedDate IS NULL			
		LEFT JOIN
			[dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
			ON PTA.PBTemplateActivityId = PAM.PBTemplateActivityId
			AND PAM.TryoutId = @TryoutId
			AND PAM.DeletedDate IS NULL			
		LEFT JOIN
			EventMeta EM ON EM.EventMetaId = @EventMetaId AND EM.DeletedDate IS NULL
		LEFT JOIN
			EvaluationScoreSettings ESS ON ESS.OrganizationId = EM.OwnerOrganizationId AND ESS.DeletedDate IS NULL
		LEFT JOIN
			EvaluationScoreColor ESC ON ESC.EvaluationScoreSettingsId = ESS.EvaluationScoreSettingsId 
			AND ESC.EvaluationPoint = PAM.EvaluationPoint AND ESC.DeletedDate IS NULL
		WHERE
			PTAG.PBTemplateId = @ProgramTemplateId
			AND PTA.PBActivityId = (CASE WHEN ISNULL(@ActivityId,0) = 0 THEN PTA.PBActivityId ELSE @ActivityId END)
			AND PTA.PBTemplateActivityId = (case WHEN ISNULL(@PBTemplateActivityId,0) = 0 THEN  PTA.PBTemplateActivityId ELSE @PBTemplateActivityId END)
			AND PTA.DeletedDate IS NULL
			AND PTAS.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND PBA.DeletedDate IS NULL
			AND PBAT.DeletedDate IS NULL
						
	--SELECT @PlayerEvaluation
	SET @EvaluationOutput = @PlayerActivityEvaluation

END;
