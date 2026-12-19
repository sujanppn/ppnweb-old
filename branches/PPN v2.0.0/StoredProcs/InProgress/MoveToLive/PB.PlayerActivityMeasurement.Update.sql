/*THIS PROCEDURE IS USED TO ADD/UPDATE THE TRYOUT PLAYER'S ACTIVITY EVALUATION BY ONE ACTIVITY GROUP AT A TIME
@Created By: Vivek Shrestha
Created Date: 2-JUL-20015
Test:

--<Activity> 
--<ActivityEvaluation>
--	<PlayerActivityMeasurementId></PlayerActivityMeasurementId>
--	<ProgramTemplateActivityId></ProgramTemplateActivityId>
--	<ActivityMeasurementId></ActivityMeasurementId>
--	<MeasuredValue></MeasuredValue>
--</ActivityEvaluation>
--</Activity>

Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
	Exec [dbo].[PB.PlayerActivityMeasurement.Update]
	@TryoutId = 4339
	,@ActivityNote = ''
	,@RequestingUserId = 3
	,@ActivityMeasurementXML = 
		'<ActivityGroup><ActivityEvaluation><ProgramTemplateActivityId>1289</ProgramTemplateActivityId><MeasuredValue>0</MeasuredValue><MeasuredValue2>0</MeasuredValue2><MeasuredValue3>0</MeasuredValue3><HasAccuracy>False</HasAccuracy><AccuracyValue>0</AccuracyValue><Strikes>0</Strikes><Balls>0</Balls><EvaluationPoint>0</EvaluationPoint><ActivitySets></ActivitySets></ActivityEvaluation><ActivityEvaluation><ProgramTemplateActivityId>1579</ProgramTemplateActivityId><MeasuredValue>0</MeasuredValue><MeasuredValue2>0</MeasuredValue2><MeasuredValue3>0</MeasuredValue3><HasAccuracy>False</HasAccuracy><AccuracyValue>0</AccuracyValue><Strikes>0</Strikes><Balls>0</Balls><EvaluationPoint>0</EvaluationPoint><ActivitySets><ActivitySet><PlayerActivitySetId>0</PlayerActivitySetId><SetOrder>1</SetOrder><Reps>1</Reps><MeasuredValue>-1</MeasuredValue><MeasuredValue2>0</MeasuredValue2><MeasuredValue3>0</MeasuredValue3><Duration>0</Duration></ActivitySet></ActivitySets></ActivityEvaluation></ActivityGroup>'
,@MsgType = @MsgType OUTPUT
,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText

*/
/*
Updated By: 
Change Log Date:
Desc: 
*/
--Select * from PlayerActivityMeasurement


