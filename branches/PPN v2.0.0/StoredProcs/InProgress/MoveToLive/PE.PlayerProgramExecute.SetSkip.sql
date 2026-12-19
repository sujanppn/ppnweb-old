
/*THIS PROCEDURE IS USED TO SET THE TRYOUT EVALUATION SKIP FLAG OF A PLAYER IN AN EVENT
@Created By: Abin Karmacharya

Test: 
	DECLARE @MsgType VARCHAR(10), @MsgText VARCHAR(100)
	EXEC [dbo].[PE.PlayerProgramExecute.SetSkip]
	@TryoutId = 1533
	,@RequestingUserId = 318
	,@IsProgramSkipped = true
	,@MsgType =	@MsgType OUTPUT
	,@MsgText =	@MsgText OUTPUT
	SELECT @MsgType, @MsgText
*/

ALTER PROCEDURE [dbo].[PE.PlayerProgramExecute.SetSkip]
(
	@TryoutId			INT
	,@IsProgramSkipped	BIT
	,@RequestingUserId	INT
	,@MsgType			VARCHAR(10) =	NULL OUTPUT
	,@MsgText			VARCHAR(100) =	NULL OUTPUT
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
	DECLARE @skippedFlag BIT = NULL
	DECLARE @eventOwnerId INT = NULL

	Select @EventMetaId = T.EventMetaId, @programTypeCode = ISNULL(EM.ProgramTypeCode,'')
			,@userOrganization = EM.OwnerOrganizationId, @programTemplateId = EM.ProgramTemplateId
			,@skippedFlag = ISNULL(T.IsProgramSkipped, 0)
			,@eventOwnerId = EM.OwnerUserID
			 from Tryouts T 
			JOIN 
		EventMeta EM 
		ON EM.EventMetaId = T.EventMetaId 
		where T.TryoutId = @TryoutId AND T.DeletedDate IS NULL AND EM.DeletedDate IS NULL

	EXEC [dbo].[sp.EventMeta.CheckPermission]
	@EventMetaId = @EventMetaId
	,@UserID = @RequestingUserId
	,@OwnerOrganizationId = @userOrganization
	,@HasPermission  = @HasAccess OUTPUT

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
		IF (@skippedFlag = @IsProgramSkipped )
		BEGIN
			SET @MsgText = CASE WHEN @IsProgramSkipped = 1 THEN 'Already skipped this program.' ELSE 'Skip undo already done.' END	
		END
		ELSE
		BEGIN
			Update Tryouts Set 
				IsProgramSkipped = @IsProgramSkipped
				,UpdatedBy = @RequestingUserId
				,UpdatedDate = GETUTCDATE() 
				Where TryoutId = @TryoutId
			SET @MsgType = 'OK'
			SET @MsgText = 'Data updated successfully.'	
		END
	END
	ELSE
	BEGIN
		SET @MsgText = 'You do not have sufficient permission to do this action.'	
	END	
END;

