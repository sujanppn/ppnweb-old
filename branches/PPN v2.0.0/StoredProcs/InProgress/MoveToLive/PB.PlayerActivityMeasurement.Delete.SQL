
/*THIS PROCEDURE IS USED TO DELETE THE TRYOUT PLAYER'S ACTIVITY EVALUATION 
@Created By: Manoj Kumar Shrestha
Created Date: 20-Mar-2017
Test:
Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
	Exec [dbo].[PB.PlayerActivityMeasurement.Delete]
	@TryoutId = 2865
	,@ProgramTemplateActivityId = 1
	,@RequestingUserId = 3
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText

*/
/*
Updated By: Manoj Kumar shrestha
Change Log Date: 24-Sep-2018
Desc: Recalculate average score while deleting record from PlayerActivityMeasurement
*/
--Select * from PlayerActivityMeasurement


ALTER PROCEDURE [dbo].[PB.PlayerActivityMeasurement.Delete]
(
	@TryoutId						INT = 0
	,@ProgramTemplateActivityId		INT = 0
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

	DECLARE @EventMetaId INT
	DECLARE @userOrganization INT
	DECLARE @CntActivity INT, @TotalPoint INT, @AveragePoint FLOAT , @BestScore INT ,@WorstScore INT;
	DECLARE @EvaluationPercent FLOAT;
	DECLARE @HasAccess BIT = NULL
	DECLARE @programTemplateId INT
	DECLARE @programTypeCode VARCHAR(50) = ''

	Select @EventMetaId = T.EventMetaId, @programTypeCode = ISNULL(EM.ProgramTypeCode,'')
	   , @userOrganization = EM.OwnerOrganizationId, @programTemplateId = EM.ProgramTemplateId 
	FROM
	   Tryouts T 
			JOIN 
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId 
		where T.TryoutId = @TryoutId 
		--AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL

	-- check the permission
	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @RequestingUserId
	,@OwnerOrganizationId = @userOrganization
	,@HasPermission  = @HasAccess OUTPUT

	--Select @HasAccess as HasAccess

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
		
		IF EXISTS (SELECT 1 FROM [dbo].[PlayerActivitySet] WITH (NOLOCK)
					WHERE 
						TryoutId = @TryoutId
						AND PBTemplateActivityId = @ProgramTemplateActivityId)
		BEGIN
			SET @MsgType='ERROR'
			SET @MsgText='Data exists in playerActivitySet table.'
			RETURN;
		END;
	
		DELETE FROM PlayerActivityMeasurement
		WHERE 
			TryoutId = @TryoutId
			AND PBTemplateActivityId = @ProgramTemplateActivityId;
			
		DELETE FROM PlayerActivityAccuracy
		WHERE 
			TryoutId = @TryoutId
			AND PBTemplateActivityId = @ProgramTemplateActivityId;
		
		--==== to recalculate Average Score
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
		--==== to recalculate Average Score
	
		SET @MsgType='OK'
		SET @MsgText='OK.'
	
	END
	ELSE
	BEGIN
		SET @MsgText = 'You do not have sufficient permission for this action.'
	END
END
