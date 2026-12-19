
/*THIS PROCEDURE IS USED TO LOG THE TRYOUT PLAYER'S ACTIVITY MEASUREMENT 
@Created By: Manoj Kumar Shrestha
Created Date: 28-Mar-2017
Test:


Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
	Exec [dbo].[PB.PlayerActivityMeasurement.Log]
	@TryoutId = 4333
	,@PBTemplateActivityId	= 1572
	,@MeasuredValue	= 0
	,@MeasuredValue2 = 0
	,@MeasuredValue3 = 0
	,@HasAccuracy	= 0
	,@AccuracyValue	= 0
	,@Strikes		= 0
	,@Balls		= 0
	
	,@Reps	= 1
	,@SetOrder = 1
	,@Duration = 1
	,@UserId = 335
	,@RequestingUserId = 3	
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


ALTER PROCEDURE [dbo].[PB.PlayerActivityMeasurement.Log]
(
	@TryoutId						INT
	,@PBTemplateActivityId		INT = 0
	,@MeasuredValue					NUMERIC(12,4) = 0
	,@MeasuredValue2				NUMERIC(12,4) = 0
	,@MeasuredValue3				NUMERIC(12,4) = 0
	,@HasAccuracy				BIT = 0
	,@AccuracyValue				NUMERIC(12,2) = 0
	,@Strikes					INT = 0
	,@Balls						INT = 0
	--,@EvaluationPoint 	INT = 0
	,@SetOrder				INT = 0
	,@Reps				INT = 1
	,@Duration			INT = 0
	,@Overwrite			BIT = 0
	,@UserId			INT = 0
	,@RequestingUserId				INT = 0
	,@MsgType						VARCHAR(20) OUTPUT
	,@MsgText						VARCHAR(300) OUTPUT
	,@MsgCode					VARCHAR(10)= '' OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'
	SET @MsgCode = ''

	print @SetOrder
	print @Reps

	DECLARE @EventMetaId INT,@MaxSetorder INT, @UseSet BIT, @IsParent BIT = 0, @MeasurementUnitId INT, @MeasurementUnitId2 INT, @MeasurementUnitId3 INT;
	DECLARE @userOrganization INT
	DECLARE @HasAccess BIT = NULL
	DECLARE @PBTemplateId INT, @AllowMultiRepsMeasurement BIT = 0
	DECLARE @programTypeCode VARCHAR(50) = ''

	Select @EventMetaId = T.EventMetaId, @programTypeCode = ISNULL(EM.ProgramTypeCode,''), @userOrganization = EM.OwnerOrganizationId, @PBTemplateId = EM.ProgramTemplateId from Tryouts T 
			JOIN 
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId 
		where T.TryoutId = @TryoutId AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL;
		
	--======= SELECT THE Activity Measurement Unit
	SELECT @MeasurementUnitId = PA.MeasurementUnitId, @MeasurementUnitId2 = PA.MeasurementUnitId2, @MeasurementUnitId3 = PA.MeasurementUnitId3
	FROM
		dbo.PBTemplateActivity PTA
	INNER JOIN
		dbo.PBActivity PA
		ON PA.PBActivityId = PTA.PBActivityId
	WHERE
		PTA.PBTemplateActivityId = @PBTemplateActivityId;
		
	-- IF Any Measurement Unit exists then there must be Measurement Value
	--IF (@MeasurementUnitId IS NOT NULL OR @MeasurementUnitId2 IS NOT NULL OR @MeasurementUnitId3 IS NOT NULL) AND ISNULL(@MeasuredValue,0) = 0 AND ISNULL(@MeasuredValue2,0) = 0 AND ISNULL(@MeasuredValue3,0) = 0 
	--IF ((@MeasurementUnitId IS NOT NULL OR @MeasurementUnitId2 IS NOT NULL OR @MeasurementUnitId3 IS NOT NULL) AND @MeasuredValue IS NULL AND @MeasuredValue2 IS NULL AND @MeasuredValue3 IS NULL)
	--BEGIN
	--	SET @MsgType = 'ERROR'
	--	SET @MsgText = 'Activity has measurement unit.So not allowed to log without measured value.'
	--	RETURN;
	--END;
		
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT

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
			IF EXISTS (SELECT 1 FROM Tryouts 
						WHERE 
							TryoutId = @TryoutId 
							AND UserId = @UserId
							AND DeletedDate IS NULL)
			BEGIN
				IF @UserId = @RequestingUserId OR @IsParent = 1
				BEGIN
					Set @HasAccess = 1;
				END;
			END
		END
	END
	
	IF EXISTS (SELECT 1 FROM PlayerActivityMeasurement WITH (NOLOCK)
				WHERE TryoutId = @TryoutId
				AND PBTemplateActivityId = @PBTemplateActivityId
				AND IsComplete = 1
				AND DeletedDate IS NULL)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Activity is completed, not allowed to edit.'
		RETURN;
	END;
	
	-- CHECK IF ANY -VE MEASURED VALUE IS GIVEN where -ve is not allowed
	IF EXISTS (SELECT 1
				FROM 
					PBTemplateActivity PTA
				INNER JOIN
					PBActivity PA
					ON PA.PBActivityId =  PTA.PBActivityId
				WHERE
					PTA.PBTemplateActivityId = @PBTemplateActivityId
					AND(
					(ISNULL(PA.AllowNegativeMeasurement1,0) <> 1 AND SIGN(@MeasuredValue) = -1)
					OR (ISNULL(PA.AllowNegativeMeasurement2,0) <> 1 AND SIGN(@MeasuredValue2) = -1)
					OR (ISNULL(PA.AllowNegativeMeasurement3,0) <> 1 AND SIGN(@MeasuredValue3) = -1))
				)
	BEGIN
		SET @MsgType = 'ERROR'
		SET @MsgText = 'Negative measurement not allowed. Please check the measured value'
		RETURN;
	END;
	
	--- USER HAS PERMISSION
	IF (@HasAccess = 1)
	BEGIN		
		Declare @CurrentDate DATETIME= GETUTCDATE();
		
		--============ check set is used or not in template Activity
		SELECT @UseSet = UseSet, @AllowMultiRepsMeasurement = AllowMultiRepsMeasurement
		FROM
			PBTemplateActivity
		WHERE
			PBTemplateActivityId = @PBTemplateActivityId;
		
		BEGIN TRANSACTION Measurement
		--=========== IF SET IS NOT USED FOR ACTIVITY
		IF ISNULL(@UseSet,0) = 0
		BEGIN
			--INSERT UPDATE DATA IN TO PlayerActivityMeasurement
			BEGIN TRY			
				IF EXISTS (SELECT 1 FROM PlayerActivityMeasurement WITH (NOLOCK)
							WHERE TryoutId = @TryoutId
							AND PBTemplateActivityId = @PBTemplateActivityId
							AND DeletedDate IS NULL)
				BEGIN
					UPDATE 
						PlayerActivityMeasurement
					SET
						MeasuredValue =  @MeasuredValue
						,MeasuredValue2 =  @MeasuredValue2
						,MeasuredValue3 =  @MeasuredValue3
						--,EvaluationPoint = @EvaluationPoint
						, UpdatedDate = @CurrentDate
						, UpdatedBy = @RequestingUserId
					WHERE
						TryoutId = @TryoutId
						AND PBTemplateActivityId = @PBTemplateActivityId
						AND DeletedDate IS NULL;
				END
				ELSE
				BEGIN
					INSERT INTO PlayerActivityMeasurement
					(TryoutId, PBTemplateActivityId, MeasuredValue, MeasuredValue2, MeasuredValue3, CreatedDate, CreatedBy)
					VALUES
					(@TryoutId, @PBTemplateActivityId, @MeasuredValue, @MeasuredValue2, @MeasuredValue3, @CurrentDate, @RequestingUserId);
				END;
				
			END TRY
			BEGIN CATCH
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in saving.'
				ROLLBACK TRANSACTION Measurement;
				RETURN;
			END CATCH
			
			--==================== only if accuracy data is given ==========
			IF ISNULL(@AccuracyValue,0) <> 0 OR ISNULL(@Strikes,0) <> 0 OR ISNULL(@Balls,0) <> 0
			BEGIN
				-- DATA INSERT/UPDATE IN THE PlayerActivityAccuracy Table
				BEGIN TRY
					IF EXISTS (SELECT 1 FROM PlayerActivityAccuracy WITH (NOLOCK)
								WHERE TryoutId = @TryoutId
								AND PBTemplateActivityId = @PBTemplateActivityId
								AND DeletedDate IS NULL)
					BEGIN
						UPDATE 
							PlayerActivityAccuracy
						SET
							AccuracyValue =  @AccuracyValue
							, Strikes = @Strikes
							, Balls = @Balls
							, UpdatedDate = @CurrentDate
							, UpdatedBy = @RequestingUserId
						WHERE
							TryoutId = @TryoutId
							AND PBTemplateActivityId = @PBTemplateActivityId
							AND DeletedDate IS NULL;
					END
					ELSE
					BEGIN
						INSERT INTO PlayerActivityAccuracy
						(TryoutId, PBTemplateActivityId, AccuracyValue, Strikes, Balls, CreatedDate, CreatedBy)
						VALUES
						(@TryoutId, @PBTemplateActivityId, @AccuracyValue, @Strikes, @Balls, @CurrentDate, @RequestingUserId);
					END;
					
				END TRY
				BEGIN CATCH
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Error in saving'
					ROLLBACK TRANSACTION Measurement;
					RETURN;
				END CATCH
			END;		
		END;
		ELSE --- SET IS USED IN TemplateActivity
		BEGIN

			IF NOT EXISTS (SELECT 1 FROM PlayerActivityMeasurement WITH (NOLOCK)
							WHERE TryoutId = @TryoutId
							AND PBTemplateActivityId = @PBTemplateActivityId
							AND DeletedDate IS NULL)
			BEGIN
				INSERT INTO PlayerActivityMeasurement
				(TryoutId, PBTemplateActivityId, MeasuredValue, MeasuredValue2, MeasuredValue3, CreatedDate, CreatedBy)
				VALUES
				(@TryoutId, @PBTemplateActivityId, NULL, NULL, NULL, @CurrentDate, @RequestingUserId);
			END;
			
			IF ISNULL(@AllowMultiRepsMeasurement,0) = 0
			BEGIN
				-- GET THE MAXIMUM SET ORDER 
				SET @Setorder = ISNULL((SELECT MAX(SetOrder) FROM PlayerActivitySet
									WHERE
										TryoutId = @TryoutId
										AND PBTemplateActivityId = @PBTemplateActivityId
										AND DeletedDate IS NULL),0) + 1;
			END;
			ELSE	
			BEGIN
				IF @SetOrder IS NULL OR @Reps IS NULL
				BEGIN
					SET @MsgType = 'ERROR'
					SET @MsgText = 'Setorder or set repitition number should not be null, while measuring activity sets'
					ROLLBACK TRANSACTION Measurement;
					RETURN;
				END;
			
				IF EXISTS (SELECT 1 FROM PlayerActivitySet
							WHERE 
								TryoutId = @TryoutId
								AND PBTemplateActivityId = @PBTemplateActivityId
								AND Setorder = @Setorder
								AND Reps = @Reps)
				BEGIN
					IF @OverWrite = 1
					BEGIN
						UPDATE 
							PlayerActivitySet
						SET
							MeasuredValue = @MeasuredValue
							,MeasuredValue2 = @MeasuredValue2
							,MeasuredValue3 = @MeasuredValue3
							,Duration = @Duration
							,UpdatedBy = @RequestingUserId
							,UpdatedDate = @CurrentDate
						WHERE
							TryoutId = @TryoutId
							AND PBTemplateActivityId = @PBTemplateActivityId
							AND Setorder = @Setorder
							AND Reps = @Reps;
							
							GOTO TransCommit
						
					END;
					ELSE
					BEGIN
						SET @MsgType = 'ERROR'
						SET @MsgCode = 'DUP'
						SET @MsgText = 'You have already logged measurements for SET ' +  CAST(@SetOrder AS VARCHAR(4)) + ' REP ' + CAST(@Reps AS VARCHAR(4))
						ROLLBACK TRANSACTION Measurement;
						RETURN;
					END;
				END;
			END;
				
			-- Data Insert/Update in the PlayerActivitySet Table
			BEGIN TRY
				INSERT INTO PlayerActivitySet
				(TryoutId, PBTemplateActivityId,SetOrder,MeasuredValue,MeasuredValue2
				,MeasuredValue3,Reps, Duration, CreatedDate, CreatedBy)
				VALUES
				(@TryoutId, @PBTemplateActivityId,@Setorder, @MeasuredValue,@MeasuredValue2
				,@MeasuredValue3,@Reps, @Duration, @CurrentDate, @RequestingUserId);
					
			END TRY
			BEGIN CATCH
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in saving'
				ROLLBACK TRANSACTION Measurement;
				RETURN;
			END CATCH
		END;
			
		TransCommit:
		COMMIT TRANSACTION Measurement;
		SET @MsgType = 'OK'
		SET @MsgText = 'Transaction Successful'
		
	END
	ELSE
	BEGIN
		SET @MsgText = 'You do not have sufficient permission for this action.'
	END
END
