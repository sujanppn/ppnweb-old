

/*THIS PROCEDURE IS USED GET THE PLAYER Activity List and associate marks
@Created By: Vivek Shrestha
Created Date: 4-Nov-2015
Test: 

DECLARE @EvaluationOutput VARCHAR(MAX)
EXEC [dbo].[PB.PlayerFitnessEvaluation.Get]
	@TryoutId	= 1532
	,@ActivityGroupId	= 10
	,@RequestingUserId 	=  374
	,@EvaluationOutput = @EvaluationOutput OUTPUT
SELECT @EvaluationOutput EvaluationOut

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerFitnessEvaluation.Get]
(
	@TryoutId	INT
	,@ActivityGroupId	INT
	,@RequestingUserId 	INT
	,@EvaluationOutput VARCHAR(MAX) OUTPUT
)
AS

BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;


	DECLARE @ProgramTemplateId INT, @UserId INT, @EventMetaId INT, @OrganizationId INT;
	DECLARE @EvaluationGroup VARCHAR(MAX), @ActivityMeasurement VARCHAR(MAX);
	DECLARE @Activities	VARCHAR(MAX), @HasAccuracy BIT, @TotalScore NUMERIC(9,4),  @AverageScore NUMERIC(9,4);
	DECLARE @PlayerEvaluation VARCHAR(MAX), @Note VARCHAR(1000);
	DECLARE @ActivityGroupName VARCHAR(100)= (SELECT ActivityGroupName FROM ActivityGroup WHERE ActivityGroupId = @ActivityGroupId AND DeletedDate IS NULL)
	
	IF @ActivityGroupName IS NULL 
		SET @ActivityGroupName = ''

	-- FIND OUT PROGRAM TEMPLATE USED AND USER ID
	SELECT @ProgramTemplateId = EM.ProgramTemplateId, @UserId = T.UserId, @EventMetaId = T.EventMetaId
	FROM 
		[dbo].[Tryouts] T WITH (NOLOCK)
	INNER JOIN
		[dbo].[EventMeta] EM WITH (NOLOCK)
		ON T.EventMetaId = EM.EventMetaId
	WHERE 
		T.TryoutId = @TryoutId
		AND T.DeletedDate IS NULL
		AND EM.DeletedDate IS NULL
		
	SELECT @OrganizationId = OwnerOrganizationId FROM [dbo].[EventMeta] WITH (NOLOCK)
	WHERE EventMetaId = @EventMetaId and DeletedDate IS NULL;
		
	IF @ProgramTemplateId IS NULL OR @UserId IS NULL
	BEGIN
		RETURN;
	END;
	
	SET @EvaluationGroup = '"EvaluationGroups" : ['
	
	SELECT @EvaluationGroup += ISNULL(STUFF
		((SELECT DISTINCT ',' +'{"Value": "'+ PTA.SituationName + '"}'
		FROM
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTA.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		WHERE
			PTAG.PBTemplateId = @ProgramTemplateId
			AND PTAG.ActivityGroupId = @ActivityGroupId			
			AND PTA.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
		FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
		), 1, 1,''),'');

	SET @EvaluationGroup += ']'


	
	-- CHECKING FOR ACCURACY FIELD Required or not
	--SELECT @HasAccuracy =IsAccuracyRequired
	--FROM 
	--	[dbo].[ActivityGroup]
	--WHERE 
	--	ActivityGroupId = @ActivityGroupId
	--	AND DeletedDate IS NULL;
	
	/*SET @ActivityMeasurement = '"Measurements" : ['
	
	SELECT @ActivityMeasurement += ISNULL(STUFF
		((SELECT ',' +'{"MeasurementType": "' + MT.MeasurementName  + '",'
					+'"UnitName": "'+ M.UnitName + '"}'
		FROM
			[dbo].[ActivityGroupMeasurement] AGM WITH (NOLOCK)
		LEFT JOIN
			[dbo].[MeasurementType] MT WITH (NOLOCK)
			ON AGM.MeasurementTypeId = MT.TypeId
			AND MT.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementUnit] M WITH (NOLOCK)
			ON AGM.MeasurementUnitId = M.MeasurementId
			AND M.DeletedDate IS NULL
		WHERE
			AGM.ActivityGroupId = @ActivityGroupId
			AND AGM.DeletedDate IS NULL
		FOR XML PATH('')
		), 1, 1,''), '');
		
	SET @ActivityMeasurement += ']'
	*/
	
	--================= LISTING ALL THE ACTIVITIES AND MEASURED VALUE OF USER
	SET @Activities= '"Activities" : ['
	SELECT @Activities += ISNULL(STUFF
		((SELECT ',' +'{"ActivityId": ' + CAST(ISNULL(PTA.PBTemplateActivityId,0) AS VARCHAR(10))  + ','
					+'"ActivityName": "'+ PBA.ActivityName + '",'
					+ '"ActivityMeasurementId": "'+ CAST(ISNULL(PBA.MeasurementUnitId, 0) AS VARCHAR(10)) + '",'
					+ '"MeasurementType": "'+ (Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					 PBA.MeasurementTypeId
					 AND PBMT.DeletedDate IS NULL) + '",'
					+'"MeasurementUnit": "'+ (Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
					 PBA.MeasurementUnitId 
					 AND PBMU.DeletedDate IS NULL) + '",'
					
					+ '"ActivityMeasurementId2": "'+ CAST(ISNULL(PBA.MeasurementUnitId2, 0) AS VARCHAR(10)) + '",'
					+ '"MeasurementType2": "'+ (Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					 PBA.MeasurementTypeId2 
					  AND PBMT.DeletedDate IS NULL) + '",'
					+'"MeasurementUnit2": "'+ (Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
					PBA.MeasurementUnitId2 
					AND PBMU.DeletedDate IS NULL) + '",'
					
					+ '"ActivityMeasurementId3": "'+ CAST(ISNULL(PBA.MeasurementUnitId3, 0) AS VARCHAR(10)) + '",'
					+ '"MeasurementType3": "'+ (Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					 PBA.MeasurementTypeId3 
					 AND PBMT.DeletedDate IS NULL) + '",'
					+'"MeasurementUnit3": "'+ (Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
					PBA.MeasurementUnitId3 
					AND PBMU.DeletedDate IS NULL) + '",'
					
					+ '"TotalSets": "'+ CAST(ISNULL(PTA.TotalSets, ISNULL(PBA.TotalSets,0)) AS VARCHAR(10)) + '",'
					+ '"PlannedReps": "'+ CAST(ISNULL(PTA.TotalReps,ISNULL(PBA.TotalReps,0)) AS VARCHAR(10)) + '",'
					+ '"ActivitySet": [' 
						+ ISNULL(STUFF(
						(SELECT ','
						+ '{"ActivitySetId": '+ CAST(ISNULL(PTA.TotalReps, 0) AS VARCHAR(10)) + ','
						+ '"MeasuredValue": ' + (SELECT ISNULL( CONVERT( VARCHAR(10), PAS.MeasuredValue),'')) + ','
						+ '"SetOrder": '+ CAST(ISNULL(PAS.SetOrder, 0) AS VARCHAR(10)) + ','
						+ '"Reps": '+ CAST(ISNULL(PAS.SetOrder, 0) AS VARCHAR(10)) + ','
						+ '"Duration": '+ CAST(ISNULL(PAS.Duration, 0) AS VARCHAR(10)) + '}'
						FROM PlayerActivitySet PAS WITH(NOLOCK)
						WHERE PAS.TryoutId = @TryoutId
							AND PAS.PBTemplateActivityId = PTA.PBTemplateActivityId
							AND PAS.DeletedDate IS NULL
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'')
					+ '],'  
					+ '"EvaluationPoint": ' + CAST(ISNULL(PAA.EvaluationPoint,0) AS VARCHAR(10)) + ','
					+ '"Color": "' + ISNULL(ESC.EvaluationColor,'#FFF') + '",'	
					+ '"HasAccuracy": ' + CAST(ISNULL(PBA.IsAccuracyRequired,0) AS VARCHAR(5)) + ','
					+ '"AccuracyValue": '+ CAST(ISNULL(PAA.AccuracyValue,0) AS VARCHAR(10)) + ',' 
					+'"Strikes": '+ CAST(ISNULL(PAA.Strikes,0) AS VARCHAR(10)) + ','
					+'"Balls": '+ CAST(ISNULL(PAA.Balls,0) AS VARCHAR(10)) + ','
					+ '"EvaluationGroup": "'+ CAST(ISNULL(PTA.SituationName,'') AS VARCHAR(80))	+ '"}'
		FROM
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTA.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		INNER JOIN
			[dbo].[PBActivity] PBA WITH (NOLOCK)
			ON PTA.PBActivityId = PBA.PBActivityId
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
			EvaluationScoreColor ESC ON ESC.EvaluationScoreSettingsId = ESS.EvaluationScoreSettingsId AND ESC.EvaluationPoint = PAA.EvaluationPoint AND ESC.DeletedDate IS NULL
		WHERE
			PTAG.PBTemplateId = @ProgramTemplateId
			AND PTAG.ActivityGroupId = @ActivityGroupId
			AND PTA.DeletedDate IS NULL
			AND PBA.DeletedDate IS NULL
		ORDER BY PTA.DisplayOrder, PTA.PBActivityId
		FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
		), 1, 1,''), '');
		
		/* [dbo].[PlayerActivityMeasurement] PAM WITH (NOLOCK)
			ON PTA.ProgramTemplateActivityId = PAM.ProgramTemplateActivityId*/
		
	SET @Activities += ']'
	


	--=========== SELECTING NOTES FOR TRYOUT ==========
	SELECT @Note = ISNULL(Note,'') 
	FROM 
		[dbo].[PlayerActivityGroupNote] PAGN WITH (NOLOCK)
	WHERE 
		PAGN.TryoutId = @TryoutId
		AND PAGN.PBTemplateId = @ProgramTemplateId
		AND PAGN.DeletedDate IS NULL
	SET @Note = ISNULL(@Note,'')

	--=========== SELECTING TotalScore ==============
	Select @TotalScore = TotalScore, @AverageScore = AverageScore
	FROM
		[dbo].[Tryouts] WITH (NOLOCK)
	WHERE 
		TryoutId = @TryoutId
		AND DeletedDate IS NULL;
		
	SET @TotalScore = ISNULL(@TotalScore,0);
	SET @AverageScore  = ISNULL(@AverageScore ,0);
		
	SET @PlayerEvaluation = '{'+ @EvaluationGroup + ',"ActivityGroupId":'+ CAST(@ActivityGroupId AS VARCHAR(10))
								+ ',"ActivityGroupName":"'+ @ActivityGroupName + '"'
								+ ',' + @Activities + ', "TotalScore":'+ CAST(@TotalScore AS VARCHAR(10)) 
								+ ', "AverageScore":'+ CAST(@AverageScore AS VARCHAR(10)) +',"Note": "'+@Note +'" }'
						
	--SELECT @PlayerEvaluation
	SET @EvaluationOutput = @PlayerEvaluation

END;
