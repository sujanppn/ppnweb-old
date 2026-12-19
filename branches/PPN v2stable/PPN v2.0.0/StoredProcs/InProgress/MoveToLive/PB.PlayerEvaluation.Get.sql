
/*THIS PROCEDURE IS USED GET THE PLAYER Activity List and associate marks
@Created By: Vivek Shrestha
Created Date: 4-Nov-2015
Test: 

DECLARE @EvaluationOutput VARCHAR(MAX)
EXEC [dbo].[PB.PlayerEvaluation.Get]
	@TryoutId	= 35461
	,@ActivityGroupId	= 58
	,@RequestingUserId 	=  1517
	,@EvaluationOutput = @EvaluationOutput OUTPUT
SELECT @EvaluationOutput EvaluationOut

*/

/*
Updated By: 
Change Log Date:06-Mar-2017 
Desc: 
*/

ALTER PROCEDURE [dbo].[PB.PlayerEvaluation.Get]
(
	@TryoutId	INT
	,@ActivityGroupId	INT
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
	DECLARE @Activities	VARCHAR(MAX), @HasAccuracy BIT, @TotalScore NUMERIC(9,4),  @AverageScore NUMERIC(9,4),@GroupAverageScore NUMERIC(9,4);
	DECLARE @PlayerEvaluation VARCHAR(MAX), @Note VARCHAR(1000), @PBTemplateActivityGroupId INT,@IsActivityGroupComplete BIT;
	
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
	
	--=============
	SELECT @PBTemplateActivityGroupId = PBTemplateActivityGroupId
	FROM 
		PBTemplateActivityGroup PTAG
	WHERE
		PTAG.PBTemplateId = @ProgramTemplateId
		AND PTAG.ActivityGroupId = @ActivityGroupId	
		AND PTAG.DeletedDate IS NULL
		
	--=============
	--======= TO CHECK ALL ACTIVITY OF GROUP IS COMPLETE OR NOT
	IF EXISTS (SELECT 1
				FROM
					PBTemplateActivityGroup PG
				INNER JOIN
					PBTemplateActivitySection PS
					ON PG.PBTemplateActivityGroupId = PS.PBTemplateActivityGroupId
				INNER JOIN
					PBTemplateActivity PA
					ON PS.PBTemplateActivitySectionId = PA.PBTemplateActivitySectionId
				LEFT JOIN
					PlayerActivityMeasurement PM
					ON PM.PBTemplateActivityId = PA.PBTemplateActivityId
					AND PM.TryoutId = @TryoutId
					AND PM.IsComplete = 1
				WHERE
					PG.PBTemplateActivityGroupId = @PBTemplateActivityGroupId
					AND PM.PlayerActivityMeasurementId IS NULL
					AND PG.DeletedDate IS NULL
					AND PS.DeletedDate IS NULL
					AND PA.DeletedDate IS NULL
					AND PM.DeletedDate IS NULL)
	BEGIN
		SET @IsActivityGroupComplete = 0;	
	END;
	ELSE
	BEGIN
		SET @IsActivityGroupComplete = 1;
	END;
	
	SET @EvaluationGroup = '"EvaluationGroups" : ['
	
	SELECT @EvaluationGroup += ISNULL(STUFF
		((SELECT ',' +'{"Id": "'+ CAST(PTAS.PBTemplateActivitySectionId AS VARCHAR(10))+ '","Value": "'+ PTAS.SectionName + '","Order": "'+ CAST(PTAS.DisplayOrder AS VARCHAR(10)) + '"}'
		FROM
			[dbo].[PBTemplateActivitySection] PTAS WITH (NOLOCK)
		INNER JOIN
			[dbo].[PBTemplateActivityGroup] PTAG WITH (NOLOCK)
			ON PTAS.PBTemplateActivityGroupId = PTAG.PBTemplateActivityGroupId
		WHERE
			PTAG.PBTemplateId = @ProgramTemplateId
			AND PTAG.ActivityGroupId = @ActivityGroupId			
			AND PTAS.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
		ORDER BY PTAS.DisplayOrder
		FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'
		), 1, 1,''),'');

	SET @EvaluationGroup += ']'

	--================= LISTING ALL THE ACTIVITIES AND MEASURED VALUE OF USER
	SET @Activities= '"Activities" : ['
	SELECT @Activities += ISNULL(STUFF
		((SELECT ',' +'{"ActivityId": ' + CAST(ISNULL(PTA.PBTemplateActivityId,0) AS VARCHAR(10))  + ','
					+ '"ActivityMasterId": ' + CAST(ISNULL(PTA.PBActivityId,0) AS VARCHAR(10))  + ','
						+'"ActivityDescription":' + '"' + [dbo].[Fn.JSONFormatter](ISNULL(PBA.Description,''))  + '" ,'
					
					+'"VideoPath": [' + ISNULL((SELECT STUFF((SELECT ', ' 
								+'{"ActivityFileId":' + CAST(PBActivityFileId AS VARCHAR(10)) + ','
								+'"FileTitle":' + '"' + ISNULL(FileTitle,'')  + '" ,'
								+'"FileUrl":' + '"' + ISNULL(FileUrl,'')  + '" ,'
								+'"FilePathUrl":' + '"' + (CASE WHEN ISNULL(FilePath,'') = '' THEN '' ELSE @RootUrl + Replace(FilePath,'~','') END)  + '" ,'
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
					
					
					+ '"PlayerNote": "'+ ISNULL(PAN.Note, '') + '",'
					+ '"ActivityName": "'+ PBA.ActivityName + '",'
					+ '"ActivityTypeName": "'+ PBAT.ActivityTypeName + '",'
					+ '"UseSet": '+ CASE WHEN (PTA.UseSet = 1) THEN 'true' ELSE 'false' END + ','
					+ '"SetCount": '+ CAST(ISNULL(PTA.TotalSets,ISNULL(PBA.TotalSets,0)) AS VARCHAR(10))  + ','
					+ '"RepCount": '+ CAST(ISNULL(PTA.TotalReps,ISNULL(PBA.TotalReps,0)) AS VARCHAR(10)) + ','
					+ '"AllowMultiRepsMeasurement": '+ CASE WHEN (PTA.AllowMultiRepsMeasurement = 1) THEN 'true' ELSE 'false' END + ','
					+ '"Tempo": "'+ ISNULL(PTA.Tempo,ISNULL(PBA.Tempo,'')) + '",'
					+ '"MeasurementUnitId": "'+ CAST(ISNULL(PBA.MeasurementUnitId, 0) AS VARCHAR(10)) + '",'					
					+ '"MeasurementType": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					  PBA.MeasurementTypeId 
					 AND PBMT.DeletedDate IS NULL),'') + '",'
					+ '"MeasurementUnit": "'+ ISNULL(MU1.ShortName,'') + '",'
					+'"MeasuredValue": "' + ISNULL(FORMAT(PAM.MeasuredValue,ISNULL(MU1.UnitDataType,'')),'')  + '",'
					+'"LoggedDate": "' +   (CASE WHEN ISNULL(PAM.UpdatedDate,PAM.CreatedDate) IS NULL THEN '' ELSE					
					 CAST(CAST(ISNULL(PAM.UpdatedDate,PAM.CreatedDate)
												AS DATE) AS VARCHAR(25)) END)  + '",'
					+ '"ActivitySets": [' 
						+ ISNULL(STUFF(
						(SELECT ','
						+ '{"ActivitySetId": '+ CAST(ISNULL(PAS.PlayerActivitySetId, 0) AS VARCHAR(10)) + ','
						+ '"MeasuredValue": "' + ISNULL(FORMAT(PAS.MeasuredValue,ISNULL(MU1.UnitDataType,'')),'')  + '",'
						+ '"MeasuredValue2": "' + ISNULL(FORMAT(PAS.MeasuredValue2,ISNULL(MU2.UnitDataType,'')),'')  + '",'
						+ '"MeasuredValue3": "' + ISNULL(FORMAT(PAS.MeasuredValue3,ISNULL(MU3.UnitDataType,'')),'')  + '",'
						+ '"SetOrder": '+ CAST(PAS.SetOrder AS VARCHAR(10)) + ','
						+ '"Reps": '+ CAST(ISNULL(PAS.Reps, 0) AS VARCHAR(10)) + ','
						+ '"LoggedDate":"' + ISNULL(CAST(CAST(ISNULL(PAS.UpdatedDate, PAS.CreatedDate) AS DATE) AS VARCHAR(25)),' ') + '",'
						+ '"Duration": '+ CAST(ISNULL(PAS.Duration/60, 0) AS VARCHAR(10)) + '}'
						FROM PlayerActivitySet PAS WITH(NOLOCK)
						WHERE PAS.TryoutId = @TryoutId
							AND PAS.PBTemplateActivityId = PTA.PBTemplateActivityId
							AND PAS.DeletedDate IS NULL
						ORDER BY ISNULL(PAS.UpdatedDate,PAS.CreatedDate) DESC
						FOR XML PATH(''), root('MyString'), type 
    				 ).value('/MyString[1]','varchar(max)'),1,1,''),'')
					+ '],'  
					
					+ '"MeasurementUnitId2": "'+ CAST(ISNULL(PBA.MeasurementUnitId2, 0) AS VARCHAR(10)) + '",'					
					+ '"MeasurementType2": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					 PBA.MeasurementTypeId2 
					 AND PBMT.DeletedDate IS NULL),'') + '",'
					+'"MeasurementUnit2": "'+ ISNULL(MU2.ShortName,'') + '",'
					+'"MeasuredValue2": "' + ISNULL(FORMAT(PAM.MeasuredValue2,ISNULL(MU2.UnitDataType,'')),'')   + '",'
					
					+ '"MeasurementUnitId3": "'+ CAST(ISNULL(PBA.MeasurementUnitId3, 0) AS VARCHAR(10)) + '",'					
					+ '"MeasurementType3": "'+ ISNULL((Select MeasurementName from MeasurementType PBMT Where PBMT.TypeId = 
					  PBA.MeasurementTypeId3 
					 AND PBMT.DeletedDate IS NULL),'') + '",'
					+'"MeasurementUnit3": "'+ ISNULL(MU3.ShortName,'') + '",'
					+'"MeasuredValue3": "' +  ISNULL(FORMAT(PAM.MeasuredValue3,ISNULL(MU3.UnitDataType,'')),'') + '",'
					+'"UnitDateType1": "'+ ISNULL(MU1.UnitDataType,'') + '",'
					+'"UnitDateType2": "'+ ISNULL(MU2.UnitDataType,'') + '",'
					+'"UnitDateType3": "'+ ISNULL(MU3.UnitDataType,'') + '",'
					+'"AllowNegativeMeasurement1": ' + (CASE WHEN AllowNegativeMeasurement1 = 1 THEN 'true' ELSE 'false' END) + ','
					+'"AllowNegativeMeasurement2": ' + (CASE WHEN AllowNegativeMeasurement2 = 1 THEN 'true' ELSE 'false' END) + ','
					+'"AllowNegativeMeasurement3": ' + (CASE WHEN AllowNegativeMeasurement3 = 1 THEN 'true' ELSE 'false' END) + ','
					+'"IsComplete": ' + CAST(ISNULL(PAM.IsComplete,0) AS VARCHAR(2))+ ','
					+'"EventStartDate": "' + ISNULL(CONVERT(VARCHAR(25), TSqlToolbox.DateTimeUtil.UDF_ConvertUtcToLocalByTimezoneIdentifier(EM.EventTimeZone, EM.StartDate), 101), '') + '",'
					+ '"EvaluationPoint": ' +  ISNULL(CAST(PAM.EvaluationPoint AS VARCHAR(10)),'')  + ','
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
			EvaluationScoreColor ESC ON ESC.EvaluationScoreSettingsId = ESS.EvaluationScoreSettingsId AND ESC.EvaluationPoint = PAM.EvaluationPoint AND ESC.DeletedDate IS NULL
		LEFT JOIN
			[dbo].[PlayerActivityNote] PAN WITH (NOLOCK)
			ON PTA.PBTemplateActivityId = PAN.PBTemplateActivityId
			AND PAN.TryoutId = @TryoutId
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
			AND PTAS.DeletedDate IS NULL
			AND PTAG.DeletedDate IS NULL
			AND PBA.DeletedDate IS NULL
			AND PBAT.DeletedDate IS NULL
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
	
	SELECT @GroupAverageScore = CAST(SUM(ISNULL(PAM.EvaluationPoint,0)) AS FLOAT)/ CAST(COUNT(*) AS FLOAT)
							--CAST(ROUND (AVG( CAST (ISNULL(PAM.EvaluationPoint,0) AS DECIMAL (8,2))), 2) AS float) 
	FROM
		PBTemplateActivityGroup PAG
	INNER JOIN
		PBTemplateActivitySection PAS
		ON PAS.PBTemplateActivityGroupId = PAG.PBTemplateActivityGroupId
	INNER JOIN
		PBTemplateActivity PA
		ON PA.PBTemplateActivitySectionId = PAS.PBTemplateActivitySectionId
	INNER JOIN
		PlayerActivityMeasurement PAM
		ON PA.PBTemplateActivityId = PAM.PBTemplateActivityId
	WHERE
		PAM.TryoutId = @TryoutId
		AND PAG.PBTemplateId = @ProgramTemplateId
		AND PAG.ActivityGroupId = @ActivityGroupId
		AND PAM.EvaluationPoint >= 0
		AND PAG.DeletedDate IS NULL
		AND PAS.DeletedDate IS NULL;
		
	SET @GroupAverageScore = ISNULL(@GroupAverageScore,0);
		
	SET @PlayerEvaluation = '{'+ @EvaluationGroup + ',"ActivityGroupId":'+ CAST(@ActivityGroupId AS VARCHAR(10))
								+ ',"PBTemplateActivityGroupId":' + ISNULL(CAST(@PBTemplateActivityGroupId AS VARCHAR(10)),'')
								+ ',"UseScore":'+ CASE WHEN (@UseScore = 1) THEN 'true' ELSE 'false' END
								+ ',"IsActivityGroupComplete":'+ CASE WHEN (@IsActivityGroupComplete = 1) THEN 'true' ELSE 'false' END
								+ ',"ActivityGroupName":"'+ @ActivityGroupName + '"'
								+ ',' + @Activities 
								+ ', "GroupAverageScore":' + CAST(@GroupAverageScore AS VARCHAR(10)) 
								+ ', "TotalScore":'+ CAST(@TotalScore AS VARCHAR(10)) 
								+ ', "AverageScore":'+ CAST(@AverageScore AS VARCHAR(10)) +',"Note": "'+REPLACE(@Note,'"','\"')+'" }'
						
	--SELECT @PlayerEvaluation
	SET @EvaluationOutput = @PlayerEvaluation
	
	

END;
