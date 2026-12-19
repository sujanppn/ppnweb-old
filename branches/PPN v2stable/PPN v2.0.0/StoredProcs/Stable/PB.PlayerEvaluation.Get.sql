
/*THIS PROCEDURE IS USED GET THE PLAYER Activity List and associate marks
@Created By: Vivek Shrestha
Created Date: 4-Nov-2015
Test: 

DECLARE @EvaluationOutput VARCHAR(MAX)
EXEC [dbo].[PB.PlayerEvaluation.Get]
	@TryoutId	= 1560
	,@ActivityGroupId	= 12
	,@RequestingUserId 	=  318
	,@EvaluationOutput = @EvaluationOutput OUTPUT
SELECT @EvaluationOutput EvaluationOut

*/

/*
Updated By: 
Change Log Date:
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerEvaluation.Get]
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
	DECLARE @UseScore BIT = 0;
	IF @ActivityGroupName IS NULL 
		SET @ActivityGroupName = ''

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
		FOR XML PATH('')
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
					+ '"ActivityMasterId": ' + CAST(ISNULL(PTA.PBActivityId,0) AS VARCHAR(10))  + ','
					+ '"ActivityName": "'+ PBA.ActivityName + '",'
					+ '"UseSet": '+ CASE WHEN (PTA.UseSet = 1) THEN 'true' ELSE 'false' END + ','
					+ '"SetCount": '+ CAST(ISNULL(PTA.TotalSets,ISNULL(PBA.TotalSets,0)) AS VARCHAR(10))  + ','
					+ '"RepCount": '+ CAST(ISNULL(PTA.TotalReps,ISNULL(PBA.TotalReps,0)) AS VARCHAR(10)) + ','
					+ '"Tempo": "'+ ISNULL(PTA.Tempo,ISNULL(PBA.Tempo,'')) + '",'
					+ '"ActivityMeasurementId": "'+ CAST(ISNULL(PTA.MeasurementUnitId, ISNULL(PBA.MeasurementUnitId, 0)) AS VARCHAR(10)) + '",'					
					+ '"MeasurementType": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					 (CASE WHEN PTA.MeasurementTypeId IS NOT NULL THEN PTA.MeasurementTypeId ELSE PBA.MeasurementTypeId END)
					 AND PBMT.DeletedDate IS NULL),'') + '",'
					+'"MeasurementUnit": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
					(CASE WHEN PTA.MeasurementUnitId IS NOT NULL THEN PTA.MeasurementUnitId ELSE PBA.MeasurementUnitId END)
					 AND PBMU.DeletedDate IS NULL),'') + '",'
					
					+'"MeasuredValue": "' + ISNULL((SELECT ISNULL( CONVERT( VARCHAR(10), PAM.MeasuredValue),'')
												FROM 
													[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
												WHERE PAM.TryoutId = @TryoutId
													AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
													AND PAM.DeletedDate IS NULL),0) + '",'
					+ '"ActivitySets": [' 
						+ ISNULL(STUFF(
						(SELECT ','
						+ '{"ActivitySetId": '+ CAST(ISNULL(PTA.TotalReps, 0) AS VARCHAR(10)) + ','
						+ '"MeasuredValue": ' + (SELECT ISNULL( CONVERT( VARCHAR(10), PAS.MeasuredValue),'')) + ','
						+ '"MeasuredValue2": ' + (SELECT ISNULL( CONVERT( VARCHAR(10), PAS.MeasuredValue2),'')) + ','
						+ '"MeasuredValue3": ' + (SELECT ISNULL( CONVERT( VARCHAR(10), PAS.MeasuredValue3),'')) + ','
						+ '"SetOrder": '+ CAST(ISNULL(PAS.SetOrder, 0) AS VARCHAR(10)) + ','
						+ '"Reps": '+ CAST(ISNULL(PAS.Reps, 0) AS VARCHAR(10)) + ','
						+ '"Duration": '+ CAST(ISNULL(PAS.Duration/60, 0) AS VARCHAR(10)) + '}'
						FROM PlayerActivitySet PAS WITH(NOLOCK)
						WHERE PAS.TryoutId = @TryoutId
							AND PAS.PBTemplateActivityId = PTA.PBTemplateActivityId
							AND PAS.DeletedDate IS NULL
						FOR XML PATH('')),1,1,''),'')
					+ '],'  
					
					+ '"ActivityMeasurementId2": "'+ CAST(ISNULL(PTA.MeasurementUnitId2, ISNULL(PBA.MeasurementUnitId2, 0)) AS VARCHAR(10)) + '",'					
					+ '"MeasurementType2": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					 (CASE WHEN PTA.MeasurementTypeId2 IS NOT NULL THEN PTA.MeasurementTypeId2 ELSE PBA.MeasurementTypeId2 END)
					 AND PBMT.DeletedDate IS NULL),'') + '",'
					+'"MeasurementUnit2": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
					(CASE WHEN PTA.MeasurementUnitId2 IS NOT NULL THEN PTA.MeasurementUnitId2 ELSE PBA.MeasurementUnitId2 END)
					 AND PBMU.DeletedDate IS NULL),'') + '",'
					+'"MeasuredValue2": "' + ISNULL((SELECT ISNULL( CONVERT( VARCHAR(10), PAM.MeasuredValue2),'')
												FROM 
													[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
												WHERE PAM.TryoutId = @TryoutId
													AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
													AND PAM.DeletedDate IS NULL),0) + '",'
					
					+ '"ActivityMeasurementId3": "'+ CAST(ISNULL(PTA.MeasurementUnitId3, ISNULL(PBA.MeasurementUnitId3, 0)) AS VARCHAR(10)) + '",'					
					+ '"MeasurementType3": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					 (CASE WHEN PTA.MeasurementTypeId3 IS NOT NULL THEN PTA.MeasurementTypeId3 ELSE PBA.MeasurementTypeId3 END)
					 AND PBMT.DeletedDate IS NULL),'') + '",'
					+'"MeasurementUnit3": "'+ ISNULL((Select ShortName from MeasurementUnit PBMU Where PBMU.MeasurementId =
					(CASE WHEN PTA.MeasurementUnitId3 IS NOT NULL THEN PTA.MeasurementUnitId3 ELSE PBA.MeasurementUnitId3 END)
					 AND PBMU.DeletedDate IS NULL),'') + '",'
					+'"MeasuredValue3": "' + ISNULL((SELECT ISNULL( CONVERT( VARCHAR(10), PAM.MeasuredValue3),'')
												FROM 
													[dbo].[PlayerActivityMeasurement] PAM  WITH (NOLOCK)
												WHERE PAM.TryoutId = @TryoutId
													AND PAM.PBTemplateActivityId = PTA.PBTemplateActivityId
													AND PAM.DeletedDate IS NULL),0) + '",'
					
					+ '"EvaluationPoint": ' + CAST(ISNULL(PAA.EvaluationPoint,0) AS VARCHAR(10)) + ','
					+ '"Color": "' + ISNULL(ESC.EvaluationColor,'#FFF') + '",'	
					+ '"HasAccuracy": ' + CAST(ISNULL(PBA.IsAccuracyRequired,0) AS VARCHAR(5)) + ',' 
					+ '"AccuracyValue": '+ CAST(ISNULL(PAA.AccuracyValue,0) AS VARCHAR(10)) + ',' 
					+ '"Strikes": '+ CAST(ISNULL(PAA.Strikes,0) AS VARCHAR(10)) + ','
					+ '"Balls": '+ CAST(ISNULL(PAA.Balls,0) AS VARCHAR(10)) + ','
					+ '"EvaluationGroup": "'+ CAST(ISNULL(PTA.SituationName,'') AS VARCHAR(80)) 
					+ '"}'
		FROM
			[dbo].[PBTemplateActivity] PTA WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTA.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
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
			EvaluationScoreColor ESC ON ESC.EvaluationScoreSettingsId = ESS.EvaluationScoreSettingsId AND ESC.EvaluationPoint = PAA.EvaluationPoint AND ESC.DeletedDate IS NULL
		/*LEFT JOIN
			[dbo].[MeasurementUnit] MU WITH (NOLOCK)
			ON PBA.MeasurementUnitId = MU.MeasurementId
			AND MU.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[MeasurementType] MT WITH (NOLOCK)
			ON PBA.MeasurementTypeId = MT.TypeId
			AND MT.DeletedDate IS NULL*/
		WHERE
			PTAG.PBTemplateId = @ProgramTemplateId
			AND PTAG.ActivityGroupId = @ActivityGroupId
			AND PTA.DeletedDate IS NULL
			AND PBA.DeletedDate IS NULL
		ORDER BY PTA.DisplayOrder, PTA.PBActivityId
		FOR XML PATH('')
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
								+ ',"UseScore":'+ CASE WHEN (@UseScore = 1) THEN 'true' ELSE 'false' END
								+ ',"ActivityGroupName":"'+ @ActivityGroupName + '"'
								+ ',' + @Activities + ', "TotalScore":'+ CAST(@TotalScore AS VARCHAR(10)) 
								+ ', "AverageScore":'+ CAST(@AverageScore AS VARCHAR(10)) +',"Note": "'+@Note +'" }'
						
	--SELECT @PlayerEvaluation
	SET @EvaluationOutput = @PlayerEvaluation

END;