ALTER PROCEDURE [dbo].[PB.PlayerActivityMeasurement.Update]
(
	@TryoutId						INT
	,@ActivityNote					VARCHAR(800)
	,@ActivityMeasurementXML		xml --VARCHAR(MAX)
	,@RequestingUserId				INT
	,@MsgType						VARCHAR(20) OUTPUT
	,@MsgText						VARCHAR(300) OUTPUT
)
AS
BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'

	DECLARE @EventMetaId INT
	DECLARE @userOrganization INT
	DECLARE @HasAccess BIT = NULL
	DECLARE @programTemplateId INT
	DECLARE @programTypeCode VARCHAR(50) = ''

	Select @EventMetaId = T.EventMetaId, @programTypeCode = ISNULL(EM.ProgramTypeCode,''), @userOrganization = EM.OwnerOrganizationId, @programTemplateId = EM.ProgramTemplateId from Tryouts T 
			JOIN 
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId 
		where T.TryoutId = @TryoutId AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL

	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @RequestingUserId
	,@OwnerOrganizationId = @userOrganization
	,@HasPermission  = @HasAccess OUTPUT

	Select @HasAccess as HasAccess

	IF(@HasAccess != 1 OR @HasAccess IS NULL) -- GIVE ACCESS TO REQUESTING PLAYER'S OWN EVALUATION
	BEGIN
		IF (@programTypeCode NOT IN ('','TRYOUT'))
			BEGIN
			IF ((Select UserId from Tryouts Where TryoutId = @TryoutId AND DeletedDate IS NULL) = @RequestingUserId)
			BEGIN
				Set @HasAccess = 1
			END
		END
	END
	IF (@HasAccess = 1)
	BEGIN
		--Initialize XML Pointer
		DECLARE @XmlPtr AS INT

		-- SELECTING For Activity Measurement
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('ProgramTemplateActivityId[1]', 'int')) AS Id
			, @TryoutId as TryoutId
			,doc.col.value('ProgramTemplateActivityId[1]', 'int') ProgramTemplateActivityId
			--,doc.col.value('ActivityMeasurementId[1]', 'int') ActivityMeasurementId
			,doc.col.value('MeasuredValue[1]', 'varchar(30)') MeasuredValue
			,doc.col.value('MeasuredValue2[1]', 'varchar(30)') MeasuredValue2
			,doc.col.value('MeasuredValue3[1]', 'varchar(30)') MeasuredValue3
			,doc.col.value('EvaluationPoint[1]','INT') EvaluationPoint
		INTO #tmpActivityEvaluationRawList
		FROM @ActivityMeasurementXML.nodes('/ActivityGroup/ActivityEvaluation') doc(col)
		
		-- SELECTING For Activity Sets
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('SetOrder[1]', 'int')) AS Id
			, @TryoutId as TryoutId
			,doc.col.value('../../ProgramTemplateActivityId[1]', 'int') ProgramTemplateActivityId
			,doc.col.value('SetOrder[1]', 'int') AS SetOrder
			,doc.col.value('MeasuredValue[1]', 'numeric(10,2)') AS SetMeasuredValue
			,doc.col.value('MeasuredValue2[1]', 'numeric(10,2)') AS SetMeasuredValue2
			,doc.col.value('MeasuredValue3[1]', 'numeric(10,2)') AS SetMeasuredValue3
			,doc.col.value('Reps[1]', 'int') AS SetReps									---REPS
			,doc.col.value('Duration[1]', 'int') AS SetDuration
		INTO #tmpActivitySets
		FROM @ActivityMeasurementXML.nodes('/ActivityGroup/ActivityEvaluation/ActivitySets/ActivitySet') doc(col)
		
		IF EXISTS (SELECT 1 FROM #tmpActivitySets 
					WHERE
						SetOrder IS NULL
						OR SetReps IS NULL) AND (SELECT COUNT(*) FROM #tmpActivitySets) <> 0
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Setorder or set repitition number should not be null, while measuring activity sets'
			RETURN;
		END;
		
		-- CHECK IF ANY -VE MEASURED VALUE IS GIVEN
		IF EXISTS (SELECT 1
					FROM 
						#tmpActivityEvaluationRawList T
					INNER JOIN
						PBTemplateActivity PTA
						ON PTA.PBTemplateActivityId = T.ProgramTemplateActivityId
					INNER JOIN
						PBActivity PA
						ON PA.PBActivityId =  PTA.PBActivityId
					WHERE
						(ISNULL(PA.AllowNegativeMeasurement1,0) <> 1 AND SIGN(T.MeasuredValue) = -1)
						OR (ISNULL(PA.AllowNegativeMeasurement2,0) <> 1 AND SIGN(T.MeasuredValue2) = -1)
						OR (ISNULL(PA.AllowNegativeMeasurement3,0) <> 1 AND SIGN(T.MeasuredValue3) = -1)
					)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Negative measurement not allowed. Please check the measured value'
			RETURN;
		END;
		
		-- CHECK IF ANY -VE MEASURED VALUE IS GIVEN in SETS
		IF EXISTS (SELECT 1
					FROM 
						#tmpActivitySets T
					INNER JOIN
						PBTemplateActivity PTA
						ON PTA.PBTemplateActivityId = T.ProgramTemplateActivityId
					INNER JOIN
						PBActivity PA
						ON PA.PBActivityId =  PTA.PBActivityId
					WHERE
						(ISNULL(PA.AllowNegativeMeasurement1,0) <> 1 AND SIGN(T.SetMeasuredValue) = -1)
						OR (ISNULL(PA.AllowNegativeMeasurement2,0) <> 1 AND SIGN(T.SetMeasuredValue2) = -1)
						OR (ISNULL(PA.AllowNegativeMeasurement3,0) <> 1 AND SIGN(T.SetMeasuredValue3) = -1)
					)
		BEGIN
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Negative measurement not allowed. Please check the measured value'
			RETURN;
		END;

		SELECT Id, TryoutId, ProgramTemplateActivityId
		,(SELECT CASE WHEN MeasuredValue = '' THEN NULL ELSE CAST(MeasuredValue AS DECIMAL (9,4)) END) AS MeasuredValue 
		,(SELECT CASE WHEN MeasuredValue2 = '' THEN NULL ELSE CAST(MeasuredValue2 AS DECIMAL (9,4)) END) AS MeasuredValue2
		,(SELECT CASE WHEN MeasuredValue3 = '' THEN NULL ELSE CAST(MeasuredValue3 AS DECIMAL (9,4)) END) AS MeasuredValue3
		,EvaluationPoint
		INTO #tmpActivityEvaluationList 
		FROM
			#tmpActivityEvaluationRawList T
		
		
		--=== Selecting for Activity Accuracy
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('ProgramTemplateActivityId[1]', 'int')) AS Id
			, @TryoutId as TryoutId
			,doc.col.value('ProgramTemplateActivityId[1]','INT') ProgramTemplateActivityId
			,doc.col.value('HasAccuracy[1]','BIT') HasAccuracy
			,doc.col.value('AccuracyValue[1]','DECIMAL(9,4)') AccuracyValue
			,doc.col.value('Strikes[1]','INT') Strikes
			,doc.col.value('Balls[1]','INT') Balls
			
			INTO #tmpActivityAccuracyList
			FROM @ActivityMeasurementXML.nodes('/ActivityGroup/ActivityEvaluation') doc(col)
		


		
		/*EXECUTE sp_xml_preparedocument @XmlPtr OUTPUT, @ActivityMeasurementXML

		SELECT ROW_NUMBER() OVER(ORDER BY ProgramTemplateActivityId) AS Id, @TryoutId as TryoutId, * INTO #tmpActivityEvaluationRawList FROM
		OPENXML (@XmlPtr, '/ActivityGroup/ActivityEvaluation', 2) WITH
		(
			ProgramTemplateActivityId INT
			,ActivityMeasurementId INT
			,MeasuredValue VARCHAR(30)
		)

		SELECT * FROM #tmpActivityEvaluationRawList

		SELECT Id, TryoutId, ProgramTemplateActivityId, ActivityMeasurementId,(SELECT CASE WHEN MeasuredValue = '' THEN NULL ELSE CAST(MeasuredValue AS DECIMAL (9,4)) END) AS MeasuredValue INTO #tmpActivityEvaluationList FROM
		#tmpActivityEvaluationRawList

		SELECT * FROM #tmpActivityEvaluationList
		--OPENXML (@XmlPtr, '/ActivityGroup/ActivityEvaluation', 2) WITH
		--(
		--	ProgramTemplateActivityId INT
		--	,ActivityMeasurementId INT
		--	,MeasuredValue VARCHAR(30)
		--)

		--==== WILL BE USED LATER, PLEASE DO NOT DELETE IT
		----DECLARE @activityGroupNote VARCHAR(500)
		----SELECT top 1 @activityGroupNote = ActivityGroupNote FROM
		----OPENXML (@XmlPtr, '/Activity', 2) WITH
		----(
		----	ActivityGroupNote VARCHAR(500) 
		----)
		----Select @activityGroupNote as ActivityGroupNote
		

		SELECT ROW_NUMBER() OVER(ORDER BY ProgramTemplateActivityId) AS Id, @TryoutId as TryoutId, * INTO #tmpActivityAccuracyList FROM
		OPENXML (@XmlPtr, '/ActivityGroup/ActivityEvaluation', 2) WITH
		(
			ProgramTemplateActivityId INT
			,HasAccuracy BIT
			,AccuracyValue DECIMAL (9,4)
			,Strikes INT
			,Balls INT
			,EvaluationPoint INT
		)

		--SELECT * FROM #tmpActivityEvaluationList
		--SELECT * FROM #tmpActivityAccuracyList
		EXECUTE sp_xml_removedocument @XmlPtr;*/

		--UPDATE #tmpActivityEvaluationList SET ActivityMeasurementId = NULL WHERE ActivityMeasurementId = 0

		Declare @CurrentDate DATETIME= GETUTCDATE()
		
		BEGIN TRANSACTION Measurement
		--Select * from PlayerActivityMeasurement
		BEGIN TRY
			MERGE INTO 
				PlayerActivityMeasurement PAM
			USING 
				#tmpActivityEvaluationList T
				ON PAM.TryoutId = T.TryoutId
				AND PAM.PBTemplateActivityId = T.ProgramTemplateActivityId
				AND PAM.DeletedDate IS NULL
				--AND PAM.ActivityMeasurementId = T.ActivityMeasurementId
			WHEN MATCHED THEN
				UPDATE	SET PAM.MeasuredValue =  T.MeasuredValue
							,PAM.MeasuredValue2 =  T.MeasuredValue2
							,PAM.MeasuredValue3 =  T.MeasuredValue3
							, PAM.EvaluationPoint = T.EvaluationPoint
							, PAM.UpdatedDate = @CurrentDate
							, PAM.UpdatedBy = @RequestingUserId
			WHEN NOT MATCHED THEN
				INSERT (TryoutId, PBTemplateActivityId, MeasuredValue, MeasuredValue2, MeasuredValue3,EvaluationPoint, CreatedDate, CreatedBy)
				VALUES
					(T.TryoutId, T.ProgramTemplateActivityId, T.MeasuredValue, T.MeasuredValue2, T.MeasuredValue3, T.EvaluationPoint, @CurrentDate, @RequestingUserId);
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in saving.'
			ROLLBACK TRANSACTION Measurement;
			RETURN;
		END CATCH
		
		-- Data Insert/Update in the PlayerActivitySet Table
		BEGIN TRY
			MERGE INTO 
				PlayerActivitySet PAS
			USING 
				#tmpActivitySets T
				ON PAS.TryoutId = T.TryoutId
				AND PAS.PBTemplateActivityId = T.ProgramTemplateActivityId
				AND PAS.SetOrder = T.SetOrder
				AND PAS.Reps = T.SetReps
				AND PAS.DeletedDate IS NULL
			WHEN MATCHED THEN
				UPDATE	SET PAS.MeasuredValue =  T.SetMeasuredValue
							,PAS.MeasuredValue2 =  T.SetMeasuredValue2
							,PAS.MeasuredValue3 =  T.SetMeasuredValue3
							--,PAS.Reps = T.SetReps
							,PAS.Duration = ISNULL(T.SetDuration,0) * 60
							, PAS.UpdatedDate = @CurrentDate
							, PAS.UpdatedBy = @RequestingUserId
			WHEN NOT MATCHED THEN
				INSERT (TryoutId, PBTemplateActivityId,SetOrder,MeasuredValue,MeasuredValue2,MeasuredValue3,Reps, Duration, CreatedDate, CreatedBy)
				VALUES
					(T.TryoutId, T.ProgramTemplateActivityId,T.SetOrder, T.SetMeasuredValue,T.SetMeasuredValue2,T.SetMeasuredValue3,T.SetReps, T.SetDuration, @CurrentDate, @RequestingUserId);
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in saving'
			ROLLBACK TRANSACTION Measurement;
			RETURN;
		END CATCH
		
		-- DATA INSERT/UPDATE IN THE PlayerActivityAccuracy Table
		BEGIN TRY
			MERGE INTO 
				PlayerActivityAccuracy PAA
			USING 
				#tmpActivityAccuracyList TA
				ON PAA.TryoutId = TA.TryoutId
				AND PAA.PBTemplateActivityId = TA.ProgramTemplateActivityId
				AND PAA.DeletedDate IS NULL
			WHEN MATCHED THEN
				UPDATE	SET PAA.AccuracyValue =  TA.AccuracyValue
							, PAA.Strikes = TA.Strikes
							, PAA.Balls = TA.Balls
							
							, PAA.UpdatedDate = @CurrentDate, PAA.UpdatedBy = @RequestingUserId
			WHEN NOT MATCHED THEN
				INSERT (TryoutId, PBTemplateActivityId, AccuracyValue, Strikes, Balls, CreatedDate, CreatedBy)
				VALUES
					(TA.TryoutId, TA.ProgramTemplateActivityId, TA.AccuracyValue, TA.Strikes, TA.Balls, @CurrentDate, @RequestingUserId);
		END TRY
		BEGIN CATCH
			SET @MsgType = 'ERROR'
			SET @MsgText = 'Error in saving'
			ROLLBACK TRANSACTION Measurement;
			RETURN;
		END CATCH
				
		
		-- CALCULATING AVERAGE SCORE OF TRYOUT
		DECLARE @CntActivity INT, @TotalPoint INT, @AveragePoint FLOAT , @BestScore INT ,@WorstScore INT;
		DECLARE @EvaluationPercent FLOAT;
		
		SELECT @CntActivity = COUNT(*), @TotalPoint = SUM(EvaluationPoint)
		FROM
			[dbo].[PlayerActivityMeasurement] WITH (NOLOCK)
		WHERE 
			TryOutId = @TryOutId
			AND EvaluationPoint IS NOT NULL
			AND DeletedDate IS NULL;

		Print @CntActivity
		Print @TotalPoint
			
		SET @AveragePoint = CAST(@TotalPoint AS FLOAT)/CAST(@CntActivity AS FLOAT);
		
		SELECT @BestScore = BestScore, @WorstScore = WorstScore 
		FROM 
			[dbo].[EvaluationScoreSettings] WITH (NOLOCK)
		WHERE 
			OrganizationId = @UserOrganization
			AND DeletedDate IS NULL;
			
		SET @EvaluationPercent = [dbo].[Fn.CalculatePlayerEvaluationTotal] (CAST(@BestScore AS DECIMAL(5,2)),CAST(@WorstScore AS DECIMAL(5,2)),@AveragePoint)
		
		UPDATE [dbo].[Tryouts]
		SET TotalScore = @EvaluationPercent
			, AverageScore  = @AveragePoint
		WHERE 
			TryoutId = @TryOutId;
			
		--=====================
		
		/*Select @programTemplateId = PBTemplateId from PBTemplateActivity where PBTemplateActivityId = (Select TOP 1 ProgramTemplateActivityId from #tmpActivityEvaluationList)*/
		
		
		IF (@programTemplateId IS NOT NULL)
		BEGIN
			DECLARE @PlayerActivityGroupNoteId INT = (SELECT PlayerActivityGroupNoteId FROM PlayerActivityGroupNote WHERE PBTemplateId = @programTemplateId AND TryoutId = @TryoutId AND DeletedDate IS NULL)
			IF (@PlayerActivityGroupNoteId IS NOT NULL)
			BEGIN
				UPDATE PlayerActivityGroupNote SET Note = @ActivityNote, UpdatedDate = @CurrentDate, UpdatedBy = @RequestingUserId WHERE PlayerActivityGroupNoteId = @PlayerActivityGroupNoteId
			END
			ELSE
			BEGIN
				INSERT INTO PlayerActivityGroupNote (PBTemplateId, TryoutId, Note, CreatedDate, CreatedBy)
				Values
					(@programTemplateId, @TryoutId, @ActivityNote, @CurrentDate, @RequestingUserId)
			END
		END
		
		COMMIT TRANSACTION Measurement;
		SET @MsgType = 'OK'
		SET @MsgText = 'Transaction Successful'
		
		Drop Table #tmpActivityEvaluationList
		Drop Table #tmpActivityAccuracyList
	END
	ELSE
	BEGIN
		SET @MsgText = 'You do not have sufficient permission for this action.'
	END
END
