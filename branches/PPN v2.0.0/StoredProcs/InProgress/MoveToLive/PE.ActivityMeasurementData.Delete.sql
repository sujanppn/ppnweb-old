

/*THIS PROCEDURE IS USED TO ADD/UPDATE THE TRYOUT PLAYER'S ACTIVITY DATA BY ONE ACTIVITY AT A TIME
@Created By: Abin Karmacharya
Created Date: 3/1/2017 11:29:02 AM
Test:

Declare @MsgType VARCHAR(20), @MsgText VARCHAR(300)
Exec [dbo].[PE.ActivityMeasurementData.Delete]
	@TryoutId = 3967
	,@PBTemplateActivityId = 1430
	,@PlayerActivitySetId = 0
	,@RequestingUserId = 335
	,@MsgType = @MsgType OUTPUT
	,@MsgText = @MsgText OUTPUT

Select @MsgType, @MsgText

*/

--Select * from PlayerActivityMeasurement


ALTER PROCEDURE [dbo].[PE.ActivityMeasurementData.Delete]
(
	@TryoutId						INT
	,@PBTemplateActivityId			INT
	--,@PlayerActivityMeasurementId	INT
	,@PlayerActivitySetId			INT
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
		where T.TryoutId = @TryoutId 
		--AND T.DeletedDate IS NULL 
		--AND EM.DeletedDate IS NULL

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
		
		IF(@PlayerActivitySetId>0)
		BEGIN
			-- DELETE data in PlayerActivitySet table
			Delete PlayerActivitySet Where TryoutId = @TryoutId AND PlayerActivitySetId = @PlayerActivitySetId;
			IF (SELECT COUNT(*) FROM PlayerActivitySet Where 
				TryoutId = @TryoutId AND PBTemplateActivityId = @PBTemplateActivityId
				AND DeletedDate IS NULL) = 0
			BEGIN
			PRINT 'MAHESH'
				Delete PlayerActivityMeasurement Where TryoutId = @TryoutId AND PBTemplateActivityId = @PBTemplateActivityId;
			END;
		END
		ELSE
		BEGIN
			-- DELETE data in PlayerActivityAccuracy & PlayerActivityMeasurement table
			BEGIN TRANSACTION MeasurementDelete			
			BEGIN TRY
				Delete PlayerActivityAccuracy Where TryoutId = @TryoutId AND PBTemplateActivityId = @PBTemplateActivityId
				Delete PlayerActivityMeasurement Where TryoutId = @TryoutId AND PBTemplateActivityId = @PBTemplateActivityId

				
			END TRY
			BEGIN CATCH
				SET @MsgType = 'ERROR'
				SET @MsgText = 'Error in deleting.'
				ROLLBACK TRANSACTION MeasurementDelete;
				RETURN;
			END CATCH
			COMMIT TRANSACTION MeasurementDelete;
		END
		--COMMIT TRANSACTION MeasurementDelete;
		SET @MsgType = 'OK'
		SET @MsgText = 'Delete Successful'
		
	END
	ELSE
	BEGIN
		SET @MsgText = 'You do not have sufficient permission for this action.'
	END
END
