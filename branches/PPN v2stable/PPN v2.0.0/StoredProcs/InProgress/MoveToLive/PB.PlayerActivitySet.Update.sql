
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
	@TryoutId = 1334
	,@ActivityNote = ''
	,@RequestingUserId = 318
	,@ActivityMeasurementXML = 
		'<ActivityGroup><ActivityEvaluation><ProgramTemplateActivityId>948</ProgramTemplateActivityId><MeasuredValue>1</MeasuredValue><HasAccuracy>False</HasAccuracy><AccuracyValue>0</AccuracyValue><Strikes>0</Strikes><Balls>0</Balls><EvaluationPoint>0</EvaluationPoint><ActivitySets></ActivitySets></ActivityEvaluation><ActivityEvaluation><ProgramTemplateActivityId>952</ProgramTemplateActivityId><MeasuredValue>3</MeasuredValue><MeasuredValue2>3</MeasuredValue2><MeasuredValue3>3</MeasuredValue3><HasAccuracy>False</HasAccuracy><AccuracyValue>0</AccuracyValue><Strikes>0</Strikes><Balls>0</Balls><EvaluationPoint>5</EvaluationPoint><ActivitySets></ActivitySets></ActivityEvaluation><ActivityEvaluation><ProgramTemplateActivityId>953</ProgramTemplateActivityId><MeasuredValue>0</MeasuredValue><MeasuredValue2>3</MeasuredValue2><MeasuredValue3>3</MeasuredValue3><HasAccuracy>False</HasAccuracy><AccuracyValue>0</AccuracyValue><Strikes>0</Strikes><Balls>0</Balls><EvaluationPoint>0</EvaluationPoint><ActivitySets></ActivitySets></ActivityEvaluation></ActivityGroup>'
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


ALTER PROCEDURE [dbo].[PB.PlayerActivitySet.Update_deleted]
(
	@TryoutId						INT
	--,@PBTemplateActivityId			INT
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

		-- SELECTING For Activity Sets
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('SetOrder[1]', 'int')) AS Id
			, @TryoutId as TryoutId
			--, @PBTemplateActivityId as ProgramTemplateActivityId
			,doc.col.value('../../ProgramTemplateActivityId[1]', 'int') ProgramTemplateActivityId
			,doc.col.value('SetOrder[1]', 'int') AS SetOrder
			,doc.col.value('MeasuredValue[1]', 'numeric(10,2)') AS SetMeasuredValue
			,doc.col.value('MeasuredValue2[1]', 'numeric(10,2)') AS SetMeasuredValue2
			,doc.col.value('MeasuredValue3[1]', 'numeric(10,2)') AS SetMeasuredValue3
			,doc.col.value('Reps[1]', 'int') AS SetReps
			,doc.col.value('Duration[1]', 'int') AS SetDuration
		INTO #tmpActivitySets
		FROM @ActivityMeasurementXML.nodes('/ActivityGroup/ActivityEvaluation/ActivitySets/ActivitySet') doc(col)

		
		--=== Selecting for Activity Accuracy
		SELECT
			ROW_NUMBER() OVER(ORDER BY doc.col.value('ProgramTemplateActivityId[1]', 'int')) AS Id
			, @TryoutId as TryoutId
			,doc.col.value('ProgramTemplateActivityId[1]','INT') ProgramTemplateActivityId
			,doc.col.value('HasAccuracy[1]','BIT') HasAccuracy
			,doc.col.value('AccuracyValue[1]','DECIMAL(9,4)') AccuracyValue
			,doc.col.value('Strikes[1]','INT') Strikes
			,doc.col.value('Balls[1]','INT') Balls
			,doc.col.value('EvaluationPoint[1]','INT') EvaluationPoint
			INTO #tmpActivityAccuracyList
			FROM @ActivityMeasurementXML.nodes('/ActivityGroup/ActivityEvaluation') doc(col)

		Declare @CurrentDate DATETIME= GETUTCDATE()
		
		BEGIN TRANSACTION Measurement
		
		-- Data Insert/Update in the PlayerActivitySet Table
		BEGIN TRY
			MERGE INTO 
				PlayerActivitySet PAS
			USING 
				#tmpActivitySets T
				ON PAS.TryoutId = T.TryoutId
				AND PAS.PBTemplateActivityId = T.ProgramTemplateActivityId
				AND PAS.SetOrder = T.SetOrder
				AND PAS.DeletedDate IS NULL
			WHEN MATCHED THEN
				UPDATE	SET PAS.MeasuredValue =  T.SetMeasuredValue
							,PAS.MeasuredValue2 =  T.SetMeasuredValue2
							,PAS.MeasuredValue3 =  T.SetMeasuredValue3
							,PAS.Reps = T.SetReps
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
							, PAA.EvaluationPoint = TA.EvaluationPoint
							, PAA.UpdatedDate = @CurrentDate, PAA.UpdatedBy = @RequestingUserId
			WHEN NOT MATCHED THEN
				INSERT (TryoutId, PBTemplateActivityId, AccuracyValue, Strikes, Balls, EvaluationPoint, CreatedDate, CreatedBy)
				VALUES
					(TA.TryoutId, TA.ProgramTemplateActivityId, TA.AccuracyValue, TA.Strikes, TA.Balls, TA.EvaluationPoint, @CurrentDate, @RequestingUserId);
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
			[dbo].[PlayerActivityAccuracy] WITH (NOLOCK)
		WHERE 
			TryOutId = @TryOutId
			AND EvaluationPoint > 0
			AND DeletedDate IS NULL;
			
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
