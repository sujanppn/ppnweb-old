/*THIS PROCEDURE IS USED TO UPDATE ACTIVITY EVALUATION
@Created By: Manoj Kumar Shrestha
Created Date: 29-Mar-2017
Test:


Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
	Exec [dbo].[PB.PlayerActivityMeasurement.Evaluation]
	@TryoutId = 2865
	,@PBTemplateActivityId	= 0
	,@EvaluationPoint = 5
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


ALTER PROCEDURE [dbo].[PB.PlayerActivityMeasurement.Evaluation]
(
	@TryoutId						INT
	,@PBTemplateActivityId		INT = 0
	,@EvaluationPoint			INT = NULL
	,@UserId					INT = 0
	,@RequestingUserId				INT = 0
	,@MsgType						VARCHAR(20) OUTPUT
	,@MsgText						VARCHAR(300) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;

	SET @MsgType='ERROR'
	SET @MsgText='An error occurred.'
	
	DECLARE @EventMetaId INT,@MaxSetorder INT, @UseSet BIT, @IsParent BIT = 0;
	DECLARE @userOrganization INT, @OrganizationId INT
	DECLARE @HasAccess BIT = NULL
	DECLARE @programTypeCode VARCHAR(50) = ''
	
	-- check requesting User is parent of given user or not
	EXEC [dbo].[sp.IsParent.check]
	 @UserId  = @UserId
	,@RequestingUserId = @RequestingUserId
	,@IsParent = @IsParent OUTPUT
	
	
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

	Select @EventMetaId = T.EventMetaId, @programTypeCode = ISNULL(EM.ProgramTypeCode,''), @userOrganization = EM.OwnerOrganizationId from Tryouts T 
			JOIN 
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId 
		where T.TryoutId = @TryoutId AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL
	
	-- CHECK permission on EventMeta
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
	
	--- USER HAS PERMISSION
	IF (@HasAccess = 1)
	BEGIN		
		Declare @CurrentDate DATETIME= GETUTCDATE();
		
		-- data already exists
		IF EXISTS (SELECT 1 FROM PlayerActivityMeasurement WITH (NOLOCK)
					WHERE TryoutId = @TryoutId
					AND PBTemplateActivityId = @PBTemplateActivityId
					AND DeletedDate IS NULL)
		BEGIN
			UPDATE 
				PlayerActivityMeasurement
			SET
				EvaluationPoint  =  @EvaluationPoint
				, UpdatedDate = @CurrentDate
				, UpdatedBy = @RequestingUserId
			WHERE
				TryoutId = @TryoutId
				AND PBTemplateActivityId = @PBTemplateActivityId
				AND DeletedDate IS NULL;
		END;
		ELSE
		BEGIN
			INSERT INTO PlayerActivityMeasurement
			(TryoutId, PBTemplateActivityId, MeasuredValue, MeasuredValue2, MeasuredValue3,EvaluationPoint, CreatedDate, CreatedBy)
			VALUES
			(@TryoutId, @PBTemplateActivityId, NULL, NULL, NULL,@EvaluationPoint, @CurrentDate, @RequestingUserId);
		
		END;
		
		-- CALCULATING AVERAGE SCORE OF TRYOUT
		DECLARE @CntActivity INT, @TotalPoint INT, @AveragePoint FLOAT , @BestScore INT ,@WorstScore INT;
		DECLARE @EvaluationPercent FLOAT;
		
		SELECT @OrganizationId = OwnerOrganizationId
		FROM
			[dbo].[Tryouts] T 
		INNER JOIN
			[dbo].[EventMeta] E
			ON E.EventMetaId = T.EventMetaId
		WHERE
			T.TryoutId = @TryOutId;
		
		SELECT @CntActivity = COUNT(*), @TotalPoint = SUM(EvaluationPoint)
		FROM
			[dbo].[PlayerActivityMeasurement] WITH (NOLOCK)
		WHERE 
			TryOutId = @TryOutId
			AND EvaluationPoint >= 0
			AND DeletedDate IS NULL;

		Print @CntActivity
		Print @TotalPoint
			
		SET @AveragePoint = CAST(@TotalPoint AS FLOAT)/CAST(@CntActivity AS FLOAT);
		
		SELECT @BestScore = BestScore, @WorstScore = WorstScore 
		FROM 
			[dbo].[EvaluationScoreSettings] WITH (NOLOCK)
		WHERE 
			OrganizationId = @OrganizationId
			AND DeletedDate IS NULL;
			
		SET @EvaluationPercent = [dbo].[Fn.CalculatePlayerEvaluationTotal] (CAST(@BestScore AS DECIMAL(5,2)),CAST(@WorstScore AS DECIMAL(5,2)),@AveragePoint)
		
		UPDATE [dbo].[Tryouts]
		SET TotalScore = @EvaluationPercent
			, AverageScore  = @AveragePoint
		WHERE 
			TryoutId = @TryOutId;
			
		--=====================
		
		
		SET @MsgType = 'OK'
		SET @MsgText = 'Evaluation point saved'
		
	END;
	ELSE
	BEGIN
		SET @MsgText = 'You do not have sufficient permission for this action.'
	END
	
	
END;